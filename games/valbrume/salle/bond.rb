require_relative '../mouvements/catalogue'

# Le moteur gère la trajectoire dans la salle. Les semelles se replient
# seulement de quelques pixels par rapport à cette trajectoire.
class Sauteur < Forgeron
  # Garde réemployée, décalage vertical du buste, deux bottes (x, hauteur,
  # inclinaison). Le pied arrière quitte le sol en dernier.
  ELAN=[
    [0, 0,36,0, 0,18,0,0],
    [5, 3,36,0, 0,18,0,0],
    [2,-2,36,0, 1,18,0,3],
    [1,-3,36,4, 1,18,3,4],
    [0,-3,37,5, 0,17,4,5],
    [15,-2,38,6,-1,16,5,5],
    [14,-1,39,6,-2,16,6,5],
    [13,0,39,6,-2,17,6,4],
    [12,1,38,6,-2,18,6,4],
    [11,1,37,5,-2,19,6,3],
    [10,0,37,4,-1,19,5,2],
    [9,-1,36,3,-1,19,4,2],
    [8,-2,36,3, 0,18,3,1],
    [4, 3,36,0, 0,18,0,0],
    [3, 1,36,0, 0,18,0,0],
    [1, 0,36,0, 0,18,0,0]
  ]

  def bond(k)
    cle,dy,*pieds=ELAN.fetch(k)
    modele=NAIN[12][cle]
    return modele if k.zero? || k==15
    bx,by=GARDE[cle]
    pieds.each_slice(3).with_index do |(x,h,pente),i|
      sol=43-h
      u=(x+bx)/2+3+(by+dy-30)/2+h/2
      v=(by+dy+sol)/2-2-h/2
      cheville=sol-3-[pente,0].max+(3*pente/8.0).round
      membre(bx,by+dy-1,u,v,3,0);membre(u,v,x,cheville,3,0)
      membre(bx,by+dy-1,u,v,2,i.zero? ? 1 : 3)
      membre(u,v,x,cheville,2,i.zero? ? 2 : 6)
      (-3..5).each do |j|
        y=sol-[pente,0].max+((j+3)*pente/8.0).round
        a=j<3 ? 5 : 3
        r(x+j,y-a+1,1,a,0)
        p(x+j,y-1,2);p(x+j,y-2,4) if j>=2
        p(x+j,y-5,i.zero? ? 6 : 8) if j<3
      end
      r(u-2,v-1,5,2,3);p(u+1,v-1,5)
    end
    # Recopier les lignes du casque à la boucle de ceinture, y compris
    # le marteau et les mains, pour partager les blocs de la garde sur disque.
    (0..by).each do |j|
      modele.l[j].each_with_index{|c,x|p(x,j+dy,c) if c>=0}
    end
    self
  end
end
BOND=16.times.map{|k|Sauteur.new.bond(k)}
