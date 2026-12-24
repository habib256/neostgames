require 'open3'

# Chaque paysage dispose de seize encres ST. Réserver le noir aux acteurs
# et aux plans proches. Les rangs de l'acier, du cuir et de l'or suivent
# ceux de la banque de Bram. Teinter leurs reflets avec la lumière du lieu.
module Paysage
  # Peintures en pleine image, déjà nettes : accentuer deux fois moins.
  PEINTES=%w[fjord crique col large]
  FJORD=%w[001 102 224 435 634 754 775 777 013 024 035 156 477 301 611 732]
  CRIQUE=%w[000 102 125 446 645 754 776 777 122 155 477 142 462 312 521 732]
  COL=%w[000 102 225 447 745 754 776 777 114 336 567 546 657 313 522 732]
  SALLES=[
    # L'arche, l'épave, les chutes et les os blanchis par le soleil.
    %w[000 102 233 335 656 764 776 777 122 145 466 441 546 312 521 732],
    %w[000 102 124 335 632 753 775 777 212 732 466 433 742 312 522 743],
    %w[000 102 234 446 045 763 776 777 122 231 567 356 452 312 521 732],
    %w[000 102 324 435 425 754 776 777 214 634 656 125 733 312 522 743],
    # Les moulins, l'orage, le phare, les aurores et la porte du col.
    %w[000 102 333 435 145 754 776 777 123 446 656 551 765 312 521 732],
    %w[000 102 224 436 644 764 776 777 113 325 657 124 547 313 521 733],
    %w[000 102 224 335 742 764 776 777 113 532 656 323 446 412 633 732],
    %w[000 102 225 435 124 764 776 777 013 144 476 546 264 313 522 732],
    %w[000 102 224 436 035 754 776 777 113 546 656 434 644 313 522 732],
    # Puits, cristaux, treuil, ville engloutie, rois de pierre.
    %w[000 102 313 525 633 754 776 777 112 212 466 423 742 312 522 732],
    %w[000 102 124 336 376 763 776 777 113 056 576 135 166 313 521 732],
    %w[000 102 323 525 742 754 776 777 112 212 466 622 412 312 522 732],
    %w[000 102 135 346 023 764 776 777 012 034 476 154 364 312 521 732],
    %w[000 102 214 535 324 764 776 777 113 644 656 435 546 313 522 732],
    # Lave, champignons, forge, chambre du dragon et trône.
    %w[000 102 313 525 751 754 776 777 212 740 466 611 720 312 511 742],
    %w[000 102 324 436 024 763 776 777 013 155 656 624 035 312 521 732],
    %w[000 102 323 435 762 754 776 777 112 631 466 212 774 312 522 742],
    %w[000 102 135 446 156 764 776 777 013 235 656 024 267 313 522 732],
    %w[000 102 324 535 642 754 776 777 213 752 666 301 532 312 522 732]
  ]

  # Isoler chaque cadre AVANT le filtre de réduction. Les panneaux de la
  # planche ne sont pas tous d'une largeur ou hauteur entière identique.
  def self.source(nom,colonnes=1,rangees=1,haut=173)
    fichier="art/#{nom}.png"
    w,h=IO.popen(['magick','identify','-format','%w %h',fichier], &:read).split.map(&:to_i)
    (colonnes*rangees).times.map do |k|
      # Une image propre à la salle remplace sa vignette. Voir art/SALLES.md.
      grande="art/salles/#{nom}-#{k+1}.png"
      if File.exist?(grande)
        flux,err,ok=Open3.capture3('magick',grande,'-filter','Lanczos','-resize',"320x#{haut}^",
          '-gravity','center','-extent',"320x#{haut}",'-unsharp','0x0.72+0.25+0.02',
          '-background','black','-alpha','remove','-depth','8','rgb:-',binmode:true)
        raise err unless ok.success? && flux.bytesize==320*haut*3
        next flux
      end
      j,i=k.divmod(colonnes)
      marge=colonnes>1 ? 2 : 0
      x=(w*i).fdiv(colonnes).round+marge
      y=(h*j).fdiv(rangees).round+marge
      dx=(w*(i+1)).fdiv(colonnes).round-marge-x
      dy=(h*(j+1)).fdiv(rangees).round-marge-y
      flux,err,ok=Open3.capture3('magick',fichier,'-crop',"#{dx}x#{dy}+#{x}+#{y}",'+repage',
        '-filter','Lanczos','-resize',"320x#{haut}!",'-unsharp',PEINTES.include?(nom) ? '0x0.72+0.25+0.02' : '0x0.72+0.52+0.024',
        '-depth','8','rgb:-',binmode:true)
      raise err unless ok.success? && flux.bytesize==320*haut*3
      flux
    end
  end

  def self.reduit(flux,encres,grain=0)
    # La palette du ST fournit huit niveaux par composante. Une petite
    # trame régulière adoucit les aplats du ciel et les reflets dans l'eau.
    indices=encres.each_with_index.filter_map do |s,i|
      [i,*s.chars.map{|c|(c.to_i*255+3)/7}] if i!=0
    end
    cache={}
    trame=[-3,1,3,-1].map{|n|n*grain}
    flux.bytes.each_slice(3).with_index.map do |(r,g,b),i|
      d=trame[(i&1)+((i/320)&1)*2]
      r+=d
      g+=d
      b+=d
      cle=(r+32)*1048576+(g+32)*1024+b
      cache[cle] ||= indices.min_by do |_,u,v,z|
        a=r-u
        c=g-v
        e=b-z
        3*a*a+5*c*c+2*e*e+(a+2*c+e)**2/4
      end.first
    end.each_slice(320).to_a
  end

  # Un damier d'un pixel fond deux encres voisines dans les dégradés
  # doux (ciel, brume, eau). Les arêtes et les détails restent francs.
  # Un contraste de 75 partout ajoutait 23 Ko à la disquette, 50 en ajoute 7.
  CONTRASTE=50
  PENTE=26
  def self.fondu(flux,encres,contraste=CONTRASTE)
    niveaux=encres.map{|s|s.chars.map{|c|c.to_i*255.0/7}}
    ecart=lambda do |p,q|
      r,v,b=p[0]-q[0],p[1]-q[1],p[2]-q[2]
      3*r*r+5*v*v+2*b*b+(r+2*v+b)**2/4
    end
    pixels=flux.bytes.each_slice(3).to_a
    clarte=pixels.map{|r,v,b|(r+2*v+b)/4}
    cache={}
    pixels.each_with_index.map do |p,i|
      y,x=i.divmod(320)
      proche,second=cache[p.map{|c|c>>1}]||=begin
        tri=(1..15).sort_by{|j|ecart.(p,niveaux[j])}
        a=tri[0]
        seul=ecart.(p,niveaux[a])
        voisines=tri[1,5].select{|j|niveaux[a].zip(niveaux[j]).sum{|u,v|(u-v)**2}.between?(1,contraste**2)}
        b=voisines.min_by{|j|ecart.(p,niveaux[a].zip(niveaux[j]).map{|u,v|(u+v)/2})}
        mele=b && ecart.(p,niveaux[a].zip(niveaux[b]).map{|u,v|(u+v)/2})
        [a,b && mele<seul*0.7 ? b : a]
      end
      next proche if proche==second || (x+y).even?
      doux=[[-2,0],[2,0],[0,-2],[0,2]].all? do |dx,dy|
        u,v=x+dx,y+dy
        !u.between?(0,319) || !v.between?(0,pixels.size/320-1) || (clarte[v*320+u]-clarte[i]).abs<=PENTE
      end
      doux ? second : proche
    end.each_slice(320).to_a
  end
end
