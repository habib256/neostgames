# Les bancs reprennent les formations réelles des champs et du marché.
# Seul le test du pont isole une cible à la limite du suivi de caméra.
require_relative 'sonde'
require_relative 'route_i'
require_relative 'controle_attente'
require_relative 'controle_ville'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  # Relancer la ville depuis le menu après la première entrée. Le pont
  # réutilise les deux banques pendant le dialogue du second départ.
  SondeValbrume.essai(machine) do |s|
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(4))
    s.serveur(%i[Secteur Panneau Bilan PauseRecit]) do |io|
      cmd=lambda do |line|
        io.puts line
        res=io.gets
        raise "#{line}: #{res}" unless res&.start_with?('ok')
        res
      end
      cmd.call("run #{s.origine+29}")
      [10,50,7,334].each_with_index do |n,i|
        cmd.call(i.even? ? 'joy 80' : 'joy 00')
        cmd.call("run #{n}")
      end
      verifie_ville(s,cmd)
      cmd.call('key make 01')
      cmd.call('run 10')
      cmd.call('key break 01')
      raise 'Missing city menu' unless cmd.call('run 40').include?('Panneau=0x0001')
      cmd.call('joy 80')
      cmd.call('run 10')
      cmd.call('joy 00')
      etat=cmd.call('run 350')
      raise "City restart failed: #{etat}" unless %w[Secteur=0x0004 Bilan=0x0000 PauseRecit=0x0000].all?{|v|etat.include?(v)}
      verifie_ville(s,cmd)
      cmd.call('quit')
    end
  end
  # Charger chaque difficulté depuis un profil V5, puis vérifier le plafond
  # dans le jeu et au premier retour de KO.
  SondeValbrume.essai(machine) do |s|
    [6,5,8].each_with_index do |coeurs,difficulte|
      File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(1,difficulte:difficulte,rangs:[]))
      a=s.parcours(1200,{29=>128,39=>0,89=>128,97=>0},%i[Difficulte VieMaxBram Coeurs Reprises Bilan])
      attendu=[difficulte,coeurs,coeurs]
      raise "Wrong starting health #{difficulte}" unless a[140].values_at(:Difficulte,:VieMaxBram,:Coeurs)==attendu
      reprise=a.drop(140).find{|f|f[:Reprises]==2 && f[:Bilan]==0}
      raise "Wrong retry health #{difficulte}" unless reprise && reprise.values_at(:Difficulte,:VieMaxBram,:Coeurs)==attendu
    end
  end
  # Une capture au début de la troisième étape, consigne affichée.
  SondeValbrume.essai(machine,'uk',38) do |s|
    t=s.origine+40
    prefixe=File.join(s.dossier,'hud')
    s.execute('--gemdos-ro','--frames',t.to_s,'--shot-from',t.to_s,'--shot-every','1',prefixe)
    vue=rendu(prefixe,t)
    coeurs=16.times.map{|y|vue.byteslice(y*960+16*3,96*3)}.join.scan(/.../mn)
    plein=File.binread('out/raid-hud.dat',128,2560)
    check_picture(coeurs,plein.bytes.each_slice(8).map{|ligne|ligne.pack('C*')*6}.join,'six hearts')
    legende(vue,1,'3/5  UP FIRE',112)
    a=s.parcours(140,{65=>129,71=>0},%i[Mode PV Mode2 PV2 Coeurs FoudrePrete Carambolages])
    raise 'No reaction to launch' unless a.any?{|f|f.values_at(:Mode,:PV,:Mode2)==[9,0,4]}
    raise 'Missing collision' unless a.last.values_at(:PV2,:Coeurs,:FoudrePrete,:Carambolages)==[2,6,1,1]
  end
  SondeValbrume.essai(machine,'uk',39) do |s|
    champs=%i[Coeurs FoudrePrete Mode]
    a=s.parcours(106,{88=>136,91=>129,98=>0},champs)
    # Feu avant Haut, dès les premiers tops ou après le signal de pleine charge.
    [86,70,34].each do |debut|
      g=s.parcours(106,{debut=>128,91=>129,98=>0},champs+%i[Charge Action HauteurEcu Hauteur])
      raise 'Missing neutral charge' unless g[90][:Charge]>0 && (debut!=34 || g[90][:Charge]>=48)
      raise 'Expected high guard' unless g[94..97].all?{|f|f.values_at(:Action,:HauteurEcu,:Charge,:Hauteur)==[6,1,0,0]}
      raise 'Missed high parry from charge' unless g.last.values_at(*champs)==[6,1,6]
    end
    b=s.parcours(106,{},champs)
    raise 'Missing high parry' unless a.last.values==[6,1,6] && b.last.values==[4,0,1]
  end
  # Une charge au début du quatrième combat doit projeter le premier
  # sur le second avant que l'un des deux puisse blesser Bram.
  SondeValbrume.essai(machine,'uk',41) do |s|
    a=s.parcours(150,{12=>128,66=>0},%i[Mode PV Mode2 PV2 Charge Carambolages Coeurs])
    raise 'Charge not ready' unless a.any?{|f|f[:Charge]>=48}
    raise 'Missing field relay' unless a.any?{|f|f.values_at(:Mode,:Mode2)==[12,13]}
    raise 'Bad charge outcome' unless a.last.values_at(:PV,:PV2,:Carambolages,:Coeurs)==[0,2,1,6]
  end
  SondeValbrume.essai(machine,'uk',40) do |s|
    a=s.parcours(140,{1=>129,7=>0},%i[Mode PV Exploits AvanceRaid])
    raise 'No ring out' unless a.any?{|f|f.values_at(:Mode,:PV)==[9,1]} &&
      a.any?{|f|f.values_at(:Mode,:PV)==[3,0]} && a.last.values==[0,0,1,1]
  end
  SondeValbrume.essai(machine,'uk',22) do |s|
    marche=RouteValbrume.marche(6,3).transform_keys{|t| t==6 ? t : t-34}
    course=marche.merge(385=>0,390=>8,395=>0,400=>8,435=>0)
    champs=%i[Echappee AvanceRaid PV PV2 PV3 PV4 Coeurs]
    a=s.parcours(525,marche,champs)
    b=s.parcours(525,course,champs)
    raise 'No patrol after escape' unless a.last.values==[0,0,4,2,0,1,6]
    raise 'Thief caught twice or missing' unless b.last.values==[1,1,0,0,0,0,6]
  end
  puts "#{machine}: uppercut, charged collision, high parry, bridge fall and market chase OK"
end
