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

# Le soleil continue sa course au col. Les colonnes donnent le zénith,
# le ciel au-dessus des cimes, l'horizon, les reflets et la roche à l'ombre.
# Boucler par l'heure bleue sans assombrir la piste ni les balises.
LUMIERES=[
  %w[126 357 577 754 235],
  %w[157 367 577 765 235],
  %w[146 467 776 754 335],
  %w[236 656 764 743 435],
  %w[125 447 766 755 335],
  %w[236 557 765 764 235]
].freeze
NB_LUMIERES=LUMIERES.size*8
PAS_LUMIERE=4*50
PAS_PISTE=108*50
# Arrondir au plus proche pour garder le même ciel des deux côtés du col.
def heure_vue(rang,pas)
  ((rang*PAS_PISTE+pas+PAS_LUMIERE/2)/PAS_LUMIERE)%NB_LUMIERES
end
def lumieres(pays)
  cycle=LUMIERES.map{|ligne|ligne.map{|s|rvb(s)}}
  cycle.each_with_index.flat_map do |l,i|
    n=cycle[(i+1)%cycle.size]
    8.times.map do |k|
      haut,cimes,bas,reflet,ombre=l.zip(n).map{|a,b|mele(a,b,k/8.0)}
      ciel=15.times.map do |j|
        mot_st(j<8 ? mele(haut,cimes,j/8.0) : mele(cimes,bas,(j-8)/6.0))
      end
      mots=jour(pays).map{|s|s.to_i(16)}
      mots[3]=mot_st(ombre)
      mots[6]=mot_st(reflet)
      # Laisser le blanc pur à la neige. Les reflets restent plus clairs
      # que la roche, même sous la lumière rasante.
      mots[7]=mot_st(mele(reflet,[7,7,7],0.58))
      mots[0]=ciel.first
      mots+ciel+[mots[2]]
    end
  end.flatten
end
