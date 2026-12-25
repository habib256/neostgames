# Un pilote joue toute la tour avec le seul manche : scarabées, clés,
# leviers, monte-charges et rafales. Puis chute, retrouvailles et cadence.
# ST et STE en parallèle. TRACE=1 suit le pilote, VUES=dossier photographie.
require_relative 'essai'
class Pilote
  CELLULE=2048
  attr_reader :e,:n,:images
  def initialize(m,dir)
    @m=m;@e=Essai.new(m,dir);@images=Hash.new(0);@n=0
    @table=->(nom,rang,taille,mot){e.lit(nom,(rang*taille+mot)*2)}
  end
  def rate(t) = raise("#{@m}: #{t} at #{(e.mot('Cote')/384.0).round(2)}/#{(e.mot('Angle')/2048.0).round(2)}, hits #{@chocs}, falls #{e.mot('Chutes')}")
  def verifie(vrai,t) = (rate(t) unless vrai)
  def pas(j=0)
    e.tient('%02x'%j);e.envoie('run 2');@n+=1
    d=e.mot('Duree');@images[d]+=1
    rate("frame of #{d}") if d>2 && @strict
    rate('stuck') if @n>12000
  end
  def attend(t,max=400)
    max.times{return if yield;pas}
    rate("waited for #{t}")
  end
  def angle(c) = (c*CELLULE).round&65535
  def signe(v) = ((v+32768)&65535)-32768
  def ecart(c) = signe(angle(c)-e.mot('Angle'))
  def va(c,marge=420)
    loop do
      d=ecart(c);v=e.signe('Elan')
      return if d.abs<marge && v==0
      pas(d.abs<marge+v.abs*12 ? 0 : d>0 ? 8 : 4)
    end
  end
  def calme(marge=0) = e.mot('Cote')<21*384 || e.mot('PhaseVent')<140-marge
  # Du bord d'une dalle au centre de la suivante. Une rafale se laisse passer.
  def saute(bord,cible,etage,marge=0)
    sens=ecart(cible)>0 ? 8 : 4
    s=sens==8 ? 1 : -1
    va(bord-s*0.75) unless calme(marge)
    attend('lull'){calme(marge)}
    # Un joueur n'appuie pas toujours au bord : jusqu'à trois images trop tôt.
    appel=560+(@hasard ? @hasard.rand(0..900) : 0)
    pas(sens) while ecart(bord)*s>appel
    4.times{pas(sens|1) if e.mot('Sol')!=0}
    verifie(e.mot('Sol')==0,"no jump to #{etage}")
    while e.mot('Sol')==0
      d=ecart(cible)*s
      pas(d>500 ? sens : d< -500 ? 12-sens : 0)
    end
    arrive(etage)
  end
  def arrive(etage)
    p=e.mot('Appui0')/384
    verifie(p==etage,"landed on #{p} instead of #{etage}")
    warn "#{@m} #{etage} image #{n}" if ENV['TRACE']
  end
  def tombe(bord,cible,etage)
    sens=ecart(bord)>0 ? 8 : 4
    pas(sens) until e.mot('Sol')==0
    while e.mot('Sol')==0
      d=ecart(cible);pas(d.abs<400 ? 0 : d>0 ? 8 : 4)
    end
    arrive(etage)
  end
  def porte(c)
    va(c);pas;pas
    3.times{pas(1) if e.mot('Porte')==0}
    verifie(e.mot('Porte')!=0,'door ignored')
    # 88 pas, deux par image. La neige ne doit pas retarder la sortie.
    attend('door exit',45){e.mot('Porte')==0}
  end
  def feu = (pas(0x80);pas(0x80);pas;pas)
  def tourne(sens) = (3.times{pas(sens)};attend('stop'){e.mot('Elan')==0})
  def couleur = e.mot('Couleur')
  def frappe_levier(c,depuis)
    va(depuis);tourne(ecart(c)>0 ? 8 : 4)
    avant=couleur;feu
    attend('lever',12){couleur!=avant};attend('swing',14){e.mot('Geste')==0}
  end
  def cle(i) = e.lit('Cles',(i*7+5)*2)
  def pose_cle = (avant=e.lit('CleTenue',2);feu;verifie(avant!=0 && e.lit('CleTenue',2)==0,'key kept');attend('no swing',2){e.mot('Geste')==0})
  # Attendre le scarabée de pied ferme, le retourner, puis l'achever.
  def chasse(i)
    etat=->{e.lit('Rondes',(i*6+5)*2)}
    300.times do
      return if etat[].between?(1,999) || etat[]>32767
      d=signe(e.lit('Rondes',i*12)+e.lit('Rondes',i*12+6)-e.mot('Angle'))
      if d.abs.between?(1500,3700) && e.mot('Geste')==0
        sens=d>0 ? 8 : 4
        pas(sens) if (e.mot('Regard')==0)!=(d>0)
        feu
      else
        v=e.signe('Rondes',(i*6+4)*2)
        # Le suivre s'il s'éloigne, reculer d'un rien s'il est trop près.
        pas(d.abs<1500 ? (d>0 ? 4 : 8) : (v>0)==(d>0) ? (d>0 ? 8 : 4) : 0)
      end
    end
    rate("beetle #{i} still alive")
  end
  def monte_charge(i,haut) = attend('lift',200){e.mot('SurLift')==i && e.mot('Cote')==haut*384}

  CONSIGNES=File.read('out/consignes.i').scan(/^Dit(\w+) equ (\d+)$/).to_h{|n,i|[i.to_i,n]}
  def indication = CONSIGNES[e.mot('Annonce')]
  def indice(nom)
    attend("hint #{nom}",6){indication==nom}
  end
  def vue(nom) = (e.photo("#{ENV['VUES']}/#{nom}-#{@m}.ppm") if ENV['VUES'])
  def aides
    # Repartir du même état pour chaque essai. Les commandes et les
    # collisions sont celles du jeu, seule la dalle de départ change.
    pas
    e.envoie('save 0')
    lieu=lambda do |c,r|
      e.envoie('load 0')
      {'Angle'=>angle(c),'Cote'=>r*384,'Appui0'=>r*384,'ReposTour'=>0}.each{|k,v|e.pose(k,v)}
      3.times{pas}
    end
    strict(true)
    lieu[29.5,5]
    e.envoie('key make 23')
    indice('CleForge')
    18.times{pas};vue('forge')
    e.envoie('key break 23')
    pas;pas
    verifie(indication=='Serrure','hint stuck')
    pas(9);pas(9)
    verifie(e.mot('Porte')==0 && e.mot('Cote')>5*384,'diagonal at lock')
    lieu[2.7,9]
    e.envoie('key make 23');indice('PassageD')
    va(6.5);indice('PassageG')
    va(4.5);indice('Passage')
    e.envoie('key break 23')
    pas(5);pas(5)
    verifie(e.mot('Porte')==0 && e.mot('Cote')>9*384,'diagonal at open door')
    lieu[13,12]
    39.times{pas}
    verifie(indication!='Braise','early idle hint')
    10.times{pas};indice('Braise')
    pas(8);pas(8)
    verifie(e.mot('ReposTour')==0,'idle hint not reset')
    lieu[20.5,13]
    verifie(cle(1)==1,'missing quartz key')
    e.envoie('key make 23')
    indice('SautG')
    e.pose('Angle',angle(13.2));e.pose('Cote',12*384)
    pas;pas;indice('Depose')
    pose_cle;indice('Inverse')
    10.times{pas};vue('levier')
    frappe_levier(11.5,12.4);va(13.2)
    attend('picked key',10){cle(1)==1}
    indice('Quartz')
    e.envoie('key break 23')
    # Les deux bords de la même dalle, de part et d'autre du nord.
    [6,10].each do |j|
      lieu[0,24]
      48.times{pas(j)}
      bord=e.mot('Angle')
      4.times{pas(j)}
      verifie(e.mot('Sol')!=0 && e.mot('Angle')==bord && e.mot('Elan')==0,'walked off the edge')
      verifie(ecart(j==6 ? 30 : 1).abs.between?(345,417),'stopped too early')
      vue('bord') if j==6
      3.times{pas(j&12)}
      verifie(e.mot('Sol')==0,'stuck at the edge')
    end
    lieu[16,9]
    46.times{pas(6)}
    verifie(e.mot('SurLift')==1 && e.mot('Cote')==11*384,'lift lost Bram')
    e.envoie('key make 23');indice('SautG');e.envoie('key break 23')
    lieu[30,7]
    verifie(e.mot('AlerteTour')!=0,'no brittle warning')
    8.times{pas(2)};indice('FissureG');vue('fissure')
    12.times{pas(2)}
    verifie(e.mot('Sol')==0 && e.mot('EffaceJauge')==0,'brittle ledge held')
    # Sous la fissure du 7e, la forge rattrape Bram. Au 19e, c'est
    # la corde qui le ramène. Tenir le manche pendant toute la chute.
    lieu[7,19]
    20.times do
      pas(8)
      break if e.mot('Rappel')>0
    end
    6.times{pas(8)}
    verifie(e.mot('Rappel')>0,'held direction skipped recall')
    pas;pas(1);pas(1)
    verifie(e.mot('Rappel')==0 && e.mot('Cote')>0,'fresh jump ignored on recall')
    verifie(e.mot('Camera')==0,'camera missed the first jump')
    vue('rappel')
    lieu[20,21]
    e.pose('PhaseVent',168);e.pose('DureeAvis',90)
    12.times{pas};indice('VentD');vue('avis')
    18.times{pas};vue('vent')
    verifie(e.mot('Vent')>0 && e.mot('EffaceJauge')==2,'missing wind meter')
    45.times{pas}
    verifie(e.mot('EffaceJauge')==0,'wind meter stuck')
    lieu[2,0]
    26.times{pas(128)}
    verifie(e.mot('Charge')>=48 && e.mot('EffaceJauge')==2,'no charge meter')
    vue('charge')
    3.times{pas};pas(130)
    attend('buffered low kick',16){e.mot('Geste')==288}
    verifie(e.mot('FeuRetenu')==0,'attack repeated')
    puts "Passed #{@m}: hints, lever, door jumps, careful steps, recall, meters and queued kick"
  end

  def grimpe
    saute(3.5,5.5,1);saute(7,9.5,2);saute(11,12.9,3);chasse(0)
    # Le premier cadenas refuse, puis la clé.
    saute(20,22.5,4);saute(24,26,5)
    va(29.5);pas;pas;pas(1);pas(1);pas
    verifie(e.mot('Porte')==0,'locked door opened')
    saute(31,34.5,6);saute(33,30.5,7);saute(29,28,8);va(28.4)
    attend('key',10){cle(0)==1}
    tombe(27,26,5);porte(29.5);verifie(cle(0)==3,'key not used')
    saute(16,18.5,6);saute(17,14.5,7);saute(13,10.5,8);saute(9,6.3,9)
    porte(4.5);saute(18,16,9);monte_charge(1,11);saute(15,13,12)
    # Braise, clé, puis quartz : la clé posée le temps d'un coup.
    saute(14,17,13);saute(18,20.3,13);attend('key',10){cle(1)==1}
    saute(19,17,13);saute(16,13,12);va(13.2);pose_cle
    frappe_levier(11.5,12.4);verifie(couleur==1,'runes unchanged')
    va(13.2);attend('key back',10){cle(1)==1}
    va(10.8)
    attend('beetle away',300){e.lit('Rondes',12+6)<2600}
    saute(10,7.5,13);va(6.6)
    attend('beetle away',300){e.lit('Rondes',12+6)<2600 && e.signe('Rondes',12+8)<0}
    saute(6,4.5,14);pose_cle;chasse(1);va(3);va(4.5);attend('key',10){cle(1)==1}
    saute(5,7.5,15);porte(10.5);verifie(cle(1)==3,'second key not used')
    saute(24,22,16);saute(20,18.3,17);chasse(2);saute(14,12.3,17);monte_charge(2,20)
    saute(11,9,20);saute(7,5,21);porte(3.5)
    # La neige : ne sauter qu'entre les rafales.
    saute(22,24.5,22);saute(26,28,23,70);saute(29,31.3,24);saute(33,35.2,25);chasse(3)
    verifie(e.mot('SauveCote')==25*384,'missing rest point')
    frappe_levier(3.5,4.6);saute(9,11,26);saute(12,12.9,27);chasse(4)
    va(15.5);attend('key',10){cle(2)==1}
    saute(12,11,26);saute(10,8,25);va(6);pose_cle;frappe_levier(3.5,4.6)
    va(6);attend('key',10){cle(2)==1}
    saute(2,0.3,26);saute(30,28,27,70);saute(26,24,28);saute(25,27,29);saute(29,31,30)
    verifie(e.mot('Vent')==0 && e.mot('PhaseVent')==0,'wind at summit')
    va(0.5);pas;pas;3.times{pas(1) if e.mot('Etat')==0}
    verifie(e.mot('Etat')!=0 && cle(2)==3,'summit door ignored')
  end
  def pilier = banque('Pilier',245760)
  def banque(nom,taille)
    memoire(e.base+Essai::SYM.fetch(nom),taille)
  end
  def memoire(adr,taille)
    (0...taille).step(4096).map{|o|[e.envoie("peek #{(adr+o).to_s(16)} #{[4096,taille-o].min}").split.last].pack('H*')}.join
  end
  # Rejouer les mêmes trames avec et sans réemploi des deux marges.
  # Au sommet, les flocons traversent les deux marges de la paroi.
  def parois
    e.tient('00')
    camera=27*24-44
    {'Cote'=>27*384,'Appui0'=>27*384,'CameraFine'=>camera*16,'Temps'=>236,'Niveau'=>5,'Rappel'=>600}.each{|k,v|e.pose(k,v)}
    e.envoie('save 1')
    pages=Essai::SYM.fetch('Parois')
    taille=(Essai::SYM.fetch('Paroi')-pages)/2
    normal,entier=[false,true].map do |forcer|
      e.envoie('load 1')
      28.times.map do
        if forcer
          2.times{|i|e.envoie("poke #{(e.base+pages+i*taille).to_s(16)} ffffffff")}
        end
        e.envoie('run 2')
        face=memoire(e.base+Essai::SYM.fetch('Face'),4).unpack1('N')
        memoire(face+16*160,170*160)
      end
    end
    normal.each_with_index{|vue,i|verifie(vue==entier[i],"wall mismatch on frame #{i}")}
    # Un intrus dessiné volontairement à chaque passe serait commun
    # aux deux images. Sur la paroi droite, seule la neige (encre 7)
    # peut recouvrir le décor. Attendre la rotation des deux pages.
    puits=File.binread('out/puits.bin')
    origine=(648-camera)*310/648
    normal.drop(2).each_with_index do |vue,i|
      170.times do |y|
        3.times do |g|
          fond=puits.unpack('n4',offset:(origine+y)*80+56+8*g)
          plans=vue.unpack('n4',offset:y*160+136+8*g)
          next if plans==fond
          ecart=plans.zip(fond).reduce(0){|m,(a,b)|m|(a^b)}
          blanc=plans[0]&plans[1]&plans[2]&~plans[3]
          verifie(ecart&~blanc==0,"unexpected right wall sprite on frame #{i+2}, row #{y}")
        end
      end
    end
  end
  def strict(v) = @strict=v
  def maladroit(graine) = @hasard=Random.new(graine)
end

Dir.mktmpdir do |dir|
  ok=ENV.fetch('MACHINES','st ste').split.product(ENV.fetch('ESSAIS_TOUR','tour regles maladroit aides').split).map do |m,partie|
    fork do
      Dir.mkdir("#{dir}/#{partie}") rescue nil
      p=Pilote.new(m,"#{dir}/#{partie}");e=p.e
      if partie=='aides'
        p.aides
      elsif partie=='maladroit'
        # Des appels de saut trop tôt de zéro à trois images, au hasard.
        p.maladroit(m=='st' ? 1 : 2);p.grimpe
        puts "Passed #{m}: clumsy climb in #{p.n/25} s, #{e.mot('Chutes')} falls"
      elsif partie=='tour'
        p.strict(true);p.grimpe
        p.verifie(e.mot('Chutes')==0,'pilot fell')
        puts "Passed #{m}: whole tower in #{p.n/25} s, #{e.mot('Butin')} gems on the way, steady 25 Hz"
        p.strict(false)
        20.times{p.pas}
        p.verifie(e.mot('FinPas')>20,'no reunion')
        p.strict(true);200.times{p.pas};p.strict(false)
        p.verifie(e.mot('Total')==1200+150*e.mot('Butin')+[450-75*e.mot('Chutes'),0].max,'bad total')
        e.photo("#{ENV['VUES']}/aube-#{m}.ppm") if ENV['VUES']
        p.verifie(p.pilier==File.binread('out/pilier5.bin'),'wrong snow on the pillar')
        4.times{p.pas(0x80)}
        e.envoie('run 200')
        p.verifie(e.envoie('peek 70 4').split.last.hex>0x200000 || e.envoie('peek 70 4').split.last.hex!=e.base+Essai::SYM['Vertical'],'no return to the desktop')
      else
        lieu=->(c,r,sc=c,sr=r){{'Angle'=>p.angle(c),'Cote'=>r*384,'Appui0'=>r*384,'SauveAngle'=>p.angle(sc),'SauveCote'=>sr*384,'Chute'=>0,'Elan'=>0}.each{|k,v|e.pose(k,v)};20.times{p.pas}}
        # Le pilier et les dalles calculés au chargement valent ceux de l'hôte.
        p.verifie(p.pilier==File.binread('out/pilier1.bin'),'wrong pillar')
        p.verifie(p.banque('Dalles',107520)==File.binread('out/dalles.bin'),'wrong ledges')
        # Dalle fragile au-dessus du vide : elle cède et la porte recueille.
        lieu[23,18,4.5,9]
        90.times{p.pas}
        p.verifie(e.mot('Chutes')==1 && e.mot('Cote')==9*384,'no return to the door')
        # Le détour au-dessus du balcon est facultatif.
        avant=e.mot('Butin')
        lieu[18.5,23]
        p.verifie(e.mot('Butin')==avant+1,'bonus ledge')
        # Un scarabée repousse Bram sans autre peine, et la clé rentre.
        lieu[28.4,8];p.verifie(p.cle(0)==1,'key out of reach')
        lieu[16.5,3]
        p.attend('beetle hit',200){e.mot('Protection')>0}
        p.verifie(p.cle(0)==0 && e.lit('Cles',6)==p.angle(28.5),'key kept after a hit')
        # Une clé posée rentre seule après douze secondes.
        lieu[28.4,8];lieu[26,5];p.pose_cle
        p.verifie(p.cle(0)==2,'key not on the ledge')
        p.attend('key home',500){p.cle(0)==0}
        # Le vent ne pousse qu'en l'air, un sens puis l'autre.
        # À l'écart de la porte : haut doit faire sauter.
        lieu[20.8,21]
        2.times do |k|
          p.attend('gust',400){e.mot('PhaseVent').between?(222,226)}
          depart=e.mot('Angle');6.times{p.pas}
          p.verifie(e.mot('Angle')==depart,'pushed on the ground')
          p.pas(1);p.pas(1);10.times{p.pas}
          d=p.signe(e.mot('Angle')-depart)
          p.verifie(k==0 ? d>600 : d< -600,"gust moved Bram by #{d}")
          p.va(20.8)
        end
        p.parois
        puts "Passed #{m}: pillar, brittle ledge, beetle, keys, wind and both wall margins"
      end
      e.ferme
    end
  end.map{|x|Process.wait2(x)[1].success?}
  exit 1 unless ok.all?
end
