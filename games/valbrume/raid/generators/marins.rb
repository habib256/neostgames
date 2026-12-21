# Les marins de la forteresse regardent à gauche. Le moteur aligne
# les pieds en 47, le bassin en 32 et retourne les dessins au chargement
# des banques graphiques par le générateur.
require_relative '../../../../assets/valbrume/nain'
require_relative 'empreinte'

require_relative '../../animations/hybrid/parts'

class Marin < Toile
  prepend HybridParts
  def initialize
    super(64,48)
  end

  def motif(x,y,*lignes)
    lignes.each_with_index do |l,j|
      l.chars.each_with_index{|c,i|p(x+i,y+j,c.hex) unless c==' '}
    end
  end

  def capitaine(x,y)
    motif(x-14,y,
      '           000000',
      '         00543321000   0000',
      '       0033222221110000edc0',
      ' 000  03222666621110edddc0',
      '0eed00322160606110eddcb00',
      '0cdee002216666610edcb00',
      ' 0bcdeedc015150decb00',
      '  00bcdeeeeeeddcb100',
      '    00bbbccbbbaaa00',
      '    0edcb00000bbba0',
      '   0cd6601100d0ddc00',
      '  0edc00000cd00ccb10',
      ' 0edddcb0bc000bcb110',
      '  000233322210cc210',
      '   0eeeee001110b110',
      '   0baabb021100210',
      '   00333221102110',
      '    002211112110',
      '      001101100',
      '        00 00')
  end


  def torse(x,y)
    motif(x-10,y,
      '     00000   00000',
      '    0fe544000cddc00',
      '   0dc0655220cb10000',
      '  0dc0065320cb103320',
      '  0c0d03520cd01332210',
      '  000b0320cb103322110',
      ' 0e002020c0102221210',
      ' 0c0120000e012212210',
      '  00122100c012122100',
      '  0ccbb10001112210',
      '  0fffffcccbb11100',
      '  0000000000000000',
      '  0deed0bb110ddc00',
      '  0c00d001110cb100',
      '  0dddc011210000000',
      ' 002220132210c0ff00',
      '0dcc001333210b0baf00',
      '0000 0ccbb111b00ba000',
      '     000000000 00000')
  end

  def botte(x,y)
    motif(x-7,y,
      '   000000000',
      '   0edccbb10',
      '   00ccbb100',
      '   0cb00110',
      '  0dcbb1010',
      '00dcbbaaa00',
      '0cbaaaaaaa0',
      '00000000000')
  end

  def pirate(k)
    # Tête, poignet, pointe, puis appuis (x et hauteur de chaque botte).
    x,y,a,b,u,v,g,h,d,e=[
      [32,5,20,30, 5,13, 23,40,42,40],
      [32,3,22,29, 8,11, 29,40,39,36],
      [32,5,23,31, 6,17, 41,40,23,40],
      [32,3,19,28, 4,12, 38,36,28,40],
      [36,5,23,24, 6,17, 26,40,41,40],
      [36,3,19,17,10, 3, 26,40,41,40],
      [28,5,15,23, 3,12, 21,40,43,40],
      [28,6,16,30, 2,29, 21,40,43,40],
      [36,7,24,34, 8,40, 26,40,41,40],
      [28,8,17,35, 3,43, 21,40,42,40],
      [32,6,21,30,18, 8, 24,40,41,40],
      [36,3,27,34,13,44, 26,37,42,40],
      [36,6,25,35,10,42, 24,40,41,40],
      [32,4,20,29, 6,11, 24,40,40,40],
      # Garde basse, garde haute, puis estoc ramené au flanc.
      [32,8,19,36, 3,39, 20,40,44,40],
      [36,3,20,16, 5, 6, 25,40,42,40],
      [36,5,26,27, 6,26, 26,40,41,40]
    ].fetch(k)
    [[g,h],[d,e]].each_with_index do |(pied,haut),i|
      part(i.zero? ? :leftFoot : :rightFoot,pied,haut,-4+i)
      genou=pied-3
      membre(32,33,genou,haut,4,0)
      membre(32,33,genou,haut,3,i.zero? ? 2 : 3)
      fil(31,34,genou-1,haut,3)
      botte(pied,haut)
    end
    part(:scarf,x+6,y+11,-2)
    vent=[0,-2,-1,1][k%4]
    [2,1].each do |r|
      membre(x+5,y+10,x+14,y+13+vent,r,r==2 ? 0 : 11)
      membre(x+14,y+13+vent,x+21,y+10+vent,r,r==2 ? 0 : 11)
    end
    fil(x+13,y+12+vent,x+21,y+9+vent,12)
    # Crochet arrière à l'autre bout du baudrier.
    part(:hook,x+13,y+25,-1)
    membre(x+7,y+20,x+13,y+25,3,0)
    membre(x+7,y+20,x+13,y+25,2,3)
    motif(x+10,y+23,'000000','0edcc0','00cc00 000',' 0650 06e0',' 0540  050',' 035500540','  0355540','   00000')
    part(:chest,x,y+15,0)
    torse(x,y+15)
    part(:head,x,y+8,1)
    capitaine(x,y)
    # Le coude suit l'arc du poignet.

    ex=[a+9,x+9].min; ey=[b+3,y+29].min
    part(:elbow,ex,ey,2)
    [3,2].each do |r|
      membre(x+5,y+22,ex,ey,r,r==3 ? 0 : 2)
      membre(ex,ey,a,b,r,r==3 ? 0 : 3)
    end
    fil(a,b-2,ex,ey-2,5)
    motif(x+1,y+17,
      '    000000',
      '  00edddcc00',
      ' 0e65533332c0',
      '0d55333322210',
      '0c33322222110',
      '0edddccccbbb0',
      ' 00cb110ed00',
      '   0000000')
    # Sabre recourbé, reflet froid au tranchant.
    part(:blade,u,v,3)
    if k==6 || k==7
      fil(11,4,5,10,4)
      fil(5,10,3,15,5)
      fil(3,15,2,24,6) if k==7
    end
    ax=(a+u)/2-1; ay=(b+v)/2+1
    [2,1].each do |r|
      membre(a,b,ax,ay,r,r==2 ? 0 : 3)
      membre(ax,ay,u,v,r,r==2 ? 0 : 5)
    end
    fil(a,b-1,ax,ay-1,5); fil(ax,ay-1,u,v,6)
    part(:hand,a,b,4)
    motif(a-4,b-4,
      '  000',' 0ee0',' 0dc0000',' 0c0dddb0',' 0b0ccb00',
      '0dc0bb0','0ed0000',' 0dcbb0','  0000')
    self
  end

  def pince(x,y,ouverte)
    motif(x-6,y-5,
      '  00000000',
      ' 0cdeedcbb0',
      '0edccfffbb10',
      '0cc000bfbb10',
      '00    0bfb10')
    motif(x-6,y,*(ouverte ?
      ['       0bc0','00    0bbc0','0cc000cfc00',' 0edccbc00','  000000'] :
      ['0edcccbbc00',' 0cbffbc00','  000000']))
  end

  def crabe(k)
    x,y,a,b=[
      [32,27,17,36],[32,28,15,38],[34,29,23,32],
      [33,26,17,27],[30,28,6,36],[31,30,13,39],[35,25,24,37]
    ][k]
    # Trois paires de pattes, en opposition de phase.
    [-1,1].each do |sens|
      3.times do |i|
        t=i*5
        u=x+sens*(5+t)
        v=38+i
        pied=u+sens*3+(k==1 ? i.even? ? -2 : 2 : 0)
        part("#{sens<0 ? :left : :right}Foot#{i}",pied,46,-5+i)
        membre(x+sens*4,y+9,u,v,2,0)
        membre(u,v,pied,46,1,0)
        fil(u,v,pied,45,11)
        fil(u,v,pied,42,12)
        p(u,v,14)
      end
    end
    part(:rearClaw,x+13,y+7,-1)
    pince(x+13,y+7,k==1)
    part(:shell,x,y+7,0)
    motif(x-14,y,
      '         00      00',
      '    00  0ed000000c0  00',
      '   0ed00edccbbccccb00d0',
      '   0ceee65556655543dc00',
      '  0ed554332de3324332cc0',
      ' 0d543322cdeec2223211bc0',
      ' 0ceeecccddccddddcbbbbe0',
      '0bdebbbbbe6eccbbbdcbbbc0',
      '0d000000000000000000b00',
      '0c06ef0006ef0000b0bb00',
      ' 0b000000000000b0bc00',
      ' 00ccc0edcc00ccbc000',
      '  0d0e0cbba00e0d00',
      '   0d00bbba000d0',
      '    00000000000')
    part(:shoulder,x+4,y+10,1)
    membre(x+4,y+10,a,b,3,0)
    membre(x+4,y+10,a,b,2,11)
    fil(x+4,y+8,a,b-2,12)
    disque(x+4,y+9,4,0); disque(x+4,y+9,3,3)
    r(x+2,y+7,4,1,5); p(x+3,y+7,6)
    motif(x-13,y+6,
      ' 00000000000000',
      '0cc0000000ccbb0',
      '0e6f000ee6f000',
      '0b000000000bc0',
      ' 0ddc000dcbb0',
      '  0e0aaa0e00',
      '   0000000')
    part(:claw,a,b,2)
    pince(a,b,[0,2,3,6].include?(k))
    self
  end
end

class Marin
  def chavire(k)
    # Quatre battements de jambes et une pose de surprise.
    phase=[0,-1,0,1,0][k]
    x=32
    y=k.zero? ? 34 : 29
    [-1,1].each do |sens|
      pied=x+sens*(9+phase*2)
      h=y+6+sens*phase*4
      h-=3 if k==4
      part(sens<0 ? :leftFoot : :rightFoot,pied,h,-3)
      membre(x,y,pied,h,4,0)
      membre(x,y,pied,h,3,2)
      botte(pied,h)
      main=x+sens*(k.zero? ? 18 : 13)+phase*2
      v=k.zero? ? 20 : 6+sens*phase*2
      part(sens<0 ? :leftHand : :rightHand,main,v,-1)
      coude=x+sens*13
      [3,2].each do |r|
        membre(x+sens*5,y-7,coude,y-10,r,r==3 ? 0 : 3)
        membre(coude,y-10,main,v,r,r==3 ? 0 : 2)
      end
      motif(main-3,v-3,'  0000',' 0edde0',' 0dccb0',' 0dbb00','  0bb0','  000')
      disque(x+sens*7,y-8,5,0)
      disque(x+sens*7,y-8,4,3)
      r(x+sens*7-2,y-11,4,1,5)
    end
    part(:chest,x,y-7,0)
    r(x-6,y-9,13,12,0)
    r(x-5,y-8,11,11,2)
    r(x-6,y-2,13,2,15)
    r(x-5,y,11,2,10)
    r(x-3,y-1,4,3,13)
    # Le personnage éjecté est tourné à droite dans le dictionnaire.
    part(:head,x,y-18,1)
    capitaine(x,y-26)
    motif(x-10,y-11,' 00000','0eeee0','0b0000',' 0bba0','  000')
    self
  end

  def self.hybrid
    poses=17.times.map{|i|new.pirate(i)}+7.times.map{|i|new.crabe(i)}
    HybridParts.render('port',poses)
  end

  def self.falls
    poses=5.times.map{|i|new.chavire(i)}+[0,2,1,3].map{|i|new.crabe(i)}
    HybridParts.render('portfall',poses)
  end
end

return unless $PROGRAM_NAME == __FILE__

poses=Marin.hybrid
if ENV['APERCU_MARINS']
  couleurs=File.binread('out/route.pal').unpack('n*').map{|v|[8,4,0].map{|s|(v>>s&7)*36}.pack('C*')}
  File.open(ENV['APERCU_MARINS'],'wb') do |f|
    f.write("P6\n512 144\n255\n")
    poses.each_slice(8){|serie|48.times{|y|serie.each{|t|t.l[y].each{|c|f.write(couleurs[c<0 ? 8 : c])}}}}
  end
end

# Même format de groupes par lignes que les gobelins. L'index de chaque
# pas contient quatre phases par sens. Les poses fixes en ont deux.
dir='out/port'
Dir.mkdir(dir) unless Dir.exist?(dir)
opaques={}; blocs={}; index=[]; flux=''.b
codes=[]
poses.each_with_index do |pose,i|
  marche=i<4 || (poses.size-7..poses.size-6).cover?(i)
  codes << (index.size | (marche ? 0 : 128))
  [1,-1].each do |sens|
    (marche ? [0,4,8,12] : [0,8]).each do |dx|
      mots=[]; pleins=[]
      pose.l.each_with_index do |ligne,y|
        groupes={}
        ligne.each_with_index do |c,i|
          next if c<0
          x=32+dx+sens*(i-32)
          raise 'Invalid bounds' unless x.between?(0,79)
          (groupes[x.div(16)] ||= [-1]*16)[x%16]=c
        end
        groupes.each do |col,pixels|
          if pixels.include?(-1)
            mots << (y*160+col*8) << (blocs[pixels] ||= blocs.size*10-32768)
          else
            pleins << (y*160+col*8) << (opaques[pixels] ||= opaques.size*8)
          end
        end
      end
      raise 'Empty masked sprite' if mots.empty?
      index << empreinte_acteur(flux.size,mots,pleins)
      flux << [mots.size/2-1,*mots,pleins.size/2-1,*pleins].pack('n*')
    end
  end
end

def plans(pixels)
  4.times.map{|b|pixels.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}.pack('n4')
end
masques=blocs.keys.map{|pix|[pix.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}].pack('n')+plans(pix)}.join
peinture=opaques.keys.map{|pix|plans(pix)}.join
{'horde.dat'=>flux,'horde.idx'=>index.pack('N*'),'horde.blc'=>masques,'pleins.dat'=>peinture}.each do |nom,data|
  taille=File.size("out/#{nom}")
  puts "#{nom} #{data.size}/#{taille}"
  raise "Bank overflow #{nom}" if data.size>taille
  File.binwrite("#{dir}/#{nom}",data.ljust(taille,"\0"))
end

# Reprendre directement les dix poses originales du nain avec leur
# dictionnaire. Les trois autres index partagent les poses répétées.
original=File.binread('out/chute.dat')
table=original.unpack('n20')
corps=original[40...table[10]]
indices=table.take(10).map{|i|i+40}
fin=corps.unpack('n*').reject{|n|n==65535}.each_slice(2).map(&:last).max+20
dico=File.binread('out/chute.blc',fin)
groupe={}
anim=Marin.falls
adresses=anim.each_with_index.map do |pose,k|
  next if k==4
  adr=corps.size+80
  pose.l.each_with_index do |l,y|
    l.each_slice(16).with_index do |bloc,x|
      next if bloc.all?(&:negative?)
      unless groupe.key?(bloc)
        groupe[bloc]=dico.size
        [bloc,bloc.reverse].each do |ligne|
          masque=ligne.reduce(0){|m,c|m*2+(c<0 ? 0 : 1)}
          dico << [masque].pack('n') << plans(ligne)
        end
      end
      corps << [160*y+8*x,groupe[bloc]].pack('n2')
    end
  end
  corps << [-1].pack('n')
  adr
end
indices.concat([0,2,1,1,2,2,3,3,2,2,5,5,5,5,6,6,7,7,8,8].map{|i|adresses[i]})
# Les tireurs de la rade restent des gobelins. Copier les poses à partir
# de la banque finale pour conserver aussi les retouches du squelette.
source=File.binread('out/chute.blc')
motifs={}
dico.bytes.each_slice(20).with_index{|b,i|motifs[b.pack('C*')]=20*i}
tireur=[0,2].map do |k|
  adresse=80+corps.size
  pos=table[10+k]
  loop do
    dst,id=original.unpack("@#{pos}n2")
    break if dst==65535
    bloc=source.slice(id,20)
    motifs[bloc] ||= begin
      offset=dico.size
      dico << bloc
      offset
    end
    corps << [dst,motifs[bloc]].pack('n2')
    pos+=4
  end
  corps << [-1].pack('n')
  adresse
end
indices.concat([0,0,1,1,0,0,1,1,0,0].map{|k|tireur[k]})
{'chute.dat'=>indices.pack('n*')+corps,'chute.blc'=>dico}.each do |nom,data|
  taille=File.size("out/#{nom}")
  puts "#{nom} #{data.size}/#{taille}"
  raise "Bank overflow #{nom}" if data.size>taille
  File.binwrite("#{dir}/#{nom}",data.ljust(taille,"\0"))
end

# La fin libre des motifs des marins voyage dans le même lot comprimé.
require_relative 'depart'
bateau=depart
taille=File.size('out/horde.blc')
raise 'No room for ship' if masques.size+bateau.size>taille
File.binwrite("#{dir}/horde.blc",masques.ljust(taille-bateau.size,"\0")+bateau)

File.binwrite('out/marins.idx',codes.pack('C*'))
