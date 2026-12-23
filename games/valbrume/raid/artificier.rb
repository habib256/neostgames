# Patrouilles réelles, avec et sans escorte. Le banc ne modifie que
# le point de départ. Le seul périphérique utilisé ensuite est le manche.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

POUDRE=%i[SonActif HorlogeJeu Page Bilan Vague X CameraX Sens Etat Hauteur HauteurEcu
  Coeurs Points Flacon RepitParade TirsArcher SensFleche Artificier TirsBombe
  RouleBombe MecheBombe SouffleBombe AgeBombe BombeX BombeY DepartBombe
  CibleBombe RenvoiBombe Tempete Fuites PertesVues VieCible AvanceRaid
  A PV Mode T Style A2 PV2 Mode2 T2 Style2 P2 Dir2 A3 PV3 Mode3 T3 Style3 P3 Dir3
  A4 PV4 Mode4 T4 Dir4 P4].freeze

def verifie_meche(s,a)
  # Contrôler les pixels du Shifter, y compris en plein vol. Au ST PAL
  # les trois pages en attente décalent l'image par rapport à la simulation.
  prefixe=File.join(s.dossier,'meche')
  tir=a.index{|f|f[:MecheBombe]>0}
  fin=a.index{|f|f[:SouffleBombe]>0}
  s.execute('--gemdos-ro','--frames',(s.origine+fin+2).to_s,
            '--shot-from',(s.origine+tir).to_s,'--shot-every','1',prefixe)
  phases={}
  (tir...fin).each do |i|
    f=a[i]
    chemin=format('%s%05d.ppm',prefixe,s.origine+i+3)
    trame=File.binread(chemin).split("\n",4).last
    x,y=f.values_at(:BombeX,:BombeY)
    pixel=->(u,v){trame.byteslice(3*((38+y+v)*416+48+x+u),3)}
    nombre=[48,24,12].count{|n|f[:MecheBombe]>n}+1
    points=[[-5,1],[-2,2],[1,2],[4,1]].map{|u,v|pixel[u,v]}
    attendu=Array.new(nombre,"\xee\xee\xee".b)+Array.new(4-nombre,"\x00\x00\x22".b)
    raise "Fuse lights at tick #{i} (#{nombre})" unless points==attendu
    (phases[nombre]||=[])<<pixel[0,0]
  end
  raise 'Missing fuse or flash' unless phases.keys==[4,3,2,1] && phases[1].uniq.size==2
  puts 'st uk: four fuse stages and flashing shell visible on the Shifter OK'
end

def verifie_tirs(s,roule)
  a=s.parcours(372,{},POUDRE)
  raise 'Bow on grenadier' unless a.all?{|f|f[:Artificier]==1 && f[:SensFleche]==0 && f[:TirsArcher]==0}
  raise 'Missing throw poses' unless (20..35).all?{|p|a.any?{|f|f[:P4]==p}}
  entree=a.take_while{|f|f[:Mode4]==5}
  bord=roule ? 65514 : 342
  raise 'Bad entry' unless entree.first[:A4]==bord && entree.first[:P4]==36
  # Deux pas peuvent tomber entre deux affichages à 60 Hz. Vérifier la
  # phase exacte de chaque pose échantillonnée sur tout le cycle de 64 px.
  course=entree.drop_while{|f|f[:A4]==bord}
  raise 'No entrance' if course.empty?
  # Le passage au lancer efface la pose de course au dernier pas. La
  # sonde NTSC peut donc lire 38 puis 48 sans échantillonner le 43.
  # Inclure le poste de tir et contrôler tous les pas dans le bon sens.
  trajet=a.take(entree.size+1).map{|f|((f[:A4]-bord)*(roule ? 1 : -1))&0xffff}
  raise "Wrong entrance #{trajet}" unless trajet.last==70 &&
    trajet.each_cons(2).all?{|u,v|[0,5,10].include?(v-u)}
  raise 'Missing windup' unless a.fetch(entree.size)[:Mode4]==0
  raise 'Wrong gait' unless course.all?{|f|f[:P4]==36+(((f[:A4]*f[:Dir4]-2)>>3)&7)}
  tirs=a.select{|f|f[:MecheBombe]>0}.group_by{|f|f[:TirsBombe]}
  raise 'Missing second throw' unless tirs.keys==[1,2]
  tirs.each do |n,tir|
    sol=n==1 ? roule : !roule
    raise 'Throw alternation' unless tir.all?{|f|f[:RouleBombe]==(sol ? 1 : 0)}
    raise 'Non-monotonic fuse' unless tir.map{|f|f[:MecheBombe]}.each_cons(2).all?{|x,y|x-y==1 || x==y || x-y==2}
    raise 'Wrong aim' unless tir.first[:CibleBombe]==tir.first[:X]
    raise 'Moving target' unless tir.map{|f|f[:CibleBombe]}.uniq.size==1
    raise 'Wrong height' unless sol ? tir.all?{|f|f[:BombeY]==177} : tir.map{|f|f[:BombeY]}.min==107
    fin=tir.select{|f|f[:AgeBombe]==48}
    raise 'Missed target' unless fin.size>=14 && fin.all?{|f|f[:BombeY]==177 && f[:BombeX]==f[:CibleBombe]}
    raise 'Wrong fuse length' unless tir.first[:MecheBombe].between?(78,80) && tir.last[:MecheBombe]<=2
    raise 'Early blast' unless tir.all?{|f|f[:SouffleBombe]==0}
  end
  raise 'Fixed throw range' if tirs.values.map{|tir|(tir.first[:DepartBombe]-tir.first[:CibleBombe]).abs}.uniq.size<2
  coups=a.each_cons(2).count{|x,y|y[:SouffleBombe]>0 && x[:SouffleBombe]==0}
  raise 'One heart per burst' unless coups==2 && a.map{|f|f[:Coeurs]}.uniq==[6,5,4]
  raise 'Landing cue missing' unless a.any?{|f|f[:SonActif]==35}
  verifie_meche(s,a) if !roule && s.machine=='st' && s.zone=='uk'
  # Renvoi à gauche dès le roulement, à droite après le premier rebond.
  gestes=roule ? {71=>4,76=>0,85=>130,91=>0} : {140=>130,146=>0}
  b=s.parcours(225,gestes,POUDRE)
  raise 'Direct hit cue missing' unless b.any?{|f|f[:SonActif]==36}
  retour=b.select{|f|f[:RenvoiBombe]==1}
  raise 'Missed low kick' if retour.empty? || retour.first[:Etat]!=18 || retour.first[:RouleBombe]!=1
  sursaut=retour.select{|f|f[:MecheBombe]>0 && f[:AgeBombe].between?(2,19)}
  raise 'Missing grenadier panic' unless sursaut.map{|f|f[:P4]}.uniq.sort==[44,45]
  explosion=->(v){v.index{|f|f[:SouffleBombe]>0}}
  raise 'Kick reset fuse' unless explosion[b] && (explosion[b]-explosion[a]).abs<=2
  raise 'Wrong returned blast' unless b.last.values_at(:Coeurs,:PV4,:TirsBombe)==[6,0,1] &&
    b.any?{|f|f[:SouffleBombe]>0 && f[:Points]==650}
  puts "#{s.machine} #{s.zone}: #{roule ? 'west' : 'east'}, windup, aim, arc, roll, fuse, impact and kick OK"
end

def parades(s)
  a=s.parcours(218,{169=>1,176=>0},POUDRE)
  raise 'Jump did not clear fire' unless a.find{|f|f[:SouffleBombe]>0}[:Hauteur]>=22 && a.last[:Coeurs]==6
  # Reculer de vingt pixels puis abaisser l'écu vers la droite.
  g={116=>4,136=>0,146=>136,153=>128,159=>138,166=>130}
  b=s.parcours(212,g,POUDRE)
  raise 'Low guard failed' unless b.last[:Coeurs]==6 && b.any?{|f|f[:SouffleBombe]>0 && f[:HauteurEcu]==65535}
  c=s.parcours(212,g.merge(159=>137,166=>129),POUDRE)
  raise 'High guard stopped blast' unless c.last[:Coeurs]==5
  # Partir après le lâcher. Le sol, la cible et la bombe défilent ensemble.
  d=s.parcours(216,{113=>8,117=>0,121=>8,148=>0,149=>128,153=>0,164=>128,169=>0},POUDRE)
  en_vol=d.select{|f|f[:MecheBombe]>0}
  # Ignorer une lecture isolée, saisie entre les deux mises à jour du top.
  raise 'Shot changed with camera' unless en_vol.last[:CameraX]-en_vol.first[:CameraX]>=28 &&
    en_vol.map{|f|(f[:CibleBombe]+f[:CameraX])&65535}.chunk(&:itself).select{|_,n|n.size>1}.map(&:first).uniq.size==1
  raise 'Dead thrower cancelled bomb' unless en_vol.last[:PV4]==0 && d.any?{|f|f[:SouffleBombe]>0}
  raise 'Homing bomb' unless d.last[:Coeurs]==6
  raise 'Wave ended too soon' if d.any?{|f|f[:AvanceRaid]>0 && f[:MecheBombe]+f[:SouffleBombe]>0}
  puts "#{s.machine}: jump, low guard, camera, attack after release and delayed wave end OK"
end

def duree(s,n)
  a=s.parcours(248,{},POUDRE)
  lancement=a.find{|f|f[:MecheBombe]>0}
  impact=a.find{|f|f[:SouffleBombe]>0}
  raise "Wrong #{n}-tick fuse" unless lancement && impact &&
    lancement[:MecheBombe].between?(n-2,n-1) &&
    (impact[:HorlogeJeu]-lancement[:HorlogeJeu]-lancement[:MecheBombe]).abs<=1 &&
    impact.values_at(:Coeurs,:BombeX)==[5,lancement[:CibleBombe]]
  puts "#{s.machine}: #{n}-tick fuse and impact OK"
end

def fuite(a,k,cote)
  depart=a.select{|f|f[:"Mode#{k}"]==8}
  raise 'No panic' if depart.empty?
  raise 'Fleeing target' unless depart.drop(1).all?{|f|f[:VieCible]==0 && f[:Fuites]==1}
  poses=depart.map{|f|f[:"P#{k}"]}.uniq
  raise "Broken escape: #{poses}" unless (44..49).all?{|p|poses.include?(p)}
  x=depart.last[:"A#{k}"]
  raise 'Retreated into screen' unless cote==1 ? x>=329 && x<350 : x>65500
  sorti=a.find{|f|f[:"PV#{k}"]==0}
  raise 'Reward for fleeing' unless sorti && sorti[:Points]==depart.first[:Points] && sorti[:"Mode#{k}"]==0
end

def temoins(s)
  # Deux morts au même top sous l'orage. Le troisième peut craquer ou
  # rester pour combattre. Sa décision attend la fin de toutes les touches.
  g=->(t){RouteValbrume.gestes([[33,128,2],[t,2,1,7],[t+8,132,1,6]])}
  a=s.parcours(279,g[130],POUDRE)
  raise 'Unseen deaths' unless a.any?{|f|f[:PertesVues]==2 && f[:PV]+f[:PV4]==0}
  gele=a.select{|f|f[:Tempete]>0 && f[:MecheBombe]>0}
  raise 'Fuse advanced during spell' unless gele.size>=42 && gele.map{|f|f[:MecheBombe]}.uniq.size==1
  fuite(a,2,1)
  b=s.parcours(279,g[142],POUDRE)
  # À cette date l'artificier tombe 53 pixels derrière lui.
  raise 'Saw a death behind him' unless b.last.values_at(:Fuites,:PertesVues,:PV2)==[0,1,1]
  c=s.parcours(211,g[92],POUDRE)
  raise 'Interrupted bomb launched' unless c.last[:PV4]==0 && c.last[:TirsBombe]==0
  raise 'Automatic panic' unless c.last.values_at(:Fuites,:PertesVues,:PV2)==[0,2,1]
  d=s.parcours(233,RouteValbrume.gestes([[60,128,7]]),POUDRE)
  fuite(d,4,1)
  raise 'Missing abandoned bomb' unless d.any?{|f|f[:Mode4]==8 && f[:MecheBombe]>0} &&
    d.any?{|f|f[:SouffleBombe]>0 && f[:PV4]==0}
  puts 'st: interrupted windup, spell, courage, escape, abandoned bomb and score OK'
end

def pont(s)
  # En sautant dans le groupe, Bram oblige le sabreur et l’artificier
  # à reculer. Deux sondes peuvent entourer la mise à jour d’une pose.
  sauts=(0...8).to_h{|i|[40+i*40,i.even? ? 9 : 8]}
  essai=s.parcours(460,sauts,POUDRE)
  [2,4].each do |rang|
    x,mode,pv,pose=%w[A Mode PV P].map{|k|:"#{k}#{rang}"}
    pas=essai.each_cons(2).filter_map do |u,v|
      next unless u[mode]==0 && v[mode]==0 && v[pv]>0
      distance=v[x]+v[:CameraX]-u[x]-u[:CameraX]
      next unless distance.abs.between?(1,6)
      v[pose]
    end
    marche=rang==2 ? (2..2) : (36..43)
    raise "Missing steps #{rang}" unless pas.count{|p|marche.include?(p)}>=10
    raise "Sliding enemy #{rang}" if pas.each_cons(3).any?{|trio|trio.all?{|p|[0,1,20].include?(p)}}
  end
  a=s.parcours(429,{},POUDRE)
  raise 'Wrong bridge patrol' unless a.first.values_at(:PV,:PV2,:PV3,:PV4,:Artificier)==[3,4,2,1,1]
  appels=a.map do |f|
    lames=['','2','3'].count{|k|f[:"Mode#{k}"]==1 && f[:"T#{k}"]<[16,24,34,12].fetch(f[:"Style#{k}"])}
    arme=f[:Mode4]==0 && f[:T4].between?(1,31)
    lames+((arme || f[:MecheBombe]>0) ? 1 : 0)
  end
  raise 'Too many windups' unless appels.max==2
  chocs=a.each_index.select{|i|i>0 && a[i][:RepitParade]==12 && a[i-1][:RepitParade]!=12}
  raise "Contacts too close: #{chocs}" unless chocs.size>=4 && chocs.each_cons(2).all?{|i,j|j-i>=12}
  g=RouteValbrume.gestes([[29,128,3],[156,2,1,7],[164,132,1,6],[238,128,7],[380,132,7]])
  b=s.parcours(580,g,POUDRE)
  fuite(b,3,-1)
  puts 'st: four enemies, separated attacks and escape to the left OK'
end

[['st','uk'],['ste','uk'],['st','us'],['ste','us']].each do |m,z|
  SondeValbrume.essai(m,z,9) do |s|
    verifie_tirs(s,false)
    parades(s) if z=='uk'
  end
  SondeValbrume.essai(m,z,10){|s|verifie_tirs(s,true)}
end
SondeValbrume.essai('st','uk',11){|s|temoins(s)}
SondeValbrume.essai('st','uk',12){|s|pont(s)}
SondeValbrume.essai('st','uk',13){|s|duree(s,64)}
SondeValbrume.essai('st','uk',14){|s|duree(s,56)}
