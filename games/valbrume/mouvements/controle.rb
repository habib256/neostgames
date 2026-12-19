# Une rangée par mouvement, seize poses de 64 × 48 chacune.
chemin = ARGV.fetch(0, File.expand_path('../out/nain.ppm', __dir__))
image = File.binread(chemin)
entete = /\AP6\s+1024\s+720\s+255\r?\n/n.match(image)
abort 'Expected P6 1024 x 720, max value 255' unless entete
pixels = image.byteslice(entete.end(0)..)
abort 'Unexpected pixel data size' unless pixels.bytesize == 1024 * 720 * 3

vide = "\xff\x00\xff".b
fond = vide * 64
%w[strike walk run].each_with_index do |nom, rang|
  poses = []
  envols = 0
  16.times do |i|
    lignes = Array.new(48) do |y|
      pixels.byteslice(((rang * 48 + y) * 1024 + i * 64) * 3, 64 * 3)
    end
    ref = "#{nom} frame #{i}"
    abort "#{ref}: top clipping" unless lignes.first == fond
    abort "#{ref}: side clipping" unless lignes.all? { |l| l.start_with?(vide) && l.end_with?(vide) }
    bas = lignes.rindex { |l| l != fond }
    abort "#{ref}: empty frame" unless bas
    poses << lignes.join
    next if rang.zero?
    abort "#{ref}: below floor at y=#{bas}" if bas > 43
    abort "#{ref}: airborne walk at y=#{bas}" if rang == 1 && bas < 43
    envols += 1 if bas < 43
  end
  nombre = poses.uniq.size
  abort "#{nom}: only #{nombre} distinct poses" if nombre < 12
  abort 'Run needs at least two airborne frames and one ground contact' if rang == 2 && !envols.between?(2, 15)
  puts "#{nom} distinct=#{nombre}/16" + (rang.zero? ? '' : " airborne=#{envols}")
end

# Le point d'appui d'une botte reste au même endroit dans le décor.
require_relative 'poses'
[[Forgeron::MARCHE,2],[Forgeron::COURSE,4]].each do |table,pas|
  appuis=table.each_with_index.map{|(x,h),i|x+pas*i if h==0}.compact
  abort 'Sliding foot' unless appuis.uniq.size==1
end

require_relative 'arene'
TOUS.each_with_index do |poses,r|
  abort "Duplicate frames: #{r}" unless poses.map(&:l).uniq.size==16
  poses.each_with_index do |t,k|
    abort "Clipping: #{r}/#{k}" unless t.l.first.max<0 && t.l.all?{|l|l.first<0 && l.last<0}
    ZONES[r][k].each_value do |x,y,w,h|
      abort "Invalid box: #{r}/#{k}" unless x>=0 && y>=0 && w>0 && h>0 && x+w<=64 && y+h<=48
    end
  end
end
raise 'Edge contact' if contact([0,0,2,2],[2,1,1,1])
raise 'Missed contact' unless contact([0,0,2,2],[1,1,1,1])
[[6,8..11],[17,7..10]].each do |r,actives|
  raise 'Active frames' unless (0..15).select{|k|ZONES[r][k][:attack]}==actives.to_a
end
puts '336 poses and collision checks OK'
