# Les listes tiennent dans 64 Kio. Dans le mot haut de chaque adresse,
# ranger la première ligne (6 bits), la première colonne (2), la largeur
# moins deux (2) et la hauteur moins un (6), en groupes de seize pixels.
def empreinte_acteur(adresse,masques,pleins)
  groupes=(masques+pleins).each_slice(2).map(&:first)
  x=groupes.map{|d|d%160/8}
  y=groupes.map{|d|d/160}
  largeur=x.max-x.min+1
  raise 'Invalid sprite offset' unless adresse.between?(0,65535)
  raise 'Invalid sprite bounds' unless x.min.between?(0,3) && x.max<=4 &&
    largeur.between?(2,5) && y.min>=0 && y.max<48
  code=(y.min<<10)|(x.min<<8)|((largeur-2)<<6)|(y.max-y.min)
  (code<<16)|adresse
end
