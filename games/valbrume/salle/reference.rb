# Les comparaisons de captures doivent suivre les dessins actifs et les
# éventuelles retouches, sans réécrire les banques en cours de test.
require_relative '../animations/apply'
def references_nain(groupes)
  # Sans le générateur des banques, les gestes hors Forge doivent eux
  # aussi passer par le rendu hybride avant la comparaison.
  if ENV['VALBRUME_FORGE']!='0' && ENV['ATLAS_ORIGINAL']!='1'
    forge=ValbrumeEdits.forge_project.fetch('clips').map{|clip|clip.fetch('action')}
    autres=groupes.reject{|nom,_|forge.include?(nom)}
    groupes=groupes.merge(Hybrid.dwarf(autres)) unless autres.empty?
  end
  groupes.map do |nom,poses|
    poses.map.with_index do |t,k|
      pixels=ValbrumeEdits.pixels(nom,k)
      pixels ? Toile.new(64,48).tap{|image|image.l.replace(pixels)} : t
    end
  end
end
def reference_nain(nom,poses)
  references_nain(nom=>poses).first
end
