require_relative '../../../../assets/valbrume/nain'
require_relative '../../animations/hybrid/boss'

# Le Gardien du Creuset. Les nervures suivent les chanfreins du métal.
# Les pistons et les phalanges partagent la même forge à deux profondeurs.
class Creuset < Toile
  FER=[0,1,2,3,4,5,6]
  OR=[0,10,11,12,13,14,6]
  def initialize
    super(320,200)
  end

  def plaque(x,y,w,h,m=OR)
    h.times do |j|
      b=[2-j,3+j-h,0].max
      (b...w-b).each do |i|
        t=[i,j,w-1-i,h-1-j].min
        a=if t==0
            0
          elsif j==1 || i==1
            5
          elsif j==h-2 || i==w-2
            1
          else
            [2,3,4,3,3,2,1,2][i*8/w]
          end
        p(x+i,y+j,m[a])
      end
    end
  end

  def clou(x,y,a=2,m=FER)
    disque(x,y,a,0)
    disque(x,y,a-1,m[3])
    p(x,y+1-a,m[6])
  end

  def axe(x,y,a,m=OR)
    a.downto(0) do |u|
      d=(a-u)%6
      disque(x,y,u,m[[0,5,4,3,2,1][d]])
      next if u<2 || d==0
      (-u..u).each do |i|
        j=Math.sqrt(u*u-i*i).round
        p(x+i,y+j,m[[0,2,1,2,3,4][d]])
      end
    end
    clou(x,y,3)
  end

  def corps
    # Sabatons de fonte à charnières et carter du ventre.
    plaque(205,109,79,64,FER)
    [223,266].each do |x|
      plaque(x-14,150,29,30)
      3.times{|j|plaque(x-13,160+5*j,29,6,FER)}
      plaque(x-20,173,35,15,FER)
      plaque(x-23,178,42,10)
      4.times{|i|plaque(x-21+i*8,179,9,8,FER)}
      axe(x+9,171,8)
    end
    plaque(217,118,54,46)
    3.times{|i|plaque(219,146+i*6,49,7,FER)}
    # Deux tuyères annelées et tuyaux de chauffe.
    [215,269].each do |x|
      plaque(x-6,75,14,57,FER)
      4.times{|i|plaque(x-8,73+i*6,18,6)}
      r(x-6,74,13,1,0)
      [7,15,8,7].each_with_index{|c,i|r(x-4+i*3,98,1,26,c)}
    end
    # Les deux bielles en porte-à-faux.
    plaque(166,99,104,15,FER)
    [176,208,280].each do |x|
      plaque(x-8,102,17,45,FER)
      plaque(x-11,108,23,9)
      axe(x,102,x==280 ? 19 : 14)
      8.times do |i|
        a=i*Math::PI/4
        b=x==280 ? 15 : 10
        clou(x+(Math.cos(a)*b).round,102+(Math.sin(a)*b).round,2,FER)
      end
      axe(x,102,7,FER)
    end
    plaque(264,117,31,34,FER)
    3.times{|i|plaque(263,120+i*9,33,10)}
    axe(278,155,15,FER)
    axe(278,155,11)
    # Masque d'idole, sourcils biseautés et barbe en lamelles.
    axe(241,97,26,FER)
    plaque(219,84,45,29)
    plaque(223,89,35,21,FER)
    plaque(223,78,35,12)
    7.times{|i|clou(225+5*i,84)}
    [-1,1].each do |s|
      x=240
      14.times do |i|
        u=x+s*(i+3)
        v=97-i/3
        [0,14,13,12,11,0,0,8,15,0,1,2,3].each_with_index{|c,k|p(u,v-6+k,c)}
        p(u,v+1,6) if i.between?(3,5)
      end
      plaque(x+s*19-3,93,8,26)
      clou(x+s*19,110)
      # Défenses recourbées vers le haut.
      15.times do |j|
        u=x+s*(18+j*2/3)
        v=90-j
        w=1+(14-j)/3
        fil(u-w,v,u+w,v,0)
        fil(u-w+1,v,u+w-1,v,3)
        p(u-w+1,v,6)
      end
    end
    plaque(235,68,11,40)
    axe(240,81,8)
    [-1,1].each do |s|
      fil(240,76,240+s*4,81,14)
      fil(240+s*4,81,240,86,15)
    end
    r(239,79,3,5,8)
    p(240,80,6)
    clou(240,81,4,FER)
    plaque(231,100,18,8)
    7.times{|i|plaque(226+i*4,107,5,12+[i,6-i].min*2,FER)}
    # Foyer scellé dans une couronne rivetée.
    axe(242,139,22)
    14.times do |i|
      a=i*Math::PI/7
      clou(242+(19*Math.cos(a)).round,139+(19*Math.sin(a)).round)
    end
    disque(242,139,16,0)
    4.times{|i|plaque(230,128+i*6,25,6,FER)}
    self
  end

  def poing
    plaque(160,115,32,14,FER)
    plaque(160,117,32,9)
    5.times{|i|clou(163+i*6,121)}
    plaque(161,125,30,19,FER)
    4.times do |i|
      x=160+i*8
      plaque(x,129,8,16)
      plaque(x,138,8,9,FER)
      p(x+2,142,6)
    end
    plaque(179,125,12,11)
    clou(184,130)
    self
  end

  def fracture(k)
    x,y=[[272,96],[221,89],[271,146]][k]
    [0,3,-2,2,6,3,-3,-1].each_cons(2).with_index do |(a,b),i|
      [14,0,0,15].each_with_index{|c,j|fil(x+a+j,y+i*4,x+b+j,y+4+i*4,c)}
    end
    4.times{|i|disque(x+i*3,y+8+i*2,2,0)}
    self
  end

  def debris(k)
    8.times do |i|
      x=176+(i%4-2)*(k+2)+i/4*32
      y=181-((k+1)*(i*3%7+6)-k*k)
      clou(x,y,2+i%2,i.even? ? FER : OR)
      p(x+1,y+4,15)
    end
    self
  end

  def souffle(k)
    8.times do |i|
      a=i*Math::PI/4
      x=241+(Math.cos(a)*(14+k*11)).round
      y=137+(Math.sin(a)*(14+k*9)).round
      [0,15,13,6].each_with_index{|c,j|disque(x,y,7-j*2,c)}
    end
    self
  end
end

def pieces_gardien
  socle=Creuset.new.corps
  # Tranches de huit lignes pour enfoncer la statue sans dépasser le sol.
  pieces=15.times.map do |i|
    t=Creuset.new
    y=68+i*8
    t.l[y,8]=socle.l[y,8]
    t
  end
  pieces << Creuset.new.poing
  2.times{pieces << Creuset.new}
  3.times{|i|pieces << Creuset.new.fracture(i)}
  4.times{|i|pieces << Creuset.new.debris(i)}
  3.times{|i|pieces << Creuset.new.souffle(i)}
  BossLayers.paint('guardian',pieces,{15 => 'piston',16 => 14,17 => 12})
end

def table_gardien(pieces)
  # Seuls les poings, le foyer, les fissures et les éclats bougent.
  # Le cimier est au-dessus du cache, l'effondrement a son propre fond.
  bandes=Array.new(104){[]}
  ajoute=lambda do |piece,dx,dy|
    piece.l.each_with_index do |ligne,y|
      colonnes=ligne.each_index.select{|x|ligne[x]>=0}
      next if colonnes.empty?
      raise 'Guardian outside arena' unless (y+dy).between?(84,187)
      bandes[y+dy-84].concat(colonnes.minmax.map{|x|(x+dx)/16})
    end
  end
  42.times{|dy|[0,32].each{|dx|ajoute.call(pieces[15],dx,dy)}}
  pieces[16..24].each{|piece|ajoute.call(piece,0,0)}
  # Un enregistrement par suite de rangées de même largeur.
  y=84
  table=[]
  bandes.each_slice(4).map{|l|l.flatten.minmax}.chunk_while{|a,b|a==b}.each do |g|
    a,b=g.first
    if a
      n=(b-a+1)*8
      table.concat([y*160+a*8,g.size*4-1,160-n,-n/2])
    end
    y+=g.size*4
  end
  [*table,-1].pack('n*')
end
