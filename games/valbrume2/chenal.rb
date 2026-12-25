# Les trois lectures de flottaison et les vingt travées utilisent les mêmes
# échantillons Q8.8. La pente détermine directement une adresse de dessin.
module Chenal
  module_function

  # Une paire comprend un creux, une rampe de lancement, une fosse,
  # puis une épaule de réception. L'abscisse de l'épaule varie de paire
  # en paire. Chaque nœud donne x, y, les arrondis de part et d'autre
  # et la courbure du versant qui suit, en centièmes.
  COTE=[
    [[64,10,14,12,0],[192,-25,54,16,26],[312,10,12,18,-48],[448,-21,40,42,7]],
    [[64, 8,20,16,0],[192,-26,40,28,22],[336,14,14,12,-30],[464,-20,36,32,7]],
    [[64,12,12,12,0],[192,-23,48,12,40],[312, 9,10, 8,-56],[432,-18,32,48,7]],
    [[64, 9,28,12,0],[192,-26,54,24,22],[336,13,16,16,-57],[472,-17,32,28,7]]
  ].freeze

  # La parabole déplace la partie raide du versant vers la crête et
  # élargit le fond du creux. Les deux extrémités gardent leur hauteur
  # et une tangente horizontale. Aucun calcul de courbe sur le ST.
  def versant(u,longueur,y0,y1,debut,fin,courbure)
    course=longueur-(debut+fin)*0.5
    d=if u<debut
      u*u/(2.0*debut)
    elsif u<=longueur-fin
      u-debut*0.5
    else
      course-(longueur-u)**2/(2.0*fin)
    end
    f=d/course
    f+=courbure.fdiv(100)*f*(1-f)
    ((y0+(y1-y0)*f)*256).round
  end

  # Un nœud tous les huit pixels, interpolé une fois au changement
  # de plan. La marge de 320 pixels évite un bouclage par sonde.
  def train(paires,limite)
    points=paires.each_with_index.flat_map do |paire,i|
      raise 'Missing downhill run' unless paire[1][1]<paire[3][1]
      paire.map{|x,y,g,d,c|[i*512+x,y,g,d,c]}
    end
    raise 'Wave layout' unless points.size==16 && points.all?{|x,*|x%8==0}
    points << [points.first[0]+2048,*points.first.drop(1)]
    noeuds=points.each_cons(2).flat_map do |(x,a,_,debut,c),(fin,b,g,*)|
      (0...fin-x).step(8).map{|u|versant(u,fin-x,a,b,debut,g,c)}
    end.rotate(-points.first[0]/8)
    # Refaire le calcul signé du 68000, arrondi compris. Le clapot
    # opposé ajoute au plus 392/256 pixel sur une travée du Shifter.
    table=noeuds+noeuds.take(41)
    profil=table.each_cons(2).flat_map{|a,b|8.times.map{|i|a+i*((b-a)>>3)}}
    pente=(0...2048).map{|i|(profil[i]-profil[i+16]).abs}.max
    raise "Wave slope overflow #{pente}" if pente+392>limite*256
    raise 'Wave wrap' unless profil.size==2368 && profil.last(320)==profil.first(320)
    table.pack('n*')
  end

  def houle
    File.binwrite('out/cote.bin',train(COTE,8))
    # Les prises, les embruns et la détection de réception lisent les
    # mêmes positions de crête. Les deux plans partagent leur rythme.
    File.binwrite('out/cretes.bin',COTE.flat_map{|paire|[0,paire[3][0]-448]}.pack('n*'))
    port=576.times.map{|x|(256*11*Math.sin(x*Math::PI/128)).round}
    courtes=[2,4].map{|a|448.times.map{|x|(256*a*Math.sin(x*Math::PI/64)).round}}
    File.binwrite('out/houle.bin',(port+courtes.flatten).pack('n*'))
  end

  # Une lèvre d'écume sur les tremplins. Le vent détache des filets
  # vers la gauche. Quatre poses et quatre décalages de quatre pixels.
  # Les trois colonnes sont indépendantes pour les deux bords du champ.
  def embruns
    File.open('out/levres.bin','wb') do |f|
      4.times do |k|
        t=Gravure.new(36,12)
        # La lèvre se lève, se creuse et se rabat dans le vent.
        x,h=[[16,5],[14,3],[11,2],[9,4]][k]
        t.forme(7,8,11,15,8,18,h+3,x+1,h+2,x-3,h+4,x-2,h+1,
                x+1,h,x+6,h,23,h+2,28,8,35,11)
        t.trait(-1,x,h+3,x+4,h+2,x+7,h+3,23,9)
        t.fil(23,8,28,10,-1)
        t.fil(15,10,19,8,-1)
        t.trait(7,6,11,13,9,16,7)
        t.trait(7,x-4,h+3,x-3,h+1,x,h)
        # Deux filets qui se détachent et quelques gouttes balistiques.
        7.times do |j|
          v=(k*2+j*3)%14
          u=25-v*2+j%3
          y=7-(v*(14-v)+3)/7+j%3
          t.fil(u,y,u+(j%3==0 ? 3 : 0),y,7)
        end
        0.step(12,4) do |decalage|
          colonnes=t.l.map do |ligne|
            bits=ligne.reduce(0){|m,c|m*2+(c<0 ? 0 : 1)}<<(12-decalage)
            [bits>>32,bits>>16,bits]
          end
          f.write(colonnes.transpose.flatten.pack('n*'))
        end
      end
    end
  end

  def indexe(poses)
    vide={}
    pos=poses.size*2
    table=poses.map{|p|vide[p]||=begin avant=pos;pos+=p.size;avant end}
    raise 'Layer overflow' if pos>32767
    table.pack('n*')+vide.keys.join
  end

  def piece(k)
    t=Gravure.new(16,12)
    a=[5,4,2,4][k]
    [0,15,5,6].each_with_index do |c,i|
      rx=[a-((i+1)/2),0].max
      ry=5-i/2
      (-ry..ry).each do |y|
        dx=(rx*Math.sqrt(1-y*y.fdiv((ry+0.4)**2))).round
        t.r(8-dx,5+y,2*dx+1,1,c)
      end
    end
    t.r(8,3,1,6,15)
    if a>2
      t.r(7,3,3,6,15)
      t.r(7,3,1,5,6)
      t.r(8,3,1,4,5)
    end
    t.p(8,4,7)
    t.trait(7,8-a+1,4,8-a+2,2,8,1)
    t.trait(13,9,10,8+a-1,8)
    t.r(8-a,3,3,1,7) if k==0
    t
  end

  def baril
    t=Gravure.new(16,22)
    t.forme(0,2,2,6,0,12,0,15,3,15,16,12,21,3,21,0,16,0,5)
    t.r(2,3,12,16,13)
    t.r(1,6,14,9,13)
    t.r(2,4,9,14,15)
    t.r(3,5,2,11,5)
    [5,9,12].each{|x|t.r(x,4,1,14,13)}
    [5,14].each do |y|
      t.r(1,y,14,3,0)
      t.r(1,y+1,13,1,3)
      t.r(2,y+1,5,1,6)
      t.p(3,y+1,7)
    end
    t.r(2,2,12,2,5);t.r(4,1,8,2,6);t.r(5,2,6,1,13)
    t.trait(6,7,9,10,12);t.trait(6,10,9,7,12)
    t
  end

  def recif
    t=Gravure.new(32,30)
    [[0,15,10],[14,30,7],[6,22,0]].each do |l,r,y|
      a=(l+r)/2
      t.forme(0,l,28,l+1,y+9,a+1,y,a+4,y+2,r,y+13,r,29)
      t.forme(2,l+1,26,l+2,y+9,a+1,y+1,r-2,y+13,r-1,27)
      t.forme(3,l+2,23,l+2,y+9,a+1,y+1,a-1,y+12)
      t.trait(6,l+2,y+10,a+1,y+1,a+3,y+3)
      t.trait(1,a+3,y+6,a+2,y+12,r-2,y+15,r-1,25)
      t.trait(12,l+2,y+14,a-2,y+12,a-3,y+16)
    end
    t.trait(7,0,25,3,23,6,25,9,24,12,26,17,26,20,23,23,25,28,21,30,23)
    t
  end

  def epave
    t=Gravure.new(48,44)
    # Mât brisé, pavillon déchiré et membrures ouvertes.
    t.trait(0,4,26,30,5,43,32)
    t.forme(0,14,39,28,0,32,1,23,40)
    t.trait(15,18,37,29,2);t.trait(5,17,37,28,2)
    t.forme(13,29,1,22,1,17,3,11,0,15,5,8,6,17,9,23,7,27,8)
    t.trait(14,28,2,20,4,15,3,20,6,26,5)
    t.trait(5,28,1,20,3,14,1)
    t.forme(1,25,11,42,16,37,24,35,20,31,25,31,20,26,23)
    t.forme(5,26,12,41,16,37,21,35,18,32,21,32,18,27,20)
    t.trait(6,23,10,43,16)
    t.forme(0,0,20,12,26,17,32,23,29,27,34,41,28,47,24,43,43,7,43)
    t.forme(13,2,23,12,27,17,34,23,31,27,36,45,27,41,42,9,42)
    t.trait(5,1,21,12,26,16,32);t.trait(5,28,34,41,28,46,25)
    t.trait(15,3,26,16,34,25,37,41,32)
    t.trait(15,5,30,17,37,26,40,43,35)
    [11,33,39].each{|x|t.disque(x,x==11 ? 31 : 36,2,0);t.p(x-1,x==11 ? 30 : 35,6)}
    t.trait(7,6,39,11,37,17,41,25,40,32,42,39,38,44,40)
    t
  end

  # L'aileron fend l'eau vers la gauche, sur l'échine sombre.
  def aileron
    t=Gravure.new(32,24)
    t.forme(0,5,17,11,11,17,2,20,1,20,8,23,15,31,20,31,23,0,23,0,20)
    t.forme(2,7,18,12,12,18,3,19,3,19,9,22,16,30,21,30,23,1,23,2,20)
    t.forme(3,9,17,13,12,18,4,17,10,16,17)
    t.trait(4,10,15,13,11,17,4)
    t.trait(7,2,19,6,17,10,16)
    t.trait(12,22,17,26,19,30,20)
    [[1,21],[4,20],[8,21],[27,21]].each{|x,y|t.r(x,y,3,1,7)}
    t
  end

  # Le bond, gueule ouverte vers la nef : dents claires, gorge rouge.
  def gueule
    t=Gravure.new(48,32)
    t.forme(0,1,9,8,3,18,2,25,5,29,0,33,1,34,9,42,18,46,31,8,31,11,24,3,20,9,15)
    t.forme(2,3,9,9,4,18,3,25,6,30,1,32,2,33,10,41,19,45,31,11,31,14,24,9,18,12,13)
    t.forme(3,5,8,10,5,18,4,25,8,32,12,38,20,28,16,18,10,12,10)
    # Ventre clair, gorge et deux rangées de dents.
    t.forme(4,13,24,20,21,30,22,38,31,13,31)
    t.forme(7,15,26,20,23,27,25,32,31,15,31)
    t.forme(13,5,11,14,11,17,15,14,20,6,20,11,15)
    t.forme(14,9,12,14,12,15,15,13,18,9,18,12,15)
    [4,7,10,13].each{|x|t.trait(7,x,10,x+1,12)}
    [5,8,11].each{|x|t.trait(7,x,20,x+1,18)}
    t.r(17,7,3,3,0)
    t.p(18,8,6)
    [22,25,28].each{|x|t.trait(1,x,12,x+1,17)}
    [[8,29],[2,30],[40,29],[43,27],[5,27]].each{|x,y|t.r(x,y,3,1,7)}
    t
  end

  def orage
    # Masques blancs sur le ciel. Deux embranchements asymétriques.
    eclairs=[[[38,18,75,47,63,45,91,67,84,66,103,103],
               [68,42,49,44,55,50,37,62],[88,73,102,77,104,89,116,94]],
              [[276,18,230,43,243,40,215,68,227,63,192,103],
               [251,32,260,43,255,45,266,61],[222,61,195,66,202,70,176,81]]].map do |branches|
      t=Gravure.new(320,108)
      rng=Random.new(588)
      branches.each_with_index do |points,b|
        points.each_slice(2).each_cons(2) do |(x,y),(u,v)|
          n=[(u-x).abs,(v-y).abs].max/3
          a,bord=x,y
          (1..n).each do |i|
            xx=a+(u-a)*i/n+(i==n ? 0 : rng.rand(-2..2))
            yy=bord+(v-bord)*i/n
            t.fil(x,y,xx,yy,7)
            t.fil(x+1,y,xx+1,yy,7) if b==0 && y<78
            x,y=xx,yy
          end
        end
      end
      motifs=[]
      t.l.each_with_index do |ligne,y|
        ligne.each_slice(16).with_index do |bloc,i|
          bits=bloc.reduce(0){|m,c|m*2+(c<0 ? 0 : 1)}
          motifs.push(160*y+i*8,bits) unless bits.zero?
        end
      end
      (motifs+[65535]).pack('n*')
    end
    File.binwrite('out/foudre.bin',indexe(eclairs))
    FONT['!']||=[4,4,4,4,4,0,4]
    FONT[':']||=[0,4,4,0,4,4,0]
    mots=['PERFECT','REEF','WRECK','BOOST +3','BIG WAVE','BARREL',*(2..6).map{|n|"SURF +#{n}"},'DIVE',
          'SHARK!','SHARK -5','DODGED +3',
          # Conseils des leçons, à partir du numéro 16.
          'RIGHT GO','TAP UP','LEFT BACK','RAM BARREL','LEAP REEFS','DIVE: DOWN',
          'GIANT WAVE','CALM SEA','LEAP SHARK','SHARK PACK','LAND AHEAD','TAP UP NOW','TOO EARLY','TOO LATE','SURGE',
          'HOLD FIRE','RELEASE!','CHARGED','GLIDE!','LET GO!']
    File.open('out/avis.bin','wb') do |f|
      mots.each do |s|
        t=Gravure.new(64,7,0)
        texte(t.l,(65-6*s.size)/2,0,s,1,1)
        f.write(t.l.flatten.each_slice(16).map{|l|l.reduce(0){|m,c|2*m+c}}.pack('n*'))
      end
    end
  end

  def calques
    # Chaque entrée donne le décalage sur la page et l'adresse du motif
    # masqué. Même répertoire pour le sillage et les pièces.
    motifs={}
    compacte=lambda do |groupes,w|
      flux=[]
      groupes.each_with_index do |bloc,i|
        next if bloc[0]==65535
        flux.push(i/w*160+(i%w)*8,motifs[bloc] ||= motifs.size*10)
      end
      (flux+[65535]).pack('n*')
    end
    {'embruns'=>[2,16],'ombre'=>[1,16],'ressac'=>[4,20],'gerbe'=>[3,32]}.each do |nom,(w,h)|
      chemin="out/#{nom}.bin"
      poses=File.binread(chemin).unpack('n*').each_slice(w*h*5).map do |mots|
        compacte.call(mots.each_slice(5),w)
      end
      File.binwrite(chemin,indexe(poses))
    end

    # Les colonnes sont indépendantes pour entrer et sortir du champ.
    # Préparer les seize positions dans un mot du Shifter.
    decale=lambda do |t,dx|
      s=StringIO.new(''.b)
      pose=Toile.new(t.w+16,t.h)
      t.l.each_with_index{|l,y|pose.l[y][dx,t.w]=l}
      pose.export(s,true)
      s.string.unpack('n*').each_slice(5).each_slice(pose.w/16).to_a.transpose
    end
    colonnes=[]
    # Les pièces du large gardent un liseré sombre devant les nuages.
    or_large=Gravure.new(16,8)
    or_large.disque(8,3,3,1)
    or_large.disque(8,3,2,15)
    or_large.disque(8,3,1,6)
    or_large.r(7,1,1,3,7)
    [piece(0),piece(1),piece(2),piece(3),or_large].each do |t|
      16.times do |dx|
        decale.call(t,dx).each{|col|colonnes << compacte.call(col,1)}
      end
    end
    File.binwrite('out/chenal.bin',indexe(colonnes))
    # Les grandes silhouettes ont leur propre banque. Chaque colonne
    # porte son ordonnée initiale, sa hauteur et un mot par ligne.
    roches={}
    blocs=[baril,recif,epave,aileron,gueule].flat_map do |t|
      8.times.flat_map do |phase|
        decale.call(t,phase*2).map do |col|
          a=col.index{|c|c[0]!=65535}
          next [0,0].pack('n*') unless a
          b=col.rindex{|c|c[0]!=65535}
          # Déplacements signés autour du milieu de la banque, voir Roches.
          lignes=col[a..b].map{|c|(roches[c]||=roches.size*10)-32768&65535}
          [a*160,lignes.size,*lignes].pack('n*')
        end
      end
    end
    raise 'Obstacle bank overflow' if roches.size*10>65536
    puts "Obstacles: #{roches.size*10} bytes"
    File.binwrite('out/balises.bin',indexe(blocs))
    File.binwrite('out/roches.bin',roches.keys.flatten.pack('n*'))
    raise "Mask bank overflow #{motifs.size}" if motifs.size*10>32768
    File.binwrite('out/mousse.bin',motifs.keys.flatten.pack('n*'))
    orage
  end
end
