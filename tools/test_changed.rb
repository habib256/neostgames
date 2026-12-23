require_relative 'changed'

{
  [] => [],
  %w[README.md docs/guide.md] => [],
  %w[games/etincelle/vol.s] => %w[test-etincelle test-demos],
  %w[demos/vibedemo/vibe.s games/etincelle/vol.s] => %w[test-demos test-etincelle],
  %w[games/valbrume2/flottaison.i] => %w[test-valbrume-ii],
  %w[games/valbrume/mouvements/poses.rb] => %w[test-valbrume test-valbrume-ii],
  %w[games/valbrume/salle/banques.rb] => %w[test-valbrume test-valbrume-ii],
  %w[games/valbrume/animations/edits.json] => %w[test-valbrume test-valbrume-ii],
  %w[games/valbrume/raid/asm/combat.i] => %w[test-valbrume],
  %w[games/valbrume/salle/salle.s] => %w[test-valbrume test-valbrume-disk],
  %w[games/valbrume/raid/disquette.rb] => %w[test-valbrume test-valbrume-disk],
  %w[games/valbrume/raid/generators/compagne.rb] => %w[test-valbrume test-valbrume-ii test-valbrume-disk],
  %w[sdk/tools/pack.rb games/valbrume/raid/assemble.sh] => %w[test test-valbrume-disk],
  %w[assets/valbrume/ballade.rb] => %w[test-demos test-valbrume],
  %w[games/etincelle/vol.s sdk/Makefile] => %w[test]
}.each do |paths, expected|
  [false, true].each do |long|
    actual = affected_targets(paths, long: long)
    wanted = long && !expected.empty? ? %w[test-long] : expected
    raise "#{paths.inspect}: expected #{wanted}, got #{actual}" unless actual == wanted
  end
end
puts 'Changed file selection OK'
