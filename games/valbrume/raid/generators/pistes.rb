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
    reserve: nil, # Index des variantes graphiques, jamais un objet de piste.
    c: ['DOWN RIGHT',:croc,102,49,1],
    s: [' DODGE    ',:stalactite,28,26,1],
    t: ['KICK/JUMP ',:tonneau,151,32,3],
    f: ['KICK/JUMP ',:flamme,157,26,2],
    g: ['KICK/JUMP ',:recif,163,20,1],
    o: [' GO RIGHT ',:piece,153,16,4],
    l: ['JUMP GOLD ',:piece,109,16,4]
  }.freeze

  # Les indices des anciens enregistrements restent stables. Seules les
  # rencontres jouables sont exportées. Le premier nombre désigne les quais.
  VAGUES_PORT=[4,4,4,3,3,4,5].freeze
  PASSAGES=[
    # Marché des lanternes. Les premiers ouvrages sont isolés.
    ['o8 t10 m9 l9',        3,  0, -2, 64,  0,  0,  0, 0],
    ['l8 o8 t12 t9 l9',    -3, 72,  3,  0,  0,  0,  1,136],
    ['l9',        3,  0,  0,  0,  2,104, -1,56],
    ['t10 t8 t8 l9 o7',  -4,112,  2, 48,  0,  0,  1, 0,:B],
    ['t9',    3, 60, -3,  0, -2,115,  1,65],
    # Chantier. Poulies, crochets et câbles de mise à l'eau.
    ['c9 o8 c8 m10',       -3,  0,  0,  0,  3,  0,  0, 0],
    ['t10 c9 t11 o7',   3, 72, -4, 26,  0,  0, -1, 0],
    ['o7',   -3, 20,  3,  0,  3, 84,  0, 0],
    ['c8 c7 c7 l8',     4,  0,  0,  0, -3, 70,  1,32,:B],
    ['',-4, 66,  4, 10,  3,110, -1, 0],
    # Fonderie. Corps des fours, becs de coulée, coffres.
    ['f9 o9 m8 f10',        0,  0, -4, 56,  3,  0, -1, 8,:B],
    ['f8 f7 f7 c9 l9',    4,  0,  3, 58,  0,  0, -1,26],
    ['f8 o8',     -3, 12,  3,  0, -3, 85,  0, 0],
    ['l9',     4, 90, -4, 36,  0,  0,  1, 0,:B],
    ['f8 c9',   4,  0, -4, 50,  3, 80, -1,30,:B],
    # Grotte. Alterner les stalactites et les saillies au sol.
    ['g9 s10 g9 o8',        0,  0,  4,  0, -3, 66,  0, 0],
    ['g8 m8',      4, 70, -4,  0,  3, 25,  0, 0],
    ['o8 s9 g10 s8 o8',     -4,  0,  3, 55,  0,  0,  1,10,:B],
    ['s9 l9',     3, 24,  0,  0,  4,100, -1, 0],
    ['g9',  -4, 69,  3, 12, -3,100,  1, 0],
    # Écluse. Coffre à quai et passages sous les crochets.
    ['m9 c8 o9',        4,  0, -3,  0,  0,  0, -1,76],
    ['t8',    -4,  0,  4, 80,  3, 25,  0, 0],
    ['c9 t9 c9 t9 o8',     3, 12,  0,  0, -4, 52, -1, 0,:B],
    ['o8',    -4, 56,  4,  0,  3,110,  1,30],
    ['',  5, 85, -4,  0,  3, 35, -1,12,:B],
    # Levant. La dernière pièce précède le duel contre le capitaine.
    ['l9 t10 o8 g9',       -3, 66,  0,  0,  3,  0, -1,105],
    ['f10 l9',    4,  0,  3, 88,  0,  0, -1, 0,:B],
    ['t10 f9 l8 g9',    -3,  0,  3, 76, -2,126,  1,54],
    ['l8 g9 m8 f10 o8 l9',     4, 72, -4, 20,  3,  0, -1,32,:B],
    ['', 5,  0,  0,  0,  0,  0,  0, 0]
  ].freeze

  # Les installations de levage appartiennent au chantier, à la
  # fonderie et à l’écluse. Le même trajet pilote le dessin et les chocs.
  QUARTIERS_AVEC_PALANS=[2,3,5].freeze

  def self.parcours
    raise 'Expected six districts' unless PASSAGES.size==6*5
    File.binwrite('out/vagues.dat',(VAGUES_PORT+[0]).pack('C*'))
    PASSAGES.each_slice(5).with_index(1) do |quartier,numero|
      quartier=quartier.take(VAGUES_PORT.fetch(numero))
      if !QUARTIERS_AVEC_PALANS.include?(numero) && quartier.any?{|trajet,*_|trajet.include?('c')}
        raise "Unexpected crane hook in district #{numero}"
      end
      quartier.each do |trajet,*_|
        trajet.split.each do |etape|
          autorises={ 's'=>[4], 'g'=>[4,6], 'f'=>[3,6] }[etape[0]]
          raise "Unexpected #{etape} in district #{numero}" if autorises && !autorises.include?(numero)
        end
      end
      raise 'Expected one extra life per district' unless quartier.sum{|t,*_|t.count('m')}==1
    end
    raise 'Too many persistent objects' if PASSAGES.each_slice(5).any?{|q|q.sum{|t,*_|t.split.size}>24}
    table=[]
    donnees=''.b
    PASSAGES.each do |texte,*postes|
      district,vague=table.size.divmod(5)
      if vague>=VAGUES_PORT.fetch(district+1)
        table<<0
        next
      end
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
  # communes et réserver l'encre animée à la braise.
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
      # Couvercle relevé vu par l'intérieur, ferrures dans l'axe du corps.
      r(0,0,32,12,-1)
      12.times do |y|
        x=[4-y,1].max
        r(x,y,32-2*x,1,0)
        next if y==0
        r(x+1,y,30-2*x,1,y==1 ? 13 : 12)
        next if y<3
        r(3,y,26,1,11)
        r(4,y,24,1,y<5 ? 10 : 1)
      end
      [6,24].each do |x|
        r(x,1,2,11,3)
        r(x,2,1,9,5)
      end
      # Le bandeau du corps garde la position de la plaque du quartier.
      r(0,12,32,4,0)
      r(1,13,30,2,3)
      r(2,13,28,1,5)
      # Tas d'or éclairé par la gauche, plus haut au centre.
      (5..26).each do |x|
        h=(5.2*Math.sin(Math::PI*(x-4)/23.0)).round+1
        r(x,13-h,1,h,12)
        r(x,13-h,1,[h-1,2].min,13)
        p(x,12-h,0)
      end
      # Trois pièces et pas de rivets : un dessin plus chargé coûtait un
      # secteur à PORT.PAK, donc une grappe de la disquette. raid/memoire.rb
      # refuse la construction si la marge disparaît.
      [[9,8],[15,5],[21,7]].each do |x,y|
        motif(x,y,'.ddd.','de6dc','.cbc.')
      end
      motif(9,2,'.e.','e6e','.e.')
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
      # Une pointe compacte et deux éclats courts sous le bandeau.
      pointe(3,0,2,12,1)
      pointe(12,0,2,15,1)
      pointe(7,0,4,26,1)
      motif(0,0,'0234532235432130','0365423465432520','0543234654323650')
      fil(6,5,6,14,6)
    end

    def recif(_)
      pointe(3,19,2,16,-1)
      pointe(12,19,2,13,-1)
      pointe(8,19,3,20,-1)
      r(0,19,16,1,0)
      p(5,8,6)
    end

    # Au phare, trois blocs de grès éclatés, avec des arêtes au soleil.
    def eboulis(_)
      motif(0,0,
        '.........0000...', '........06eed0..', '.......06edcb0..',
        '......06eedcb0..', '......0eddbba0..', '.....06ddbcba0..',
        '.....0edbcbba0..', '....00000bbba0..', '...06eedc0baa0..',
        '..06eedcbc00000.', '..0eddccbb06ed0.', '.06ddbcbaa0edcb0',
        '.0edbcba000dcbb0', '00dbbaa06ed0baa0', '06e00006edcc0000',
        '0edbb0eddcbb06d0', '0dba0edccbaa0db0', '0ba00cbbbaa00ba0',
        '0aa00aaaaaa00aa0', '0000000000000000')
    end

    # Vasque en bronze sur pied, deux poses du feu sur les mêmes braises.
    def brasero(phase)
      motif(2,0,*(phase.zero? ? %w[
        ....d....... ....cd...... .....dc..... .....edc..d.
        ..c.deedc.c. ..d.ce6edc.. .cd.de6ed.c. .dedee6e.dd.
        .dede66edde. .eeee66eedd. ..eeeeeeee.. .dddddddddd.
      ] : %w[
        .......c.... ......dc.... ..d..cdc.... ..c..ded....
        ...cdedc.c.. .d..ded..d.. .dced6edcd.. .edee6edde..
        .dee66eeedc. .eede66eedc. ..eeeeeeee.. .dddddddddd.
      ]))
      motif(0,12,
        '0000000000000000','06eeeddddddccb00','0dcbbbbbbbbbaa00',
        '.0edbcddcbdcba0.','..0dcbddcbbba0..','...0cbbbbbaa0...',
        '....00000000....','.....06edb0.....','.....0dcca0.....',
        '.....0dcba0.....','....00ccba00....','...06eeedccb0...',
        '..0edccbbbbaa0..','..000000000000..')
    end

    # Plaques émaillées sous la serrure, communes au coffre fermé et ouvert.
    # Lanterne, ancre, enclume, cristal, clef et tour.
    PLAQUES=[
      %w[...dd... .deeeed. ..d..d.. .de66ed. .de66ed. .de66ed. ..d..d.. .deeeed. ...dd...],
      %w[...66... ..6..6.. ...66... .666666. ...66... 6..66..6 66.66.66 .666666. ...66...],
      %w[....cc.. ...dee.. dddddddd .eeeeeee ..dddd.. ...dc... ...dc... ..deed.. .deeeed.],
      %w[...66... ..6556.. .655456. 65554446 .654443. .654443. ..6443.. ...63... ...6....],
      %w[.ee..... e..e.... e..e.... .eee.... ...ee... ....ee.. .....eee ......e. ......ee],
      %w[...e.... ..eee... .66e666. ...e.... ..eee... ...6.... ..6e6... ..6e6... .66666..]
    ].freeze
    def plaque(i)
      bord=[13,5,12,4,14,13].fetch(i)
      r(0,0,16,12,0)
      r(1,1,14,10,bord)
      r(2,1,12,9,1)
      [1,14].each{|x|[1,9].each{|y|p(x,y,6)}}
      motif(4,1,*PLAQUES.fetch(i))
    end

    def tonneau(phase)
      # Trois orientations par demi-tour, deux bondes opposées, éclairage fixe sur le métal.
      angle=phase*Math::PI/3
      cos=Math.cos(angle)
      sin=Math.sin(angle)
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
            a=(u*cos+v*sin).abs.floor
            [10,12,11,11,11,12][a%6]
          end
          p(x,y,c)
        end
      end
      8.times do |i|
        a=i*Math::PI/4+angle
        p((15.5+14*Math.cos(a)).round,(15.5+14*Math.sin(a)).round,1)
      end
      [-7,7].each do |r|
        x=(15.5+r*cos).round
        y=(15.5+r*sin).round
        disque(x,y,3,0)
        disque(x,y,2,13)
        p(x-1,y-1,6)
      end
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
    # La pièce est déjà disponible dans le programme des champs.
    raise 'Coin must end the bank' unless debut.fetch(:piece)+640==images.size
    File.binwrite('out/piece.dat',images.slice!(debut.fetch(:piece),640))
    [8,9].each{|i|table[i][0,2]=[0].pack('n')}
    index=[[:brasero,26,2],[:eboulis,20,1],[:plaque,12,6]].map do |dessin,h,n|
      adresse=images.size
      n.times{|i|Objet.new(h,dessin,i).export(StringIO.new(images,'ab'),true)}
      adresse
    end
    table[2]=index.pack('n*').ljust(18,"\0")
    File.binwrite('out/obstacles.dat',table.join+images)
  end
end

if __FILE__==$PROGRAM_NAME
  Pistes.parcours
  Pistes.dessins
end
