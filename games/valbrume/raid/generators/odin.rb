# Une moitié de portrait en 16 couleurs. Le 68000 réfléchit le casque et
# la barbe puis pose le bandeau sur un seul œil. Le visage domine la mêlée.
def odin
  t=Toile.new(48,60)
  # Fourrure des épaules et mèches qui partent au vent.
  7.times do |i|
    x=2+i*4
    y=51-i*2
    t.membre(x,y,41,33,3,1)
    t.membre(x,y,41,31,2,3)
    t.fil(x,y-1,33,31,5)
  end
  [22,20,18,16].zip([0,2,4,11]).each{|r,c|t.disque(47,27,r,c)}
  t.disque(46,27,14,12)
  t.disque(44,26,10,13)
  # Barbe tressée, joues et moustache.
  6.times do |i|
    x=25+i*4
    y=31+i
    v=43+i*3
    t.membre(x+3,y,x-5,v,3,1)
    t.membre(x+4,y,x-3,v-1,2,4)
    t.fil(x+4,y,x-3,v-2,6)
    t.fil(x+6,y,x-1,v-1,5)
    t.fil(x-3,v,x-6,v+1,3)
  end
  t.membre(47,41,47,56,4,2)
  t.membre(45,41,47,57,2,5)
  t.fil(46,44,47,58,6)
  t.r(43,48,5,4,11)
  t.r(43,49,5,1,14)
  t.disque(47,37,5,1)
  t.fil(44,39,47,38,10)
  t.membre(47,33,32,39,3,1)
  t.membre(47,33,31,38,2,5)
  t.fil(47,32,30,38,6)
  t.fil(46,35,34,40,4)
  t.membre(47,25,46,32,2,11)
  t.fil(47,25,46,31,14)
  t.r(45,32,3,1,10)
  t.membre(34,25,42,27,2,1)
  t.fil(35,25,42,27,6)
  t.r(38,25,3,3,6)
  t.p(39,26,9)
  t.membre(31,21,43,25,2,2)
  t.membre(31,20,43,24,1,6)
  # Casque d'acier, couvre-joue, aile à quatre rémiges.
  18.times do |j|
    x=47-Math.sqrt(22**2-(18-j)**2).to_i
    t.r(x,j+2,48-x,1,1)
    t.r(x+1,j+2,47-x,1,3)
    t.r(x+3,j+2,45-x,1,4) if j<13
    t.p(x+3,j+2,6)
    t.p(x+4,j+2,5)
  end
  4.times do |i|
    x=2+i*3
    y=1+i*8
    t.membre(x+2,y+2,29,17+i*3,3,1)
    t.membre(x+2,y+1,29,16+i*3,2,4)
    t.fil(x,y,28,15+i*3,6)
    t.fil(x+4,y+1,29,15+i*3,5)
  end
  [1,14,12,11,1].each_with_index{|c,i|t.fil(27,16+i,47,18+i,c)}
  [0,12,14,11,2].each_with_index{|c,i|t.fil(29+i,18,25+i,35,c)}
  [5,4,3,2].zip([1,12,14,11]).each{|r,c|t.disque(28,20,r,c)}
  t.p(27,19,6)
  [1,13,14,11].each_with_index{|c,i|t.fil(43+i,1,42+i,18,c)}
  9.times do |j|
    x=39+j
    t.r(x,j+15,48-x,1,[1,12,14,13,11,1,4,6,6][j])
  end
  t
end

def forge_sort(masse)
  File.open('out/marteau.dat','wb') do |f|
    # Le marteau de frappe est rangé à demi-échelle.
    fer=Toile.new(48,38)
    38.times{|y|48.times{|x|fer.p(x,y,masse.l[2*y][2*x])}}
    fer.export(f,true)
    odin.export(f,true)
    # Huit silhouettes tournent autour du centre de gravité du fer.
    8.times do |i|
      a=i*Math::PI/4
      32.times do |y|
        bits=32.times.map do |x|
          u=((x-15.5)*Math.cos(a)+(y-15.5)*Math.sin(a)).round
          v=((y-15.5)*Math.cos(a)-(x-15.5)*Math.sin(a)).round
          manche=u.abs<=2 && v.between?(-12,1) || u.abs<=3 && v.between?(-13,-11)
          tete=v.between?(0,10) && u.abs<=(v==0 || v==10 ? 9 : 11)
          rune=(u.abs+(v-5).abs==4 || u.abs==7 && v.between?(2,8))
          (manche || tete) && !rune ? 1 : 0
        end
        f.write([bits.join].pack('B*'))
      end
    end
    raise 'Storm asset size mismatch' unless f.pos==1140+1800+1024
  end
end
