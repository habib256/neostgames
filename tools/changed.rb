# Inclure les modifications locales et les nouveaux fichiers.
require 'open3'
def git(*args)
  data,status=Open3.capture2('git',*args)
  abort 'Invalid Git revision' unless status.success?
  data.split("\0")
end

# Megademo II embarque aussi Étincelle.
def affected_targets(paths, long: false)
  targets=paths.flat_map do |path|
    case path
    when %r{^games/valbrume2/} then 'test-valbrume-ii'
    when %r{^games/valbrume3/} then 'test-valbrume-iii'
    when %r{^games/valbrume/(raid/generators/(compagne|marins)\.rb$|mouvements/[^/]+\.rb$|animations/|salle/(poses|bond|coups|puissance|foulee|reprise|garde_nain|assaut|braise|exercices)\.rb$)}
      %w[test-valbrume test-valbrume-ii]
    when %r{^games/valbrume/} then 'test-valbrume'
    when %r{^games/etincelle/} then %w[test-etincelle test-demos]
    when %r{^demos/} then 'test-demos'
    when 'assets/valbrume/lettres.rb' then %w[test-demos test-valbrume test-valbrume-ii test-valbrume-iii]
    when 'assets/valbrume/nain.rb' then %w[test-demos test-valbrume test-valbrume-ii]
    when %r{^assets/valbrume/} then %w[test-demos test-valbrume]
    # La descente utilise ces fichiers directement, sans passer par neost.i.
    when %r{^sdk/asm/common/(ikbd|ym|pal|systeme|pack|pack_move|interleave)\.i$},
         %r{^sdk/tools/(toile\.rb|build_cache\.rb|font\.rb|pack\.rb|optimal\.c|prediction\.rb|prg\.rb|headless\.rb|disque\.sh|rig/.*\.js)$}
      %w[test test-valbrume-iii]
    when %r{^docs/}, /\.md$/ then []
    else 'test'
    end
  end.uniq
  # Le prototype a sa propre suite, hors de test et test-long.
  descente=targets.delete('test-valbrume-iii')
  targets=['test'] if targets.include?('test')
  # Le test court lance le PRG brut. Tester aussi le démarrage pour les
  # modifications du conditionnement de la disquette et du prologue.
  disk_files = %w[
    games/valbrume/salle/salle.s games/valbrume/raid/asm/donnees.i
    games/valbrume/raid/asm/prologue.i games/valbrume/raid/build.sh
    games/valbrume/raid/disquette.rb games/valbrume/raid/assemble.sh
    games/valbrume/raid/banques.sh games/valbrume/raid/generators/banques.rb
    games/valbrume/raid/generators/champs.rb games/valbrume/raid/asm/legende.i
    games/valbrume/raid/generators/recit.rb games/valbrume/raid/generators/bandeau.rb
    games/valbrume/raid/generators/renverse.rb
    games/valbrume/raid/generators/compagne.rb games/valbrume/raid/generators/vallee.rb
    games/valbrume/raid/generators/prologue.rb sdk/tools/disque.sh
    sdk/tools/pack.rb sdk/tools/pack.s sdk/tools/prg.rb
  ]
  targets << 'test-valbrume-disk' unless (paths & disk_files).empty?
  targets=['test-long'] if !targets.empty? && long
  targets << descente if descente
  targets
end

return unless __FILE__ == $PROGRAM_NAME
base=ENV.fetch('BASE','HEAD')
paths=git('diff','--name-only','--no-renames','-z',base,'--')+
      git('ls-files','--others','--exclude-standard','-z')
targets=affected_targets(paths, long: ENV['LONG']=='1')
if targets.empty?
  puts 'No affected build targets'
else
  exec('make',*targets)
end
