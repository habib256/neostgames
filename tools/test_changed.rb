require_relative 'changed'

{
  [] => [],
  %w[README.md docs/guide.md] => [],
  %w[games/etincelle/vol.s] => %w[test-etincelle test-demos],
  %w[demos/vibedemo/vibe.s games/etincelle/vol.s] => %w[test-demos test-etincelle],
  %w[games/valbrume2/flottaison.i] => %w[test-valbrume-ii],
  %w[games/valbrume/mouvements/poses.rb] => %w[test-valbrume test-valbrume-ii],
  %w[games/valbrume/salle/banques.rb] => %w[test-valbrume],
  %w[games/valbrume/salle/poses.rb] => %w[test-valbrume test-valbrume-ii],
  %w[games/valbrume/animations/edits.json] => %w[test-valbrume test-valbrume-ii],
  %w[games/valbrume/raid/asm/combat.i] => %w[test-valbrume],
  %w[games/valbrume/salle/salle.s] => %w[test-valbrume test-valbrume-disk],
  %w[games/valbrume/raid/disquette.rb] => %w[test-valbrume test-valbrume-disk],
  %w[games/valbrume/raid/generators/compagne.rb] => %w[test-valbrume test-valbrume-ii test-valbrume-disk],
  %w[games/valbrume/raid/generators/marins.rb] => %w[test-valbrume test-valbrume-ii],
  %w[sdk/tools/pack.rb games/valbrume/raid/assemble.sh] => %w[test test-valbrume-disk test-valbrume-iii],
  %w[assets/valbrume/lettres.rb] => %w[test-demos test-valbrume test-valbrume-ii test-valbrume-iii],
  %w[assets/valbrume/nain.rb] => %w[test-demos test-valbrume test-valbrume-ii],
  %w[sdk/tools/build_cache.rb] => %w[test test-valbrume-iii],
  %w[sdk/tools/font.rb] => %w[test test-valbrume-iii],
  %w[sdk/tools/toile.rb] => %w[test test-valbrume-iii],
  %w[sdk/asm/common/ikbd.i] => %w[test test-valbrume-iii],
  %w[sdk/tools/headless.rb] => %w[test test-valbrume-iii],
  %w[sdk/tools/prg.rb] => %w[test test-valbrume-disk test-valbrume-iii],
  %w[sdk/tools/rig/engine.js games/valbrume3/test.rb] => %w[test test-valbrume-iii],
  %w[assets/valbrume/ballade.rb] => %w[test-demos test-valbrume],
  %w[games/etincelle/vol.s sdk/Makefile] => %w[test]
}.each do |paths, expected|
  [false, true].each do |long|
    actual = affected_targets(paths, long: long)
    wanted = long && !expected.empty? ? ['test-long',*(expected & ['test-valbrume-iii'])] : expected
    raise "#{paths.inspect}: expected #{wanted}, got #{actual}" unless actual == wanted
  end
end
[false,true].each do |long|
  jeu='games/valbrume3/jeu.i'
  suite=long ? 'test-long' : 'test'
  raise 'Missing descent' unless affected_targets([jeu],long:long)==%w[test-valbrume-iii]
  raise 'Missing descent with SDK' unless affected_targets([jeu,'sdk/asm/common/ikbd.i'],long:long)==[suite,'test-valbrume-iii']
end
puts 'Changed file selection OK'
