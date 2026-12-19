# Une rangée de cimes au crépuscule. La mire en bas donne le pixel source.
rng=Random.new(68000)
paysage=200.times.map do |y|
  384.times.map do |x|
    t=y+((x^y).odd? ? 1 : -1)
    c=[1,2,3,4,10,11,12,13][[t/14,0].max.clamp(0,7)]
    c=15 if y<45 && rng.rand(300).zero?
    c=14 if (x-258)**2+(y-86)**2<27**2
    c
  end
end
[52,80,115].each_with_index do |niveau,i|
  sommets=15.times.map{niveau+rng.rand(48)}
  384.times do |x|
    a,b=sommets[x/32,2]
    base=(a*(32-x%32)+b*(x%32))/32+rng.rand(3)
    (base...152).each do |y|
      couleur=[4,3,1][i]
      couleur+=1 if b>a
      couleur+=2 if i==0 && y-base<5+rng.rand(5)
      paysage[y][x]=couleur
    end
  end
end
(152...196).each do |y|
  x=0
  while x<384
    c=(x-258).abs<20+rng.rand(30) ? rng.rand(10..14) : rng.rand(1..4)
    n=[rng.rand(2..22),384-x].min
    paysage[y][x,n]=[c]*n
    x+=n
  end
end
384.times{|x| (196...200).each{|y|paysage[y][x]=x%16}}
File.open('out/panorama.dat','wb') do |f|
  paysage.each do |ligne|
    ligne.each_slice(16) do |bloc|
      f.write(4.times.map{|bit|bloc.reduce(0){|v,c|v*2+c[bit]}}.pack('n4'))
    end
  end
end
