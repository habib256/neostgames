# Comparer la partie fixe de la salle aux pixels du décor assemblé.
capture=File.binread(ARGV.fetch(0))
entete=/\AP6\s+416\s+285\s+255\r?\n/n.match(capture)
abort 'Unexpected screen format' unless entete
palette=File.binread('out/salle.pal').unpack('n*').map do |mot|
  [8,4,0].map{|s|((mot>>s)&7)*34}.pack('C*')
end
fond=File.binread('out/salle.dat')
90.times do |y|
  ligne=fond.byteslice(y*160,160).unpack('n*').each_slice(4).map do |plans|
    15.downto(0).map{|i|palette[plans.reverse.reduce(0){|v,p|2*v+p[i]}]}.join
  end.join
  abort "Room not visible at row #{y}" unless capture.byteslice(entete.end(0)+((38+y)*416+48)*3,960)==ligne
end
puts 'GEMDOS boot OK'
