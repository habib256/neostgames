# La musique telle que le YM la reçoit, comparée aux partitions.
# Trois parties depuis un démarrage à froid : la côte et les mines depuis
# le menu, puis la démo entière avec l'illustration de la tempête.
Dir.chdir(__dir__)
require 'tmpdir'
require 'fileutils'
require './musique'
ROOT=ENV.fetch('NEOST_ROOT')

class Releve
  attr_reader :trames
  def initialize(fichier)
    b=File.binread(fichier)
    n=b[12,4].unpack1('N')
    d=34
    3.times{d=b.index("\0",d)+1}
    @trames=Array.new(n){|i|b[d+16*i,16].bytes}
  end
  def periode(i,voix)=@trames[i][2*voix]+256*(@trames[i][2*voix+1]&15)
  def volume(i,voix)=@trames[i][8+voix]&31

  # La note est-elle celle attendue, vibrato compris ?
  def note?(i,voix,midi)
    return volume(i,voix)==0 if midi==0
    p=Musique.periode(midi)
    volume(i,voix)>0 && (periode(i,voix)-p).abs<=(voix==1 ? p/128+1 : 0)
  end

  # Suit une partition depuis la trame I. Chaque note doit commencer à
  # l'heure, à trois trames près autour d'un chargement, et durer jusqu'à
  # la suivante. Rend le nombre de notes et la trame où l'air s'arrête.
  def suit(i,voix,suite,limite)
    lues=0
    suite.cycle do |midi,duree|
      depart=(i..i+3).find{|t|t+2*duree+4<@trames.size && note?(t,voix,midi)}
      return [lues,i] unless depart && i<limite
      milieu=(depart+1..depart+2*duree-2).all?{|t|note?(t,voix,midi)}
      return [lues,i] unless milieu
      lues+=1
      i=depart+2*duree
    end
  end

  # L'air précédent peut finir sur la même hauteur : une attaque se
  # reconnaît alors au retour du volume à neuf.
  def debut(voix,suite,apres)
    premiere=suite.first
    (apres...@trames.size-200).find do |i|
      note?(i,voix,premiere[0]) && volume(i,voix)==9 &&
        (!note?(i-1,voix,premiere[0]) || volume(i-1,voix)!=9) && suit(i,voix,suite,@trames.size)[0]>=6
    end
  end
end

def verifie(nom,vrai,detail=nil)
  raise "#{nom} #{detail}" unless vrai
end

MER,COTE,MINES=[Musique::MER,Musique::COTE,Musique::MINES].map{|a|Musique.voix(a)}
machines=ENV.fetch('MACHINES','st ste').split
Dir.mktmpdir('musique') do |dir|
  travaux=machines.product(%w[cote mines demo]).map do |m,partie|
    fork do
      image="#{dir}/#{m}-#{partie}.st"
      FileUtils.cp('out/Beyond.st',image)
      appui={'cote'=>'03','mines'=>'04'}[partie]
      # La foudre arrive environ 85 secondes après le départ de la démo.
      trames=partie=='demo' ? 11500 : 6800
      # Le menu arrive vers la trame 3 550 sur ST et 4 100 sur STE. Appuyer
      # avant la démonstration, qui s'ouvre douze secondes plus tard.
      instant=m=='st' ? 4050 : 4600
      commande=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",
        '--machine',m,'--mem','1m','--disk',image,'--disk-ro','--frames',trames.to_s,'--ym-dump',"#{image}.ym"]
      commande+=['--key-hold','6','--scancode-at',instant.to_s,appui] if appui
      verifie('Emulator failed',system(*commande,out:File::NULL,err:File::NULL))
      r=Releve.new("#{image}.ym")
      menu=r.debut(1,MER[0],3000)
      verifie("#{m}: no sea theme",menu)
      # Le mixeur ne change jamais, et les deux ports gardent leur sens.
      verifie("#{m}: mixer changed",r.trames[menu..].map{|t|t[7]}.uniq.size==1)
      if partie=='demo'
        _,coupe=r.suit(menu,1,MER[0],menu+600)
        verifie("#{m}: menu theme broken",coupe>=menu+550,coupe-menu)
        # Le choc de coque prend B, l'illustration fait taire l'air.
        silence=(menu+1200...r.trames.size-120).find{|i|(i...i+60).all?{|t|r.volume(t,0)==0 && r.volume(t,1)==0}}
        verifie("#{m}: vision is not silent",silence)
        reprise=(silence+60...r.trames.size-60).find{|i|r.volume(i,1)>0}
        verifie("#{m}: music lost after the vision",reprise && (reprise..r.trames.size-1).count{|t|r.volume(t,1)>0}>600)
        chocs=(menu+600...silence).count{|t|r.periode(t,1)>=128 && r.periode(t,1)%128==0 && r.volume(t,1)>0}
        verifie("#{m}: hull impacts lost",chocs>20,chocs)
        puts "#{m}: sea theme, hull impacts, silent vision and resume OK"
      else
        air=partie=='cote' ? COTE : MINES
        terre=r.debut(1,air[0],instant)
        verifie("#{m}: no #{partie} theme",terre)
        # Le chant de la mer tient sans trou jusqu'à la fin du décodage.
        notes,fin=r.suit(menu,1,MER[0],terre)
        verifie("#{m}: gap while loading",terre-fin<=60,[notes,fin,terre])
        notes,fin=r.suit(terre,1,air[0],6500)
        verifie("#{m}: #{partie} melody broken",fin>=6500,[notes,fin])
        # L'accompagnement cède au bruit d'entrée, puis revient juste.
        bruit=(terre...terre+40).count{|t|r.volume(t,0)>0 && Musique.voix(partie=='cote' ? Musique::COTE : Musique::MINES)[1].none?{|n,_|Musique.periode(n)==r.periode(t,0)}}
        verifie("#{m}: entry sound lost",bruit>=8,bruit)
        basse=air[1].flat_map{|n,d|[n]*(2*d)}
        juste=(200...1500).count{|k|r.periode(terre+k,0)==Musique.periode(basse[k%basse.size])}
        verifie("#{m}: accompaniment broken",juste>1200,juste)
        puts "#{m}: #{partie}, #{notes} notes in time, load covered, entry sound first OK"
      end
    end
  end
  verifie('Music test failed',travaux.map{|p|Process.wait2(p)[1].success?}.all?)
end
