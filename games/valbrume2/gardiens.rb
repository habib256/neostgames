require_relative 'nef'
require_relative '../../sdk/tools/dense'

# Les deux sentinelles partagent les mêmes quatre attitudes, mais pas
# les mêmes silhouettes. La pose ouverte laisse voir la pierre du cœur.
class Gardien < Gravure
  def initialize(pierre,pose)
    super(64,40)
    haut=pose==1
    ouvert=pose==2
    recul=pose==3
    y=recul ? 5 : haut ? 0 : 2
    2.times do |cote|
      if pierre
        forme(1,16,19,30,19,28,38,10,38,11,32,15,32)
        forme(2,17,23,28,22,26,36,13,36,18,31)
        trait(9,13,34,21,34,24,31)
        forme(1,32,7+y,21,7+y,13,1+y,16,13+y,10,17+y,17,27+y,32,31+y)
        forme(3,31,9+y,20,9+y,17,7+y,21,15+y,16,18+y,20,25+y,31,29+y)
        forme(2,32,11+y,22,11+y,26,15+y,21,23+y,32,28+y)
        trait(5,15,4+y,20,10+y,28,10+y)
        r(22,14+y,10,5,1)
        trait(15,23,15+y,28,17+y,29,17+y)
        r(26,16+y,3,1,7)
        r(23,20+y,3,4,9)
      else
        3.times do |i|
          x=1+i*6
          forme(1,x,39,x+3,28+i*2,x+19,22,x+23,31,x+6,32+i*2)
          trait(15,x+2,35,x+4,29+i*2,x+13,26+i*2)
        end
        forme(1,32,11+y,23,11+y,11,19+y,17,30+y,32,33+y)
        forme(14,32,13+y,22,14+y,14,20+y,20,28+y,32,31+y)
        forme(15,31,14+y,23,15+y,18,21+y,27,17+y,31,20+y)
        trait(5,19,19+y,24,15+y,28,15+y)
        r(22,8+y,4,9,1)
        disque(23,8+y,5,1);disque(23,8+y,3,6)
        r(21,8+y,3,3,1);p(21,8+y,7)
        trait(1,24,19+y,28,21+y,31,20+y)
      end
      x=ouvert ? 8 : haut ? 10 : 18
      z=haut ? 10 : ouvert ? 29 : 23+y
      forme(1,20,18+y,x-6,z-4,x-5,z+5,21,27+y)
      disque(x,z,8,1)
      if pierre
        r(x-6,z-6,13,12,2)
        3.times do |i|
          r(x-5+i*4,z-5,3,6,3)
          r(x-5+i*4,z-5,3,1,haut ? 7 : 9)
        end
        r(x-5,z+3,9,1,15)
      else
        disque(x,z,6,14)
        forme(1,x-7,z,x-8,z-9,x+5,z-5,x+6,z+3)
        forme(15,x-6,z-2,x-6,z-7,x+4,z-4,x+5,z+1)
        trait(5,x-5,z-5,x-5,z-6,x+2,z-4)
        trait(1,x-6,z+2,x+1,z+4,x+3,z+2)
      end
      l.each(&:reverse!) if cote==0
    end
    if ouvert
      [1,15,5,7].each_with_index do |c,i|
        r=9-i*2
        forme(c,32,26-r,32+r,26,32,26+r,32-r,26)
      end
    end
  end
end

%w[crabe pierre].each_with_index do |nom,i|
  poses=StringIO.new(''.b)
  4.times{|p|Gardien.new(i==1,p).export(poses,true)}
  raise 'Invalid guardian sprites' unless poses.size==6400
  File.binwrite("out/#{nom}.dense",NgDense.compress(poses.string))
end
File.open('out/onde.bin','wb') do |f|
  t=Toile.new(16,12)
  t.disque(8,6,5,1);t.disque(8,6,4,15);t.disque(7,6,3,5);t.disque(6,5,2,7)
  t.export(f,true)
end
# Silhouettes des attaques et des pièges, même masque que PetitActeur.
File.open('out/dangers.bin','wb') do |f|
  ajoute=lambda do |&dessin|
    t=Gravure.new(16,12)
    t.instance_eval(&dessin)
    t.export(f,true)
  end
  ajoute.call do
    r(1,10,14,2,1); r(3,10,10,1,15)
    trait(7,3,3,8,8,13,3); trait(5,3,2,8,7,13,2)
  end
  ajoute.call do
    forme(1,15,0,15,11,4,11,0,7,10,8,1,2,7,0)
    forme(15,14,1,14,10,5,10,3,8,12,9,3,2,8,1)
    trait(7,4,2,10,2,13,4)
  end
  ajoute.call do
    forme(1,0,6,5,0,11,0,15,5,13,10,6,11,1,9)
    forme(3,1,6,5,1,10,1,14,5,11,9,6,10,2,8)
    trait(7,2,6,6,2,10,2); trait(2,7,4,9,6,8,9)
  end
  ajoute.call do
    r(1,0,14,12,1)
    3.times do |j|
      r(2,1+j*4,12,3,3);r(3,1+j*4,10,1,7)
      r(5+4*(j%2),1+j*4,1,3,1)
    end
  end
  [3,15].each do |c|
    ajoute.call do
      r(2,1,12,11,1); r(3,1,10,9,3); r(4,0,8,2,7)
      r(4,4,3,2,c);r(9,4,3,2,c);r(6,8,4,1,1);r(1,10,14,1,3)
    end
  end
  ajoute.call do
    r(6,0,4,7,1);r(7,0,2,6,3);r(0,4,16,8,1);r(1,5,14,6,3)
    r(2,5,12,1,7);r(1,9,14,2,15);r(6,6,4,3,1);r(7,6,2,2,5)
  end
  ajoute.call do
    forme(15,0,5,5,6,4,1,9,5,12,0,15,7,13,11,2,11)
    forme(5,2,6,6,8,6,5,10,7,12,4,14,9,12,10,5,10)
    r(7,9,6,2,7)
  end
  [false,true].each do |bas|
    ajoute.call do
      r(0,9,16,3,1);r(2,9,12,1,7)
      x=bas ? 13 : 3
      trait(1,7,9,x,2); trait(7,8,9,x+1,2)
      disque(x,2,2,1);disque(x,2,1,bas ? 6 : 15)
    end
  end
  raise 'Invalid hazard bank' unless f.pos==1200
end
