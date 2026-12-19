require_relative '../mouvements/catalogue'

# Le haut de la garde conserve ses lignes de pixels. Les bottes restent
# indépendantes du déplacement du buste et de la rotation des épaules.
class GardeNain < Forgeron
  # Garde, translation du torse, déport des épaules, puis x et levée
  # de la botte avant et de la botte arrière.
  PAS_GARDE=[
    # Marche glissée. La chaussure en appui recule de deux pixels à
    # chaque pose. La lecture en sens inverse donne le pas de retraite.
    [[0,0,0,0,40,0,14,0],[1,0,1,0,38,0,15,2],
     [2,0,0,0,36,0,18,4],[1,0,0,0,34,0,21,2],
     [15,0,0,0,32,0,22,0],[14,0,2,0,33,2,20,0],
     [0,0,1,0,36,4,18,0],[1,0,0,0,39,2,16,0]],
    # L'épaule passe devant la tête au contact. Le pied arrière pousse
    # alors que la jambe avant réceptionne le poids de la cuirasse.
    [[0,0,0,0,36,0,18,0],[14,-1,3,-2,36,0,18,0],
     [2,0,4,1,36,1,18,0],[4,2,2,3,39,3,17,0],
     [5,3,1,4,43,0,19,3],[6,2,3,3,42,0,21,2],
     [3,0,1,1,39,0,20,0],[1,0,0,0,36,0,18,0]],
    # Évitement arrière, le visage s'écarte avant les hanches.
    [[0,0,0,0,36,0,18,0],[15,0,1,-2,36,0,18,1],
     [14,-2,1,-4,36,0,15,2],[13,-4,0,-6,36,0,12,0],
     [12,-5,1,-6,35,1,12,0],[11,-4,2,-4,34,0,12,0],
     [14,-1,2,-2,35,0,15,2],[15,0,0,0,36,0,18,0]],
    # Passage sous la lame adverse, coude et marteau rentrés.
    [[0,0,0,0,36,0,18,0],[2,0,2,1,37,2,18,0],
     [3,0,4,3,40,2,18,0],[4,1,5,4,42,0,18,0],
     [5,2,6,4,42,0,21,2],[6,1,5,3,41,0,23,1],
     [2,0,3,2,39,0,21,0],[1,0,0,0,36,0,18,0]],
    # Contre-pied. Le talon se dérobe, puis le marteau se réarme.
    [[0,0,0,0,36,0,18,0],[1,0,1,0,35,1,18,0],
     [15,-1,2,-1,32,3,18,0],[14,-2,3,-1,30,1,18,0],
     [12,-2,3,0,30,0,17,1],[11,-1,1,1,32,1,16,0],
     [10,0,0,2,35,2,16,0],[9,0,0,1,37,0,17,0]]
  ]

  def garde_salle(rang,k)
    cle,dx,dy,penche,av,h,ar,v=PAS_GARDE[rang][k]
    return NAIN[12][cle] if [dx,dy,penche,av,h,ar,v]==[0,0,0,36,0,18,0]
    bx,by=GARDE[cle]
    botte(av,43-h,bx+dx,by+dy,true)
    botte(ar,43-v,bx+dx,by+dy,false)
    (0..by).each do |j|
      # Le déport progressif préserve la boucle de la ceinture.
      u=dx+(penche*[(by-j)/10.0,1].min).round
      NAIN[12][cle].l[j].each_with_index{|c,x|p(x+u,j+dy,c) if c>=0}
    end
    if rang==1 && k.between?(2,6)
      x,y,a=[[27,28,5],[34,26,6],[41,25,7],[37,26,7],[30,25,6]][k-2]
      membre(bx+dx-2,by+dy-4,x,y,4,0)
      membre(bx+dx-2,by+dy-4,x,y,3,2)
      membre(bx+dx-2,by+dy-5,x,y-1,1,3)
      [0,7,2,3,4].each_with_index{|c,i|disque(x,y,a-i,c)}
      r(x-a+2,y,2*a-3,2,2);r(x-2,y-a+2,5,1,5)
      [-1,1].each{|s|p(x+s*(a-2),y,9)}
      disque(x,y,2,0);disque(x,y,1,8);p(x,y-1,10)
    end
    self
  end
end

GARDE_NAIN=5.times.map{|r|8.times.map{|k|GardeNain.new.garde_salle(r,k)}}

# Le poids passe sur la jambe avant, le buste reste sous la garde
# moyenne. Réutiliser les appuis du pas glissé en raccourcissant le pas.
PAS_BAS=8.times.map do |k|
  cle,dx,dy,_,av,h,ar,v=GardeNain::PAS_GARDE.first[k]
  GardeNain::PAS_GARDE[5]||=[]
  GardeNain::PAS_GARDE[5]<<[cle,dx,7+dy/2,4,av,h/2,ar,v/2]
  GardeNain.new.garde_salle(5,k)
end
