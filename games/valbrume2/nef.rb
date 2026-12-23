# Le Drakkar de la Forge. Repère de la ligne de flottaison en (80,88).
require_relative '../valbrume/mouvements/poses'
require 'stringio'

class Gravure < Toile
  def p(x,y,c)
    super if x.between?(0,w-1)
  end

  def trait(c,*points)
    points.each_slice(2).each_cons(2){|a,b|fil(*a,*b,c)}
  end

  def forme(c,*points)
    sommets=points.each_slice(2).to_a
    bords=sommets.zip(sommets.rotate)
    ys=sommets.map(&:last)
    (ys.min..ys.max).each do |j|
      coupes=bords.filter_map do |(x,y),(u,v)|
        (x+(u-x)*(j-y).fdiv(v-y)).round if (y>j)!=(v>j)
      end
      coupes.sort.each_slice(2){|a,b|r(a,j,b-a+1,1,c)}
    end
    trait(c,*points,*sommets.first)
  end
end

class Nef < Gravure
  def initialize(soleil,orage,marin:true)
    super(160,112)
    @teintes=soleil.zip(orage).map{|ab|ab.join.chars.map(&:hex)}
    @melanges={}
    voile
    # Bram garde son casque, son marteau et la barbe de la première aventure.
    encres=[0,1,8,9,11,12,1,13,15,6,7]
    if marin
      Forgeron.new.pose(1,4).l.each_with_index do |row,y|
        row.each_with_index{|c,x|p(x+59,y+28,encres.fetch(c)) if c>=0}
      end
    end
    bordage
    dragon
  end

  def voile
    trait(1,10,63,52,10,126,69)
    trait(1,10,64,52,11,126,70)
    trait(13,52,10,106,65)
    r(49,4,6,68,0);r(50,5,4,65,13);r(52,5,1,66,5)
    disque(52,5,3,1);disque(52,5,2,15);r(52,3,2,2,6)
    forme(13,50,5,50,12,38,10,27,13,15,10,22,8,17,5,28,6,39,3)
    forme(14,49,5,49,10,40,8,28,11,19,10,24,8,19,6,29,7,40,4)
    trait(5,20,6,29,7,40,4,48,5)
    trait(6,42,6,44,7,42,8,40,7,42,6)
    46.times do |j|
      # Les laizes s'incurvent toutes dans le vent.
      vent=(9*Math.sin(j*Math::PI/45)).round
      51.times do |i|
        x=14+i+vent
        y=15+j-(i/13)-(6*Math.cos((i-25)*Math::PI/50)*j/45).round
        c=[6,7,7,7,7,7,7,7,7,6,6,5,6][i%13]
        c=6 if j>38 && c==7
        c=5 if j==42 || i<5
        c=14 if i.between?(1,3) || i.between?(47,49) || j.between?(43,44)
        c=1 if i==0 || i==50 || j==45
        r(x,y,1,2,c)
      end
    end
    4.times{|i|fil(10,14+i,68,10+i,[0,15,13,0][i])}
    7.times{|i|r(14+i*8,14-i*8/14,2,4,1)}
    # Le marteau de Bram sur un soleil rouge.
    disque(48,34,13,13);disque(48,34,12,14)
    trait(15,35,34,48,21,61,34,48,47,35,34)
    forme(1,38,29,42,27,54,27,57,29,56,35,51,35,49,43,46,43,46,35,39,35)
    r(47,32,2,10,6);r(40,29,16,5,5);r(40,29,16,2,7)
    [41,53].each{|x|r(x,28,2,6,6);p(x+1,28,7)}
  end

  def bordage
    # Poupe en volute et membrures du fond.
    forme(0,9,54,16,54,20,60,35,66,63,69,101,68,124,62,136,54,
          128,79,117,91,104,96,44,96,29,89,16,71)
    forme(13,11,54,16,57,28,65,69,71,120,67,133,59,126,78,111,92,42,92,19,72)
    forme(14,14,59,32,67,82,71,122,65,130,62,121,79,100,86,51,86,26,78)
    forme(1,21,68,48,74,95,74,126,68,122,74,97,79,47,79,25,74)
    [0,1,8,12,16].each_with_index do |j,i|
      trait([6,15,13,1,0][i],13+j,57+j*2,25+j/2,66+j,45,70+j,90,71+j,111,69+j,128-j/2,64+j)
    end
    [16,9,3].each{|j|trait(15,26+j,72+j,48,77+j,96,77+j,115,74+j)}
    disque(13,54,10,0);disque(13,54,9,14);disque(13,53,7,15)
    disque(14,54,6,13);disque(14,55,4,1);disque(13,54,3,6);disque(14,54,2,14)
    trait(6,6,52,10,47,15,47)
    5.times do |i|
      x=40+16*i;y=[75,77,78,78,76][i]
      [[8,0],[7,15],[6,13],[5,1],[4,9],[3,8],[2,15],[1,6]].each{|a,c|disque(x,y,a,c)}
      trait(6,x-6,y-3,x-3,y-6,x+2,y-6);p(x+1,y-1,7)
      [-4,4].each{|dx|p(x+dx,y,12);p(x,y+dx,11)}
    end
  end

  def dragon
    # Écailles, gorge dorée et crinière de la proue.
    forme(0,109,84,119,70,111,65,118,63,111,55,118,56,109,46,122,49,
          113,37,133,42,139,56,134,69,125,81,114,88)
    forme(14,112,81,122,68,115,65,122,64,114,57,122,59,112,48,123,51,120,44,
          133,44,136,58,131,69,125,76)
    forme(15,116,82,128,63,129,53,136,53,134,65,127,76)
    trait(6,113,84,124,77,132,66,135,55)
    trait(13,116,59,124,63,128,60,131,62)
    trait(13,119,68,124,69,128,66,132,67)
    trait(13,112,50,122,54,128,53)
    # Deux bois dressés et un museau entrouvert, garni de crocs.
    forme(1,128,39,137,19,138,29,144,23,141,34,135,42)
    forme(15,130,38,136,24,136,34,142,28,140,33,134,40)
    trait(6,137,22,137,32,143,26)
    forme(0,113,31,128,37,136,34,142,40,150,39,155,42,154,49,143,50,150,55,
          153,53,152,59,142,59,135,55,123,56,118,48,109,42,120,43)
    forme(13,118,35,131,39,136,35,143,42,150,40,154,43,153,48,139,49,134,54,
          124,54,120,47,113,44,123,45)
    forme(14,122,38,131,40,136,36,142,43,151,41,153,44,152,47,137,48,130,52,122,47)
    forme(15,134,53,143,55,151,57,151,58,142,57)
    trait(6,134,36,137,36,142,42,151,40,154,43)
    trait(6,133,51,139,47,152,47)
    r(149,43,3,2,0);p(149,42,5)
    forme(7,146,48,149,48,147,52);r(141,48,2,2,6)
    forme(0,125,41,138,42,134,48,130,48)
    forme(12,129,43,137,43,134,46,132,46);r(133,43,2,3,8);p(133,43,7)
    trait(6,124,39,136,41,139,40)
    forme(0,128,41,119,40,110,34,103,23,115,31,111,21,124,32)
    forme(15,126,40,118,38,111,33,106,26,118,33,113,25,123,33)
    trait(6,106,26,119,34,114,26,123,33,126,39)
    trait(13,114,34,122,37,121,34)
    disque(124,48,4,1);disque(124,48,3,15);disque(124,48,2,6);p(124,47,7)
  end

  # Un pixel de la petite nef recouvre plusieurs pixels du modèle.
  # Conserver les traits fins et choisir l'encre la plus proche sous
  # les deux éclairages. Le cache est commun aux deux échelles.
  def encre(echantillons)
    comptes=echantillons.tally
    n=echantillons.size-comptes.delete(-1).to_i
    return -1 if n<6
    return comptes.keys.first if comptes.size==1
    @melanges[comptes] ||= begin
      mix=Array.new(6,0.0)
      comptes.each{|c,k|6.times{|j|mix[j]+=@teintes[c][j]*k.fdiv(n)}}
      @teintes.each_index.min_by do |c|
        diff=0.0
        6.times{|j|diff+=(mix[j]-@teintes[c][j])**2}
        diff-6.0*comptes[c].to_i.fdiv(n)
      end
    end
  end

  # Une entrée par pose de tangage. Les décalages adressent le premier
  # groupe utile de la ligne depuis le pivot. Un -1 termine la liste.
  def tourne(angle,zoom=1)
    # La carène de 64 pixels passe à 44 près des côtes et à 14 au large.
    # Échantillonner directement le dessin à chaque angle, en une passe.
    s=Math.sin(angle*Math::PI/180)*32*zoom/22
    c=Math.cos(angle*Math::PI/180)*32*zoom/22
    pts=[-0.375,-0.125,0.125,0.375]
    sous=pts.product(pts).map{|dx,dy|[dx*c+dy*s,dy*c-dx*s]}
    flux=StringIO.new(''.b)
    (-76..39).each do |y|
      row=Array.new(192,-1)
      (24..167).each do |i|
        x=i-96
        u=80+x*c+y*s
        v=88+y*c-x*s
        next unless u.between?(-0.9,w) && v.between?(-0.9,h)
        row[i]=encre(sous.map do |du,dv|
          xx=(u+du).round
          yy=(v+dv).round
          xx.between?(0,w-1) && yy.between?(0,h-1) ? l[yy][xx] : -1
        end)
      end
      a=row.index{|n|n>=0}
      next unless a
      b=row.rindex{|n|n>=0}/16
      a/=16
      raise "Ship outside viewport: #{angle}, #{y}, #{a}, #{b}" unless a>=1 && b<=10 && y.between?(-76,23)
      flux.write([160*y+8*(a-6),b-a].pack('n2'))
      troncon=Toile.new((b-a+1)*16,1)
      troncon.l[0]=row[a*16,troncon.w]
      # Le masque seul suffit pour un groupe noir. Le groupe transparent
      # est identifié directement par $ffff. Réserver un mot impossible
      # dans les motifs du dessin courant pour les contours noirs.
      ligne=StringIO.new(''.b)
      troncon.export(ligne,true)
      ligne.string.unpack('n*').each_slice(5) do |bloc|
        raise 'Reserved ship mask' if bloc[0]==0x55a5
        flux.write((if bloc[0]==65535
          [65535]
        elsif bloc[1..].sum==0
          [0x55a5,bloc[0]]
        else
          bloc
        end).pack('n*'))
      end
    end
    flux.string+"\xff\xff".b
  end
end
