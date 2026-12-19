require_relative 'pierre'
require_relative 'garde_nain'
require_relative 'assaut'
require_relative 'coups'
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}

require_relative 'position'
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  images=220.times.map do |n|
    b=File.binread(format('%s/%s%05d.ppm',ARGV.fetch(0),m,debut+n))
    200.times.map{|y|b.byteslice(15+((38+y)*416+48)*3,960)}.join
  end
  [[0..16,PAS_BAS[4]],[18..25,NAIN[4][8]],[26..42,PAS_BAS[4]],
   [52..69,ASSAUT[0][4]],[67..92,COUPS[1][9]],
   [104..120,ASSAUT[0][4]],[120..139,ASSAUT[1][4]],[134..157,COUPS[0][9]],
   [165..187,COUPS[1][9]],[194..219,COUPS[0][9]]].each do |plage,pose|
    points=plage.map{|n|position(images[n],pose,rgb)}.compact
    raise "Missing level #{m} #{plage}" if points.empty?
    puts "#{m} #{plage} #{points.inspect}"
  end
end
