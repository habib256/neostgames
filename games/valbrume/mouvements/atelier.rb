require_relative 'arene'
require_relative '../../../assets/valbrume/lettres'
FONT['8']=[14,17,17,14,17,17,14]
{'nain'=>NAIN,'gobelin'=>VERTS}.each do |nom,poses|
  ppm("out/#{nom}.ppm",poses.flat_map{|rangee|48.times.map{|j|rangee.flat_map{|t|t.l[j]}}})
  File.open("out/#{nom}.msk",'wb'){|f|poses.flatten.each{|t|t.export(f,true)}}
end
File.write('out/zones.json',JSON.generate(ZONES))
class Toile
  def bande(x,y,n,c)
    c.each_with_index{|v,j|r(x,y+j,n,1,v)}
  end
  def centre(x,y,s,z,c)
    texte(l,x-(s.size*6-1)*z/2,y,s,z,c)
  end
end
base=Toile.new(320,200,1)
base.instance_eval do
  320.times{|i|p(i,1,7);p(i,198,7)}
  [0,112,224].each_with_index do |x,i|
    r(x,46,96,106,0)
    bande(x,47,96,[6,9,7,0]);bande(x,148,96,[0,8,7,6])

    16.times{|k|r(x+1+6*k,178,4,2,3)}
  end
  [104,216].each do |x|
    [0,3,5,4,3,2,2,1,2,0].each_with_index{|c,i|r(x-5+i,52,1,97,c)}
    [45,57,134,146].each{|y|bande(x-7,y,14,[0,9,7,6,0])}
    [0,7,9,6,0,3,2].each_with_index{|c,i|disque(x,99,8-i,c)}
    r(x-1,96,3,7,8);p(x-1,96,10)
  end
  centre(160,6,'NEOST  /  MOTION STUDY',1,5)
  centre(161,20,'THE IRON DWARF',3,6)
  centre(160,18,'THE IRON DWARF',3,[10]*4+[5]*4+[4]*2+[3]*2+[7]*2+[8]*3+[9]*3+[10])
  [0,1].each do |i|
    3.times{|n|r(i==0 ? 6 : 283+n*4,23+n*4,31-n*4,2,[7,9,8][n])}
  end
  centre(160,188,'1-8 PAGE  H BOXES  SPACE PAUSE  L-R STEP  ESC EXIT',1,4)
end
File.open('out/cadre.dat','wb'){|f|base.export(f)}

def galerie(rang,k)
  t=Toile.new(48,48,1)
  t.instance_eval do
    # Le mur se déplace à la moitié de la vitesse du sol.
    mur=k*{1=>1,2=>2,16=>-1}.fetch(rang,0)
    teinte=[[6,7,8,9],[2,3,4,5],[2,3,4,5]][rang%3]
    48.times do |x|
      u=(x+mur)%32
      44.times do |y|
        v=(u+8*(y/5%2))%16
        c=(v==0 || y%5==4) ? 1 : teinte[0]
        c=teinte[1] if y%5==0 && v>0
        c=teinte[1] if (v*71+y*13)%31==0
        p(x,y,c)
      end
      if rang==0
        a=(x-25).abs
        if a<21
          v=29-Math.sqrt(21*21-a*a).round
          r(x,v,1,44-v,6)
          r(x,v+2,1,42-v,7)
          r(x,v+3,1,41-v,8) if a<18
          flamme=22+(x*19+k/2+((x*13)%7))%11
          r(x,flamme,1,44-flamme,9)
          r(x,v+2,1,42-v,6) if x%6==0
        end
      elsif u<8
        r(x,0,1,44,[1,2,3,4,3,2,1,1][u])
        [1,8,36].each{|y|bande(x,y,1,[1,4,3,2,1])}
      elsif u.between?(14,24)
        v=10+(19-u).abs
        r(x,v,1,28-v,1)
        if u.between?(16,22) && u!=19
          r(x,v+2,1,14-(19-u).abs,teinte[2])
          r(x,v+2,1,5,teinte[3])
          p(x,20,1)
        end
      end
    end
    # La lumière du couloir détache les bottes du mur.
    if rang>0
      48.times do |x|
        u=(x+mur)%32
        (27..43).each do |y|
          next if u<8
          c=if rang==1
            (y%5==4 || (u+y/5*8)%16==0) ? 3 : 4
          else
            y<33 ? 3 : 4
          end
          p(x,y,c)
        end
      end
    end
    bande(0,44,48,[teinte[3],teinte[1],teinte[0],0])
    48.times do |i|
      u=(i+2*mur)%16
      r(i,44,1,3,0) if u==0
      p(i,45,teinte[2]) if u==1
    end
    r(12,43,24,1,0)
    if rang==5
      [30,39].each{|i|r(i,0,2,44,6)}
      6.times{|i|bande(30,(i*8+k)%48,11,[9,7])}
    end
    depart={15=>3,16=>2,17=>1,19=>9,20=>12}.fetch(rang,7)
    TOUS[rang][k%16].l.each_with_index do |ligne,j|
      48.times do |x|
        c=ligne[x+depart]
        p(x,j,c) if c>=0
      end
    end
  end
  t
end
File.open('out/regle.dat','wb') do |f|
  16.times do |k|
    t=Toile.new(96,1,1)
    16.times{|n|t.r(6*n+1,0,4,1,n==k ? 9 : 3)}
    t.export(f)
  end
end
File.open('out/labels.dat','wb') do |f|
  (NOMS.each_slice(3).to_a+[%w[DWARF DUEL GOBLIN]]).each do |noms|
    t=Toile.new(320,16,1)
    noms.each_with_index{|s,i|t.centre(48+i*112,1,s,2,[10]*5+[9]*5+[8]*4)}
    t.export(f)
  end
end

# Un mot par groupe de huit pixels, doublés dans les quatre plans.
# Les deux lignes identiques réutilisent le même bloc au décodage.
blocs={}
def encode(f,t,blocs)
  t.l.each do |ligne|
    indices=ligne.each_slice(8).map do |pixels|
      blocs[pixels] ||= blocs.size*2
    end
    f.write(indices.pack('n*'))
  end
end
fond=arene
ppm('out/arene.ppm',fond.l)
decor=Toile.new(320,96)
fond.l.each_with_index{|l,y|decor.l[y*2]=decor.l[y*2+1]=l.flat_map{|v|[v,v]}}
File.open('out/decor.dat','wb'){|f|decor.export(f)}
File.open('out/poses.dat','wb') do |f|
  21.times{|r|16.times{|k|encode(f,galerie(r,k),blocs)}}
  [1,16].each{|r|16.times{|k|encode(f,galerie(r,k+16),blocs)}}
end
File.open('out/duel.dat','wb') do |f|
  [false,true].each{|debug|duel(fond,debug).each{|t|t.l.map!{|l|l[32,96]};encode(f,t,blocs)}}
end
puts "Unique blocks: #{blocs.size}"
abort 'Block overflow' if blocs.size>32768
File.open('out/blocs.dat','wb') do |f|
  blocs.each_key{|pixels|f.write(4.times.map{|b|pixels.reduce(0){|m,c|m*4+3*c[b]}}.pack('n4'))}
end
