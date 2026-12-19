require_relative '../mouvements/catalogue'

# Le pied avant freine le corps. Le talon arrière se pose, le bassin
# descend et le marteau quitte l’épaule en décrivant un arc vers l’avant.
# Bassin, épaule, prise, fer, talon arrière (abscisse et hauteur), tête.
REPRISE=[
  [29,29,34,19,43,23,20,11,14,7,18],
  [30,32,35,22,42,25,21,10,15,4,20],
  [31,35,35,25,40,27,25,10,16,1,24],
  [31,36,34,27,38,28,31,12,17,0,27],
  [30,34,32,25,36,28,39,14,18,0,26],
  [28,32,30,23,34,28,44,19,18,0,24],
  [27,30,28,21,32,26,43,19,18,0,22]
].each_with_index.map do |(bx,by,sx,sy,gx,gy,hx,hy,tx,leve,tete),k|
  Forgeron.new.tap do |t|
    t.instance_eval do
      [[36,0],[tx,leve]].each_with_index do |(x,h),i|
        sol=43-h
        u=(x+bx)/2+3+(by-30)/2
        v=(by+sol)/2-2-h/2
        membre(bx,by-1,u,v,3,0);membre(u,v,x,sol-3,3,0)
        membre(bx,by-1,u,v,2,i.zero? ? 1 : 3)
        membre(u,v,x,sol-3,2,i.zero? ? 2 : 6)
        soleret(x,sol,(h*2/3.0).round,i.zero?)
        r(u-2,v-1,5,2,3);p(u+1,v-1,5)
      end
      membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
      piece(:buckle,bx-7,by-3)
      # La seconde main rattrape le manche lorsqu’il passe devant le visage.
      membre(sx+2,sy+3,gx,gy,3,0)
      co,si=marteau(gx,gy,hx,hy)
      visage(sx,tete,false,[-6,-4,-1,2,3,2,1][k],k==2)
      ex=[25,27,29,31,30,28,27][k]
      ey=[23,27,31,34,33,31,30][k]
      px=[25,29,34,38,36,34,32][k]
      py=[30,33,33,28,28,28,26][k]
      membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,px,py,3,0)
      membre(ex,ey,px,py,2,7);fil(ex,ey-2,px,py-2,9)
      epauliere(sx-3,sy)
      [[px,py],[gx+(co*4).round,gy+(si*4).round]].each do |u,v|
        piece(:grip,u-2,v-2)
      end
    end
  end
end
REPRISE << Forgeron.new.combat(3,0)
