# Pulsation binaire, basse en ré, ostinato de bronze et enclume bruitée.
File.open('out/frappe.ym','wb') do |f|
  128.times do |i|
    basse=[38,38,34,36,38,41,31,33][i/4%8]
    air=[62,65,69,72,69,65,64,61,62,69,74,77,76,72,69,64]
    16.times do |j|
      notes=[basse+(j<2 ? 12 : 0),basse+[12,19,24,19][(i*2+j/8)%4],air[i%16]+(i/32%2)*12]
      reg=notes.flat_map do |n|
        p=(125000/(440*2**((n-69)/12.0))).round
        [p&255,p>>8]
      end
      reg+=[j+1,j<3 ? 0x1c : 0x38,13-j/3,10-j%8, j<3 ? 15-j*2 : (i<16 ? 0 : 11-j/3)]
      f.write(reg.pack('C*'))
    end
  end
end
