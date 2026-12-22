# Les bancs reprennent les formations réelles des champs et du marché.
# Seul le test du pont isole une cible à la limite du suivi de caméra.
require_relative 'sonde'
require_relative 'route_i'
require_relative 'controle_attente'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  # Une capture au début de la troisième étape, consigne affichée.
  SondeValbrume.essai(machine,'uk',38) do |s|
    t=s.origine+40
    prefixe=File.join(s.dossier,'hud')
    s.execute('--gemdos-ro','--frames',t.to_s,'--shot-from',t.to_s,'--shot-every','1',prefixe)
    vue=rendu(prefixe,t)
    coeurs=16.times.map{|y|vue.byteslice(y*960+16*3,80*3)}.join.scan(/.../mn)
    plein=File.binread('out/raid-hud.dat',128,2560)
    check_picture(coeurs,plein.bytes.each_slice(8).map{|ligne|ligne.pack('C*')*5}.join,'five hearts')
    legende(vue,1,'3/5  UP FIRE',112)
    a=s.parcours(140,{65=>129,71=>0},%i[Mode PV Mode2 PV2 Coeurs FoudrePrete Carambolages])
    raise 'No reaction to launch' unless a.any?{|f|f.values_at(:Mode,:PV,:Mode2)==[9,0,4]}
    raise 'Missing collision' unless a.last.values_at(:PV2,:Coeurs,:FoudrePrete,:Carambolages)==[2,5,1,1]
  end
  SondeValbrume.essai(machine,'uk',39) do |s|
    champs=%i[Coeurs FoudrePrete Mode]
    a=s.parcours(106,{88=>136,91=>129,98=>0},champs)
    b=s.parcours(106,{},champs)
    raise 'Missing high parry' unless a.last.values==[5,1,6] && b.last.values==[3,0,1]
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
    raise 'No patrol after escape' unless a.last.values==[0,0,4,2,0,1,5]
    raise 'Thief caught twice or missing' unless b.last.values==[1,1,0,0,0,0,5]
  end
  puts "#{machine}: uppercut, collision, high parry, bridge fall and market chase OK"
end
