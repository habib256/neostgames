require 'open3'

# Chaque paysage dispose de seize encres ST. Réserver le noir aux acteurs
# et aux plans proches. Les rangs de l'acier, du cuir et de l'or suivent
# ceux de la banque de Bram. Teinter leurs reflets avec la lumière du lieu.
module Paysage
  FJORD=%w[001 112 224 435 644 754 775 777 013 024 035 156 477 301 611 732]
  CRIQUE=%w[000 102 235 447 645 754 776 777 013 045 377 043 472 312 521 732]
  COL=%w[000 102 225 447 745 754 776 777 114 336 567 546 657 313 522 732]
  SALLES=[
    # L'arche, l'épave, les chutes et les os blanchis par le soleil.
    %w[000 102 235 457 656 764 776 777 113 045 367 142 462 312 521 732],
    %w[000 102 224 436 644 753 775 777 113 335 557 534 755 312 522 743],
    %w[000 102 235 457 554 763 776 777 123 346 577 142 462 312 521 732],
    %w[000 102 225 447 645 754 776 777 114 335 657 535 744 312 522 743],
    # Les moulins, l'orage, le phare, les aurores et la porte du col.
    %w[000 102 236 447 645 754 776 777 114 336 567 242 562 312 521 732],
    %w[000 102 225 447 645 764 776 777 114 335 667 546 557 313 521 733],
    %w[000 102 225 346 645 764 776 777 113 335 567 024 056 412 633 732],
    %w[000 102 225 447 645 764 776 777 114 045 477 065 374 313 522 732],
    %w[000 102 335 447 655 754 776 777 224 546 667 535 745 313 522 732],
    # Puits, cristaux, treuil, ville engloutie, rois de pierre.
    %w[000 102 224 436 635 754 776 777 213 323 567 423 744 312 522 732],
    %w[000 102 125 347 545 763 776 777 114 046 477 036 167 313 521 732],
    %w[000 102 224 446 634 754 776 777 213 324 567 423 733 312 522 732],
    %w[000 102 135 347 456 764 776 777 114 245 577 054 376 312 521 732],
    %w[000 102 325 547 655 764 776 777 213 435 667 546 756 313 522 732],
    # Lave, champignons, forge, chambre du dragon et trône.
    %w[000 102 224 446 635 754 776 777 213 434 567 611 721 312 511 742],
    %w[000 102 135 347 736 763 776 777 014 046 377 415 626 312 521 732],
    %w[000 102 324 546 644 754 776 777 213 435 567 533 765 312 522 742],
    %w[000 102 235 457 656 764 776 777 114 046 477 025 346 313 522 732],
    %w[000 102 325 546 645 754 776 777 213 435 567 413 625 312 522 732]
  ]

  # Isoler chaque cadre AVANT le filtre de réduction. Les panneaux de la
  # planche ne sont pas tous d'une largeur ou hauteur entière identique.
  def self.source(nom,colonnes=1,rangees=1,haut=173)
    fichier="art/#{nom}.png"
    w,h=IO.popen(['magick','identify','-format','%w %h',fichier], &:read).split.map(&:to_i)
    (colonnes*rangees).times.map do |k|
      j,i=k.divmod(colonnes)
      marge=colonnes>1 ? 2 : 0
      x=(w*i).fdiv(colonnes).round+marge
      y=(h*j).fdiv(rangees).round+marge
      dx=(w*(i+1)).fdiv(colonnes).round-marge-x
      dy=(h*(j+1)).fdiv(rangees).round-marge-y
      flux,err,ok=Open3.capture3('magick',fichier,'-crop',"#{dx}x#{dy}+#{x}+#{y}",'+repage',
        '-filter','Lanczos','-resize',"320x#{haut}!",'-unsharp','0x0.72+0.52+0.024',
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
end
