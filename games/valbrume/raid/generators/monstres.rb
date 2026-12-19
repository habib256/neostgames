# Bestiaire du Creuset. Pied au point (24,47), face à gauche.
# Les encres tournantes 7, 8 et F restent dans le feu et les yeux.
require_relative '../../../../assets/valbrume/nain'

require_relative '../../animations/hybrid/parts'

class Monstre < Toile
  prepend HybridParts
  FER=[1,2,3,4,5,6]
  OR=[10,11,12,13,14,6]

  def initialize
    super(48,48)
  end

  def motif(x,y,*lignes)
    lignes.each_with_index{|l,j|l.chars.each_with_index{|c,i|p(x+i,y+j,c.hex) unless c==' '}}
  end

  # Cabochon éclairé du haut à gauche, avec reflet de lave par dessous.
  def bulle(x,y,a,b,nu=FER)
    (-b..b).each do |j|
      (-a..a).each do |i|
        u=i.fdiv(a)
        v=j.fdiv(b)
        s=u*u+v*v
        next if s>1
        c=if (i.abs+1)**2*b*b+j*j*a*a>a*a*b*b || (j.abs+1)**2*a*a+i*i*b*b>a*a*b*b
            0
          elsif v>0.54
            nu[2]
          else
            nu[[(3-2*u-2.5*v-s*2).floor,0].max]
          end
        p(x+i,y+j,c)
      end
    end
    p(x-a/3,y-b/3,nu[5])
  end

  def bras(x,y,u,v,a,nu=FER)
    membre(x,y,u,v,a,0)
    membre(x,y,u,v,a-1,nu[1])
    fil(x,y-1,u,v-1,nu[3])
  end

  def pas(k,x,y)
    [-1,1].each do |s|
      u=24+s*[6,9,3,-6,5,8,7,5][k]
      v=(k==2 && s==1 ? 44 : 47)
      part(s<0 ? :leftFoot : :rightFoot,u,v,-3+s)
      bras(x,y,u,v-4,4)
      motif(u-6,v-6,'    0000000','   0edcbba0',' 00c0bbdc00','065440aaa0',
            '0543322210','0222111110',' 000000000')
    end
  end

  def kobold(k)
    x,y=[[23,23],[22,24],[24,22],[22,24],[28,21],[18,29],[30,22],[31,29]][k]
    pas(k,x,y+11)
    part(:tail,41,y+8,-1)
    membre(x+3,y+10,41,y+8,2,0)
    fil(x+3,y+10,41,y+8,12)
    motif(39,y+2,'    00','   0d0','  0dc0','  0c0',' 0b0','0cb0','0b0','00')
    part(:chest,x,y+8,0)
    bulle(x,y+8,7,7,OR)
    part(:head,x,y,1)
    motif(x-13,y-8,
      '         00        0000',
      '         0e000    0edc0',
      '        00deed0000dc00',
      '       0eecccbba0db00    00',
      '      0edddccbbbbaa00000dc0',
      '     0edcccbccba0cddccbaa0',
      '     0dc0000abba0cbaaaa00',
      '    0cc0fe6000aabaaa000',
      '  00cdb00000dcba0000',
      ' 0eeddcccbbaabaa0',
      '003cbbbba000ab00',
      '011000060ee0a0',
      ' 00 0e00000a00',
      '    0cbbbaa0',
      '     000000')
    u,v=[[15,35],[13,36],[19,34],[15,34],[28,27],[11,41],[27,38],[23,40]][k]
    part(:hand,u,v,3)
    bras(x+4,y+8,u,v,3,OR)
    bulle(x+5,y+7,5,4)
    a,b=k==5 ? [1,43] : [u-9,v-7]
    part(:blade,a,b,4)
    membre(u,v,a,b,1,0)
    fil(u,v,a,b,6)
    fil(u,v+1,a+2,b+2,4)
    bulle(u,v,3,3,OR)
  end

  def renegat(k)
    x,y=[[26,11],[25,12],[26,10],[25,12],[29,10],[23,13],[30,12],[25,14]][k]
    pas(k,x,y+24)
    part(:chest,x,y+18,0)
    bulle(x,y+18,11,12)
    motif(x-11,y+20,' 0deedcccddcbbcbaa00',' 0baa00eed00aaadcba0',' 0caab0ddd0abbbcbaa0',' 000000000000000000')
    # Heaume à cornes et mèches de barbe de cuivre.
    part(:head,x,y,1)
    motif(x-14,y-10,
      '                    000',
      '                   0ee0',
      ' 00       000000   0ed0',
      ' 0e0    00655ed3000ddc0',
      ' 0de000065433ed330dc00',
      '  0dec0543333dc220c00',
      '   0005533322dc22100',
      '     0e6dddededccbb0',
      '    0edcbccbcedbbaa0',
      '    00000000cdc0000',
      '     0fe60a0cd0f6a0',
      '     0000ab0bc00000',
      '    0dceeddcbabccba0',
      '   0dcb0dcba0bbddcba0',
      '   0cbbae000eba0cbba0',
      '    0b0ceeedcbababa0',
      '    0a0dcdccbba0ba0',
      '     0ccbcdcbba0a0',
      '     0b0bcbaba000',
      '      0a0aba0a0',
      '       000a000',
      '         000')
    part(:shoulder,x+9,y+13,2)
    bulle(x+9,y+13,7,6,OR)
    motif(x+3,y+14,'0e6edccbdcbc0',' 00000000000')
    u,v=[[15,29],[14,30],[16,28],[15,30],[21,26],[8,27],[26,33],[14,23]][k]
    part(:hand,u,v,3)
    bras(x+8,y+16,u,v,4)
    motif(x+1,y+13,'  06544320',' 054333220',' 053322210',' 0dcbcbc00','  0000000')
    motif(u+3,v-3,'  0000',' 0edcb0','0bcdba0','0bccba0','0edcba0','0cbbba0',' 00000')
    part(:shield,u,v,4)
    bulle(u,v,8,13,OR)
    bulle(u,v,6,11)
    motif(u-4,v-8,'    e','   edd','  eedcc',' dc dc b',' c  dc b','    dc','    dc',
          '  00000',' 0e6dcb0',' 0dcba00','  00000','    dc','    cb','    cb','    b')
  end

  def salamandre(k)
    x,y=[[19,30],[17,31],[20,29],[17,31],[24,24],[14,26],[24,30],[26,33]][k]
    part(:tail,44,y-6,-3)
    bras(28,37,42,y+1,4,OR)
    bras(42,y+1,44,y-6,2,OR)
    u=18+[0,-3,1,4,1,-1,2,-3][k]
    part(:leftFoot,u,47,-2)
    bras(18,37,u,44,3,OR)
    motif(u-5,43,'  000000',' 0ccbbba0','0edc0eda0','06b06bbb0',' 0000000')
    part(:chest,26,35,0)
    bras(x+4,y+1,23,34,5,OR)
    5.times do |i|
      motif(17+i*4,24+i%2*2,'   00','  0f0',' 0fd0','0dcba0','0cbaaa0','0baaa0')
    end
    bulle(26,35,13,8,OR)
    3.times{|i|motif(25+i*4,32+i%2,'ee0','db0','b0')}
    motif(18,34,'eeeccccccbbc00','bbabbbbbbabaa0',' ccccccccbbb0',' aaabcbbbaa0',' edddddcccc0','  bbbbbbbbb0')
    u=34+[0,3,-1,-4,-1,1,-2,3][k]
    part(:rightFoot,u,47,1)
    bras(34,37,u,44,3,OR)
    bulle(34,37,5,5,OR)
    motif(u-5,43,'  000000',' 0ccbbba0','0edc0eda0','06b06bbb0',' 0000000')
    part(:head,x,y,1)
    motif(x-13,y-8,
      '            000    000',
      '           0ef00000dc0',
      '         00edddccdc00',
      '       00eeddcccba00',
      '      0edcccbbaabb0',
      '   000dc0000bccbaa0',
      '  0eddc0fe600bcba0',
      ' 0eabcbc0000baba0',
      ' 0ccbcbbbaaaba00',
      ' 00aaaa00000000',
      '  06a06a06a00',
      '   00000000')
    if [4,5].include?(k)
      motif(x-11,y+2,'    00fec0','   0edc00','  06d000',' 0edcb0','0edcb0','0cb00','000')
      bulle(x-10,y+3,3,3,OR) if k==4
    else
      motif(x-12,y+2,'  06a06a060',' 0deeddccb0',' 0cccbbba0','  0000000')
    end
  end

  def golem(k)
    x,y=[[25,7],[24,9],[25,6],[24,9],[26,6],[22,10],[28,8],[25,7]][k]
    [-1,1].each do |s|
      u=24+s*[9,11,6,3,8,9,7,9][k]
      part(s<0 ? :leftFoot : :rightFoot,u,47,-3+s)
      bras(x+s*6,y+22,u,41,5)
      motif(u-7,39,'   000000000','  05444333220','  03332222110',' 006554444320',
            '0644333333220','0533322222110','0322211111110','0bbbccbbbaa00',' 00000000000')
    end
    part(:chest,x,y+14,0)
    bulle(x,y+14,13,14)
    motif(x-10,y+9,
      '00000000000000000000','06555444322355544320','05443333210343332210',
      '04333222210222221110','03222000000000111110',' 0000dcba0abc000000',
      '    0bc0d6ed0b0','    0ba0efdb0b0','    0ab0dfcb0a0','     0aa000ba0','      0000000')
    part(:head,x,y,1)
    motif(x-10,y-5,
      '      00000000','    006554433300','   0544433333220','  05433332332210',
      '  04333222222110','  00000000000000','  0feee030eee0b0','  00000320000110',
      '  04330331023210','  03220000021100','   000000000000','   05323233210','    000000000')
    [-1,1].each do |s|
      u,v=s==1 ? [x+12,y+23] : [[10,32],[9,30],[12,31],[11,34],[10,9],[7,40],[16,34],[10,32]][k]
      part(s<0 ? :leftHand : :rightHand,u,v,3+s)
      bras(x+10*s,y+11,u,v,5)
      bulle(x+11*s,y+9,7,7)
      motif(x+11*s-5,y+7,' 655444332',' 433233222',' 322222211',' 0cb0bb0c0')
      bulle(u,v,7,7)
      motif(u-5,v-2,' 654054043',' 432032032',' 322032021',' 221021011',' 000000000')
    end
    part(:belt,x,y+20,5)
    motif(x-7,y+20,' 0000000000000','055330433033220','022110222021110',' 0000000000000',' 0bbaaaabbb00')
    if k==3
      motif(x-13,y+6,'  0',' 0e','  0f',' 0e','0f')
      motif(x-3,y-4,'  0',' 0f','0f',' 00','  0e')
    end
    if [6,7].include?(k)
      motif(x-13,y+6,'  0',' 0e','  0f',' 0e','0f')
      motif(x-3,y-4,'  0',' 0f','0f',' 00','  0e')
      motif(x+7,y+3,'  0',' 0f','0f',' 0e','  0d','   0','  0d',' 0f','0f','0d',' 0','0')
      motif(x-8,y+12,'0f',' 0e',' 0d','  0d',' 0f','0f',' 0','  0')
    end
  end

  def artificier(k)
    x,y=[[26,14],[25,15],[26,12],[25,15],[30,12],[20,15],[30,15],[25,17]][k]
    pas(k,x,y+19)
    # Réservoir riveté, masque de mineur et lunettes.
    part(:tank,x+9,y+8,-1)
    bulle(x+9,y+8,7,13,OR)
    [2,13].each{|i|motif(x+8,y+i,'00000000','65443320','00000000')}
    part(:chest,x,y+13,0)
    bulle(x,y+13,9,10,OR)
    motif(x-7,y+15,'0aaa0eee0aaaa0','01110da5011110','00000ddd000000')
    part(:head,x,y,1)
    motif(x-12,y-10,
      '          000000',
      '         0deeedd00',
      '       00ddccbcbb00',
      '      0edcccbbbabbb0',
      '    00dccbbbbbbaaaa0',
      '   0e6eedddcccbbabba0',
      '  0edcbbaaabbbbaaabb0',
      '  0000000000000000000',
      '  06e6006eed0ccbbba0',
      '  06350564330cbaaaa0',
      '  05330543320bbbaaa0',
      '  00000000000bbbba0',
      '   0b0444320baaba0',
      '    055543220aaa0',
      '    040302020aa0',
      '    03020101000',
      '     0000000')
    u,v=[[14,30],[13,31],[16,27],[14,32],[35,10],[7,24],[29,34],[14,26]][k]
    part(:hand,u,v+3,2)
    bras(x+5,y+12,u,v+3,4,OR)
    motif(x-3,y+10,'  00000',' 0ddbbc0',' 0bbaa0',' 0eccb0','  0000')
    bulle(x+6,y+10,5,5)
    motif(x+3,y+11,'0eddbcba0',' 0000000')
    unless k==5
      part(:bomb,u,v,3)
      bulle(u,v,6,6)
      motif(u-3,v-10,'   f','  e6f','  c f','  b','0cdc0',' 000')
      motif(u-2,v,' 06','665',' 5')
    end
    part(:fingers,u+1,v+5,4)
    bulle(u+1,v+5,3,3,OR)
    motif(u,v+4,'ecb','dba','cba')
  end

  SPECIES=%i[kobold renegat vampire salamandre golem artificier].freeze
  def self.hybrid
    poses=SPECIES.flat_map do |esp|
      # Les huit poses ailées sont entièrement dessinées dans bat.js.
      8.times.map{|k|new.tap{|m|m.public_send(esp,k) unless esp==:vampire}}
    end
    HybridParts.render('mines',poses)
  end

  def self.shots
    Hybrid.render('shots',Array.new(3){Toile.new(16,16)})
  end
end

return unless $PROGRAM_NAME == __FILE__

poses=Monstre.hybrid
dir=ARGV.first || 'out/mines'
Dir.mkdir(dir) unless Dir.exist?(dir)
File.open("#{dir}/monstres.dat",'wb') do |f|
  poses.each do |pose|
    pose.l.each do |ligne|
      ligne.each_slice(16) do |bloc|
        masque=bloc.reduce(0){|m,c|m*2+(c<0 ? 0 : 1)}
        plans=4.times.map{|b|bloc.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
        f.write([masque,*plans].pack('n5'))
      end
    end
  end
end
if ENV['APERCU_MONSTRES']
  couleurs=%w[001 112 223 335 546 665 777 012 133 362 211 422 642 753 775 752].map{|s|s.chars.map{|c|c.to_i*36}.pack('C*')}
  File.open(ENV['APERCU_MONSTRES'],'wb') do |f|
    f.write("P6\n384 288\n255\n")
    poses.each_slice(8){|serie|48.times{|y|serie.each{|t|t.l[y].each{|c|f.write(couleurs[c<0 ? 8 : c])}}}}
  end
end

# Quatre décalages par tir, avec un mot de débordement.
File.open("#{dir}/tirs.dat",'wb') do |f|
  Monstre.shots.each do |pose|
    [0,4,8,12].each do |dx|
      t=Toile.new(32,16)
      pose.l.each_with_index{|row,y| t.l[y][dx,16]=row}
      t.export(f,true)
    end
  end
end
