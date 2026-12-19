# Fond en quatre plans et partition YM préparés sur l'hôte.
require_relative '../../assets/valbrume/lettres'
require_relative '../../sdk/tools/pack'
srand(1985)
p = Array.new(200) { [0]*320 }
def centre(p,y,s,z,c)
  texte(p,160-(s.size*6-1)*z/2,y,s,z,c)
end

# Ciel, étoiles, soleil strié et deux crêtes découpées.
(45..125).each { |y| p[y].fill(y<84 ? 1 : 2) }
260.times do
  x,y=rand(2..317),rand(2..100)
  next if x.between?(22,297) && y<50
  p[y][x]=[2,2,8,7,6].sample
end
[[20,15],[285,56],[42,65],[304,29]].each do |x,y|
  (-2..2).each { |d| p[y+d][x]=p[y][x+d]=[6,7,8][d.abs] }
end
(50..103).each do |y|
  next if y>57 && (y-57)%5 < (y-46)/11
  w=Math.sqrt(30**2-(y-75)**2).round
  (271-w..271+w).each { |x| p[y][x]=[5,4,3][(y-45)/20] }
end
[ [2,3,87], [0,8,103] ].each do |ombre,lumiere,base|
  320.times do |x|
    y=(base+12*Math.sin(x*0.055+base)+5*Math.sin(x*0.17)+rand(3)).to_i
    (y..125).each { |v| p[v][x]=v==y ? lumiere : ombre }
  end
end
# Quadrillage en perspective. Trois encres se relaient vers le bas.
p[125].fill(3)
(126..199).each do |y|
  (-20..20).each do |k|
    x=160+k*(8+y-126)*0.84
    p[y][x.round]=2 if x.round.between?(0,319)
  end
end
[128,132,137,144,153,165,181,199].each_with_index { |y,i| p[y].fill(9+i%3) }
centre(p,4,'-  N E O S T  -',1,7)
# Lettrage chromé incliné, avec extrusion violette sous le reflet.
logo=Array.new(28) { [0]*260 }
texte(logo,0,0,'MEGADEMO II',4,[6,6,7,7,7,7,8,8,8,8,2,2,1,1,6,6,5,5,4,4,4,3,3,3,3,3,4,6])
5.downto(0) do |d|
  logo.each_with_index do |row,y|
    row.each_with_index do |c,x|
      next if c==0
      p[16+y+d][26+x+(27-y)/4-d/2]=[c,0,2,2,1,0][d]
    end
  end
end

def plans(p)
  p.map do |ligne|
    raise 'Invalid width' unless ligne.size==320
    ligne.each_slice(16).map { |bloc| 4.times.map { |b| bloc.reduce(0){|m,c|m*2+c[b]} }.pack('n4') }.join
  end.join
end
logo=plans(p.take(50))

# Catalogue continu par pages de cinq lignes. Les pages sont stockées sans le logo commun.
tableaux=['PLAY ALL','THE GLASS','MOTHERBOARD','MEMORY CITY','68000',
          'FLOPPY DRIVE','FOUR PLANES','SHIFTER','ROTOZOOM','UNLIMITED BOBS',
          'QUARTZ LENS','YM2149','PLAYER PIANO','SHADOW THEATRE','LIQUID TIN',
          'DESOLDERING','BREAKING BORDERS','THE GREAT WAVE','OUTSIDE']
FONT['5']=[31,16,16,30,1,1,30]
FONT['6']=[14,16,16,30,17,17,14]
FONT['8']=[14,17,17,14,17,17,14]
FONT['9']=[14,17,17,15,1,1,14]
tableaux += ['VIBE CUBE','VIBE SPIRAL','VIBE KNOT','VIBE FLOWER',
             'NEON','VALBRUME','FORGES','GIVRE','ETINCELLE']
# Le premier choix lance la visite complète. Les autres ouvrent directement
# leur programme avec un numéro local, sans écran de sélection intermédiaire.
choix=(1..18).map { |i| [5,i] } + (1..4).map { |i| [6,i] } +
      (1..4).map { |i| [i,0] } + [[7,0]]
raise 'Catalog mismatch' unless choix.size+1==tableaux.size
File.write('out/choix.i',choix.map { |programme,n| "    dc.b #{programme},#{n}\n" }.join)
ecrans=tableaux.each_slice(5).with_index.map do |noms,page|
  titre="LEFT / RIGHT      PAGE #{page+1} OF 6      UP / DOWN"
  e=p.map { |ligne| ligne.map { |c| c==11 ? 9 : c } }
  (50..62).each { |y| e[y].fill(0,32,256) }
  centre(e,53,titre,1,5)
  noms.each_with_index do |nom,i|
    y=65+i*23
    c=11+i
    21.times do |j|
      x=34+(20-j)/3
      e[y+j][x,244]=[j==20 ? 2 : 0]*244
      e[y+j][x,24]=[c]*24
      e[y+j][x+240,4]=[c]*4
    end
    texte(e,45,y+3,(i+1).to_s,2,0)
    texte(e,70,y+3,nom,2,c)
  end
  if page==5
    (137..167).each { |y| e[y].fill(0,32,256) }
    texte(e,54,149,'S  GAME SPEED',1,5)
    4.times { |i| texte(e,160+32*i,146,(i+1).to_s,2,6) }
  end
  (182..197).each { |y| e[y].fill(0) }
  centre(e,187,'RETURN PLAY   A PLAY ALL   M SOUND   ESC EXIT',1,7)
  plans(e.drop(50))
end.join

# Huit mesures de seize doubles croches, six trames par pas.
# Trois voix : basse, arpège, puis réponse dans l'aigu.
musique=''.b
[[45,48,52,55],[41,45,48,52],[48,52,55,59],[43,47,50,57],
 [45,48,52,55],[41,45,48,52],[38,41,45,48],[40,44,47,50]].each_with_index do |accord,i|
  96.times do |t|
    pas=t/6
    notes=[accord[0]-12+(pas%8==6 ? 12 : 0),
           accord[[0,1,2,3,2,1,3,2][pas%8]]+12,
           accord[[2,3,1,2,3,2,1,0][pas/2]]+24]
    periodes=notes.map { |n| (125000/(440*2**((n-69)/12.0))).round }
    volumes=[10-t%12/2,8-t%6, i.even? || pas<4 ? 0 : 7-t%12/2]
    musique << periodes.pack('v3') << [0,56,*volumes].pack('C5')
  end
end
raise 'Invalid panel size' unless ecrans.size==6*24000 && logo.size==8000 && musique.size==768*11
File.binwrite('out/portail.bin',RaidPack.compresse(logo+musique+ecrans))
