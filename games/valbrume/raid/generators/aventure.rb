# Les trois frontons partagent le même relief de cuivre. Les masques
# monochromes sont peints sur place dans les couleurs du panorama.
require_relative '../../../../assets/valbrume/nain'
require_relative '../../../../assets/valbrume/lettres'

File.open('out/menu.dat','wb') do |f|
  ['MAIN MENU','ONCE MORE','GAME OVER'].each do |nom|
    masque=Toile.new(192,21,0)
    x=96-(nom.size*6-1)*3/2
    texte(masque.l,x,0,nom,3,1)
    masque.l.each_with_index do |ligne,y|
      # Les angles du métal sont biseautés. L'ombre descend à droite.
      bord=ligne.each_with_index.map do |p,i|
        next 0 if p.zero?
        dx=(i-x)%3
        dy=y%3
        coin=dx!=1 && dy!=1 && ligne[i+dx-1].zero? &&
          (y+dy-1<0 || y+dy-1>=21 || masque.l[y+dy-1][i].zero?)
        coin ? 0 : 1
      end
      f.write([bord.join].pack('B*'))
    end
  end
  raise 'Invalid heading masks' unless f.pos==3*21*24
end

# Masque et quatre plans des fioles, un groupe de seize pixels.
# Les silhouettes restent distinctes sans couleur, ronde avec croix
# pour le soin et taillée en pointe avec éclair pour la magie.
soin=%w[
  ......0000......
  .....0DEDC0.....
  .....0ABBA0.....
  ....06555530....
  .....05..30.....
  ....06.55.30....
  ...06....5.30...
  ..06.55555..30..
  ..06BFFFFFB.30..
  ..05FFFEFFFB30..
  ..04FFEEEFFB30..
  ..03BFFEFFFB20..
  ...03BFFFFB20...
  ....033BB320....
  .....035530.....
  .....000000.....
]
magie=%w[
  ......0000......
  .....0DEDC0.....
  .....0ABBA0.....
  ....06555530....
  .....06..30.....
  .....05..30.....
  ...005.55.300...
  ..065.6666.530..
  ..06.3886.8830..
  ...05886.8830...
  ...0686666830...
  ....03886.30....
  ....0356.330....
  .....065530.....
  ......0300......
  .......0........
]
# Une marque de réserve est un heaume ailé, une charge un cristal.
casque=%w[
  0000000000000000
  000000cccd000000
  06000356dc300060
  05603dddedcc0650
  0256300000036520
  0023dccdedccd200
  00032000b0023000
  00005466c6650000
  0000db00c0bd0000
  00000bcddd700000
  000000abb0000000
  2222222222222222
]
cristal=%w[
  0000000000000000
  0000000550000000
  0000005665000000
  0000056968500000
  0000659968850000
  0005666669665000
  0000358988830000
  0000035998300000
  0000003593000000
  0000000330000000
  0000000000000000
  2222222222222222
]
File.open('out/potions.dat','wb') do |f|
  [soin,magie,casque,cristal].each_with_index do |objet,n|
    objet.each do |ligne|
      raise 'Invalid bonus width' unless ligne.size==16
      f.write([ligne.chars.map{|c|c=='.' ? 1 : 0}.join].pack('B*')) if n<2
      4.times do |plan|
        f.write([ligne.chars.map{|c|c.to_i(16)[plan]}.join].pack('B*'))
      end
    end
  end
  raise 'Invalid object masks' unless f.pos==512
end

# Le marteau de l'orage est forgé tête en bas. La hampe est rangée
# sur deux groupes, la double panne et ses ailes sur six.
t=Toile.new(96,76)
[[8,1],[7,6],[6,12],[5,11],[4,14],[3,12],[2,15]].each do |r,c|
  t.disque(47,8,r,c)
end
t.p(46,7,6)
[1,6,14,12,10,11,12,13,12,11,10,14,4,0].each_with_index{|c,x|t.r(41+x,15,1,29,c)}
5.times do |i|
  y=18+i*4
  t.fil(43,y+2,52,y-2,10)
  t.fil(43,y+1,52,y-3,13)
  t.fil(43,y,49,y-3,6)
end
[15,35,38].each do |y|
  [6,14,12,10].each_with_index{|c,j|t.r(39,y+j,18,1,c)}
end
2.times do |cote|
  miroir=->(x){cote.zero? ? x : 95-x}
  4.times do |j|
    (j*5..38).each do |x|
      y=28+j*7+(x-j*5)*2/5
      [6,14,5,4,3,2,12,0].first([x-j*5+1,8].min).each_with_index{|c,i|t.p(miroir[x],y+i,c)}
    end
  end
  33.times do |y|
    m=[3-y,y-29,0].max
    (12+m..47).each do |x|
      k=[x-12,y,32-y].min
      encre=if k<=1
        k.zero? ? 0 : 6
      elsif x<22 || x.between?(26,29)
        [6,14,13,12,13,14,6,12,11,0][(x-12)%10]
      elsif y<6 || y>25
        [6,5,4,3,2,1,0][k]
      else
        [3,5,6,1,2,3,4,5,6,2][(x+y*2)%10]
      end
      t.p(miroir[x],41+y,encre)
    end
  end
  [46,67].each do |y|
    [16,27,34].each{|x|t.disque(miroir[x],y,2,1);t.p(miroir[x],y-1,6);t.p(miroir[x],y,13)}
  end
end
[[18,0],[17,14],[16,12],[14,11],[13,6],[12,3],[11,1],[10,7]].each do |r,c|
  (-r..r).each{|j|a=r-j.abs;t.r(47-a,57+j,2*a+2,1,c)}
end
[[51,49,43,58],[43,58,52,56],[52,56,45,65]].each do |x,y,u,v|
  t.membre(x,y,u,v,1,13)
  t.fil(x,y,u,v,6)
end
File.open('out/marteau.dat','wb') do |f|
  [32,96].each_with_index do |largeur,i|
    partie=Toile.new(largeur,i.zero? ? 28 : 48)
    partie.h.times{|y|partie.l[y]=t.l[y+i*28][(96-largeur)/2,largeur]}
    partie.export(f,true)
  end
  raise 'Invalid storm hammer' unless f.pos==3440
  # 64 directions en virgule fixe signée. Le rayon tient dans un mot.
  64.times{|i|a=i*Math::PI/32;f.write([Math.cos(a),Math.sin(a)].map{|v|(127*v).round}.pack('c*'))}
end
