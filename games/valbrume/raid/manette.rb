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
  sondes=%w[Bilan Bande Coeurs X Etat Elan Hauteur Action Pose Inactif Charge Puissance Canal Orbe Energie Manche].flat_map do |nom|
    # Le mot de vie suit la position dans chaque fiche d'adversaire.
    adresse=base+sym.fetch(nom)+(nom=='Bande' ? 2 : 0)
    ['--probe',"#{nom}=#{adresse.to_s(16)}:#{nom=='Manche' ? 1 : 2}"]
  end
  essai=lambda do |nom,entrees,fin=80|
    # Le premier front lance la partie. Relâcher avant le premier mouvement.
    actions={0=>0x80,4=>0}.merge(entrees)
    commandes=actions.flat_map{|n,v|['--joy-at',(t+n).to_s,'%02x'%v]}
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
    test
  end

  # Après la première vague, personne ne peut interrompre le salut.
  attente={}
  14.times{|i|attente[15*i]=0x80;attente[15*i+4]=0}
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

  charge=essai.call('hammer',{10=>0x80,60=>0})
  charge.call(12..14,'Pose',528)
  charge.call(58..61,'Charge',48..50)
  # Une fois le bras tendu, aucun retour avant le relâchement.
  (28..59).each{|n|charge.call(n..n,'Pose',341)}
  charge.call(61..66,'Action',20)
  charge.call(61..66,'Puissance',48..50)

  # Armer au neutre, tirer en arrière puis relâcher la direction.
  # Le bouclier doit encaisser plusieurs assauts sans dépenser la charge.
  ecu=essai.call('shield',{10=>0x80,30=>0x84,40=>0x80,270=>0},285)
  ecu.call(24..29,'Charge',10..20)
  ecu.call(33..36,'Action',6)
  ecu.call(50..55,'Pose',100)
  ecu.call(70..265,'Pose',104)
  ecu.call(268..270,'Coeurs',8)
  ecu.call(268..270,'Action',6)
  ecu.call(268..270,'Charge',0)
  ecu.call(274..277,'Action',0)
  ecu.call(274..277,'Orbe',0)

  orbe=essai.call('fireball',{10=>0x80,16=>0x88,22=>0x80,39=>0})
  orbe.call(17..25,'Canal',1)
  orbe.call(40..48,'Action',42)
  orbe.call(45..55,'Energie',27..31)
  orbe.call(45..55,'Orbe',180..300)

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
    puts "#{machine} joystick 1 OK: title, start, greeting, movement, walk, double tap, jump, high, low, charge, shield, fireball, combo"
  end
end
