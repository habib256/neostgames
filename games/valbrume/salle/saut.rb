require_relative '../../../sdk/tools/headless'
require_relative 'pierre'
dir=ARGV.fetch(0)
rgb=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}
fond=Toile.new(320,200,0).salle.l.map{|l|l.map{|c|rgb[c]}.join}
%w[st ste].each do |m|
  debut=m=='st' ? 250 : 750
  points=421.times.map do |n|
    b=NgHeadless.screen(format('%s/%s%05d.ppm',dir,m,debut+n))
    lignes=(30..165).select{|y|NgHeadless.line(b,y)!=fond[y]}
    raise "Missing sprite at #{n}" if lignes.empty?
    y=lignes[0]
    ligne=NgHeadless.line(b,y)
    x=(0...320).find{|i|ligne.byteslice(i*3,3)!=fond[y].byteslice(i*3,3)}
    [x,165-lignes.last]
  end
  h=points.map(&:last)
  petit=h[0...38].max
  grand=h[40...89].max
  raise 'Jump height mismatch' unless petit.between?(18,33) && grand.between?(46,49) && grand-petit>=14
  bonds=->(plage){h[plage].chunk{|v|v>8}.select(&:first).map{|_,g|g.size}}
  raise 'Unwanted repeat' unless bonds.call(40...89).size==1
  duo=bonds.call(90...165)
  raise 'Landing buffer or dive failed' unless duo.size==2 && duo.last<duo.first
  raise 'Air steering failed' unless points[185][0]>180 && points[205][0]<160
  raise 'Momentum lost' unless points[260][0]<points[235][0]-5
  raise 'Ladder jump failed' unless h[365..405].max>=65 && points[409][0]>100
  puts "#{m}: short #{petit}px, high #{grand}px, buffered jump, dive, reversal, momentum and ladder OK" 
end
