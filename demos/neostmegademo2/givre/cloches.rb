# « Dernière benne », boîte à musique et arpèges sur les trois voix du YM.
harmonies=[[50,57,65],[46,53,62],[41,48,57],[48,55,64],
           [43,50,58],[46,53,62],[45,52,61],[50,57,65]]
theme=[81,77,74,0,76,77,81,84,86,81,77,0,76,72,69,0,
       70,74,79,81,82,77,74,0,73,76,81,85,86,81,74,0]
File.open('out/givre.ym','wb') do |f|
  128.times do |n|
    accord=harmonies[n/8%8]
    16.times do |j|
      note=theme[n/2%32]
      aigu=note+(n>=64 ? -12 : 0)
      notes=[accord[0]-12,accord[[0,1,2,1,2,1,2,1][n%8]]+12,aigu]
      reg=notes.flat_map do |m|
        periode=m<=0 ? 1 : (125000/(440*2**((m-69)/12.0))).round
        [periode&255,periode>>8]
      end
      reg+=[0,56,9-n%4,11-j/2,note==0 ? 0 : 13-(n%2*16+j)/4]
      f.write(reg.pack('C*'))
    end
  end
end
