require_relative '../../../../assets/valbrume/nain'
require_relative '../../animations/hybrid/render'

# Le moteur du SDK résout les épaules, les mains et les pieds avant
# chaque dessin. Le prologue et les vignettes partent du même squelette.
module Eira
  POSES=(%w[attente inspire cligne invite ecoute bracelet]+8.times.map{|i|"coup#{i}"}+
    %w[sourit surprise recule alerte appel saisie taille noeud pieds bascule1
       bascule2 bascule3 portee0 portee1 portee2 portee3 navire]).freeze

  # À cette distance, deux réductions successives perdaient les yeux.
  # Peindre sur le pont déjà réduit. Les poignets sont alignés sur le
  # point (53,79) utilisé par l’éclat du 68000 dans depart.i.
  PROUE=%w[
    .......000000
    ....000cfacba00
    ..00bcbaacdcfba0
    .0bdb0bccbbabcca0
    .0ba0daabcccbabaa0
    0cb0de6edbaabcbbba0
    0baac8dcbbaac0acba0
    0cbcddcbcdcabc0bba0
    0b000dc0000acb0ac0
    .0a06ed076edb0cfba0
    ..078dd78ddcde0bca0
    .0b0cdcdddcba0bfb0
    .0a0cdcaacdb0acba0
    ..0a0cdafcb0bcdb0
    ...000cddb0bcfb0
    ....00000cc0cba0
    ...078cdddce7bc0
    ..0488ecdcdb8eda0
    .08838bcdb887baa0
    .078778c87888cca0
    .0acbcdcdedcdcbba0
    .0bdbbcbbabbcbcba0
    .0b000cbbcccba0aa0
    ..0cbddeedbdcab00
    ..0adbec66ecbed0
    ...0caaaabacba0
    ...078748878370
    ...078488788370
    ..0788488778770
    ..0788787788870
    ..0bcddbcdddbb0
    ...0ababbccbba0
    ....0bb00bb0.
  ].freeze

  def self.sur_le_pont(t)
    PROUE.each_with_index do |ligne,j|
      ligne.each_char.with_index{|c,i|t.p(44+i,55+j,c.hex) unless c=='.'}
    end
  end

  def self.planche
    @planche ||= begin
      cadres=POSES.map{Toile.new(96,72)}
      Hybrid.render('eira',cadres,POSES)
      POSES.zip(cadres).to_h
    end
  end

  def self.pose(nom)
    planche.fetch(nom)
  end

  def self.articulations(nom)
    pose(nom).instance_variable_get(:@hybrid_points)
  end

  # Contrôles sur l'hôte avant le découpage en listes de masques ST.
  # Les pieds restent au sol pendant tout le signal, même en inspirant.
  def self.verifie
    planche.each do |nom,image|
      j=articulations(nom)
      bords=image.l.first+image.l.last+image.l.flat_map{|l|[l.first,l.last]}
      raise "Clipped Eira sprite #{nom}" unless bords.all?(&:negative?)
      [%w[shoulder elbow hand],%w[backShoulder backElbow backHand],
       %w[hip knee foot],%w[backHip backKnee backFoot]].each do |membre|
        segments=membre.map{|cle|j.fetch(cle)}.each_cons(2).map do |a,b|
          Math.sqrt(%w[x y z].sum{|axe|(a.fetch(axe)-b.fetch(axe))**2})
        end
        cible=membre.last.downcase.end_with?('foot') ? [12.5,12] : [10.5,11]
        raise "Stretched limb #{nom} #{membre.first}" unless segments.zip(cible).all?{|u,v|(u-v).abs<0.001}
      end
      # De face, en miroir et pendant le portage, les deux iris restent
      # visibles entre deux blancs. Exclure les clignements volontaires.
      if %w[surprise recule alerte appel saisie taille noeud pieds bascule1 bascule3 portee0 portee1 portee3].include?(nom)
        x,y=j.fetch('head').values_at('x','y').map(&:round)
        yeux=image.l[y..y+6].sum{|ligne|ligne[x-9,19].each_cons(3).count([6,7,6])}
        raise "Unreadable eyes #{nom}" unless yeux==2
      end
      next if nom.start_with?('bascule','portee')
      raise "Sliding Eira stance #{nom}" unless image.l.rindex{|l|l.any?{|c|c>=0}}==62
    end
    # Un seul contact par boucle, donc trois éclats distincts au moulin.
    contacts=8.times.select do |k|
      a,b=articulations("coup#{k}").values_at('poignet','bracelet')
      Math.hypot(a['x']-b['x'],a['y']-b['y'])<=3
    end
    raise 'Ambiguous bracelet contact' unless contacts==[0]
  end
end

# Les vignettes du récit regardent à droite. Préserver la couronne et
# les bottes dans les 44 lignes utiles du médaillon.
def compagne(k)
  image=Eira.pose(%w[attente sourit navire].fetch(k))
  t=Toile.new(48,48)
  44.times do |j|
    ligne=image.l[2+(j*60+22)/44]
    32.times{|i|t.p(39-i,j+2,ligne[48+((i-16)*60+22)/44])}
  end
  t
end
