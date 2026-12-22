# Trois temps du choc. Le cœur blanc se brise en éclats de couleur.
require_relative '../../../../assets/valbrume/nain'
def gerbes(nom,nombre)
  File.open("out/#{nom}.dat",'wb') do |f|
    index=[]
    f.write("\0"*(2*nombre))
    nombre.times do |phase|
      t=Toile.new(32,24)
      yield t,phase
      index << f.pos
      t.l.each_with_index do |l,y|
        l.each_slice(16).with_index do |bloc,x|
          rayons,coeur=[1,2].map{|v|bloc.reduce(0){|mot,c|mot*2+(c==v ? 1 : 0)}}
          tout=rayons|coeur
          next if tout.zero?
          masque=tout^0xffff
          f.write([y*160+x*8,masque,masque,tout,rayons,coeur].pack('n6'))
        end
      end
      f.write([-1].pack('n'))
    end
    f.rewind
    f.write(index.pack('n*'))
  end
end

gerbes('impacts',3) do |t,phase|
  [[-14,-5],[-8,-10],[2,-11],[13,-9],[15,1],[9,9],[-3,11],[-13,8]].each_with_index do |(dx,dy),i|
    a,b=[[0.0,0.64],[0.2,0.96],[0.79,1.0]][phase]
    b-=0.15 if i.odd?
    x,y=15+(a*dx).round,11+(a*dy).round
    t.membre(x,y,15+(dx*b).round,11+(dy*b).round,phase==0 ? 1 : 0,1)
    t.disque(x,y,phase==2 ? 0 : 1,1)
  end
  if phase<2
    t.disque(15,11,5-phase*2,1)
    t.disque(15,11,3-phase*2,2)
    t.fil(15,5+phase*3,15,17-phase*3,2)
    t.fil(8+phase*4,11,22-phase*4,11,2)
  end
end

# Deux bouffées basses qui s'écartent des bottes, sans flash central.
gerbes('nuages',2) do |t,phase|
  [-1,1].each do |sens|
    x=15+sens*(9+phase*4)
    t.fil(x-sens*3,11,x,11,1)
    t.disque(x,10-phase,1,1)
    t.p(x+sens*2,8-phase,1)
    t.p(x-sens*4,9,1)
  end
end
