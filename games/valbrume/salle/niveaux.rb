require_relative '../../../sdk/tools/headless'
require_relative 'reference'
require_relative 'pierre'
require_relative 'garde_nain'
require_relative 'assaut'
require_relative 'coups'
pas,bas,estoc,pointe,botte,remontant=references_nain(
  'Crouch walk'=>PAS_BAS,'Duck'=>NAIN[4],'Dagger thrust'=>ASSAUT[0],
  'Low thrust'=>ASSAUT[1],'Low sweep'=>COUPS[0],'Uppercut'=>COUPS[1])
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}

require_relative 'position'
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  images=220.times.map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',ARGV.fetch(0),m,debut+n))
    NgHeadless.region(b)
  end
  [[0..16,pas[4]],[18..25,bas[8]],[26..42,pas[4]],
   [52..69,estoc[4]],[67..92,remontant[9]],[67..92,remontant[12]],
   [104..120,estoc[4]],[120..139,pointe[4]],[134..157,botte[9]],
   [165..187,remontant[9]],[165..187,remontant[12]],[194..219,botte[9]]].each do |plage,pose|
    points=plage.map{|n|position(images[n],pose,rgb)}.compact
    raise "Missing level #{m} #{plage}" if points.empty?
    puts "#{m} #{plage} #{points.inspect}"
  end
end
