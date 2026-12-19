# Vérifier les 64 000 pixels actifs sans dépendre de leur stockage en plans.
palette=%w[001 112 123 235 346 457 567 777 212 422 632 743 754 765 776 667].map do |s|
  s.chars.map{|c|34*c.to_i}.pack('C*')
end
lignes=File.binread('examples/scroll/out/panorama.dat').unpack('n*').each_slice(96).map do |mots|
  mots.each_slice(4).map do |plans|
    15.downto(0).map{|i|palette.fetch(4.times.sum{|b|plans[b][i]<<b})}.join
  end.join
end
vues=(0..64).map{|x|lignes.map{|l|l[x*3,960]}.join}
base=ARGV.fetch(0)
positions=Dir.glob(base+'[0-9]*.ppm').sort.map do |path|
  image=File.binread(path)
  raise 'Invalid PAL capture' unless image.start_with?("P6\n416 285\n255\n")
  pixels=200.times.map{|y|image[15+((38+y)*416+48)*3,960]}.join
  vues.index(pixels)
end
machine=ARGV.fetch(1)
raise "Missing or torn frames: #{positions.inspect}" unless positions.size==106 && !positions.include?(nil)
deltas=positions.each_cons(2).map{|a,b|b-a}
if machine=='ste'
  raise 'Invalid STE trajectory' unless deltas.all?{|d|d.abs==1} && positions.max==64
else
  raise 'Invalid ST trajectory' unless deltas.all?{|d|d.between?(0,1)} && positions.uniq.size>=11
end
puts "#{machine} OK: 106 frames, #{positions.uniq.size} distinct positions"
