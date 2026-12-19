# Le matin du raid. Compiler la mise en scène, les cadrages au bord
# de l'écran et les masques sur l'hôte. Le ST ne rejoue que les listes.
require_relative 'compagne'
require_relative 'renverse'
require_relative 'vallee'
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
  PAS=[8,160,152,144,168,136,176].freeze
  NAIN=[0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
  BRONZE=[0,1,10,11,12,14,10,11,12,13,14,15,7,8,9,14]
  VERT=[0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14]
  def initialize
    @fond=vallee
    @fond.r(0,0,320,12,0);@fond.r(0,178,320,22,0)
    @fond.r(0,178,320,1,11)
    @fond.r(0,179,320,1,12)
    @fond.r(0,11,320,1,11)
    texte(@fond.l,8,2,'VALBRUME',1,14)
    texte(@fond.l,247,2,'FIRE / SKIP',1,5)
    @dico={};@poses={};@listes=''.b;@film=''.b
    @nain=JSON.parse(IO.popen(['node','animations/hybrid/bank.js'], &:read)).fetch('clips').to_h do |clip|
      [clip['action'],clip['frames'].map{|s|s.chars.map{|c|c=='.' ? -1 : c.hex}.each_slice(64).to_a}]
    end
    @chute=EXERCICES[4].take(3)+5.times.map{|i|Renverse.new.dessine(i)}
    @course=Gobelin.hybride(16.times.map{|i|Gobelin.new.pose(6,i)})
    @raid=Gobelin.hybride(16.times.map{|i|Gobelin.new.pose(2,i)})
    @amie=5.times.map{|i|compagne(i).l.map(&:reverse)}
    @portee=[3,4].map{|k|captive(k,24).l}
    @rire=6.times.map{|k|Railleur.new.ricane(k).l}
    @ha=Toile.new(12,7)
    texte(@ha.l,0,0,'HA',1,14)
    @peur=Toile.new(5,10)
    @peur.r(1,0,3,6,14);@peur.r(1,8,3,2,14)
    @coeur=['.ff..ff.','feffffff','ffffffff','.ffffff.','..ffff..','...ff...'].map{|l|l.chars.map{|c|c=='.' ? -1 : c.hex}}
  end

  # Une entrée par groupe de 16 pixels visibles. Le même index peut
  # servir à plusieurs costumes, positions et images de la séquence.
  def plan(rows,x,y,palette=nil)
    gauche=x.div(16)
    phase=x%16
    mots=[]
    rows.each_with_index do |row,j|
      next if row.all?(&:negative?)
      ([-1]*phase+row).each_slice(16).with_index do |g,i|
        next if (gauche+i).negative? || gauche+i>=20 || g.all?(&:negative?)
        g+= [-1]*(16-g.length)
        g.map!{|c|c<0 ? -1 : palette[c]} if palette
        mots << (j*160+i*8) << (@dico[g] ||= @dico.length)
      end
    end
    return if mots.empty?
    raise 'Vertical clipping' unless y>=0 && y+rows.size<=200
    pos=@poses[mots] ||= begin
      off=@listes.size
      # Treize bits pour le motif et trois pour le pas écran.
      # Les écarts rares sont suivis du déplacement en clair.
      @listes << [mots.size/2-1].pack('n')
      precedent=0
      mots.each_slice(2) do |adr,id|
        delta=adr-precedent
        pas=PAS.index(delta)
        @listes << [(id<<3)|(pas||7)].pack('n')
        @listes << [delta].pack('n') unless pas
        precedent=adr
      end
      off
    end
    @calques << y*160+gauche*8 << pos
  end

  def gob(x,y,pas,sens,attaque=nil,escorte: true)
    l=attaque ? @raid[attaque].l : @course[pas%16].l
    plan(sens==1 ? l.map(&:reverse) : l,x-(sens==1 ? 29 : 34),y-43,escorte ? BRONZE : VERT)
  end

  def image(t)
    @calques=[]
    # Une main tendue, puis la surprise. Le couple regarde la vallée
    # avant de se retrouver face à face.
    if t<87
      plan(@nain['Idle'][0],68+(t.between?(22,46) ? 3 : 0),121,NAIN)
    elsif t<96
      plan(@nain['Guard'][(t-87)*2%16],68,121,NAIN)
    elsif t<283
      n=(t-96).clamp(0,7)
      n=282-t if t>=275
      plan(@chute[n].l,68-5*[(t-96),7].min,121,NAIN)
    elsif t<297
      plan(@nain['Guard'][(t-283)%16],33,121,NAIN)
    else
      n=t-297
      plan(@nain['Run'][n*2%32],33+4*n,121,NAIN)
    end
    if t.between?(24,46)
      plan(@coeur,115,117-(t-24)/2)
    end
    # Les deux ravisseurs arrivent depuis la ville. Le premier bondit
    # au-dessus du couple et frappe le nain avant de se retourner.
    if t>=49 && t<109
      n=t-49
      x=[320-4*n,176].max
      if t>=85
        h=t-85
        x=176-[h*6,56].min
        y=h<=10 ? 164-2*h*(10-h) : 164
        gob(x,y,n*3,-1,h>=8 ? [h-4,15].min : nil)
      else
        gob(x,164,n*2,-1)
      end
    end
    if t>=67 && t<109
      n=t-67
      gob([328-4*n,168].max,164,n*2,-1)
    end
    if t<109
      k=t<16 ? 0 : t<51 ? 1 : t<77 ? 0 : 2
      plan(@amie[k],120,121)
    elsif t<172
      n=[t-118,0].max
      x=144+4*n
      h=[(t-109)*4,31].min+[0,1,2,1][n%4]
      gob(x+24,164,n*2+6,1)
      gob(x-24,164,n*2,1)
      plan(@portee[t/4%2],x-24,121-h)
    end
    # L'escorte a quitté le champ. Les deux traînards s'arrêtent,
    # désignent le héros à terre puis démarrent l'un après l'autre.
    [112,176].each_with_index do |x,i|
      depart=173+i*16
      next if t<depart
      panique=282+i*4
      course=296-i*3
      if t<225
        n=t-depart
        gob(320-4*n,164,n*2,-1,escorte: false)
      elsif t<course
        phase=(t-225+i*4)%10
        geste=if t>=panique
          5
        elsif t<229
          0
        elsif (t<252)==i.zero?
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
    titre=case t
      when 0..55 then 'A QUIET MORNING ABOVE VALBRUME'
      when 56..83 then 'FOOTSTEPS ON THE MOUNTAIN PATH'
      when 84..113 then 'GOBLINS FROM THE CITY'
      when 114..142 then 'LET HER GO'
      when 143..172 then 'HOLD ON MY LOVE'
      when 173..224 then 'TWO MORE GOBLINS ON THE TRAIL'
      when 225..251 then 'THE KING GETS YOUR BRIDE'
      when 252..281 then 'YOU GET THE DIRT'
      when 282..295 then 'HE IS GETTING UP'
      else 'RUN'
    end
    mot=Toile.new(titre.size*6,7)
    texte(mot.l,0,0,titre,1,[6,14,14,14,14,13,13])
    plan(mot.l,160-titre.size*3,186)
    son={79=>2,96=>6,111=>8,229=>4,252=>4,281=>2,296=>8}.fetch(t,0)
    @film << [son,@calques.size/2-1,*@calques].pack('n*')
  end

  def export
    361.times{|t|image(t)}
    @film << [65535].pack('n')
    blocs=''.b
    @dico.each_key do |g|
      masque=g.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
      plans=4.times.map{|b|g.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
      blocs << [masque,*plans].pack('n*')
    end
    fond=StringIO.new(''.b)
    @fond.export(fond)
    puts "Prologue: #{blocs.size} blocks, #{@listes.size} lists, #{@film.size} cues"
    raise 'Story dictionary overflow' if blocs.size>81920 || @listes.size>65536
    File.binwrite('out/matin.dat',fond.string+@film)
    File.binwrite('out/motifs.dat',blocs)
    raise 'Prologue memory overflow' if blocs.size>76800 || @listes.size>33480 || @film.size>8920
    File.binwrite('out/scenes.dat',@listes.ljust(33480,"\0"))
  end
end
Matin.new.export
