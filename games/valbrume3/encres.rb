# Seize encres communes au décor et aux acteurs. L'encre 0 est le ciel, que
# le timer B dégrade toutes les cinq lignes. La neige descend 15, 14, 12, 8 :
# chaque couche éteint un seul plan de la précédente.
ENCRES=%w[467 101 213 325 312 254 754 765 446 621 751 132 557 611 567 777]
# Trois contrées et la grotte. Les encres 5 et 11 passent des pins à la glace.
CONTREES=[{},{5=>'267',11=>'145'},{},{5=>'267',11=>'145'}]
GROTTE=3
# Circuit condensé de la démo, cinq paliers à l'air libre puis trois sous terre.
def zone(palier) = palier%8<5 ? palier/8%3 : GROTTE
def encres(contree) = ENCRES.each_with_index.map{|s,i|CONTREES[contree][i]||s}
def rvb(s) = s.chars.map(&:to_i)

# Une descente traverse six lumières. Huit paliers séparent deux étapes.
# haut et bas bornent le dégradé du ciel, teinte multiplie les encres.
LUMIERES=[
  {haut: [2,4,6], bas: [7,6,5], teinte: [1.0,1.0,1.0]},     # matin
  {haut: [1,3,6], bas: [4,6,7], teinte: [0.95,1.0,1.0]},    # midi
  {haut: [3,2,5], bas: [7,5,2], teinte: [1.0,0.88,0.80]},   # or du soir
  {haut: [1,0,3], bas: [6,2,4], teinte: [0.88,0.70,0.90]},  # crépuscule
  {haut: [0,0,1], bas: [1,2,4], teinte: [0.55,0.65,0.95]},  # nuit
  {haut: [0,1,2], bas: [1,5,4], teinte: [0.65,0.85,0.95]}   # aurores
]
def mele(a,b,t) = a.zip(b).map{|u,v|u+(v-u)*t}
def mot_st(c) = c.map{|v|v.round.clamp(0,7)}.reduce(0){|m,v|m*16+v}

def lumieres(pays=nil)
  LUMIERES.each_with_index.flat_map do |l,i|
    n=LUMIERES[(i+1)%LUMIERES.size]
    8.times.map do |k|
      t=k/8.0
      teinte=mele(l[:teinte],n[:teinte],t)
      haut=mele(l[:haut],n[:haut],t)
      bas=mele(l[:bas],n[:bas],t)
      # Quinze bandes de cinq lignes, puis la couleur du cadre sous l'horizon.
      ciel=15.times.map{|j|mot_st(mele(haut,bas,[j/13.0,1.0].min))}
      lieu=pays || zone(i*8+k)
      # Sous terre, ni heure ni ciel : une ombre bleue au plafond.
      if lieu==GROTTE
        teinte=[1.0,1.0,1.0]
        ciel=15.times.map{|j|mot_st(mele([0,0,1],[1,0,2],j/14.0))}
      end
      mots=encres(lieu).each_with_index.map do |s,j|
        # Les acteurs gardent la moitié de leur couleur propre la nuit.
        part=[1,4,6,9,10,13].include?(j) ? 0.5 : 1.0
        mot_st(rvb(s).zip(teinte).map{|v,f|v*(1+(f-1)*part)})
      end
      mots[0]=ciel[0]
      ciel << mots[2]
      mots+ciel
    end
  end.flatten
end
