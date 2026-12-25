# Reconstruire les banques indépendamment des programmes 68000. Un changement
# de contenu, même à date inchangée, invalide les entrées comme les sorties.
require_relative '../../sdk/tools/build_cache'
Dir.chdir(__dir__)
# Le compilateur des décors sera aussi appelé depuis un dossier temporaire.
ENV['HOSTCC']=File.expand_path(ENV['HOSTCC']) if ENV['HOSTCC']&.include?('/')

ACTEURS=%w[../../assets/valbrume/*.rb ../../sdk/tools/{toile,font}.rb ../../sdk/tools/rig/**/*.js
           ../valbrume/animations/**/*.{json,js,rb} ../valbrume/mouvements/*.rb]
DECORS=%w[archers art campagne chenal crabes crique enigmes etapes gardiens nef paysage plage retour tempete]
SOURCES={
  'mer'=>ACTEURS+DECORS.map{|s|"#{s}.rb"}+
    %w[art/**/*.png ../valbrume/raid/generators/*.rb ../../sdk/tools/dense.{c,rb}],
  'bram'=>ACTEURS+%w[bram.rb echelle.js ../valbrume/salle/{poses,bond,coups,puissance,foulee,reprise,garde_nain,assaut,braise,exercices}.rb ../valbrume/raid/generators/*.rb],
  'tour'=>ACTEURS+%w[montee/{genere,tour,dalles,neige}.rb montee/art/**/*.png
                     encres.rb paysage.rb ../valbrume/raid/generators/compagne.rb]
}

ARGV.each do |lot|
  script={'mer'=>'art.rb','bram'=>'bram.rb','tour'=>'montee/genere.rb'}.fetch(lot)
  racine=File.dirname(script)
  outils=[NgBuildCache.version('node')]
  outils<<NgBuildCache.version('magick','-version') unless lot=='bram'
  outils<<NgBuildCache.version(ENV.fetch('HOSTCC','cc')) if lot=='mer'
  options=ENV.slice('ATLAS_ORIGINAL','VALBRUME_FORGE','VALBRUME_I','HOSTCC')
  options['NEIGE']=ENV['NEIGE'] if lot=='tour'
  NgBuildCache.generate(lot,out:File.join(racine,'out'),sources:['fabrique.rb',*SOURCES.fetch(lot)],
                        tools:outils,options:options) do |tmp|
    File.symlink(File.expand_path("#{racine}/art"),"#{tmp}/art")
    args=lot=='tour' ? [tmp] : []
    system(RbConfig.ruby,File.expand_path(script),*args,chdir:tmp,exception:true)
  end
end
