#!/bin/sh
# Une seule session par modèle, avec quatre allers-retours sur une copie.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Test captures and logs in $work"

controle() {
    model=$1
    prefix="$work/$model"
    ruby ../../sdk/tools/headless.rb "$model" disk out/Scrolling.st \
        --frames 12500 --shot-every 500 "$prefix" \
        --scancode-at 1350 48 --scancode-at 1500 1c --scancode-at 3650 39 \
        --scancode-at 4600 02 --scancode-at 6150 39 \
        --scancode-at 7100 03 --scancode-at 9150 39 \
        --scancode-at 10100 04 --scancode-at 12100 39 \
        >"$prefix.log" 2>&1

    # Les signatures emploient trois encres fixes par tableau et excluent
    # les couleurs animées. L'image de chargement ne peut donc pas valider le test.
    ruby - "$prefix" <<'RUBY'
require_relative '../../sdk/tools/headless'
couleurs = {
  menu: %w[027 057 077],
  givre: %w[346 677 756],
  neon: %w[046 277 367],
  valbrume: %w[546 133 354],
  forges: %w[210 421 632]
}
parcours = {1000=>:menu, 3500=>:givre, 4500=>:menu,
            6000=>:neon, 7000=>:menu, 9000=>:valbrume, 10000=>:menu,
            12000=>:forges, 12500=>:menu}
parcours.each do |n,scene|
  f = format('%s%05d.ppm', ARGV.first, n)
  img = NgHeadless.region(NgHeadless.screen(f))
  pixels = img.bytes.each_slice(3).tally
  couleurs.fetch(scene).each do |code|
    rgb = code.chars.map { |c| 34*c.to_i }
    raise "Missing #{scene} color #{code} in #{f}" if pixels.fetch(rgb,0) < 10
  end
  puts "#{File.basename(ARGV.first)} frame #{n} #{scene} OK"
end
RUBY
}

controle st &
st=$!
controle ste &
ste=$!
status=0
wait "$st" || status=1
wait "$ste" || status=1
exit "$status"
