require_relative 'combat'
require_relative 'aventure'
require_relative 'metier'
require_relative 'gobelin'
require 'json'
PALETTE[12,4]=%w[121 241 452 673]
NAIN=POSES+[:aventure,:combat,:metier,:aventure].each_with_index.flat_map do |nom,i|
  3.times.map{|r|16.times.map{|k|Forgeron.new.tap{|t|t.public_send(nom,r+(i==3 ? 3 : 0),k)}}}
end
NAIN[12]=16.times.map{|k|Forgeron.new.combat(3,k)}
VERTS=Gobelin.hybride(6.times.flat_map{|r|16.times.map{|k|Gobelin.new.pose(r,k)}}).each_slice(16).to_a
TOUS=NAIN+VERTS
NOMS=%w[STRIKE WALK RUN JUMP DUCK CLIMB SWING BLOCK HURT MINE LIFT DRINK GUARD TORCH WIN READY WALK SLASH GUARD HURT KO]

# Chaque rectangle local est décrit par son coin supérieur gauche et ses dimensions.
def zones(r,k)
  t=TOUS[r][k]
  haut=t.l.index{|l|l.max>=0}
  bas=t.l.rindex{|l|l.max>=0}
  x=r<15 ? 29 : 32
  if (6..8).cover?(r) || r==12
    _,_,x,y,g,h,a,b=[Forgeron::BALAYAGE,Forgeron::PARADE,Forgeron::RECUL,Forgeron::GARDE][r==12 ? 3 : r-6][k]
    haut=y-13
  elsif r>=15
    x,haut=t.centre
  end
  z={body:[x-8,haut+1,17,bas-haut]}
  case r
  when 6
    z[:attack]=[a-4,b-4,9,9] if k.between?(8,11)
  when 7
    z[:shield]=[g-a,h-11,a*2+1,23] if k.between?(3,13)
  when 17
    x,y,u,v=Gobelin::LAME[k]
    z[:attack]=[u,[y,v].min-1,x-u+1,(v-y).abs+3] if k.between?(7,10)
  when 18
    d=(10*Math.sin(k*Math::PI/15)).round
    z[:shield]=[20-d,21-d/2,19,19] if k.between?(3,13)
  end
  z
end
ZONES=21.times.map{|r|16.times.map{|k|zones(r,k)}}
