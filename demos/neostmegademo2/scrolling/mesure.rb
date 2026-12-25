require_relative '../../../sdk/tools/headless'

# La modulation des couleurs ne doit pas compter comme du mouvement.
# Comparer le bleu des deux images à position fixe et décalée d'un pixel.
module MesureDefilement
  def self.avance?(a,b,y,h,pas:4)
    fixe=mobile=0
    (y...y+h).step(3) do |j|
      avant=NgHeadless.line(a,j)
      apres=NgHeadless.line(b,j)
      12.step(304,pas) do |x|
        i=x*3+2
        c=avant.getbyte(i)
        fixe+=1 if c==apres.getbyte(i)
        mobile+=1 if c==apres.getbyte(i-3)
      end
    end
    mobile>fixe
  end
end
