# Le matin du raid. Compiler la mise en scène, les cadrages au bord
# de l'écran et les masques sur l'hôte. Le ST ne rejoue que les listes.
require_relative 'recit'
require_relative 'renverse'
require_relative 'moulin'
require_relative 'bracelet'
require_relative '../../mouvements/porteur'
require_relative '../../mouvements/gobelin'
require_relative '../../salle/exercices'
require_relative '../../../../assets/valbrume/lettres'
require 'json'
require 'stringio'

# Six attitudes de la seconde patrouille. Les bras restent bien séparés
# du nez pour lire le doigt accusateur et le geste de recul à 320 × 200.
class Railleur < Gobelin
  def ricane(k)
    b=34
    v=[30,31,32,31,29,32][k]
    sx=[31,29,28,30,35,39][k];sy=v-9
    jambe(b,v,42,43,true)
    jambe(b,v,25,43,false)
    membre(b,v-2,sx,sy,7,0);membre(b,v-2,sx,sy,6,6)
    r(27,v-2,15,3,0);r(28,v-1,13,1,7);r(29,v-2,4,3,9)
    # La mâchoire descend au temps fort de chaque éclat de rire.
    x=sx-4;y=sy-7
    tete(x,y,k,false,k-2,k%3, k==5 ? 2 : 0)
    if k.between?(1,4)
      r(x-5,y-2,5,2,0)
      fil(x-5,y-2,x-2,y-1,14)
      d=[0,2,4,2,5][k]
      r(x-6,y+4,10,d+2,0)
      r(x-5,y+4+d,8,2,12)
      r(x-4,y+4+d,5,1,14)
      r(x-4,y+3+d,4,1,11)
      [-5,0,2].each{|i|p(x+i,y+4,10)}
    elsif k==5
      r(x-6,y-2,5,4,0);r(x-5,y-2,3,3,10);p(x-5,y,0)
      r(x-4,y+4,4,4,0)
    end
    ex,ey,hx,hy=[[36,29,30,31],[24,27,15,29],[22,29,13,32],
                  [39,30,28,29],[41,27,31,27],[33,29,26,23]][k]
    [[3,0],[2,13]].each do |r,c|
      membre(sx+4,sy,ex,ey,r,c);membre(ex,ey,hx,hy,r,c)
    end
    disque(hx,hy,4,0);disque(hx,hy,3,13)
    if [1,2].include?(k)
      membre(hx-2,hy,hx-10,hy+3,2,0)
      membre(hx-2,hy,hx-10,hy+3,1,14)
    elsif k==5
      3.times{|i|fil(hx-3+i*2,hy,hx-6+i*3,hy-6,14)}
    end
    r(hx-2,hy-2,4,1,14)
    disque(sx+5,sy,5,0);disque(sx+5,sy,4,2)
    r(sx+2,sy-2,6,2,4);r(sx+2,sy-2,3,1,5)
    r(sx+1,sy+2,9,1,8);p(sx+3,sy+2,10)
    self
  end
end

class Matin
  # Chaque tintement est séparé du suivant par huit poses (32 VBL).
  SIGNAL=36
  COUPS=3.times.map{|i|SIGNAL+8*i}.freeze
  EIRA=156
  DUREE=424
  OMBRE=[0,0,1,1,2,3,10,10,11,12,4,11,7,7,8,13].freeze
  COEUR=%w[
    .000..000.
    0fff00fff0
    0feffffff0
    0efffffff0
    .0ffffff0.
    ..0ffff0..
    ...0ff0...
    ....00....
  ].map{|l|l.chars.map{|c|c=='.' ? -1 : c.hex}}.freeze
  NAIN=[0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
  BRONZE=[0,1,10,11,12,14,10,11,12,13,14,15,7,8,9,14]
  VERT=[0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14]
  def initialize
    @fond=Moulin.paysage
    @fond.r(0,0,320,12,0);@fond.r(0,178,320,22,0)
    @fond.r(0,178,320,1,11)
    @fond.r(0,179,320,1,12)
    @fond.r(0,11,320,1,11)
    texte(@fond.l,8,2,'VALBRUME',1,14)
    texte(@fond.l,247,2,'FIRE / SKIP',1,5)
    @dico={[-1]*16=>0};@liens=[];@poses={};@listes=''.b;@film=''.b
    @nain=JSON.parse(IO.popen(['node','animations/hybrid/bank.js'], &:read)).fetch('clips').to_h do |clip|
      [clip['action'],clip['frames'].map{|s|s.chars.map{|c|c=='.' ? -1 : c.hex}.each_slice(64).to_a}]
    end
    @chute=EXERCICES[4].take(3)+5.times.map{|i|Renverse.new.dessine(i)}
    @course=Gobelin.hybride(16.times.map{|i|Gobelin.new.pose(6,i)})
    @raid=Gobelin.hybride(16.times.map{|i|Gobelin.new.pose(2,i)})
    @portes=[nil]+(1..4).map{|k|Moulin.porte(k)}
    @medaillon=Bracelet.portrait
    @paupiere=Bracelet.cligne.l
    @geste=8.times.map{|k|Bracelet.bras(k).l}
    @porteurs=Gobelin.hybride(14.times.map{|i|Porteur.new.porte(i)})
    Eira.verifie
    poignets=Eira.articulations('coup0').values_at('poignet','bracelet')
    @contact=[EIRA-48,102].each_with_index.map{|p,i|p+(poignets.sum{|a|a[i==0 ? 'x' : 'y']}/2).round}
    @eclats=[5,9,7].each_with_index.map do |r,k|
      t=Toile.new(19,19)
      8.times do |i|
        a=i*Math::PI/4
        d=i.even? ? r : r-2
        debut=k==2 ? d-2 : 0
        t.fil(9+(debut*Math.cos(a)).round,9+(debut*Math.sin(a)).round,
              9+(d*Math.cos(a)).round,9+(d*Math.sin(a)).round,i.even? ? 6 : 14)
      end
      t.disque(9,9,3-k,6) if k<2
      t.l
    end
    @corde=2.times.map do |i|
      t=Toile.new(27,8)
      [0,14,12,10].each_with_index{|c,y|t.r(1,y+2,25,1,c)}
      [4-i,22+i].each{|x|poing(t,x,3)}
      t.l
    end
    @prises=Toile.new(31,8)
    [4,26].each{|x|poing(@prises,x,3)}
    @prises=@prises.l
    @rire=6.times.map{|k|Railleur.new.ricane(k).l}
    @ha=Toile.new(12,7)
    texte(@ha.l,0,0,'HA',1,14)
    @peur=Toile.new(5,10)
    @peur.r(1,0,3,6,14);@peur.r(1,8,3,2,14)
  end

  # Une liste par dessin, indépendamment du décalage sur le Shifter.
  # Chaque ligne commence par le nombre de groupes moins un et le
  # décalage du premier pixel. La sortie à droite est écrêtée au
  # dessin afin de conserver les mêmes listes jusqu'au dernier pas.
  def plan(rows,x,y,palette=nil)
    return if x>=320
    lignes=[]
    premier=nil
    rows.each_with_index do |row,j|
      raise 'Missing sprite row' unless row
      gauche=[0,-x].max
      droite=row.length-1
      gauche+=1 while gauche<=droite && row[gauche]<0
      next if gauche>droite
      droite-=1 while row[droite]<0
      premier||=j
      raise 'Vertical clipping' unless (y+j).between?(0,199)
      groupes=row[gauche..droite].each_slice(16).map do |g|
        g.map!{|c|c<0 ? -1 : palette.fetch(c)} if palette
        g.fill(-1,g.size...16)
        @dico[g] ||= @dico.size
      end
      raise 'Invalid line' if gauche>255 || x+gauche>=512 || groupes.size>20
      lignes[j-premier]=[groupes.size-1,gauche,*groupes]
    end
    return if lignes.empty?
    pos=@poses[lignes] ||= begin
      off=@listes.size
      @listes << [lignes.size-1].pack('n')
      lignes.each do |ligne|
        if ligne
          @listes << ligne.take(2).pack('CC')
          ligne.drop(2).each do |id|
            @liens << @listes.size
            @listes << [id].pack('n')
          end
        else
          @listes << "\xff\x00".b
        end
      end
      off
    end
    @calques << x << (y+premier)*160 << pos
  end

  def gob(x,y,pas,sens,attaque=nil,escorte: true)
    l=attaque ? @raid[attaque].l : @course[pas%16].l
    plan(sens==1 ? l.map(&:reverse) : l,x-(sens==1 ? 29 : 34),y-43,escorte ? BRONZE : VERT)
  end

  def poing(t,x,y)
    t.disque(x,y,3,0)
    t.disque(x,y,2,8)
    t.r(x-1,y-1,4,1,9)
    t.p(x+1,y+1,7)
  end

  def sortie(t)
    # Aux premiers pas, le jambage masque encore la silhouette de Bram.
    battant=[(t-5)/2,(35-t)/2,4].min
    plan(@portes[battant],Moulin::AXE-16,Moulin::SOMMET) if battant>0
    return if t<12
    if t<19
      n=t-12
      x=25+n*2
      y=109+n
      corps=@nain['Walk'][n*2]
      if n<=3
        corps=corps.each_with_index.map do |ligne,j|
          ligne.each_with_index.map{|c,i|Moulin.ouverture(i+x,j+y) ? c : -1}
        end
      end
      plan(corps,x,y,n<2 ? OMBRE : NAIN)
    elsif t<29
      n=t-19
      plan(@nain['Walk'][(14+n*2)%32],39+n*3,116+n*5/9,NAIN)
    else
      n=t.between?(55,68) ? 1 : 0
      plan(@nain['Idle'][n*3],68+n*2,121,NAIN)
    end
  end

  def signal(t)
    # Le plan large et le gros plan gardent le même poignet à chaque
    # phase, y compris pendant la levée et la fin du troisième coup.
    phase=(t-SIGNAL)%8 if gros_plan?(t)
    nom=case t
    when 7..8,20,85 then 'cligne'
    when 3..6,12..17,78..81,88..92 then 'inspire'
    when 21..23,75..77 then 'invite'
    when 24..27 then 'ecoute'
    when 28..29,55..56 then 'bracelet'
    when 30..54 then "coup#{phase}"
    when 57..61,69..70 then 'sourit'
    when 62..74 then 'ecoute'
    when 94..100 then 'surprise'
    when 101..103,114..118 then 'recule'
    when 104..113 then 'alerte'
    when 119..129 then 'appel'
    when 130..137 then 'surprise'
    else 'attente'
    end
    plan(Eira.pose(nom).l,EIRA-48,102)
    plan(@paupiere,Bracelet::X+50,Bracelet::Y+29) if t==COUPS[1]
    if phase
      # Lors de l'entrée et de la sortie du médaillon, ne jamais
      # effacer un avant-bras ni faire apparaître un quatrième contact.
      phase=1 if t<30
      phase=2 if t>54
      plan(@geste[phase],Bracelet::X,Bracelet::Y)
    end
    return unless t.between?(SIGNAL,77)
    # L'éclat part du point de contact réel des deux bracelets.
    # Les trois cœurs se posent dans le sens de lecture, entre les visages.
    COUPS.each_with_index do |debut,i|
      n=t-debut
      next if n<0
      if n<3
        plan(@eclats[n],@contact[0]-9,@contact[1]-9)
        plan(@eclats[n],Bracelet::X+25,Bracelet::Y+48)
      end
      next if n<2
      d=[n-2,6].min
      x=(@contact[0]-16)*(6-d)+(104+14*i)*d
      y=(@contact[1]-12)*(6-d)+(i==1 ? 95 : 101)*d
      plan(COEUR,x/6,y/6)
    end
  end

  def gros_plan?(t)
    t.between?(27,57)
  end

  def embuscade(t)
    n=t-78
    if n>=36
      h=n-36
      x=184-[h*7,64].min
      y=h<=10 ? 164-2*h*(10-h) : 164
      gob(x,y,n*3,-1,h>=8 ? [h-4,15].min : nil)
    else
      gob([320-4*n,184].max,164,n*2,-1)
    end
    gob([328-4*(n-18),184].max,164,n*2,-1) if n>=18
  end

  def porteur(x,k,droite)
    pose=@porteurs[k].l
    plan(droite ? pose.map(&:reverse) : pose,x-(droite ? 29 : 34),121,BRONZE)
  end

  def enlevement(t)
    # Lier les bras, serrer le nœud, puis réunir les pieds. Les deux
    # mains vertes restent au premier plan pendant la traction.
    if t<169
      n=t-138
      k=case n
        when 0..5 then 0
        when 6..10 then 1
        when 11..15 then 0
        when 16..21 then 2
        else 3
        end
      ecart=[28-n,21].max
      porteur(EIRA-ecart,k,true)
      porteur(EIRA+ecart,k,false)
      nom=n<7 ? 'saisie' : n<14 ? 'taille' : n<22 ? 'noeud' : 'pieds'
      plan(Eira.pose(nom).l,EIRA-48,102)
      if n>=3
        y=[141,136,146,156][k]
        plan(@corde[n%2],EIRA-13,y-3) unless n.between?(10,12)
      end
    elsif t<183
      # Le porteur de tête se retourne pendant que celui de derrière
      # passe sa main sous l'omoplate. Les pieds quittent le sol en dernier.
      n=t-169
      k=[3,3,3,3,4,4,4,4,4,5,5,5,5,5][n]
      ecart=[21-n,15].max
      porteur(EIRA-ecart,k,true)
      porteur(EIRA+ecart,k,n>=7)
      nom=%w[bascule1 bascule2 bascule3 portee0][n/4]
      plan(Eira.pose(nom).l,EIRA-48,107-20*n/13)
    else
      n=t-183
      x=EIRA+4*n
      h=124+Porteur::ROULIS[n%8]
      porteur(x+15,6+(n+4)%8,true)
      porteur(x-15,6+n%8,true)
      plan(Eira.pose("portee#{n/2%4}").l,x-48,h-37)
      plan(@prises,x-15,h+3)
    end
  end

  def image(t)
    @calques=[]
    if t<116
      sortie(t)
    elsif t<125
      plan(@nain['Guard'][(t-116)*2%16],68,121,NAIN)
    elsif t<346
      n=(t-125).clamp(0,7)
      n=345-t if t>=338
      plan(@chute[n].l,68-5*[t-125,7].min,121,NAIN)
    elsif t<360
      plan(@nain['Guard'][(t-346)%16],33,121,NAIN)
    else
      n=t-360
      # Après douze foulées, accélérer d'un pixel pour que le marteau
      # quitte lui aussi le bord droit avant le changement de décor.
      plan(@nain['Run'][n*2%32],33+4*n+[n-12,0].max,121,NAIN)
    end
    if t<138
      embuscade(t) if t>=78
      signal(t)
    elsif t<236
      enlevement(t)
    else
      retardataires(t-236)
    end
    titre=Recit::MATIN.reverse_each.find{|debut,_|debut<=t}.last
    mot=Toile.new(titre.size*6,7)
    texte(mot.l,0,0,titre,1,[6,14,14,14,14,13,13])
    plan(mot.l,160-titre.size*3,186)
    son={SIGNAL=>19,108=>2,125=>6,143=>20,160=>20,177=>8,292=>4,315=>4,344=>2,359=>8}.fetch(t,0)
    n=@calques.size/3
    raise 'Invalid frame header' unless n.between?(1,128) && son<64
    # Une VBL de plus par pose de course après le réveil de Bram.
    tempo=t>=360 ? 64 : 0
    @film << [((n-1)<<8)|(gros_plan?(t) ? 128 : 0)|tempo|son,*@calques].pack('n*')
  end

  def retardataires(t)
    # L'escorte a quitté le champ. Les deux traînards s'arrêtent,
    # désignent le héros à terre puis démarrent l'un après l'autre.
    [112,176].each_with_index do |x,i|
      depart=i*16
      next if t<depart
      panique=109+i*4
      course=123-i*3
      if t<52
        n=t-depart
        gob(320-4*n,164,n*2,-1,escorte: false)
      elsif t<course
        phase=(t-52+i*4)%10
        geste=if t>=panique
          5
        elsif t<56
          0
        elsif (t<79)==i.zero?
          phase<5 ? 1 : 2
        else
          phase<5 ? 3 : 4
        end
        plan(@rire[geste],x-34,121,VERT)
        if t>=panique
          plan(@peur.l,x-5,107-(t-panique)/2)
        elsif geste==4
          plan(@ha.l,x-25,114-2*(phase-5))
        end
      else
        n=t-course
        gob(x+4*n,164,n*2+4,1,escorte: false)
      end
    end
  end

  def export
    DUREE.times{|t|image(t)}
    @film << [65535].pack('n')
    # Une entrée vide en tête sert de marge aux deux extrémités.
    # Les octets de même rang se suivent sur disque, comme dans la
    # banque de combat. Restaurer les cinq mots au chargement.
    blocs=@dico.keys.map do |g|
      masque=g.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
      plans=4.times.map{|b|g.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
      [masque,*plans].pack('n*').bytes
    end
    ordre=[0]+(1...blocs.size).sort_by{|i|blocs[i]}
    index=ordre.each_with_index.to_h
    # Chaque entrée fait cinq mots. Un index en mots couvre toute
    # la réserve du village, y compris les motifs au-delà de 64 Kio.
    @liens.each{|off|@listes[off,2]=[5*index.fetch(@listes.unpack1('n',offset:off))].pack('n')}
    motifs=ordre.map{|i|blocs[i]}.transpose.flatten.pack('C*')
    fond=StringIO.new(''.b)
    @fond.export(fond)
    puts "Prologue: #{motifs.size} blocks, #{@listes.size} lists, #{@film.size} cues"
    raise 'Story lists overflow' if @listes.size>64_000
    raise 'Prologue memory overflow' if motifs.size+[@listes.size-36_864,0].max>73_472 || @film.size>13_440
    File.open('out/bracelet.dat','wb'){|f|@medaillon.export(f)}
    File.binwrite('out/matin.pal',Moulin::ENCRES.pack('n*'))
    File.binwrite('out/matin.dat',fond.string+@film)
    File.binwrite('out/motifs.dat',motifs)
    File.binwrite('out/scenes.dat',@listes.ljust(36_864,"\0"))
  end
end
Matin.new.export if $PROGRAM_NAME==__FILE__
