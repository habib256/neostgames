# Les comparaisons de captures doivent suivre les dessins actifs et les
# éventuelles retouches, sans réécrire les banques en cours de test.
require_relative '../animations/apply'
def reference_nain(nom,poses)
  poses.map.with_index do |t,k|
    pixels=ValbrumeEdits.pixels(nom,k)
    pixels ? Toile.new(64,48).tap{|image|image.l.replace(pixels)} : t
  end
end
