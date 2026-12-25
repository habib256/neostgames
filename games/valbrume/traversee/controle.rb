require_relative '../../../sdk/tools/headless'
require_relative '../salle/bond'
require_relative '../salle/position'
require_relative '../salle/reference'
garde=reference_nain('Guard',NAIN[12])
bond=reference_nain('Battle jump',BOND)
palette=File.binread('out/route.pal').unpack('n*').map{|c|'%03x'%c}.map{|s|s.chars.map{|c|34*c.to_i}.pack('C*')}
encres=[0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14].map{|i|palette[i]}
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  images=490.times.map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',ARGV.fetch(0),m,debut+n))
    NgHeadless.region(b)
  end
  raise 'Guard missing' unless garde.any?{|t|position(images[0],t,encres)==[160,-18]}
  raise 'Jump missing' unless (150..177).step(3).any?{|n|bond.any?{|t|(position(images[n],t,encres)||[0,0]).last>14}}
  raise 'Orb missing' unless (230..256).any?{|n|images[n][162*960+205*3,105*3].include?(palette[6]*4)}
  # Ligne de pierre sous les bottes et au-dessus des cabochons.
  # Vérifier le sens du raccord sur une bande hors de portée du brasero.
  [ [65..129,1], [391..463,-1] ].each do |plage,sens|
    pas=plage.each_cons(2).count do |a,b|
      x=sens==1 ? 2 : 270
      l=images[a][185*960+x*3,40*3]
      suivant=images[b][185*960+x*3,40*3]
      next false if l==suivant
      raise "Ground seam #{m} #{a}" unless images[a][185*960+(x+sens*2)*3,40*3]==suivant
      true
    end
    raise "Camera stopped #{m}" if pas<12
    puts "#{m}: #{pas} steps in #{plage.size-1} frames, #{(50.0*pas/(plage.size-1)).round(1)} fps"
  end
end
