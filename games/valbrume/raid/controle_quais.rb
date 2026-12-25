require_relative 'controle_attente'

# Refaire la composition en pixels sur l'hôte, indépendamment des
# décalages et du cache des pages du 68000. nil représente un trou.
module ControleQuais
  module_function

  def decode(data,masque=false)
    data.unpack('n*').each_slice(masque ? 5 : 4).flat_map do |plans|
      trou=masque ? plans.shift : 0
      15.downto(0).map do |b|
        c=4.times.sum{|p|plans[p][b]<<p}
        raise 'Color outside mask' if trou[b]==1 && c!=0
        c if trou[b]==0
      end
    end
  end

  # Retrouver la phase en recomposant les rangs visibles, sans lire
  # la caméra émulée. Tester aussi le raccord qui repasse de 255 à 0.
  def phase(image,plage,y,lignes,fond,pas=1)
    d=(0...256).step(pas).find do |d|
      lignes.each_with_index.all? do |l,j|
        plage.all? do |x|
          c=l[(x+d)%256] || fond.fetch(j*320+x)
          c==image[(y+j)*320+x]
        end
      end
    end
    raise "Broken harbor mask at row #{y}" unless d
    d
  end

  def demo(rgb)
    quai=File.binread('out/quais.dat').scan(/.{160}/mn)
    fixe=quai.take(70).join+quai[70,20].map{|l|l*2}.join+quai[90,12].join
    pixels=rgb.scan(/.../mn)
    palette=check_picture(pixels[16*320,122*320],fixe,'harbor panorama')
    image=pixels.map(&palette.invert)
    data=File.binread('out/quai.plans')
    clapot=(decode(data[0,1020],true)+decode(data[1020,3264])).each_slice(272).to_a
    cordes=(decode(data[4284,1360],true)+decode(data[5644,2176])).each_slice(272).to_a
    # À gauche de Bram. La dernière ligne est recouverte par le sol.
    eau=phase(image,0...64,138,clapot.take(22),decode(quai.last(6).join))
    bas=clapot.last(8).flat_map{|l|320.times.map{|x|l[(x+eau)%256]}}
    bois=phase(image,0...64,160,cordes.take(23),bas)
    raise 'Wrong harbor parallax' unless bois/2==eau%128
    [eau,bois]
  end

  def flotte(data=File.binread('out/flotte.dat'))
    barques=decode(data[0,4096])
    data[4096,512].unpack1('B*').each_char.with_index{|m,i|barques[i]=nil if m=='1'}
    [barques.each_slice(256).to_a,decode(data[4608,3840]).each_slice(320).to_a]
  end

  # Le ST de la sonde envoie 0x22 par niveau de DAC. Partir de la
  # palette du jeu car certaines teintes n'apparaissent que sur les
  # haubans ou sur le bateau, jamais dans le ciel.
  def teintes(n,voile=false)
    couleurs=File.binread('out/route.pal',32).unpack('n*')
    couleurs[3,3]=File.binread('out/marees.pal',6,n*6).unpack('n*')
    couleurs[9]=voile ? 0x362 : 0x353
    rgb=->(v){[8,4,0].map{|s|((v>>s)&7)*34}.pack('C*')}
    teintes=couleurs.take(15).each_with_index.to_h{|v,i|[rgb.call(v),i]}
    # L'encre des lanternes scintille avant d'être réservée à la voile.
    (voile ? [0x247] : [0x742,0x752,0x763,0x732]).each{|v|teintes[rgb.call(v)]=15}
    teintes
  end

  def quartier(rgb,nom,n)
    data=File.binread("out/port/#{nom}.dat")
    image=rgb.scan(/.../mn).map(&teintes(n))
    ciel=decode(data[0,10880])
    bateaux,fond=flotte(data[10880,8448])
    raise "Wrong #{nom} skyline" unless image[16*320,76*320]==ciel+fond.take(8).flatten
    phase(image,0...320,92,bateaux,fond.drop(8).flatten,2)
  end

  def rade(rgb,loin=false,phare=nil)
    pixels=rgb.scan(/.../mn)
    # Sous le HUD et au-dessus de la grande voile. Le ciel ne contient
    # ni la couleur des gobelins ni celle du pavillon sur le ST de la sonde.
    if phare
      image=pixels.map(&teintes(5,true))
      barques,fond=flotte(phare[10880,8448])
    else
      palette=check_picture(pixels[32*320,34*320],File.binread('out/port.ciel',34*160,16*160),'harbor sky')
      palette[9]="\x66\xcc\x44".b
      palette[15]=loin ? "\xee\x22\x44".b : "\x44\x88\xee".b
      image=pixels.map(&palette.invert)
      barques,fond=flotte
    end
    # La proue entre à x>=54. Écarter les combattants et les deux
    # grands bateaux pour vérifier jusqu'aux pixels entre les haubans.
    d=phase(image,0...48,92,barques,fond.drop(8).flatten,2)
    [d,image,barques,fond]
  end

  # Lire la phase zéro du bloc de la disquette. Le début du second
  # lot est aligné sur un secteur, même quand le premier est incomplet.
  def bloc_quai(indice)
    banque=File.binread('out/PORT.PAK')
    raise 'Wrong harbor bank' unless banque.start_with?('VBPC')
    tailles=banque[4,14*8].unpack('N*').each_slice(2).map(&:first)
    lot=banque[116,4].unpack1('N')
    debut=tailles.take(indice).sum
    debut+=(-lot)%512 if debut>=lot
    bloc=RaidPack.verifie(banque[512+debut,tailles[indice]])
    case indice
    when 0..4,12 then plans(bloc)
    when 5 then cumul(entrelace(bloc,4))
    when 6 then motifs(bloc[0...-14960],true)+entrelace(bloc[-14960..],2)
    when 7 then bloc[0,480]+plans(bloc[480..])
    when 8
      reste=cumul(entrelace(bloc,4))
      reste[0,80]+File.binread('out/chute.dat',5228,40)+reste[80..]
    when 9 then File.binread('out/chute.simple',6500)+motifs(bloc,false)
    when 10,11 then entrelace(bloc,2)
    else bloc
    end
  end

  def entrelace(bloc,pas)
    bloc.bytes.each_slice(bloc.size/pas).to_a.transpose.flatten.pack('C*')
  end

  def cumul(bloc)
    mots=bloc.unpack('n*')
    (2...mots.size).each{|i|mots[i]=(mots[i]+mots[i-2]) & 65535}
    mots.pack('n*')
  end

  def motifs(bloc,colonnes)
    n=bloc.size/5
    masques=bloc[0,n]
    masques=entrelace(masques,2) if colonnes
    couleurs=plans(bloc[n..])
    (n/2).times.map{|i|masques[2*i,2]+couleurs[8*i,8]}.join
  end

  def plans(bloc)
    bloc.bytes.each_slice(8).flat_map do |ligne|
      4.times.map{|p|ligne.reduce(0){|v,c|(v<<2)|(c[p+4]<<1)|c[p]}}
    end.pack('n*')
  end

  def coque(loin)
    loin ? bloc_quai(10) : bloc_quai(6)[-14960,14960]
  end

  def silhouette(bateau)
    pos=0
    104.times.map do
      x,n=bateau[pos,2].unpack('CC')
      pos+=2
      next [] if n==255
      longueur=10*(n+1)
      ligne=Array.new(x*2)+decode(bateau[pos,longueur],true)
      pos+=longueur
      ligne
    end
  end

  def superpose(fond,motif,x,y)
    motif.each_with_index do |ligne,j|
      ligne.each_with_index do |c,i|
        break if x+i>=320
        fond[y+j][x+i]=c if c
      end
    end
  end

  # La phase des mâts donne une fenêtre de seize tops. La toute dernière
  # vague, sous le quai, donne le top exact sans lire la mémoire du jeu.
  # Refaire ensuite les 64 000 pixels, y compris les trous entre les
  # cordages et le bord gauche où une proue mal coupée peut réapparaître.
  def navire(rgb,loin)
    phare=File.binread('out/port/beacon.dat') unless loin
    d,image,barques,fond=rade(rgb,loin,phare)
    eau=loin ? File.binread('out/port/pont.dat') : phare[22656,3312]
    mer=decode(eau).each_slice(144).map{|l|l.take(128)}
    t=(8*d...8*d+16).find{|n|mer.last.rotate(2*n)==image.last(320).take(128)}
    raise 'Broken foreground waves' unless t

    bateau=coque(loin)
    ciel=loin ? File.binread('out/port.ciel') : phare[0,10880]
    base=decode(bateau[-2560,2560]+ciel).each_slice(320).to_a
    base+=fond.take(8)
    base+=barques.each_with_index.map{|l,j|320.times.map{|i|l[(i+d)%256]||fond[j+8][i]}}
    base+=mer.take(30).map{|l|(l.rotate(t)*3).take(320)}
    base+=mer.map{|l|(l.rotate(2*t)*3).take(320)}
    x=(t<64 ? t*t/128+54 : t+22)&~1
    y=(loin ? 36 : 72)+[0,0,1,1,2,1,1,0,0,-1,-1,-2,-2,-1,-1,0][t/8%16]
    superpose(base,silhouette(bateau),x,y)
    if loin && (48..121).cover?(t) && (t-48)%32<10
      pos=4608+((t-48)%32<4 ? 0 : 2560)
      superpose(base,decode(bateau[pos,320],true).each_slice(32),x+48,y+71)
    end
    hauteur=loin ? 56 : 40
    superpose(base,decode(bateau[10400,hauteur*50],true).each_slice(80),0,194-hauteur)
    rendu=base.flatten
    erreur=rendu.each_index.find{|i|rendu[i]!=image[i]}
    raise "Corrupted harbor at #{erreur%320},#{erreur/320} (tick #{t})" if erreur
    t
  end
end
