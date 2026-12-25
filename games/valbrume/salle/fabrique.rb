require_relative '../../../sdk/tools/build_cache'
Dir.chdir(File.expand_path('..',__dir__))

sources=%w[salle/*.rb mouvements/*.rb animations/**/*.{js,json,rb}
           ../../assets/valbrume/{nain,lettres}.rb
           ../../sdk/tools/{toile,font}.rb ../../sdk/tools/rig/**/*.js]
NgBuildCache.generate('salle',sources:sources,tools:[NgBuildCache.version('node')],
                      options:ENV.slice('ATLAS_ORIGINAL','VALBRUME_FORGE','VALBRUME_I')) do |tmp|
  system(RbConfig.ruby,File.expand_path('salle/genere.rb'),chdir:tmp,exception:true)
end
