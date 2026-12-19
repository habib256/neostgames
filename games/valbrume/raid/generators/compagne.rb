require_relative '../../../../assets/valbrume/nain'

# Portrait au trois-quarts. Les reflets des nattes reprennent le cuivre
# du nain. Les mains sont dessinées à part pour dégager le visage.
def compagne(k)
  t=Toile.new(48,48)
  pose=lambda do |x,y,rows|
    rows.each_with_index{|l,j|l.chars.each_with_index{|c,i|t.p(x+i,y+j,c.hex) unless c=='.'}}
  end
  fuite=k>=3
  dy=[0,1,-1,0,-1].fetch(k)
  # Bottines et jambes. En vol une jambe se replie sous la jupe.
  [[19,43,29,43],[19,43,29,43],[17,43,29,43],[11,39,31,43],[19,43,35,38]][k].each_slice(2) do |x,y|
    t.membre(24,33,x,y-4,3,0)
    t.membre(24,33,x,y-4,2,11)
    pose.call(x-3,y-6,%w[.00000. .0dcb0. .0baaa00 .0cbbeec0 .0abbccb00 00aaaaaaa0 .000000000])
  end
  # Manches bouffantes et bracelets de bronze.
  bras=lambda do |sx,sy,ex,ey,x,y|
    t.membre(sx,sy,ex,ey,4,0)
    t.membre(sx,sy,ex,ey,3,8)
    t.membre(sx-1,sy-1,ex-1,ey-1,1,9)
    t.membre(ex,ey,x,y,3,0)
    t.membre(ex,ey,x,y,2,12)
    t.fil(ex,ey-1,x,y-1,13)
    t.disque(ex,ey,3,10)
    t.disque(ex,ey,2,12)
    t.fil(ex-1,ey-1,ex+1,ey-1,14)
    t.p(ex-1,ey-1,6)
    if y<ey
      pose.call(x-4,y-5,%w[..0.0.0. .0d0e0d0 .0d0e0d0. .0cdddc00 .0cddccd0 ..0cddc0 ..0bcc0 ...000])
    else
      pose.call(x-3,y-2,%w[..00000 .0cdeed0 0cddccc0 .0bcddd0 ..0abb0 ...000])
    end
  end
  bras.call(29,23+dy,*[[32,28,30,31],[34,26,38,27],[34,24,36,19],[38,20,41,12],[37,17,39,7]][k])
  # Surcot en laine, galon d’or et boucle émaillée.
  pose.call(12,19,%w[
    .......00000000000
    ......0898bbbcddbb0
    .....089988acddb8800
    .....0889988aca89980
    ......0789cd6ed99980
    ......07888cd998880
    .......07888998870
    .......0abbbbcbba0
    ......00cde6e96dc0
    ......07aabbcccca00
    .....078889889998870
    ....0789987989998880
    ....07898879889998870
    ...0799988798899988870
    ..079898879878999888870
    .079889879e978998987870
    .0cdeecdcdecdcdddeedcc0
    .00aaabbbbccccccccbbaa0
    ..00000000000000000000
  ])
  bras.call(20,23+dy,*[[17,30,21,32],[22,28,30,28],[15,26,12,22],[13,21,9,10],[14,20,11,15]][k])
  # Diadème de cuivre, raie en arc et broche de malachite.
  x=11+(k==1 ? 1 : k==2 ? -1 : 0)
  y=2+dy
  pose.call(x,y,%w[
    .........000000000
    ......000bcddedccc00
    ....00bcdeedddccddcb0
    ...0ccdedccddcbcdedcc0
    ..0cddcccdedcbccddbdcb0
    .0cdccdecddbcddcbbadcc0
    .0dbbcedccbcddbbde6dcc0
    0bcddccbcdedbbceed9ecb0
    0fcbbcb6eccbddeeeddcdc0.
    0cbccde9ebcddeeeeeeeeb0.
    0bcdbe6dcbdeebbabbdeeb0.
    0bfcbbacbdeedeeeeeeeed0.
    0bcfc0bdedcc000000eeee0.
    0bfcb0cddcde066806eeee0.
    0afcb0bcbbde669806eeee0.
    .0bb0bbcecdde8896de6eee0
    .0fa0ba96bddddccdeedddc0
    .0bb00b8ebcdddddddfbfd0
    ..0a0a0cbabcddddddffdc0
    ...0bc0ba0abcdddeeeed0
    ....00aba00abccddddc0
    .....0a00...00000000
  ])
  if k==1
    # Ses paupières se ferment lorsqu'elle tend les mains.
    pose.call(x+12,y+12,%w[deeeeeeeee0. ceeeeeeeee0. d00000ee6e0. eddddee6eee0])
    pose.call(x+15,y+17,%w[.bfddff ..fffd. ...ded.])
  elsif fuite || k==2
    pose.call(x+13,y+10,%w[babbdeeee0. bdeedeeee0.])
    pose.call(x+17,y+17,%w[f00fd b00dc .ffd.])
  end
  # Boucles d'or et natte épaisse, balancée vers l'arrière en vol.
  4.times do |i|
    u=x+2-(fuite ? i*2 : i/2)
    v=y+16+i*(fuite ? 2 : 3)
    pose.call(u,v,%w[0dccbb0 0cedcb0 0fbddc0 0dccbb0 .0cbb0])
  end
  pose.call(x+(fuite ? -4 : 1),y+(fuite ? 25 : 28),%w[0d6ed0 0abcb0 0cddc0 .0fc0. .00..])
  t
end

# Les deux mains soutiennent une traverse de bois sous les genoux.
# Origine du dessin au centre de la traverse, à la hauteur du chemin.
def captive(k,ecart)
  t=Toile.new(ecart*2,48)
  t.r(2,34,t.w-4,5,0)
  t.r(3,35,t.w-6,3,11)
  t.r(4,35,t.w-8,1,13)
  [6,t.w-7].each do |x|
    t.fil(x,36,x,38,12)
    t.r(x-3,36,7,5,0);t.r(x-2,36,5,4,8)
    t.r(x-2,36,5,1,9);t.p(x,38,7)
    t.r(x-2,41,5,6,0);t.r(x-1,41,3,6,8)
    t.r(x-2,42,5,2,4);t.r(x-1,42,3,1,6)
  end
  compagne(k).l.each_with_index do |row,j|
    row.reverse.each_with_index{|c,i|t.p(i+ecart-24,j,c) if c>=0}
  end
  t
end
