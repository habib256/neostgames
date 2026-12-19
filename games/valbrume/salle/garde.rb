require_relative '../mouvements/gobelin'


# Sentinelle de la salle. Les positions des articulations restent celles
# de Brisecroc, mais la main libre porte un gantelet de cuir clouté.
class Garde < Gobelin
  GANT=[
    ' 0000000000',
    '0988870a540',
    '07667609430',
    '09887608320',
    '07666607210',
    '08776609220',
    ' 0000000000'
  ]

  def lame(x,y,_u,_v)
    GANT.each_with_index do |ligne,j|
      ligne.chars.each_with_index{|c,i|p(x+i-4,y+j-3,c.hex) unless c==' '}
    end
  end

  def pose(rang,k)
    super
    # Pendant la parade, le bras et la rondache de face sont déjà dessinés.
    # Aux deux extrémités du geste, elle revient de profil devant le poing.
    unless rang==3 && k.between?(1,14)
      a=k*Math::PI/8
      x=centre[0]-5+(rang==1 ? (3*Math.sin(a)).round : 0)
      y=centre[1]+24+(rang==3 ? 0 : Math.cos(a).round)
      ecu(x,y,3)
      disque(x,y,2,0);disque(x,y,1,7);p(x,y-1,10)
      [-6,6].each{|dy|p(x,y+dy,9)}
    end
    self
  end
end

DEFENSE=[0,1,3].to_h{|rang|[rang,Gobelin.hybride(16.times.map{|k|Garde.new.pose(rang,k)})]}

# Le coude plie sous le choc, la tête suit en retard et la jambe
# arrière cherche un nouvel appui. L'ennemi reste derrière la rondache.
class Amorti < Garde
  def initialize(phase)
    super()
    @phase=phase
  end
  def tete(x,y,k,ko,oreille,vent,angle)
    super(x+[1,4,2][@phase],y-[1,2,1][@phase],k,true,oreille-1,vent-2,angle+1)
  end
  def jambe(b,v,x,y,loin)
    pas=loin ? [0,4,2] : [0,-1,-2]
    super(b,v,x+pas[@phase],y-(loin && @phase==1 ? 2 : 0),loin)
  end
  def ecu(x,y,largeur)
    x+=[0,5,3][@phase]
    y+=[0,-1,1][@phase]
    super(x,y,largeur)
    return unless @phase.zero?
    # Reflet d'impact du fer sur la tranche de bronze.
    x-=6
    [[-9,-6],[-3,-11],[4,-9],[6,2],[-1,8],[-9,6]].each do |dx,dy|
      fil(x,y,x+dx,y+dy,9)
      fil(x,y,x+dx*2/3,y+dy*2/3,10)
    end
    disque(x,y,3,10)
  end
end
AMORTI=Gobelin.hybride(3.times.map{|i|Amorti.new(i).pose(3,8)})
