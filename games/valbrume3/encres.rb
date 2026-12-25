# Palette d'analyse des planches de sprites. Conserver cette référence
# pour que les numéros d'encre des costumes restent indépendants du ciel.
ENCRES=%w[467 101 213 325 312 254 754 765 446 621 751 132 557 611 567 777]
CONTREES=[{},{5=>'267',11=>'145'},{},{5=>'267',11=>'145'}]
def encres(contree) = ENCRES.each_with_index.map{|s,i|CONTREES[contree][i]||s}

# Palette du Shifter. Neige 15, 14, 12, 8 : chaque couche éteint un plan.
# Deux encres passent des sapins au turquoise des séracs et de l'eau.
JOUR=%w[467 012 123 235 312 254 754 766 456 621 751 143 567 611 677 777]
def jour(contree)
  c=JOUR.dup
  case contree
  when 1 then c[5],c[11]='267','146'                # glace turquoise
  when 2 then c[5],c[11],c[6]='653','532','765'     # grès et granit au soleil
  when 3 then c[5],c[11],c[6]='457','235','765'     # ombres des hauts plateaux
  end
  c
end
def rvb(s) = s.chars.map(&:to_i)
def mele(a,b,t) = a.zip(b).map{|u,v|u+(v-u)*t}
def mot_st(c) = c.map{|v|v.round.clamp(0,7)}.reduce(0){|m,v|m*16+v}

# Du bleu du petit matin à l'or du soir. Les hautes lumières de la neige
# et le contour du skieur restent francs durant les 96 secondes.
LUMIERES=[
  [[1,3,6],[4,6,7]], [[1,4,7],[5,6,7]], [[2,5,7],[5,7,7]],
  [[1,4,7],[4,6,7]], [[2,4,7],[6,6,7]], [[2,3,6],[7,6,5]]
]
def lumieres(pays)
  LUMIERES.each_with_index.flat_map do |l,i|
    n=LUMIERES.fetch(i+1,LUMIERES.last)
    8.times.map do |k|
      haut,bas=l.zip(n).map{|a,b|mele(a,b,k/8.0)}
      ciel=15.times.map{|j|mot_st(mele(haut,bas,[j/13.0,1.0].min))}
      mots=jour(pays).map{|s|s.to_i(16)}
      # Teintes réservées au lointain. La neige, le skieur, les runes et
      # le balisage gardent leurs contrastes quelle que soit la lumière.
      t=(i*8+k)/47.0
      mots[6]=mot_st(mele(rvb(jour(pays)[6]),[7,4,3],t*t))
      mots[3]=mot_st(mele([2,3,5],[4,3,5],t*t)) if pays>=2
      mots[0]=ciel.first
      mots+ciel+[mots[2]]
    end
  end.flatten
end
