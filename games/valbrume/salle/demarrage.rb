# Comparer la partie fixe de la salle aux pixels du décor assemblé.
require_relative '../../../sdk/tools/headless'
capture=NgHeadless.screen(ARGV.fetch(0))
palette=File.binread('out/salle.pal').unpack('n*').map do |mot|
  [8,4,0].map{|s|((mot>>s)&7)*34}.pack('C*')
end
fond=File.binread('out/salle.dat')
90.times do |y|
  ligne=fond.byteslice(y*160,160).unpack('n*').each_slice(4).map do |plans|
    15.downto(0).map{|i|palette[plans.reverse.reduce(0){|v,p|2*v+p[i]}]}.join
  end.join
  abort "Room not visible at row #{y}" unless NgHeadless.line(capture,y)==ligne
end
puts 'GEMDOS boot OK'
