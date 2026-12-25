# Plan de la tour, de bas en haut. Trente-deux dalles par étage.
# # dalle, ~ dalle fragile, E braise et Q quartz : solides chacun leur tour.
# Une porte en C débouche en C+16 au même étage.
module Tour
  NEIGE=21
  ETAGES=32
  # Étage, première et dernière dalle (au-delà de 31 : on repasse par zéro).
  DALLES=[
    # La forge : sauts, scarabée, première clé.
    [0,0,31],[1,4,6],[2,8,10],[2,1,2],[3,12,19],[4,21,23],[5,25,30],
    [6,0,3],[7,29,31,'~'],[8,27,28],
    [5,11,15],[6,17,19],[7,13,15],[8,9,11],[9,2,7],
    # Le quartz : monte-charge, puis clé et levier.
    [9,18,22],[10,24,27],[12,10,13],
    [13,15,17,'E'],[13,19,21],[13,6,8,'Q'],[14,1,4],[15,6,11],
    [15,24,28],[16,30,31],[16,20,22,'~'],[17,14,18],[20,7,9],[21,1,5],
    # La couronne de glace : vent, puis tout ensemble.
    # Détour facultatif à gauche. De la gemme, redescendre sur le
    # balcon de la porte pour retrouver la voie principale.
    [21,17,21],[22,14,15],[23,17,18],[22,23,25],[23,27,28,'~'],[24,30,32],[25,2,8],
    [26,10,11,'E'],[27,12,15],
    [26,30,32,'Q'],[27,26,28,'~'],[28,22,24],[29,26,28,'~'],[30,30,34]]
  # Étage, dalle, serrure.
  PORTES=[[5,29,true],[9,4,false],[15,10,true],[21,3,false]]
  SORTIE=[30,0,true]
  # Première et dernière dalle, étage bas, étage haut.
  MONTECHARGES=[[15,16,9,11],[11,12,17,20]]
  # Étage, première et dernière dalle de la ronde.
  # Deux dalles d'accueil à gauche de la dernière clé pour pouvoir
  # se poser et choisir entre le marteau et l'écu.
  SCARABEES=[[3,14,19],[14,1,4],[17,14,17],[25,5,8],[27,14,15]]
  # Une clé par serrure, dans le même ordre.
  CLES=[[8,28],[13,20],[27,15]]
  LEVIERS=[[12,11],[25,3]]
  GEMMES=[[2,1],[7,30],[10,27],[13,7],[14,2],[16,31],[23,18],[27,27],[28,22]]

  # Portées d'un saut, en dalles vides. Mesurées en marchant : 1,86 dalle
  # en montant d'un étage, 2,67 à plat, puis 3,13, 3,51 et 3,85 en
  # descendant. AISE garde au moins 0,6 dalle de marge, soit quatre images
  # pour appuyer, et ne demande jamais la course. LIMITE est hors d'atteinte
  # même en courant du bord extrême. Indice : étages montés, de 1 à -3.
  AISE={1=>1,0=>2,-1=>2,-2=>2,-3=>3}
  LIMITE={1=>3.7,0=>5.0,-1=>5.8,-2=>6.4,-3=>6.9}

  Sol=Struct.new(:de,:a,:bas,:haut,:genre)
  def self.sols
    DALLES.map{|r,a,b,g|Sol.new(a,b,r,r,g||'#')}+MONTECHARGES.map{|a,b,r,s|Sol.new(a,b,r,s,'M')}
  end
  def self.vide(p,q)
    return 0 if p.a-p.de>=31 || q.a-q.de>=31
    droite=(q.de-p.a-1)%32
    gauche=(p.de-q.a-1)%32
    # Deux arcs qui se recouvrent ont un écart nul.
    recouvre=(p.de..p.a).any?{|c|(q.de..q.a).any?{|d|(c-d)%32==0}}
    recouvre ? 0 : [droite,gauche].min
  end
  def self.saut?(p,q,portee)
    (p.bas..p.haut).any?{|r|m=portee[q.bas-r];m && vide(p,q)<=m}
  end
  # Dalles atteintes par une clé lancée du sol p : un étage plus haut, de
  # zéro à 48 pixels devant Bram, la première qui n'est ni fragile ni vide.
  # Du bord, Bram tient encore 417 unités au-delà de sa dalle.
  def self.lancers(sols,p,couleur)
    solide=->(q){q.genre!='M' && q.genre!='~' && !(q.genre=='E' && couleur==1) && !(q.genre=='Q' && couleur==0)}
    cibles=[]
    (p.bas..p.haut).each do |r|
      hauts=sols.each_index.select{|j|sols[j].bas==r+1 && solide[sols[j]]}
      (p.de*2048-417).step((p.a+1)*2048+417,104) do |x|
        [834,-834].each do |d|
          j=7.times.lazy.filter_map{|k|c=((x+d*k)&65535)/2048;hauts.find{|h|(sols[h].de..sols[h].a).any?{|z|z%32==c}}}.first
          cibles<<j if j
        end
      end
    end
    cibles.uniq
  end
  def self.sur(sols,r,c) = sols.index{|s|s.bas==r && s.genre!='M' && (s.de..s.a).any?{|k|k%32==c%32}} || raise("Nothing under #{r}/#{c}")

  # Tous les états : sol, clés, couleur, serrures ouvertes, reprise.
  # Une clé est à sa place (:home), en main, sur un sol, ou utilisée.
  def self.verifie
    s=sols
    portes=PORTES.map{|r,c,l|[sur(s,r,c),sur(s,r,c+16),l]}
    serrures=portes.each_index.select{|i|portes[i][2]}
    sortie=sur(s,*SORTIE.take(2))
    balcon=sur(s,25,3)
    chez=CLES.map{|k|sur(s,*k)}
    leviers=LEVIERS.map{|l|sur(s,*l)}
    raise 'One key per lock' unless CLES.size==serrures.size+1
    jets={}
    suites=lambda do |e,portee,sans|
      i,cles,couleur,reprise=e
      solide=->(j,c){s[j].genre=='E' ? c==0 : s[j].genre=='Q' ? c==1 : true}
      main=cles.index(:hand)
      r=[]
      s.each_index do |j|
        next if j==i || !solide[j,couleur] || !saut?(s[i],s[j],portee)
        r<<[j,cles,couleur,j==balcon ? balcon : reprise]
      end
      # Une chute ramène à la porte et rend la clé.
      r<<[reprise,cles.map{|k|k==:hand ? :home : k},couleur,reprise]
      cles.each_with_index do |k,n|
        r<<[i,cles.dup.tap{|x|x[n]=:hand},couleur,reprise] if !main && (k==i || k==:home && chez[n]==i)
        # Une clé posée finit toujours par rentrer.
        r<<[i,cles.dup.tap{|x|x[n]=:home},couleur,reprise] if k.is_a?(Integer)
      end
      r<<[i,cles.dup.tap{|x|x[main]=i},couleur,reprise] if main && s[i].genre!='M' && !sans.include?(:pose)
      if main && !sans.include?(:pose)
        (jets[[i,couleur]] ||= lancers(s,s[i],couleur)).each{|j|r<<[i,cles.dup.tap{|x|x[main]=j},couleur,reprise]}
      end
      r<<[i,cles,1-couleur,reprise] if !main && leviers.include?(i) && !sans.include?(:levier)
      portes.each_with_index do |(a,b,_),n|
        verrou=serrures.index(n)
        [[a,b],[b,a]].each do |x,y|
          next unless x==i
          if verrou.nil? || cles[verrou]==:used then r<<[y,cles,couleur,y]
          elsif cles[verrou]==:hand && x==a then r<<[y,cles.dup.tap{|z|z[verrou]=:used},couleur,y] end
        end
      end
      r<<[:fin] if i==sortie && cles.last==:hand
      r.reject{|x|x[0]!=:fin && !solide[x[0],x[2]]}
    end
    explore=lambda do |depart,portee,sans|
      vus={depart=>[]};file=[depart]
      until file.empty?
        e=file.shift
        next if e[0]==:fin
        suites[e,portee,sans].each{|n|vus.key?(n) ? vus[n]<<e : (vus[n]=[e];file<<n)}
      end
      vus
    end
    debut=[0,[:home]*CLES.size,0,0]
    # Aucun raccourci, même à la limite du saut : chaque serrure exige sa
    # clé, chaque levier et la pose de la clé sont nécessaires.
    # Le premier parent d'un état est sur un plus court chemin.
    chemin=lambda do |vus,e|
      l=[e]
      l.unshift(vus[l[0]][0]) until l[0]==debut
      l.map{|x|x[0]==:fin ? 'end' : "#{s[x[0]].bas}/#{s[x[0]].de} #{x[1].map{|k|k.to_s[0,2]}.join(',')} #{x[2]}"}.join("\n")
    end
    [[:levier],[:pose]].each do |sans|
      vus=explore[debut,LIMITE,sans]
      raise "Solved without #{sans}\n#{chemin[vus,[:fin]]}" if vus.key?([:fin])
    end
    vus=explore[debut,LIMITE,[]]
    vus.each_key do |e|
      next if e[0]==:fin
      serrures.each_with_index do |n,k|
        raise "Lock #{k} bypassed\n#{chemin[vus,e]}" if e[0]==portes[n][1] && e[1][k]!=:used
      end
    end
    # Aucun cul-de-sac avec les seuls sauts faciles.
    vus=explore[debut,AISE,[]]
    raise 'No solution' unless vus.key?([:fin])
    bons={[:fin]=>true};file=[[:fin]]
    file.concat(vus[file.shift].reject{|e|bons[e]}.uniq.each{|e|bons[e]=true}) until file.empty?
    perdu=vus.keys.find{|e|!bons[e]}
    raise "Dead end #{perdu} on #{s[perdu[0]]}" if perdu
    GEMMES.each{|g|j=sur(s,*g);raise "Gem out of reach #{g}" unless vus.keys.any?{|e|e[0]==j}}
    vus.size
  end

  def self.compile
    e=Array.new(ETAGES){Array.new(32,'.')}
    DALLES.each do |r,a,b,g|
      (a..b).each{|k|raise "Overlap #{r}/#{k}" if e[r][k%32]!='.';e[r][k%32]=g||'#'}
      # Garder les tours lisibles : une dalle vide entre deux tronçons.
    end
    genre=->(c,r){{'.'=>0,'~'=>2,'E'=>5,'Q'=>6}[c]||(r>=NEIGE ? 4 : 1)}
    troncons=ETAGES.times.map do |r|
      l=DALLES.select{|d|d[0]==r}.map{|_,a,b,g|a==0 && b==31 ? [0,512,1,0] : [a*16,(b-a+1)*16,genre[g||'#',r],0]}
      raise "Too many ledges on #{r}" if l.size>4 || l.any?{|t|t[1]>144 && t[1]<512}
      l+[[0,0,0,0]]*(4-l.size)
    end
    fragiles=troncons.each_with_index.flat_map{|l,r|l.each_with_index.filter_map{|t,k|r*32+k*8 if t[2]==2}}
    w=->(nom,l){File.binwrite("out/#{nom}.bin",l.flatten.map{|v|v&65535}.pack('n*'))}
    angle=->(c){(c%32)*2048+1024}
    w['tour',troncons]
    w['fragiles',fragiles]
    seuils=PORTES.flat_map{|r,c,l|[[r,(c%32)*16+8,l ? 5 : 3],[r,(c+16)%32*16+8,3]]}
    serrures=seuils.each_index.select{|i|seuils[i][2]==5}+[seuils.size]
    seuils<<[SORTIE[0],SORTIE[1]*16+8,6]
    w['portes',seuils+[-1]]
    w['lifts',MONTECHARGES.map{|a,b,r,s|[a*16,(b-a+1)*16,r*384,r*384,s*384]}]
    w['rondes',SCARABEES.map{|r,a,b|[a*2048+900,(b-a+1)*2048-1800,r*384,0,45,0]}]
    w['cles',CLES.each_with_index.map{|(r,c),i|[angle[c],r*384,serrures[i]*6,angle[c],r*384,0,0]}]
    w['leviers',LEVIERS.map{|r,c|[angle[c],r*384]}]
    w['gemmes',GEMMES.map{|r,c|[angle[c],r*384,0]}]
    File.write('out/tour.i',<<~I)
      Etages equ #{ETAGES}
      ArcPorte equ #{ARC}
      NbFragiles equ #{fragiles.size}
      NbSeuils equ #{seuils.size}
      NbLifts equ #{MONTECHARGES.size}
      NbRondes equ #{SCARABEES.size}
      NbCles equ #{CLES.size}
      NbLeviers equ #{LEVIERS.size}
      NbGemmes equ #{GEMMES.size}
      CoteQuartz equ 9*384
      CoteVent equ #{NEIGE}*384
    I
    e.reverse.each_with_index{|l,i|puts '%2d %s'%[ETAGES-1-i,l.join]}
  end
end
puts "Tower: #{Tour.verifie} states, no dead end, no shortcut"
Tour.compile if defined?(ARC)
