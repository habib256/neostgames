# Vérifier le port 1 sans clavier, sans modifier la RAM ni le binaire du jeu.
# Lancer après raid/build.sh. Chaque scénario repart du même écran titre.
require 'open3'
require 'tmpdir'
Dir.chdir(File.expand_path('..',__dir__))

def execute(*args)
  trace,log,status=Open3.capture3(*args)
  raise log unless status.success? && !log.include?('halted')
  trace
end

def parcours(cmd,sym,prog,t)
  trace=execute(*cmd,'--frames',t.to_s,'--probe','vector=70:4','--probe-every',t.to_s)
  vecteur=trace.scan(/vector=0x(\h+)/).last.fetch(0).hex
  base=vecteur-sym.fetch('Vertical')+File.binread(prog,8,2).unpack('N2').sum
  raise 'Invalid VBL vector' unless base.between?(0,0xfffff)
  sondes=%w[Bilan Bande Coeurs X Etat Elan Hauteur Action Temps Pose Inactif Charge Puissance Canal Orbe Energie Manche Sens HauteurEcu DureeChoc TeinteChoc DureeReserve].flat_map do |nom|
    # Le mot de vie suit la position dans chaque fiche d'adversaire.
    adresse=base+sym.fetch(nom)+(nom=='Bande' ? 2 : 0)
    ['--probe',"#{nom}=#{adresse.to_s(16)}:#{nom=='Manche' ? 1 : 2}"]
  end
  essai=lambda do |nom,entrees,fin=80,clavier={},&controle|
    # Le premier front lance la partie. Relâcher avant le premier mouvement.
    actions={0=>0x80,4=>0}.merge(entrees)
    commandes=actions.flat_map{|n,v|['--joy-at',(t+n).to_s,'%02x'%v]}
    commandes.push('--key-hold','8') unless clavier.empty?
    clavier.each{|n,c|commandes.push('--scancode-at',(t+n).to_s,c)}
    log=execute(*cmd,'--frames',(t+fin).to_s,'--probe-every','1',*sondes,*commandes)
    trames={}
    log.each_line do |ligne|
      next unless ligne.start_with?('probe frame=')
      n=ligne[/frame=(\d+)/,1].to_i-t
      next if n<0
      trames[n]=ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)
    end
    test=lambda do |periode,champ,attendu|
      valeurs=periode.map{|n|trames.fetch(n).fetch(champ)}
      unless valeurs.any?{|v|attendu===v}
        raise "#{nom} frames #{periode} #{champ} expected #{attendu}, got #{valeurs.uniq.inspect}"
      end
    end
    test.call(0..0,'Bilan',3)
    test.call(0..0,'Bande',0)
    test.call(7..9,'Bilan',0)
    test.call(7..9,'Bande',2)
    actions.each do |n,v|
      test.call(n+1..n+4,'Manche',v)
    end
    controle&.call(trames)
    test
  end

  # Après la première vague, personne ne peut interrompre le salut.
  attente={}
  14.times{|i|attente[15*i]=0x80;attente[15*i+4]=0}
  # Après la vague, traverser les deux seuils de suivi de caméra.
  rampe=essai.call('crawl',attente.merge(240=>10,335=>6,580=>0),590)
  [[270,189],[480,130]].each do |n,x|
    (n..n+63).each{|t|rampe.call(t..t,'X',x)}
    (280..287).each{|pose|rampe.call(n..n+63,'Pose',pose)}
  end
  salut=essai.call('greeting',attente.merge(560=>8,569=>0),580)
  (528..535).each{|pose|salut.call(245..399,'Pose',pose)}
  repos=essai.call('breathing',attente,940)
  (528..535).each{|pose|repos.call(690..845,'Pose',pose)}
  (690..940).each{|n|repos.call(n..n,'Pose',528..535)}
  salut.call(470..500,'Pose',542..547)
  salut.call(540..559,'Pose',551..556)
  salut.call(562..565,'Etat',1)
  salut.call(562..565,'Inactif',0)
  salut.call(573..580,'Pose',528)

  mouvement=essai.call('movement',{10=>4,20=>8,34=>0,37=>1,49=>0})
  mouvement.call(17..20,'X',130..153)
  mouvement.call(31..34,'X',161..189)
  mouvement.call(42..52,'Hauteur',10..80)
  mouvement.call(72..80,'Hauteur',0)

  pas=essai.call('walk',{10=>4,34=>0,37=>8,40=>0,43=>8,54=>0,59=>4,67=>0})
  (13..33).each{|n|pas.call(n..n,'Etat',1)}
  (46..52).each{|n|pas.call(n..n,'Etat',2)}
  pas.call(56..57,'Elan',0)
  pas.call(62..66,'Etat',1)

  coups=essai.call('height',{10=>0x81,14=>0,40=>0x82,44=>0})
  coups.call(11..17,'Action',19)
  coups.call(41..47,'Action',18)

  # Le gobelin est à droite. Frapper du côté libre doit le laisser intact.
  dos=essai.call('manual turn',{42=>0x84,46=>0},66)
  dos.call(45..48,'Sens',65535)
  dos.call(54..57,'Bande',2)
  voltige=essai.call('air turn',{38=>1,55=>0x85,79=>0},86)
  voltige.call(60..64,'Sens',65535)
  voltige.call(70..77,'Bande',2)

  # Derniers quatre tops du geste de 16 tops, avec retour au neutre.
  [19,22].each do |touche|
    suite=essai.call('input buffer',{10=>0x88,14=>0,touche=>0x86,touche+2=>0},44) do |trames|
      # L'IKBD peut décaler la lecture d'un top. Mesurer à partir du front lu.
      premier=trames.values.find{|r|r['DureeReserve']==4}
      raise 'Unexpected input timing' unless premier && (premier['Temps']>=13)==(touche==22)
      compte=trames.values.map{|r|r['DureeReserve']}.reject(&:zero?)
      raise "Wrong input lifetime #{compte}" unless compte==[4,3,2,1].take(compte.size)
    end
    suite.call(touche+1..touche+4,'DureeReserve',4)
    suite.call(29..31,'DureeReserve',0)
    (30..34).each do |n|
      suite.call(n..n,'Action',touche==22 ? 18 : 0)
      suite.call(n..n,'Sens',touche==22 ? 65535 : 1)
    end
  end
  pivots=essai.call('combo turns',{10=>128,12=>0,16=>132,18=>0,22=>136,24=>0})
  pivots.call(32..38,'Sens',65535)
  pivots.call(49..53,'Sens',1)

  # Au sommet du saut, garder le bouton enfoncé ne doit pas doubler
  # la frappe. Le premier gobelin tombe en un seul impact.
  vol=essai.call('air hammer',{38=>1,55=>129,83=>0},94)
  vol.call(52..56,'Hauteur',35..44)
  vol.call(56..59,'Pose',416)
  (417..419).each{|pose|vol.call(57..64,'Pose',pose)}
  vol.call(64..68,'Pose',420)
  vol.call(64..68,'Puissance',32)
  vol.call(70..77,'Bande',0)
  vol.call(68..78,'TeinteChoc',13)
  vol.call(72..80,'Pose',421)
  vol.call(81..85,'Hauteur',0)
  vol.call(85..90,'Action',0)

  charge=essai.call('hammer',{10=>0x80,60=>0})
  charge.call(12..14,'Pose',528)
  charge.call(58..61,'Charge',48..50)
  # Une fois le bras tendu, aucun retour avant le relâchement.
  (28..59).each{|n|charge.call(n..n,'Pose',341)}
  charge.call(61..66,'Action',20)
  charge.call(61..66,'Puissance',48..50)

  # Armer au neutre, tirer en arrière puis relâcher la direction.
  # Garder le centre, descendre sur la taille puis couvrir les deux
  # coups hauts sans lâcher Feu. L'éclat blanc confirme chaque parade.
  ecu=essai.call('shield',{10=>128,30=>132,40=>128,100=>130,160=>129,270=>0},285)
  [77,128,195,252].each do |n|
    ecu.call(n-4..n+8,'DureeChoc',1..9)
    ecu.call(n..n+8,'TeinteChoc',6)
  end
  immobile=essai.call('static shield',{10=>128,30=>132,40=>128},152)
  immobile.call(108..119,'Coeurs',5)
  # La garde médiane tenue arrête aussi la taille basse, éclat blanc compris.
  immobile.call(136..150,'Coeurs',5)
  immobile.call(126..134,'TeinteChoc',6)
  ecu.call(24..29,'Charge',10..20)
  ecu.call(33..36,'Action',6)
  ecu.call(50..55,'Pose',100)
  ecu.call(70..265,'Pose',104)
  ecu.call(268..270,'Coeurs',5)
  ecu.call(268..270,'Action',6)
  ecu.call(268..270,'Charge',0)
  ecu.call(274..277,'Action',0)
  ecu.call(274..277,'Orbe',0)

  # Changer de côté en diagonale, puis retrouver la garde médiane.
  mobile=essai.call('shield direction',{10=>128,18=>132,25=>128,30=>129,
                    38=>130,46=>134,54=>137,62=>128,96=>0},105)
  [[30,106,1,1],[38,108,65535,1],[46,108,65535,65535],
   [54,106,1,1],[62,100,0,1]].each do |n,pose,h,sens|
    mobile.call(n+2..n+5,'Pose',pose)
    mobile.call(n+2..n+5,'HauteurEcu',h)
    mobile.call(n+2..n+5,'Sens',sens)
  end
  mobile.call(90..95,'Coeurs',5)
  # L'écu levé trop haut arrête encore le coup de face, le dos tourné non.
  [[129,5],[132,0..4]].each do |v,coeurs|
    rate=essai.call('wrong guard',{10=>128,18=>132,24=>128,31=>v},130)
    rate.call(128..129,'Coeurs',coeurs)
  end
  clavier=essai.call('down + Ctrl',{},55,{10=>'50',13=>'1d'})
  clavier.call(14..20,'Action',18)

  # Les trois anciennes entrées du projectile lèvent la garde.
  [
    [{10=>128,16=>136,22=>128,39=>0},{}],
    [{10=>2,13=>10,16=>8,19=>136,24=>128,39=>0},{}],
    [{},{18=>'39'}]
  ].each do |commandes,touches|
    garde=essai.call('direct shield',commandes,55,touches) do |frames|
      raise 'Unexpected projectile' if frames.values.any?{|f|
        f['Canal']!=0 || f['Orbe']!=0 || f['Action']==42
      }
    end
    garde.call(21..25,'Action',6)
    garde.call(42..46,'Action',0)
  end

  # Le premier gobelin approche. Tester le bout de la fente puis le corps à corps.
  [22,32,56].each do |depart|
    lame=essai.call('dagger',{depart=>0x80,depart+3=>0},depart+20)
    lame.call(depart+8..depart+11,'Bande',2)
    lame.call(depart+13..depart+17,'Bande',1)
  end

  serie=essai.call('combo',{10=>0x80,12=>0,16=>0x80,18=>0,22=>0x80,24=>0})
  serie.call(13..22,'Action',27)
  serie.call(19..26,'Pose',396)
  serie.call(21..28,'Pose',397)
  serie.call(30..40,'Action',28)
  serie.call(47..55,'Action',4)
end

Dir.mktmpdir('valbrume-joy-') do |w|
  disque="#{w}/empty.st"
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c")
  prog="#{w}/c/RAID.PRG"
  listing="#{w}/raid.lst"
  asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
  asm='vasmm68k_mot' unless File.executable?(asm)
  system(asm,'-DROUTE=1','-DRAID=1','-m68000','-Ftos','-nosym','-no-opt',
         '-L',listing,'-o',prog,'salle/salle.s',out:File::NULL,exception:true)
  sym=File.binread(listing).scan(/^(\w+) +0[02]:([0-9A-F]{8})$/).to_h.transform_values(&:hex)
  [['st',104,250],['ste',162,750]].each do |machine,rom,t|
    cmd=[File.join(ENV.fetch("NEOST_ROOT"),"build/neost-headless"),File.join(ENV.fetch("NEOST_ROOT"),"roms/tos#{rom}uk.img"),'--machine',machine,'--mem','1m',
         '--disk',disque,'--disk-ro','--gemdos',"#{w}/c",'--gemdos-ro','--auto','RAID.PRG']
    parcours(cmd,sym,prog,t)
    puts "#{machine} joystick 1 OK: title, start, greeting, movement, walk, double tap, jump, air hammer, high, low, charge, shield shortcuts, combo, manual turns, four-tick buffer"
  end
end
