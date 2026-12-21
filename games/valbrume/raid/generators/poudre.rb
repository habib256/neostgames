require_relative '../../mouvements/artificier'
require_relative '../../animations/compact'

# La quatrième fiche a un seul cache. Les poses de l'artificier et du
# fuyard prolongent les vingt poses d'arc. Aucun miroir sur la disquette.
module Poudre
  class Grenade < Toile
    include Boulet
    def initialize(longueur,phase,etape)
      super(16,24)
      boulet(8,17,phase,longueur,etape==3 && phase.even?)
      # Quatre évents sous la bande de fonte. La même lecture reste
      # possible sans la couleur, y compris au pied de Bram.
      [[3,18],[6,19],[9,19],[12,18]].each_with_index do |(x,y),i|
        r(x,y-1,3,3,0)
        next if i>=4-etape
        r(x,y,2,2,etape<2 ? 9 : 11)
        r(x,y,2,1,5)
      end
      if etape==3
        [[1,16],[2,14],[14,14],[15,16],[3,22],[12,22]].each{|x,y|p(x,y,phase.even? ? 10 : 11)}
      end
    end
  end

  def self.acteurs(archers,blocs,encres)
    gestes=Artificier::GESTES.each_index.map{|k|Artificier.new.prepare(k)}
    marche=8.times.map{|i|Artificier.new.prepare(0,2*i)}
    peur=[0,1,2,4,6,8].map{|k|Artificier.new.deroute(k)}
    poses=archers+Gobelin.hybride(gestes+marche+peur)
    raise 'Unexpected throw or run cycle' unless poses.size==50
    # Les flèches utilisent directement le début du dictionnaire. Trier
    # seulement les blocs supplémentaires avant la compression par colonnes.
    nouveaux=poses.drop(archers.size).flat_map do |pose|
      pose.l.flat_map{|ligne|ligne.each_slice(16).to_a}
    end
    (nouveaux.uniq-blocs.keys).sort.each{|bloc|blocs[bloc]=blocs.size*10}
    lignes={}
    index=poses.map do |pose|
      pose.l.map do |ligne|
        ids=ligne.each_slice(16).map{|pixels|blocs.fetch(pixels)}
        lignes[ids] ||= lignes.size
      end
    end
    mots,offsets=RowPacking.pack(lignes.keys)
    # Au cache, sauter les lignes transparentes avant la première et
    # après la dernière. Le 68000 passe directement au bon rang.
    vide=lignes.fetch([0,0,0,0])
    adresses=mots.pack('n*')
    cadres=index.map do |pose|
      haut=pose.index{|i|i!=vide}
      bas=pose.rindex{|i|i!=vide}
      debut=index.size*4+adresses.bytesize
      adresses << pose[haut..bas].map{|i|offsets.fetch(i)*2}.pack('n*')
      [debut,haut,bas-haut].pack('nCC')
    end.join
    raise 'Throw index overflow' if cadres.size+adresses.size>32767 || blocs.size*10>32768
    File.binwrite('out/tireurs.idx',cadres+adresses)
    File.open('out/tireurs.simple','wb') do |f|
      blocs.each_key do |bloc|
        f.write((-1..3).map{|j|bloc.reduce(0){|m,v|m*2+(v<0 ? 0 : j<0 ? 1 : encres[v][j])}}.pack('n5'))
      end
    end
    # Les flèches font référence aux mêmes blocs que dans la banque courte.
    arc=File.binread('out/archer.blc').scan(/(.{10}).{10}/m).join
    raise 'Arrow dictionary moved' unless File.binread('out/tireurs.simple').start_with?(arc)
    poses
  end

  # Une seule petite banque de brandons. Les positions et l'ordre des
  # couches font naître un éclair, des lobes de feu et des volutes de suie.
  # Un morceau occupe 16 x 16. Les décalages sont relatifs au centre.
  # Flash, expansion latérale, champignon puis extinction vers le haut.
  BRAISES=[
    [[0,0,0],[1,-9,-3],[1,8,-2],[1,2,-11]],
    [[5,-19,-10],[5,18,-12],[2,-10,-4],[2,11,-3],[2,-1,-12],[0,0,-1]],
    [[5,-23,-17],[5,22,-18],[3,-17,-3],[3,17,-4],[3,1,-20],[2,-9,-11],[2,9,-12],[2,0,-3]],
    [[5,-24,-23],[5,23,-25],[4,-1,-25],[3,-21,-4],[3,21,-4],[3,-11,-16],[3,11,-17],[2,0,-9],[1,-9,0],[1,9,0]],
    [[4,-20,-9],[4,21,-10],[4,-9,-21],[4,9,-23],[3,1,-15],[5,-22,-23],[5,21,-23],[5,-6,-2]],
    [[4,-16,-15],[4,16,-16],[4,0,-25],[5,-3,-12],[5,9,-7]],
    [[5,-19,-19],[5,19,-21],[5,0,-27]]
  ].freeze

  def self.feu(k)
    t=Toile.new(16,16)
    if k==5
      [[2,12],[8,5],[12,10],[14,2]].each do |x,y|
        t.p(x,y,10)
        t.p(x-1,y+1,8)
      end
      return t
    end
    # Une seule enveloppe par bouffée. L'éclairage suit son volume,
    # les fragments n'ont plus de traits verticaux plaqués par-dessus.
    couleurs=[[9,10,5,5],[11,8,9,10],[11,8,10,5],[6,11,8,9],[0,1,2,3]][k]
    lobes=[[7,8,7],[4,6,4],[10,5,4],[11,10,4],[5,11,4]]
    lobes=[[7,7,6]] if k==0
    lobes=[[7,7,4],[9,6,3]] if k==1
    16.times do |y|
      16.times do |x|
        d=lobes.map{|u,v,r|r-Math.hypot(u-x,v-y)}.max
        next if d<0
        lumiere=(d+(k==4 ? 8-y : y-7)*0.25).floor.clamp(0,3)
        t.p(x,y,couleurs[lumiere])
      end
    end
    if k==0
      [0,1,2,3].each{|i|t.fil(7,7,[0,15,2,14][i],[4,11,14,0][i],5)}
    elsif k.between?(2,3)
      t.disque(6,10,3,k==2 ? 5 : 10)
      t.disque(10,9,2,10)
      t.p(4,5,10)
    end
    t
  end

  def self.effets(encres)
    File.open('out/poudre.dat','wb') do |f|
      [6,4,2,1].each_with_index do |longueur,i|
        2.times do |j|
          t=Grenade.new(longueur,i+j*3,i)
          t.l.each{|ligne|ligne.map!{|c|c<0 ? -1 : encres.fetch(c)}}
          t.export(f,true)
        end
      end
      6.times do |k|
        t=feu(k)
        t.l.each{|ligne|ligne.map!{|c|c<0 ? -1 : encres.fetch(c)}}
        t.export(f,true)
      end
      # Adresses relatives à la table. Rectangle de restauration maximal
      # de 64 x 44 pixels, à partir de la ligne 142.
      pos=BRAISES.size*2
      listes=BRAISES.map do |frame|
        frame.map do |k,x,y|
          raise 'Burst outside frame' unless x.between?(-24,24) && y.between?(-27,1) && (0..5).cover?(k)
          [160*k,x,y].pack('ncc')
        end.join+[-1].pack('n')
      end
      f.write(listes.map{|s|debut=pos;pos+=s.size;debut}.pack('n*')+listes.join)
    end
  end
end
