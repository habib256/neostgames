require_relative '../../../sdk/tools/headless'
require_relative 'pierre'
require_relative 'garde_nain'
require_relative 'assaut'
require_relative 'exercices'
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}

require_relative 'position'
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  images=330.times.map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',ARGV.fetch(0),m,debut+n))
    NgHeadless.region(b)
  end
  [[0..16,GARDE_NAIN[0],3],[23..44,ASSAUT[0],4],[41..62,ASSAUT[1],4],
   [56..88,NAIN[6],9],[102..122,GARDE_NAIN[2],4],[150..176,GARDE_NAIN[1],4],
   [194..217,ASSAUT[3],2],[201..224,ASSAUT[3],4],[231..254,GARDE_NAIN[3],4],
   [296..329,EXERCICES.last,4]].each do |plage,cycle,k|
    points=plage.map{|n|position(images[n],cycle[k],rgb)}.compact
    raise "Missing pose #{m} #{plage}" if points.empty?
    raise 'Grounded dive' if plage.first==194 && points.first.last<=0
    puts "#{m} #{plage} #{points.first.inspect}"
  end
end
