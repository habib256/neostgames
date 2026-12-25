require_relative '../../../sdk/tools/headless'
require_relative 'reference'
require_relative 'pierre'
require_relative 'position'
require_relative 'coups'
require_relative 'puissance'
require_relative 'assaut'
lourd=reference_nain('Charged smash',LOURD)
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
fond=Toile.new(320,200,0).salle.l.map{|l|l.map{|c|rgb[c]}.join}
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  images=440.times.map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',ARGV.fetch(0),m,debut+n))
    NgHeadless.region(b)
  end
  # Suivre le disque blanc à travers le décor, hors des deux corps.
  [[106..116,6,7],[162..177,3,10],[338..351,6,5],[416..431,3,7]].each do |plage,pas,largeur|
    points=plage.map do |n|
      l=images[n][144*960,960]
      l.index(rgb[10]*(pas==6 ? 8 : 4))&.div(3)
    end.compact
    raise "Projectile speed #{m} #{points.inspect}" unless points.each_cons(2).count{|x,y|y-x==pas}>=largeur
    puts "#{m} projectile: #{pas} px/frame"
  end
  (132..134).each do |n|
    (136..151).each do |y|
      raise "Projectile trail #{m}" unless images[n][y*960+145*3,40*3]==fond[y][145*3,40*3]
    end
  end
  raise "Hammer charge #{m}" unless (210..240).any?{|n|position(images[n],lourd[5],rgb)}
end
