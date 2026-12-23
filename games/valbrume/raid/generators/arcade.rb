require_relative '../../../../assets/valbrume/nain'
require_relative '../../../../assets/valbrume/lettres'
FONT.merge!('5'=>[31,16,30,1,1,17,14],'6'=>[14,16,16,30,17,17,14],
  '7'=>[31,1,2,4,8,8,8],'8'=>[14,17,17,14,17,17,14],'9'=>[14,17,17,15,1,1,14])
orfin=[6,14,14,13,13,12,13]
acier=[6,6,5,5,4,5,6]
File.open('out/arcade.dat','wb') do |f|
  ['SCORE','BEST'].each_with_index do |nom,i|
    t=Toile.new(96,12,0)
    [3,2,1].each_with_index{|c,y|t.r(0,11-y,96,1,c)}
    t.r(i==0 ? 93 : 0,0,3,11,2)
    texte(t.l,6,1,nom,1,i==0 ? orfin : acier)
    t.export(f)
  end
  10.times{|i|f.write(FONT.fetch(i.to_s).map{|x|x<<2}.pack('C*')+"\0")}
  ['I','II','THUNDER','PARRY','PERFECT','KINGSLAYER'].each do |nom|
    t=Toile.new(96,12,0)
    t.r(0,11,96,1,3)
    t.r(1,10,94,1,2)
    x=48-nom.size*3
    texte(t.l,x,1,nom,1,orfin)
    [-1,1].each do |sens|
      3.times do |j|
        u=48+sens*(41-j*4)
        t.fil(u,2+j,u-sens*2,4,12+j)
        t.fil(u,6-j,u-sens*2,4,12+j)
      end
    end
    t.export(f)
  end
end
# Deux canaux ramifiés de 32 pixels, alignés sur les plans du ST.
rng=Random.new(478)
File.open('out/orage.dat','wb') do |f|
  2.times do |phase|
    t=Toile.new(32,144,0)
    x=16
    18.times do |n|
      u=n==17 ? 16 : rng.rand(7..24)
      y=n*8
      [0,1,2].each{|i|t.fil(x+i,y,u+i,y+8,1)}
      if n%3==phase
        v=x<15 ? 29 : 2
        t.fil(x,y,(x+v)/2,y+5,1)
        t.fil((x+v)/2,y+5,v,y+12,1)
      end
      x=u
    end
    t.l.each{|l|f.write([l.reduce(0){|m,v|m*2+v}].pack('N'))}
  end
end
# Trois niveaux, commandes et conseils contextuels. Un seul plan suffit aux lettres.
FONT.merge!('>' => [8,4,2,31,2,4,8], '<' => [2,4,8,31,8,4,2], '+' => [0,4,4,31,4,4,0], '↓' => [4,4,4,4,31,14,4],
            '↑' => [4,14,31,4,4,4,4], '→' => [0,4,6,31,6,4,0], '←' => [0,4,12,31,12,4,0])
# Plaques du premier disque. Même format que les six rubans de score.
# Les flèches montrent un geste au manche, la frappe ne part qu'au bouton.
File.open('out/riposte.dat','wb') do |f|
  # Flèches diagonales, bouton, étoile, bouclier et éclair.
  signes = [
    [127,96,112,88,76,70,3], [127,3,7,13,25,49,96],
    [28,62,127,127,127,62,28], [8,28,8,119,8,28,8],
    [127,99,99,99,54,28,8], [14,28,56,126,14,28,48]
  ]
  ['LEAP', 'LEAP', 'TAP', '+400', 'GUARD', 'THUNDER'].each_with_index do |nom,i|
    t=Toile.new(96,12,0)
    t.r(0,11,96,1,3)
    t.r(1,10,94,1,2)
    texte(t.l,48-3*nom.size,1,nom,1,orfin)
    (i<3 ? [20,69] : [5,84]).each do |x|
      signes[i].each_with_index do |bits,y|
        couleur = i==4 ? acier[y] : orfin[y]
        couleur = [6,14,13,12,12,11,11][y] if i==2
        7.times{|b| t.p(x+b,1+y,couleur) if bits[6-b]==1}
      end
    end
    t.export(f)
  end
  raise 'Invalid counter labels' unless f.pos==6*576
end
File.open('out/conseils.dat','wb') do |f|
  ['↓ NORMAL','↓ HARD','↓ EASY','FIRE TO PLAY','→+FIRE PORT','↑+FIRE KING','←+FIRE ISLES',
   'F1 MODE','F2 RUNE','P PAUSE','TAP ↓ PARRY',
   'THREE ACTS','BEAT CLOCK','THREE BOSSES','HOLD OUT','RESUME',
   'NO BONUS','FAST CHARGE','2 HIT THUNDER','PARRY HEALS'].each do |nom|
    t=Toile.new(80,16,0)
    texte(t.l,40-3*nom.size,4,nom,1,[1]*7)
    t.l.each{|l|l.each_slice(16){|s|f.write([s.reduce(0){|m,v|m*2+v}].pack('n'))}}
  end
end

# Le titre réutilise le blit des cartouches sur un plan. Séparer le
# libellé de la rune permet de composer chaque combinaison à la volée.
File.open('out/serments.dat','wb') do |f|
  ['← RAID →','← SIEGE →','← BOSS RUN →','← SURVIVAL →','LOAD PORT','LOAD ISLES',
   '↑ NO RUNE','↑ EMBER','↑ STORM','↑ STONE','PAUSED','P TO RESUME'].each do |nom|
    raise "Title overflow #{nom}" if nom.size>13
    t=Toile.new(80,16,0)
    texte(t.l,40-3*nom.size,4,nom,1,1)
    [0,14].each{|y|t.r(3,y,74,1,1)}
    t.l.each{|l|f.write([l.join].pack('B*'))}
  end
end

File.binwrite('out/runes.fnt',(' '..'Z').map do |lettre|
  FONT.fetch(lettre,[0]*7).map{|ligne|ligne<<2}.pack('C*')+"\0"
end.join)
