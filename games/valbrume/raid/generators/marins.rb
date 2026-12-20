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
      '                        00000',
      '           000000      0ede00',
      '         0065433210  00edf00',
      '        0554333321100edf00',
      '   00  05432666222100df0',
      '  0ed00332260606110df00',
      '  0ced0022216661100ce00',
      '  0bced0000151500dec00',
      '   0bcdeeedccdeedcb00',
      '    0bcdcffddffcb100',
      '    00ddcc00000c1100',
      '   0ed06e00000c0db10',
      '  0edcb0dcbb000bdc210',
      '  0dccb0011100bcde610',
      '   0002222332100c02110',
      '    0ee0ee002211021210',
      '    0bccccb00211011000',
      '    002223322111000',
      '     002222111100',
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
    # Centre du buste et hauteur, pas, main, pointe de la lame.
    x,y,pas,a,b,u,v=[
      [32,4,0,20,30,4,14],[32,5,4,20,31,5,17],
      [34,5,0,26,21,17,3],[34,4,0,31,15,37,2],
      [30,5,-2,18,24,2,18],[30,6,-2,17,30,2,32],
      [31,6,-2,21,35,6,43],[36,4,0,26,36,16,45]
    ][k]
    [26+pas,39-pas].each_with_index do |pied,i|
      j=pied-2
      h=i==1 && pas>0 ? 37 : 40
      part(i.zero? ? :leftFoot : :rightFoot,pied,h,-4+i)
      membre(32,34,j,h,4,0)
      membre(32,34,j,h,3,2)
      fil(31,35,j-1,h,3)
      botte(pied,h)
    end
    # Crochet arrière à l'autre bout du baudrier.
    part(:hook,x+13,y+25,-1)
    membre(x+7,y+20,x+13,y+25,3,0)
    membre(x+7,y+20,x+13,y+25,2,3)
    motif(x+10,y+23,'000000','0edcc0','00cc00',' 0660','  05000','  03660','   000')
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
    poses=8.times.map{|i|new.pirate(i)}+7.times.map{|i|new.crabe(i)}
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
    f.write("P6\n320 144\n255\n")
    poses.each_slice(5){|serie|48.times{|y|serie.each{|t|t.l[y].each{|c|f.write(couleurs[c<0 ? 8 : c])}}}}
  end
end

# Même format de groupes par lignes que les gobelins. L'index de chaque
# pose contient quatre phases par orientation, au pas de quatre pixels.
dir='out/port'
Dir.mkdir(dir) unless Dir.exist?(dir)
opaques={}; blocs={}; index=[]; flux=''.b
poses.each do |pose|
  [1,-1].each do |sens|
    [0,4,8,12].each do |dx|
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
# dictionnaire. Les deux autres index partagent les poses répétées.
original=File.binread('out/chute.dat')
table=original.unpack('n20')
corps=original[40...table[10]]
indices=table.take(10).map{|i|i+20}
fin=corps.unpack('n*').reject{|n|n==65535}.each_slice(2).map(&:last).max+20
dico=File.binread('out/chute.blc',fin)
groupe={}
anim=Marin.falls
adresses=anim.map do |pose|
  adr=corps.size+60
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
indices.concat([0,4,1,1,2,2,3,3,4,4,5,5,5,5,6,6,7,7,8,8].map{|i|adresses[i]})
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
