require_relative '../../../../assets/valbrume/nain'
require_relative '../../animations/hybrid/render'

# Le moteur du SDK résout les épaules, les mains et les pieds avant
# chaque dessin. Le prologue et les vignettes partent du même squelette.
module Eira
  POSES=(%w[attente cligne ecoute bracelet]+8.times.map{|i|"coup#{i}"}+
    %w[sourit surprise alerte appel saisie taille noeud pieds bascule1
       bascule2 bascule3 portee0 portee1 portee2 portee3 navire]).freeze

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
end

# Les portraits du récit regardent à droite. Sur le bateau, garder les
# boucles aux bras et aux pieds et le regard dirigé vers le quai.
def compagne(k)
  image=Eira.pose(%w[attente sourit navire].fetch(k))
  t=Toile.new(48,48)
  42.times do |j|
    ligne=image.l[9+j*54/42]
    40.times{|i|t.p(43-i,j+2,ligne[48+(i-20)*54/42])}
  end
  t
end
