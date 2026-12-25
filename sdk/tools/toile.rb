require 'stringio'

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
    Toile.export(f,l,masque)
  end
  # Variante en mémoire pour la compression et l'assemblage de plusieurs blocs.
  def self.planar(lignes,masque=false)
    io=StringIO.new(''.b)
    export(io,lignes,masque)
    io.string
  end
  # Accepter aussi les matrices de pixels préparées par un autre dessinateur.
  def self.export(f,lignes,masque=false)
    lignes.each do |ligne|
      ligne.each_slice(16) do |bloc|
        # Le pixel de gauche occupe toujours le bit 15. Compléter à droite
        # sans effacer le fond lors d'un dessin masqué.
        bloc.fill(-1,bloc.size...16) if bloc.size<16
        plans=4.times.map{|b|bloc.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
        plans.unshift(bloc.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}) if masque
        f.write(plans.pack('n*'))
      end
    end
  end
  # Un groupe supplémentaire absorbe les pixels décalés. Pour une fenêtre
  # plus courte que la toile, conserver le retour circulaire de la source.
  def decalages(f,pas: 1,largeur: w)
    raise ArgumentError,'Expected pixel step 1 or 2' unless [1,2].include?(pas)
    raise ArgumentError,'Invalid sprite width' unless largeur.between?(1,w) && largeur%16==0 && (largeur==w || largeur+16<=w)
    t=Toile.new(largeur+16,l.size)
    lignes=largeur==w ? l.map{|ligne|ligne+[-1]*16} : l
    0.step(15,pas) do |x|
      lignes.each_with_index{|ligne,j|t.l[j]=ligne.rotate(-x).take(largeur+16)}
      t.export(f,true)
    end
  end
end
