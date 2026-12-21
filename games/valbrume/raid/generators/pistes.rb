# Valbrume. Un combat par vague, avec détour facultatif aux vagues 2 à 4. Dans chaque passage,
# la distance en pas de seize pixels part de la fin de l'objet précédent.
# Les quatre postes sont le capitaine, la pince, le mousse et le tireur.
# Vie signée (gauche positive), délai en tops, A = arc, B = bombe.
require_relative '../../../../sdk/tools/toile'
require 'stringio'

module Pistes
  OBJETS={
    m: [' HIT FIRE ',:coffre,151,32,1],
    ouvert: [' EXTRA 1UP',:ouvert,151,32,1],
    reserve: nil, # Emplacement 3 inutilisé, conserver les numéros des autres objets.
    c: ['DOWN RIGHT',:croc,102,49,1],
    s: ['DOWN RIGHT',:stalactite,102,49,1],
    t: ['JUMP RIGHT',:tonneau,151,32,2],
    f: ['KICK/JUMP ',:flamme,157,26,2],
    g: ['KICK/JUMP ',:recif,163,20,1],
    o: [' GO RIGHT ',:bijou,153,16,2],
    l: ['JUMP GOLD ',:piece,109,16,4]
  }.freeze

  PASSAGES=[
    # Marché des lanternes. Les premiers ouvrages sont isolés.
    ['o8 t10 m9 l9',        3,  0, -2, 64,  0,  0,  0, 0],
    ['c8 o8 t12 t9 l9',    -3, 42,  3,  0,  0,  0,  1,94],
    ['l9',        3,  0,  0,  0,  2, 49, -1,24],
    ['t10 t9 l8 t11 o7',  -4, 76,  2, 28,  0,  0,  1, 0,:B],
    ['t9',    4, 42, -3,  0, -3, 92,  1,18],
    # Chantier. Poulies, crochets et câbles de mise à l'eau.
    ['c9 o8 c8 m10',       -3,  0,  0,  0,  3,  0,  0, 0],
    ['t10 c9 t11 o7',   3, 72, -4, 26,  0,  0, -1, 0],
    ['o7',   -3, 20,  3,  0,  3, 84,  0, 0],
    ['c8 c7 t11 o7 c9 t10 l8',     4,  0,  0,  0, -3, 70,  1,32,:B],
    ['',-4, 66,  4, 10,  3,110, -1, 0],
    # Fonderie. Corps des fours, becs de coulée, coffres.
    ['f9 o9 m8 f10',        0,  0, -4, 56,  3,  0, -1, 8,:B],
    ['f10 c8 t8 l10 f9 o8 f9',    4,  0,  3, 58,  0,  0, -1,26],
    ['f8 o8',     -3, 12,  3,  0, -3, 85,  0, 0],
    ['l9',     4, 90, -4, 36,  0,  0,  1, 0,:B],
    ['f8 c9',   4,  0, -4, 50,  3, 80, -1,30,:B],
    # Grotte. Alterner les stalactites et les saillies au sol.
    ['g9 s10 g9 o8',        0,  0,  4,  0, -4, 18,  0, 0],
    ['s9 l9',     3, 24,  0,  0,  4, 72, -1, 0],
    ['o8 g9 g8 l8 s9 g10 s8 o8',     -4,  0,  3, 55,  0,  0,  1,10,:B],
    ['s8 s8 g9 m8 o8',      4, 70, -4,  0,  3, 25,  0, 0],
    ['g9',  -4, 44,  4, 12, -3,100,  1, 0],
    # Écluse. Coffre à quai et passages sous les crochets.
    ['m9 c8 o9',        4,  0, -3,  0,  0,  0, -1,76],
    ['t8',    -4,  0,  4, 80,  3, 25,  0, 0],
    ['c10 l8 t9 g9 t10 o8',     3, 12,  0,  0, -4, 52, -1, 0,:B],
    ['o8',    -4, 56,  4,  0,  3,110,  1,30],
    ['',  5, 85, -4,  0,  3, 35, -1,12,:B],
    # Levant. La dernière pièce précède le duel contre le capitaine.
    ['l9 t10 o8 g9',       -4, 34,  0,  0,  4,  0, -1,76],
    ['c10 l9',    4,  0,  4, 59,  0,  0, -1, 0,:B],
    ['t10 f9 o8 l9 t11 c8 g9',    -4,  0,  3, 34, -4, 94,  1,16],
    ['l8 g9 m8 f10 o8',     4, 72, -4, 20,  3,  0, -1,32,:B],
    ['', 5,  0,  0,  0,  0,  0,  0, 0]
  ].freeze

  def self.parcours
    raise 'Expected six districts' unless PASSAGES.size==6*5
    PASSAGES.each_slice(5) do |quartier|
      raise 'Expected one extra life per district' unless quartier.sum{|t,*_|t.count('m')}==1
    end
    raise 'Too many floor traps' if PASSAGES.each_slice(5).any?{|q|q.sum{|t,*_|t.count('fg')}>10}
    table=[]
    donnees=''.b
    PASSAGES.each do |texte,*postes|
      bombe=postes.size==9 && postes.pop==:B
      raise 'Bad crew' unless postes.size==8 && postes[6].abs<=1 &&
        postes.each_slice(2).all?{|pv,delai|pv.abs<=5 && delai.between?(0,255)} &&
        postes.each_slice(2).any?{|pv,delai|pv!=0 && delai==0}
      raise "Empty optional route" if texte.empty? && table.size%5!=4
      trajet=texte.split.map do |etape|
        pas=etape[1..].to_i
        raise 'Invalid gap' unless pas.between?(6,15)
        pas*16+OBJETS.keys.index(etape[0].to_sym)+1
      end
      table<<PASSAGES.size*2+donnees.size
      # Les assaillants de tête entrent côté droit, dans le sens du trajet.
      postes.each_index{|i|postes[i]=-postes[i] if i.even?}
      donnees<<[*postes,bombe ? 1 : 0,trajet.size,*trajet].pack('C*')
    end
    File.binwrite('out/pistes.dat',table.pack('n*')+donnees)
  end

  # Une ou deux colonnes ST et un masque par ligne. Le ciel de chaque quartier
  # change trois encres. Garder les reflets métalliques sur les teintes
  # communes et réserver l'encre animée aux rubis et à la braise.
  class Objet < Toile
    def initialize(h,dessin,phase)
      super(h==32 ? 32 : 16,h)
      send(dessin,phase)
    end

    def motif(x,y,*lignes)
      lignes.each_with_index do |ligne,j|
        ligne.chars.each_with_index{|c,i|p(x+i,y+j,c.hex) unless c=='.'}
      end
    end

    def chaine(x,y,n)
      n.times do |i|
        motif(x,y+i*7,'0d10','0600','0eb0','0600','c00b','d00a','1db0')
      end
    end

    def coffre(_)
      # Couvercle bombé, ferrures et bélière de la serrure.
      r(1,4,30,27,0)
      r(3,1,26,4,0)
      r(5,0,22,2,0)
      (1..29).each do |y|
        x=[5-y,2].max
        r(x,y,32-2*x,1,[12,13,12,11,10,11][y%6])
      end
      [5,23].each do |x|
        r(x,1,4,29,0)
        r(x+1,1,2,29,3)
        r(x+1,2,1,26,5)
        [4,10,18,26].each{|y|p(x+1,y,6);p(x+2,y,1)}
        r(x-1,29,6,3,0)
      end
      [12,27].each{|y|r(0,y,32,4,0);r(1,y+1,30,2,3);r(2,y+1,28,1,5)}
      motif(11,10,'..000000..','.0eeeeed0.','0eddddddc0','0edc00cdc0','0ed0000dc0',
        '0edc00cdc0','0edc00cdc0','.0dccccb0.','..000000..')
    end

    def ouvert(i)
      coffre(i)
      r(1,0,30,15,-1)
      r(2,0,28,13,0)
      r(3,1,26,10,12)
      r(5,3,22,8,1)
      7.times{|j|disque(4+4*j,13-j%3,2,13);p(4+4*j,12-j%3,6)}
      motif(11,3,'.ee..e..e.','..e..e..e.','..e..e..e.','.eee..ee..')
    end

    def piece(phase)
      largeur=[7,5,1,5][phase]
      14.times do |j|
        y=j+1
        a=(largeur*Math.sqrt(1-((j-6.5)/7.0)**2)).round
        r(7-a,y,2*a+2,1,0)
        next if j==0 || j==13
        r(8-a,y,2*a,1,11)
        r(8-a,y,[2*a-1,1].max,1,j<4 ? 14 : 13)
        p(8-a,y,j<7 ? 6 : 12)
        r(10-a,y,2*a-4,1,12) if a>3 && y.between?(4,11)
      end
      motif(6,5,'ed.','ed.','ed.','ed.','ed.','eee') if phase==0
      p(5,3,6) if phase==0
    end

    def croc(_)
      chaine(6,0,5)
      motif(0,31,'.....000000.....','....0eeeedb0....','....0bccccb0....',
        '.....0bdbb0.....','.....0e6db0.....','....0eebba0.....',
        '...0edbba0......','..0edba00....0..','.0e6b00.....060.',
        '.0edb0......0d0.','.0ecb0.....0ed0.','.0dcba0...0edb0.',
        '.0bcbb0000edb0..','..0cdbbbbbcb0...','...0bddddcb0....',
        '....0000000.....')
    end

    def pointe(x,y,b,h,sens)
      h.times do |i|
        a=b*(h-i)/h
        j=y+sens*i
        r(x-a-1,j,2*a+3,1,0)
        r(x-a,j,2*a+1,1,3)
        r(x-a,j,a+1,1,4)
        p(x-a,j,i*4<h*3 ? 5 : 6)
        p(x,j,6) if i==3 || i==5
      end
    end

    def stalactite(_)
      pointe(3,0,2,27,1)
      pointe(12,0,2,31,1)
      pointe(7,0,4,48,1)
      fil(6,14,6,26,6)
      # Les sept premières lignes se répètent jusqu'au plafond.
      7.times do |j|
        motif(0,j,'0234532235432130')
        p(4,j,6) if j==2
        p(9,j,4) if j==4
      end
    end

    def recif(_)
      pointe(3,19,2,16,-1)
      pointe(12,19,2,13,-1)
      pointe(8,19,3,20,-1)
      r(0,19,16,1,0)
      p(5,8,6)
    end

    def tonneau(phase)
      32.times do |y|
        32.times do |x|
          u=x-15.5
          v=y-15.5
          d=u*u+v*v
          next if d>256
          c=case d
          when 225..256 then 0
          when 169...225 then u+v < -6 ? 6 : u+v<8 ? 4 : 2
          when 144...169 then 0
          else
            a=(phase==0 ? u : (u+v)*0.707).floor
            [10,12,11,11,11,12][a%6]
          end
          p(x,y,c)
        end
      end
      8.times do |i|
        a=(i+phase*0.5)*Math::PI/4
        p((15.5+14*Math.cos(a)).round,(15.5+14*Math.sin(a)).round,1)
      end
      x,y=phase==0 ? [21,11] : [16,9]
      disque(x,y,3,0)
      disque(x,y,2,13)
      p(x-1,y-1,6)
    end

    def flamme(phase)
      3.times do |i|
        x=3+i*5
        j=6+((i+phase)%3)*4
        p(x,j-5,14)
        p(x+1,j-4,12)
        (j..22).each do |k|
          a=[(k-j)/3,2].min
          u=x+((k/3+i+phase)%3-1)
          r(u-a,k,2*a+1,1,15)
          r(u-a,k,2*a,1,12)
          r(u,k,1,1,k>j+6 ? 14 : 13)
          p(u+1,k,6) if k>j+9
        end
      end
      r(0,22,16,4,0)
      5.times{|i|r(i*3+1,23,2,2,11);p(i*3+1,23,14)}
    end

    def bijou(phase)
      x=phase==0 ? 12 : 3
      y=phase==0 ? 3 : 10
      motif(1,1,'.....0000.....','....0d6eb0....','...0dfeeeb0...','..0e6cbabc0...',
        '.0edb0000cc0..','0eea0ee0e0cb0.','0eda0e6ee0cb0.','0cdb00ee00cb0.',
        '.0dcba00bcb0..','..0cdbabcb0...','...0cccdb0....','....0deb0.....',
        '.....0b0......','......0.......')
      r(x-2,y,5,1,14)
      r(x,y-2,1,5,14)
      p(x,y,6)
    end
  end

  def self.dessins
    images=''.b
    # Colonnes successives pour les deux appels à PeintObjet.
    debut={}
    table=OBJETS.values.map do |texte,dessin,y,h,phases|
      next "\0"*18 unless dessin
      raise "Bad hint #{texte}" unless texte.size==10
      debut[dessin] ||= begin
        adresse=images.size
        phases.times do |i|
          t=Objet.new(h,dessin,i)
          t.w.div(16).times do |col|
            bloc=Toile.new(16,h)
            bloc.l.replace(t.l.map{|ligne|ligne.slice(col*16,16)})
            bloc.export(StringIO.new(images,'ab'),true)
          end
        end
        adresse
      end
      [debut[dessin],y*160,h-1,phases>1 ? h*(h==32 ? 20 : 10) : 0].pack('n4')+texte
    end
    File.binwrite('out/piece.dat',images.slice(debut.fetch(:piece),640))
    File.binwrite('out/obstacles.dat',table.join+images)
  end
end

if __FILE__==$PROGRAM_NAME
  Pistes.parcours
  Pistes.dessins
end
