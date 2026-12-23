# Bandeau du raid, palette de route.pal. Coordonnées et tailles en pixels.
require_relative '../../../../assets/valbrume/nain'
require_relative 'recit'

# Bram de face et insigne adverse, un chiffre hexadécimal par pixel.
NAIN = %w[
  0000345dc4300000
  0035655ed5543000
  0354333dc3334300
  04eddddeddcddc30
  0321110b01111230
  03bdcc0000ccdb30
  0400660cc0660040
  030060dedc060030
  00bccdcbbcdccb00
  0bcddcb00bcddcb0
  0cdb00666600bdc0
  0bb0bb0000bb0bb0
  00bbccdddccbbb00
  000bbcdedcbbb000
  00000bcccb000000
]
# Deux lames désignent la cible, y compris au port et au phare.
CIBLE = %w[
  0000000000000000
  0660000000000660
  0656000000006560
  0035600000065300
  0003560000653000
  0000356006530000
  0000035665300000
  0000003563000000
  00000d6565d00000
  0000db5335bd0000
  00dd5bd00db5dd00
  000bd000000db000
  00db0d0000d0bd00
  0ed0000000000de0
  0000000000000000
]
OR = [6,14,14,13,12,13,14]
ACIER = [6,6,5,5,3,5,6]

def plaque(w)
  t=Toile.new(w,16,0)
  [2,3,1].each_with_index{|c,y|t.r(0,y,w,1,c)}
  [3,2,1].each_with_index{|c,y|t.r(0,y+12,w,1,c)}
  t
end

def titre(t,x,s,c)
  texte(t.l,x+1,5,s,1,1)
  texte(t.l,x,4,s,1,c)
end

def rivet(t,x)
  [11,13,10].each_with_index{|c,i|t.r(x+i,0,1,15,c)}
  t.disque(x+1,7,3,0)
  t.disque(x+1,7,2,12)
  t.disque(x+1,7,1,10)
  t.p(x+1,6,14)
end

# Un point de vie occupe un groupe de seize pixels d'une barre continue,
# plein ou vide. Les groupes se touchent : seule une fine encoche sombre
# marque chaque point, pour que la barre reste lisible d'un coup d'œil.
def segment(couleurs)
  t=plaque(16)
  t.r(0,3,16,9,0)
  couleurs.each_with_index{|c,i|t.r(0,4+i,15,1,c)}
  t
end

def coeur(plein)
  segment(plein ? [14,14,13,13,12,12,11] : [1,1,1,1,1,1,1])
end

def gemme(couleurs)
  segment(couleurs.take(7))
end

def bilan(msg,action)
  t=plaque(160)
  rivet(t,3)
  rivet(t,154)
  x=80-(msg.size+action.size+2)*3
  titre(t,x,msg,OR)
  titre(t,x+6*(msg.size+2),action,ACIER)
  t
end

base=plaque(320)
# Une seule barre : le portrait, six points de vie, puis une plaque nue
# pour les reprises, les cristaux et le score, enfin cinq points pour
# l'adversaire jusqu'au bord droit. L'insigne aux deux lames a disparu.
NAIN.each_with_index do |s,y|
  raise unless s.size==16
  base.l[y][0,16]=s.chars.map{|c|c.to_i(16)}
end
vide=gemme([1,1,1,1,1,1,1,1])
repos=coeur(false)
File.open('out/coeurs.dat','wb') do |f|
  3.times do |n|
    paire=plaque(16)
    2.times do |i|
      %w[0cc0cc0 c6ccccc ccccccb 0cccbb0 00cbb00 000b000].each_with_index do |row,y|
        row.chars.each_with_index{|c,x|paire.p(8*i+x,5+y,i<n ? c.hex : 1) unless c=='0'}
      end
    end
    paire.export(f)
  end
end
((1..6).to_a+(15..19).to_a).each do |i|
  (i<=6 ? repos : vide).l.each_with_index{|ligne,y|base.l[y][16*i,16]=ligne}
end
# Les trois groupes libérés accueillent le repère du récit. En duel,
# à l'école ou en défi, garder la signature du héros.

# Le mot BRAM et le mot WAVE ont été retirés du bandeau : la zone
# centrale reste une plaque nue, que le jeu remplit selon le moment.
FONT['5'] ||= [31,16,30,1,1,17,14]

File.open('out/raid-hud.dat','wb') do |f|
  base.export(f)                                        # 0
  coeur(true).export(f)           # 2560
  gemme([8,6,9,9,9,8,8,7]).export(f)                   # 2688
  (1..5).each do |n|                                   # 2816 + (n-1)*128
    t=plaque(16)
    titre(t,5,n.to_s,OR)
    t.export(f)
  end
  bilan('VICTORY','FIRE TO PORT').export(f)          # 3456
  bilan('DEFEAT','FIRE TO RETRY').export(f)            # 4736
  raise unless f.pos==6016
end
File.open('out/raid-hud.dat','ab') do |f|
  bilan('VALBRUME','FIRE TO START').export(f)
  panneau=plaque(80)
  titre(panneau,4,'GO RIGHT',OR)
  [55,64].each do |x|
    11.times{|i|panneau.r(x+5-(5-i).abs,2+i,4,1,OR[[i,6].min])}
  end
  panneau.export(f)
end
File.open('out/raid-hud.dat','ab') do |f|
  roi=plaque(64)
  titre(roi,10,'THE KING',OR)
  roi.export(f)
end

# Le premier épisode garde cette invite même après le chargement du
# bandeau du port. Les neuf lignes remplacent uniquement les gemmes.
droite=plaque(80)
[17,29,41,53].each do |x|
  9.times{|i|droite.r(x+4-(4-i).abs,3+i,4,1,OR[[i,6].min])}
end
invite=Toile.new(80,9)
invite.l.replace(droite.l[3,9])
File.open('out/droite.dat','wb'){|f|invite.export(f);plaque(16).export(f)}

invite.l.each{|ligne|ligne.map!{|c| c>=10 ? 3 : c}}
File.open('out/repos.dat','wb'){|f|invite.export(f)}

# Le port prend la place du bandeau de la première étape.
Dir.mkdir('out/port') unless Dir.exist?('out/port')
File.open('out/port/raid-hud.dat','wb') do |f|
  f.write(File.binread('out/raid-hud.dat'))
  f.seek(3456)
  bilan('VICTORY','FIRE TO LAND').export(f)
  # Les quais ne montrent jamais le panneau de départ de la vallée.
  f.seek(6016)
  # Les cœurs doubles de l'ancien mode facile ne servent plus : laisser
  # des zéros jusqu'à la fin du bloc, que la compression réduit à rien.
  f.write(File.binread('out/droite.dat'),File.binread('out/repos.dat'))
  raise 'Harbor HUD overflow' if f.pos>7296
  f.write("\0"*(7296-f.pos))
  f.seek(7936)
  roi=plaque(64)
  titre(roi,14,'KRAKEN',OR)
  roi.export(f)
end

Dir.mkdir('out/mines') unless Dir.exist?('out/mines')
File.open('out/mines/raid-hud.dat','wb') do |f|
  # Le masque du Gardien remplace la tête verte dans les Mines.
  %w[
    0000000cc0000000 000002deeec00000 0002355cc5532000 0c23553cc35532c0
    0ddcdddeedddcdd0 0cb0000cc0000bc0 03b0ef0dc0fe0b30 03b0000cc0000b30
    0c2333deed3332c0 0c23550bb05532c0 0023355555533200 0020323223230200
    0002323223232000 00002ccddcc20000 0000002222000000
  ].each_with_index{|s,y|base.l[y][304,16]=s.chars.map{|c|c.to_i(16)}}
  base.export(f)
  f.write(File.binread('out/raid-hud.dat',5888,2560))
  f.seek(3456)
  bilan('REUNITED','FIRE TO REPLAY').export(f)
  f.seek(6016)
  Recit.retrouvailles(f)
  raise 'Reunion sprite overflow' if f.pos>7296
  f.seek(7936)
  roi=plaque(64)
  titre(roi,8,'GUARDIAN',OR)
  roi.export(f)
end

# Conserver les décalages du bandeau et les données de combat inchangés.
%w[out out/port out/mines].each_with_index do |dir,acte|
  File.open("#{dir}/raid-hud.dat",'ab') do |f|
    raise 'Unexpected HUD size' unless f.size==8448
    Recit.panneau(f,acte)
    raise 'Invalid story panel size' unless f.size==8448+1920
  end
end
