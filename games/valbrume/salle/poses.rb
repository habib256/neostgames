# Catalogue commun aux épisodes et à l’éditeur, sans écriture de banques.
require_relative 'bond'
require_relative 'coups'
require_relative 'puissance'
require_relative 'foulee'
require_relative 'reprise'

require_relative 'garde_nain'
require_relative 'assaut'
require_relative 'braise'
require_relative 'exercices'
# Rangées 7 à 12 : gestes d'occasion. La seconde moitié des pas est
# intercalée par le lecteur, pour préserver les numéros du catalogue.
ORDRE=[12,1,2,3,6,4,7,9,10,11,13,14,0,8,5]
CYCLES=ORDRE.map{|i|i==3 ? BOND : NAIN[i]}+FOULEE.map{|pas|pas.each_slice(2).map(&:last)}+[REPRISE+PAS_BAS]+COUPS+[LOURD]
CYCLES.concat(GARDE_NAIN+ASSAUT+EXERCICES+[BRAISE])
raise 'Bad cycle length' unless CYCLES.flatten.size==528 && CYCLES.slice(22,20).all?{|c|c.size==8}
FOULEE.each_with_index do |pas,i|
  raise 'Invalid stride' unless pas.map(&:l).uniq.size==32 && pas.each_slice(2).map{|t|t.first.l}==NAIN[i+1].map(&:l)
end
raise 'Guard mismatch' unless REPRISE.last.l==NAIN[12].first.l

require_relative '../animations/apply'
BANQUES_NAIN = ValbrumeEdits.banks(CYCLES,ORDRE)
# Les indices logiques 528 à 559 prolongent directement la boule de feu.
# Les poses répétées ne coûtent qu'un index de lignes.
%w[Idle Hello].each do |nom|
  clip=ValbrumeEdits.forge_project.fetch('clips').find{|c|c['action']==nom}
  BANQUES_NAIN << clip.fetch('frames').map.with_index do |frame,k|
    pixels=ValbrumeEdits.pixels(nom,k) || ValbrumeEdits.decode(frame)
    Toile.new(64,48).tap{|t|t.l.replace(pixels)}
  end
end
