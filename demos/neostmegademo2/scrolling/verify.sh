#!/bin/sh
# Une seule session par modèle, avec quatre allers-retours sur une copie.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Test captures and logs in $work"
cp out/Scrolling.st "$work/Scrolling.st"

controle() {
    model=$1
    rom=$2
    prefix="$work/$model"
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$model" --mem 1m \
        --disk "$work/Scrolling.st" --disk-ro --frames 12500 --shot-every 500 "$prefix" \
        --scancode-at 1350 48 --scancode-at 1500 1c --scancode-at 3650 39 \
        --scancode-at 4600 02 --scancode-at 6150 39 \
        --scancode-at 7100 03 --scancode-at 9150 39 \
        --scancode-at 10100 04 --scancode-at 12100 39 \
        >"$prefix.log" 2>&1

    # Les signatures emploient trois encres fixes par tableau et excluent
    # les couleurs animées. L'image de chargement ne peut donc pas valider le test.
    ruby - "$prefix" <<'RUBY'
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
  img = File.binread(f)
  raise "Unexpected image format in #{f}" unless img.start_with?("P6\n416 285\n255\n")
  pixels = Hash.new(0)
  200.times do |y|
    img.byteslice(15+((38+y)*416+48)*3,960).bytes.each_slice(3) { |p| pixels[p] += 1 }
  end
  couleurs.fetch(scene).each do |code|
    rgb = code.chars.map { |c| 34*c.to_i }
    raise "Missing #{scene} color #{code} in #{f}" if pixels[rgb] < 10
  end
  puts "#{File.basename(ARGV.first)} frame #{n} #{scene} OK"
end
RUBY
}

controle st 104 &
st=$!
controle ste 162 &
ste=$!
status=0
wait "$st" || status=1
wait "$ste" || status=1
exit "$status"
