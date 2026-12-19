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
    ..........0000000
    .......000bcccddc00
    .....00bcdeedddcccb00
    ....0bcdedccbbbcddedc0
    ...0cdedcbccddedccddcb0
    ..0cdecbbcdeddddcbbccb0
    .0cdcbabeedddccbbccbbd0
    .0dcbcedcbbccdeeddcbdc0
    0bcbe6ecbcdeedddccbbcb0
    0ccde9ebcddccbbbcddcba0
    0dcbe6bdedcbdbbbbdedcb0
    0ccbabbddcbdeeeeeeeedc0
    0bcbb0cdedc0000000eeed0
    0accb0cddcde066806eeed0
    0abcb0bcbbde669806eeed0
    .0bb0bbcecdde8896de6eee0
    .0ba0ba96bdccdddeeeddcb0
    .0bb00b8ebcddddddbdffb0
    ..0a0a0cbabcddddefffdc0
    ...0bc0ba0abcdddeeeed0
    ....00aba00abccddddc0
    .....0a00...00000000
  ])
  # Les pointes du diadème suivent la courbe de la frange.
  pose.call(x+8,y-1,%w[
    .......0
    ......0e0
    ..0...0ed0..0
    .0e0.0e69e00e0
    .0deed998deed0
    .0cdeed8eedcb0
    0edcbccedcbb0
    .0bbaaabbba0
  ])
  if k==1
    # Ses paupières se ferment lorsqu'elle tend les mains.
    pose.call(x+11,y+12,%w[ddeeeeeeeed dcdeeeeeeed d000000deed .dcdddeee])
    pose.call(x+15,y+17,%w[.bfddff ..fffd. ...ded.])
  elsif fuite || k==2
    pose.call(x+13,y+10,%w[babddd ...bbd])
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
