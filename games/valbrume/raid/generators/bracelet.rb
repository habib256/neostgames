require_relative 'moulin'
require_relative 'compagne'

# Gros plan du code des deux amants. Le portrait vient du tableau du
# titre. La main mobile suit les deux poignets du squelette du plan large.
module Bracelet
  X=192
  Y=93
  LARGEUR=112
  HAUTEUR=80
  def self.motif(t,x,y,lignes)
    lignes.each_with_index{|l,j|l.each_char.with_index{|c,i|t.p(x+i,y+j,c.hex) unless c=='.'}}
  end

  def self.portrait
    t=Toile.new(LARGEUR,HAUTEUR,0)
    rng=Random.new(702)
    t.r(3,3,106,74,1)
    110.times do
      x=rng.rand(4..108)
      y=rng.rand(4..74)
      t.p(x,y,[0,0,2,2,3,11].sample(random:rng))
    end
    palette=Moulin::ENCRES.map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
    portrait=morceau('ouvertures',427,0,435,512,63,74,palette)
    # Suivre la pommette, la pointe du nez et le menton. L'épaule
    # de Bram, à gauche dans la peinture, reste hors du médaillon.
    bord=[[0,10],[5,7],[12,5],[23,7],[30,11],[35,10],[40,6],[44,6],[48,9],
          [55,11],[60,16],[63,20],[68,13],[73,6]]
    bord_droit=[[0,36],[6,42],[10,51],[15,55],[23,58],[27,56],[34,62],[73,62]]
    portrait.l.each_with_index do |ligne,y|
      (a,x),(b,u)=bord.each_cons(2).find{|(h,_),(j,_)|y.between?(h,j)}
      d=x+(u-x)*(y-a)/(b-a)
      (a,x),(b,u)=bord_droit.each_cons(2).find{|(h,_),(j,_)|y.between?(h,j)}
      r=x+(u-x)*(y-a)/(b-a)
      t.l[y+3][46+d,r-d]=ligne[d...r]
      t.p(45+d,3+y,0);t.p(46+r,3+y,0)
    end
    # Deux poignets cerclés d'or. Une paume reste ouverte et horizontale.
    [0,10,12,13,13,13,13,13,13,13,12,12,12,11,10,0].each_with_index{|c,i|t.fil(27,58+i,76,67+i,c)}
    motif(t,6,54,%w[
      ................00000
      ...............0cddc0
      ...............0decba0
      ...............0ddcbba00
      ..0000000000..0eddedccba0
      .0ceddddddcc00eddddccbbba
      .0dedeeeeedddddddeedddccc
      ..0bccccccdddddeeeddccccc
      .0eddddddcbccdddddccbbbcc
      .0cdccccccdddccddccccbacc
      ..0eddddddcccdddddcccbabc
      ..0ccbbbbbcddddddcccbabbc
      ...0ceddddccccddccccbbbbc
      ....0bbbbbcccccccccbbbabb
      .....0cccccbbbbbbbbbbaaaa
      ......000aaaaaaaaa00000
      .........000000000
    ])
    manche(t,35,65,2)
    # Liserés entrecroisés et rubis aux quatre coins.
    [10,12,14,11,0].each_with_index do |c,i|
      t.r(i,i,LARGEUR-2*i,1,c);t.r(i,HAUTEUR-1-i,LARGEUR-2*i,1,c)
      t.r(i,i,1,HAUTEUR-2*i,c);t.r(LARGEUR-1-i,i,1,HAUTEUR-2*i,c)
    end
    [5,LARGEUR-6].product([5,HAUTEUR-6]).each do |x,y|
      motif(t,x-4,y-4,%w[....0.... ...0d0... ..0ede0.. .0ebabc0. 0ddaefbc0 .0bfffc0. ..0cbc0.. ...0c0... ....0....])
    end
    t
  end

  def self.manche(t,x,y,pente)
    # Un point de lumière au centre de chaque rivet, des bords foncés
    # pour que les deux bracelets restent distincts au contact.
    a=Math.atan2(pente,8)
    co=Math.cos(a);si=Math.sin(a)
    (-12..12).each do |j|
      (-12..12).each do |i|
        h=(co*i+si*j).round
        v=(co*j-si*i).round
        next if h.abs>7 || v.abs>8
        c=[0,12,14,13,11,12,13,14,13,12,11,14,12,10,0][h+7]
        c-=v>5 ? 2 : 1 if v>1 && c>=12
        c=6 if v==-5 && c==14
        c=10 if v.abs==8
        t.p(x+i,y+j,c)
      end
    end
    motif(t,x-4,y-5,%w[
      ...0aa0..
      ..0cdcb0.
      .0deeedb0
      0ce898ed0
      0de9698d0
      0cd8987b0
      .0b787cb0
      ..0bcb00.
      ...0a0...
    ])
  end

  def self.bras(k)
    j=Eira.articulations("coup#{k}")
    bas,haut=j.values_at('bracelet','poignet')
    h=[bas['y']-haut['y'],0].max
    u=34+(haut['x']-bas['x']).round
    v=49-(2.75*h).round
    t=Toile.new(LARGEUR,HAUTEUR)
    x=58-(1.4*h).round
    y=70-((j['elbow']['y']-haut['y'])*0.45).round
    y=[y,v+30].min
    # Avant-bras en raccourci et manche brodée sur le coude.
    [[8,0],[7,10],[6,12],[5,13]].each{|r,c|t.membre(x,y,u,v,r,c)}
    t.fil(x+2,y-2,u+3,v-3,14)
    t.fil(x-4,y+2,u-5,v+2,11)
    t.membre(x,y,80,69,9,0);t.membre(x,y,80,69,8,7)
    t.membre(x+2,y-1,78,66,5,8);t.fil(x+1,y-5,78,61,9)
    t.fil(x+5,y+2,74,68,7)
    t.fil(x+5,y+3,75,70,8)
    [6,12,17].each do |i|
      t.fil(x+i-1,y+5,x+i+2,y+2,1)
      t.fil(x+i,y+5,x+i+3,y+2,9)
    end
    [[9,0],[8,10],[6,11],[4,13],[2,11]].each do |r,c|
      t.membre(79,67,86,71,r,c)
    end
    t.fil(77,61,89,68,14);t.fil(79,61,90,67,12)
    t.disque(x,y,8,10);t.disque(x,y,7,12);t.disque(x,y,6,7)
    t.disque(x,y-1,4,8);t.fil(x-3,y-2,x+2,y-4,9)
    t.fil(x-3,y-5,x+4,y-4,13)
    t.fil(x-5,y+1,x+1,y+4,11)
    t.r(x-3,y+2,3,1,13);t.p(x+3,y-4,14)
    motif(t,x-2,y-2,%w[..d.. .d6d. d6acd .ccc. ..b..])
    # La main fermée enveloppe le bord du bracelet. Les doigts restent
    # visibles et la gemme des deux manchettes se trouve sur le même axe.
    motif(t,u-21,v-12,%w[
      ....000000000....
      ...0ceddddeed00..
      ..0ddedcccbdedd00
      .0cebbaabcccdddde0
      .0edcccbabbbccddd0
      0cecbddedcbacccddb0
      0ddbbecbdddcbcccdbb0
      0cddcddbcbcccbcccbb0
      .0bbceeddcbbaabcbba0
      .0ddcbcddddccbbaaa0
      .0ccccbbcccccbbba0
      ..0bbccbbbbbbaaa0
      ...0bbaaabaaa000
      ....000000000
    ])
    manche(t,u,v,4+h.round)
    t.l.each_with_index{|l,i|l.fill(-1) if i>=75}
    t
  end
end
