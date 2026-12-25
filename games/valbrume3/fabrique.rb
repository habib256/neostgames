require_relative '../../sdk/tools/build_cache'
require_relative 'paysages'
Dir.chdir(__dir__)

lot=ARGV.fetch(0)
lettres=%w[../../assets/valbrume/lettres.rb ../../sdk/tools/font.rb]
sources={
  'pistes'=>%w[encres.rb paysages.rb],
  'fond'=>%w[encres.rb paysages.rb ../../sdk/tools/{pack.rb,optimal.c,toile.rb}]+
          PAYSAGES.map{|nom,*|"art/#{nom}.png"},
  'bandeaux'=>lettres+%w[../../sdk/tools/toile.rb],
  'police'=>lettres,
  'air'=>[],
  'squelette'=>%w[encres.rb bram.js geants.js ../../sdk/tools/rig/**/*.js
                  art/{bram,montures,decor,betes,decor2,avalanche}.png]
}.fetch(lot)
outils=[]
options={}
script="#{lot}.rb"
if lot=='squelette'
  script='squelette.js'
  options=ENV.slice('BRAM')
  outils<<NgBuildCache.version('node')
elsif lot=='fond'
  ENV['HOSTCC']=File.expand_path(ENV['HOSTCC']) if ENV['HOSTCC']&.include?('/')
  options=ENV.slice('HOSTCC')
  outils<<NgBuildCache.version(ENV.fetch('HOSTCC','cc'))
end
images=%w[fond squelette].include?(lot)
outils<<NgBuildCache.version('magick','-version') if images
NgBuildCache.generate(lot,sources:['fabrique.rb',script,*sources],tools:outils,options:options) do |tmp|
  File.symlink(File.expand_path('art'),"#{tmp}/art") if images
  cmd=lot=='squelette' ? ['node',File.expand_path(script),'--build'] : [RbConfig.ruby,File.expand_path(script)]
  cmd<<'--build' if lot=='air'
  system(*cmd,chdir:tmp,exception:true)
end
