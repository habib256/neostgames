# Les dépendances aux banques graphiques restent dans la production.
require_relative '../../../sdk/tools/pack68/bench'
require_relative 'banques'
Dir.chdir(File.expand_path('..',__dir__)) do
  %w[SHOW VIBE SPARK NEON VALBRUME FORGES GIVRE].each do |name|
    filter=predictions(name,File.binread("out/#{name}.PRG"))
    Pack68.compare(name,filter.encoder)
  end
end
