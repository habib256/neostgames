# Conversion de la mascotte en quatre plans pour le ST.
require_relative '../../assets/valbrume/lettres'
require_relative '../../sdk/tools/pack'
encres=%w[002 000 113 224 036 055 077 377 416 714 743 770 445 556 667 777]
rgb=encres.map { |c| c.chars.map { |v| v.to_i*34 } }
image=Array.new(200) { [0]*320 }
pixels=File.binread('out/course.rgb')
raise 'Invalid artwork size' unless pixels.size==228*152*3
pixels.bytes.each_slice(3).with_index do |(r,g,b),i|
  image[4+i/228][46+i%228]=rgb.each_index.min_by do |k|
    x,y,z=rgb[k]
    (x-r)**2+2*(y-g)**2+(z-b)**2
  end
end
titre='UNPACKING AT FULL SPEED'
texte(image,160-titre.size*3,163,titre,1,[15,15,14,7,7,6,6])
12.times do |y|
  image[177+y][77,166]=[y==0 || y==11 ? 5 : 3]*166
end
plan=image.map do |ligne|
  ligne.each_slice(16).map { |bloc| 4.times.map { |b| bloc.reduce(0){|m,c|m*2+c[b]} }.pack('n4') }.join
end.join
File.binwrite('out/course.bin',encres.map { |n| n.to_i(16) }.pack('n*')+RaidPack.compresse(plan))
