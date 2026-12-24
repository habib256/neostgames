# Compte à rebours vers la porte. MACHINES=st ou ste pour un seul modèle.
# Le démarrage est commun, puis chaque salle est ouverte par Suite et jouée
# avec le trajet de test_parcours, sans tireur ni écriture pendant le trajet.
require 'open3'
require 'tmpdir'
require 'fileutils'
require_relative 'test_parcours'
Dir.chdir(__dir__)

ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

class Retours < Parcours
  MOT_BANDEAU=3*160+104
  def adresse(nom,decalage=0)
    (@base+SYM.fetch(nom)+decalage).to_s(16)
  end

  def poke(nom,valeur)
    envoie("poke #{adresse(nom)} #{'%04X'%valeur}")
  end

  def ouvre(etape)
    envoie('load 0')
    # Dérouter l'appel du bonus vers huit octets qui notent D0.W dans
    # Attente, inutilisé à terre. La case vide des dizaines montre alors
    # ce code sur les captures du test. Le barème des rangs reste libre.
    debut=@base+SYM.fetch('RetourPorte')
    code=20.times.map{|i|envoie("peek #{(debut+2*i).to_s(16)} 2").hex}
    i=code.index(0x6100) or raise 'No bonus call'
    cible=@base+SYM.fetch('ChiffreVide')
    envoie("poke #{(debut+2*i+2).to_s(16)} #{'%04X'%((cible-(debut+2*i+2))&0xffff)}")
    envoie("poke #{cible.to_s(16)} 33C0#{'%08X'%(@base+SYM.fetch('Attente'))}4E75")
    poke('Suite',etape)
    attend{mot('Etat')==4 && mot('Etape')==etape && mot('Suite')==0 && mot('TempsPlage')>0}
    poke('Attente',0)
    # Sans tireur : une flèche à un pas près déciderait sinon du trajet.
    poke('Archer',0)
    # Ni patrouille ni vague : ce test mesure la course, pas les combats.
    [8,20].each{|d|envoie("poke #{adresse('Crabes',d)} 0000")}
    poke('VagueNo',3)
    poke('Verrou',0)
    instant=mot('TempsPlage')+mot('Trames')
    depart,script=TRAJETS.fetch(etape-1)
    envoie("run #{depart-instant}") if instant<depart
    script.split.flat_map{|m|next [m] if m.match?(/\A[@~!?]/); t,n=m.split('*');[t]*(n||1).to_i}
  end

  # Une trame par appel. Rend le compte initial, le reste à la porte et le
  # bonus, puis vérifie que chaque page dure deux trames.
  def trajet(etape)
    initial=reste=0
    pages=[]
    touches=ouvre(etape)+['.']*40
    until touches.empty?
      touche=touches.shift
      # Au bord d'une planche, avancer le saut prévu, comme Parcours#suis.
      if 'LR'.include?(touche) && mot('Sol')==0 && mot('BordSaut')>0
        suite=touches.index{|x|x!=touche}
        touche=touches.shift(suite+1).last if suite && touches[suite].start_with?('[U')
      end
      # Repères de position et accalmies : hors mesure de cadence.
      case touche[0]
      when '@' then rejoins(touche); pages<<nil; next
      when '!' then accalmie; pages<<nil; next
      when '~','?' then next
      end
      envoie("play #{touche}")
      break if mot('Suite')!=0
      reste=mot('Rebours')
      initial=reste if initial==0
      pages<<envoie("peek #{adresse('Face')} 4")
      raise 'Counter before the gate' if reste>0 && mot('Levee')==0
      break if block_given? && reste>0
    end
    durees=pages.slice_when{|a,b|a.nil? || b.nil?}.flat_map{|l|(l.chunk_while{|a,b|a==b}.map(&:size)[1..-2] || [])}
    raise "Frame pacing in room #{etape}: #{durees.tally}" unless durees.all?{|d|d==2}
    return initial if block_given?
    raise "Room #{etape} not finished #{%w[BramX BramY Butin Levee Blessures].map{|n|mot(n)}}" if mot('Suite')==0
    bonus=mot('Attente')
    attendu=reste>0 ? 25..100 : 0..0
    raise "Bad bonus #{bonus}, #{reste} left" unless attendu.cover?(bonus) && mot('Rebours')==0
    [initial,reste,bonus]
  end

  def image(nom)
    envoie("shot #{File.join(ENV['CAPTURES'],nom)}") if ENV['CAPTURES']
  end

  def bandeau(page)
    7.times.flat_map{|y|24.times.each_slice(4).map{|b|envoie("peek #{(page+MOT_BANDEAU+160*y+b[0]).to_s(16)} 4")}}
  end

  def lent(etape)
    initial=trajet(etape){true}
    raise "No countdown in room #{etape}" unless initial>0
    envoie('joy 00')
    envoie('run 6')
    image("compte-#{etape}.png")
    vallee=@base+SYM.fetch('Vallee')
    face,dos=%w[Face Dos].map{|n|envoie("peek #{adresse(n)} 4").hex}
    raise 'Counter not drawn' if [face,dos].any?{|p|bandeau(p)==bandeau(vallee)}
    # Une chute rend la main au dernier palier sans arrêter le compte.
    avant=mot('Rebours')
    poke('BramY',182*16)
    envoie('run 20')
    raise 'Fall stopped the countdown' unless mot('Protection')>0 && (avant-mot('Rebours')).between?(18,22)
    vies=mot('Blessures')
    tics=0
    muet=true
    while mot('Rebours')>0
      envoie('run 1')
      son=mot('Note')==178 && mot('Duree')>0
      tics+=1 if son && muet
      muet=!son
    end
    raise "Ticks #{tics}" unless tics>=2
    envoie('run 8')
    face,dos=%w[Face Dos].map{|n|envoie("peek #{adresse(n)} 4").hex}
    raise 'Label not restored' unless [face,dos].all?{|p|bandeau(p)==bandeau(vallee)}
    raise 'Late player lost something' unless mot('Blessures')==vies && mot('Butin')==7 && mot('Levee')==32 && mot('Etat')==4
    image("fin-#{etape}.png")
    # Franchir ensuite la porte, sans bonus et sans second compte.
    x,y=Voyage::PLANS.fetch(etape-1).sortie
    poke('BramX',x*16)
    poke('BramY',y*16)
    poke('Sol',y*16)
    attend{mot('Suite')!=0}
    raise 'Late bonus' unless mot('Attente')==0
  end

  def lance(machine)
    envoie('save 0')
    comptes=(1..19).map{|e|trajet(e)}
    comptes.each_with_index do |(i,r,b),k|
      puts "#{machine} #{Voyage::PLANS[k].nom.ljust(13)} #{i/50.0}s, #{r/50.0}s left, bonus #{b}"
    end
    # Windmills attend l'accalmie, Deep Throne le gardien. À The Winch, le
    # pilote prend la dernière gemme au passage, loin de la porte.
    raise 'Scripted walker too often late' unless comptes.count{|i,r,_|i==0 || r>0}>=16
    [4,14].each{|e|lent(e)}
    puts "#{machine} countdown, fall, ticks, label, late exit and frame pacing OK"
  ensure
    @io.close
  end
end

travaux=ENV.fetch('MACHINES','st ste').split.map do |m|
  fork do
    Dir.mktmpdir('retour') do |dir|
      image,etat=%w[game.st boot.state].map{|n|File.join(dir,n)}
      FileUtils.cp('out/Beyond.st',image)
      cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",
           '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
      trace,log,rc=Open3.capture3(*cmd,'--frames',m=='st' ? '3800' : '4300',
        '--probe-every','100','--probe','v=70:4','--save-state',etat)
      raise log unless rc.success?
      base=trace[/.*v=0x(\h+)/m,1].hex-SYM.fetch('Vertical')
      Retours.new(cmd,base,etat).lance(m.upcase)
    end
  end
end
echecs=travaux.reject{|pid|Process.wait2(pid)[1].success?}
abort 'Return countdown failed' unless echecs.empty?
