# Pixels indexés, export planaire ST et seize variantes décalées.
class Toile
  attr_reader :l,:w,:h
  def initialize(w,h,c=-1)
    @w,@h=w,h
    @l=Array.new(h){Array.new(w,c)}
  end
  def p(x,y,c)
    @l[y][x%w]=c if y.between?(0,h-1)
  end
  def r(x,y,a,b,c)
    b.times{|j|a.times{|i|p(x+i,y+j,c)}}
  end
  def fil(x,y,u,v,c)
    n=[(x-u).abs,(y-v).abs,1].max
    (0..n).each{|i|p(x+(u-x)*i/n,y+(v-y)*i/n,c)}
  end
  def disque(x,y,a,c)
    (-a..a).each{|j|b=Math.sqrt(a*a-j*j).floor;r(x-b,y+j,2*b+1,1,c)}
  end
  def export(f,masque=false)
    l.each do |ligne|
      ligne.each_slice(16) do |bloc|
        plans=4.times.map{|b|bloc.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
        plans.unshift(bloc.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}) if masque
        f.write(plans.pack('n*'))
      end
    end
  end
  def decalages(f)
    t=Toile.new(w+16,h)
    16.times do |x|
      l.each_with_index{|ligne,j|t.l[j]=(ligne+[-1]*16).rotate(-x)}
      t.export(f,true)
    end
  end
end
