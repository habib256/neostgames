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

  def flotte
    data=File.binread('out/flotte.dat')
    barques=decode(data[0,4096])
    data[4096,512].unpack1('B*').each_char.with_index{|m,i|barques[i]=nil if m=='1'}
    [barques.each_slice(256).to_a,decode(data[4608,3840]).each_slice(320).to_a]
  end

  def rade(rgb,loin=false)
    pixels=rgb.scan(/.../mn)
    # Sous le HUD et au-dessus de la grande voile. Le ciel ne contient
    # ni la couleur des gobelins ni celle du pavillon sur le ST de la sonde.
    palette=check_picture(pixels[32*320,34*320],File.binread('out/port.ciel',34*160,16*160),'harbor sky')
    palette[9]="\x66\xcc\x44".b
    palette[15]=loin ? "\xee\x22\x44".b : "\x44\x88\xee".b
    image=pixels.map(&palette.invert)
    barques,fond=flotte
    # La proue entre à x>=54. Écarter les combattants et les deux
    # grands bateaux pour vérifier jusqu'aux pixels entre les haubans.
    d=phase(image,0...48,92,barques,fond.drop(8).flatten,2)
    [d,image,barques,fond]
  end

  # Lire la phase zéro du bloc de la disquette. Le début du second
  # lot est aligné sur un secteur, même quand le premier est incomplet.
  def coque(loin)
    banque=File.binread('out/PORT.PAK')
    raise 'Wrong harbor bank' unless banque.start_with?('VBP9')
    indice=loin ? 10 : 6
    tailles=banque[4,13*8].unpack('N*').each_slice(2).map(&:first)
    lot=banque[116,4].unpack1('N')
    debut=tailles.take(indice).sum
    debut+=(-lot)%512 if debut>=lot
    bloc=RaidPack.verifie(banque[512+debut,tailles[indice]])
    loin ? bloc : bloc[-14960,14960]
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
    d,image,barques,fond=rade(rgb,loin)
    mer=decode(File.binread('out/port/pont.dat')).each_slice(144).map{|l|l.take(128)}
    t=(8*d...8*d+16).find{|n|mer.last.rotate(2*n)==image.last(320).take(128)}
    raise 'Broken foreground waves' unless t

    bateau=coque(loin)
    base=decode(bateau[-2560,2560]+File.binread('out/port.ciel')).each_slice(320).to_a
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
