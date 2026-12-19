# Mesure sur les captures 416 × 285 du mode headless de NeoST.
def image(nom)
  b=File.binread(nom)
  raise 'Unexpected screen format' unless b.start_with?("P6\n416 285\n255\n")
  b.byteslice(15..)
end

def panneau(b)
  # Les deux bords violets encadrent le cœur rose du feu.
  votes=Hash.new(0)
  (139..154).each do |y|
    ligne=b.byteslice(((y+38)*416+48)*3,320*3)
    i=0
    while (i=ligne.index("\x88\x44\xaa".b,i))
      if i%3==0 && ligne.byteslice(i+30,3)=="\x88\x44\xaa".b && ligne.byteslice(i+12,6)=="\xee\xaa\xee".b*2
        votes[i/3-3]+=1
      end
      i+=3
    end
  end
  votes.key(votes.values.max) if votes.values.max.to_i>=6
end

# Les chaussures sont les seuls pixels noirs sur la dernière ligne.
def quai(b)
  ligne=b.byteslice((237*416+48)*3,320*3)
  pied=ligne.index("\0\0\0".b)
  [panneau(b),pied && pied/3]
end

# Recaler la phase sur une paire visible. Contrôler ensuite les deux
# masques sur quatre tours, sans oublier les entrées et les sorties.
def controle_quai(xs)
  origine=(0...xs.size-1).find{|i| xs[i][0] && xs[i][0]==xs[i+1][0]}
  raise 'Missing street sign' unless origine
  ensemble=0
  xs.each_with_index do |(x,pied),i|
    panneau=(xs[origine][0]-4*((i-origine)/2)+3)%768-3
    attendu=panneau<=306 ? panneau : nil
    raise "Street sign jump at frame #{1700+i}" unless x==attendu
    passant=(panneau-96+32)%768-32
    if passant.between?(-10,309)
      raise "Moving pedestrian at frame #{1700+i}" unless pied==passant+10
      ensemble+=1 if x
    end
  end
  raise 'Missing pedestrian and street sign overlap' unless ensemble>400
end

# La modulation rose ne doit pas compter comme du mouvement. Comparer
# le bleu des deux images aux positions fixe et décalée de 1 pixel.
def avance(a,b,y,h)
  fixe=mobile=0
  (y...y+h).step(3) do |j|
    p=((j+38)*416+60)*3+2
    74.times do
      c=a.getbyte(p)
      fixe+=1 if c==b.getbyte(p)
      mobile+=1 if c==b.getbyte(p-3)
      p+=12
    end
  end
  mobile>fixe
end

%w[st ste].each do |m|
  d=File.join(ARGV.fetch(0),m)
  son=File.binread(d+'/s.wav')
  plans=[[0,16,12],[16,22,4],[86,36,1]]
  pas=plans.map{[]}
  a=image(d+'/f01700.ppm')
  positions=[quai(a)]
  1536.times do |i|
    b=image(d+'/f%05d.ppm'%(1701+i))
    positions<<quai(b)
    plans.each_with_index{|(y,h,_),k| pas[k]<<i if avance(a,b,y,h)}
    a=b
  end
  controle_quai(positions)
  puts "#{m} street sign and pedestrians OK"
  plans.each_with_index do |(y,_,periode),k|
    intervalles=pas[k].each_cons(2).map{|a,b|b-a}
    puts "#{m} y=#{y}: #{pas[k].size} steps, frame intervals #{intervalles.tally}"
    raise 'Uneven scroll' unless pas[k].size==1536/periode && intervalles.all?{|n|n==periode}
  end
  raise 'No desktop' unless image(d+'/f03400.ppm').scan(/\x00[\xee\xff]\x00/n).size>40000
  (1700..3200).step(50) do |n|
    bloc=son.byteslice(n*3835+44,96000).unpack('s<*')
    raise 'Silent soundtrack' unless bloc.max-bloc.min>100
  end
  puts "#{m} audio and desktop OK"
end
