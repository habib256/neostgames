# Fin du duel et déplacement du tireur. Tout passe par le manche.
require_relative 'sonde'
require_relative 'controle_attente'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(2))
    gestes={29=>128,39=>0,89=>128,96=>0,317=>8,405=>4,508=>8,578=>0}
    a=s.parcours(600,gestes,%i[CameraX A4 P4 Dir4 PV4 Mode4 T4 Artificier TirsArcher])
    # La caméra seule ne doit pas faire marcher un tireur ancré dans le décor.
    pas=a.each_cons(2).filter_map do |u,v|
      next if u[:CameraX]==v[:CameraX] || v[:Mode4]!=0 || v[:PV4]==0 || v[:Artificier]!=0
      next if u[:A4]+u[:CameraX]==v[:A4]+v[:CameraX]
      v[:P4]
    end
    raise "Archer sliding: #{pas}" unless pas.uniq.size>=4 && pas.all?{|pose|pose.between?(12,19)}
    raise 'Archer no longer shoots' unless a.last[:TirsArcher]>=2
    puts "#{machine}: archer footwork during camera tracking OK"
  end
  SondeValbrume.essai(machine,'uk',2) do |s|
    gestes={1=>8,48=>0,69=>2,76=>0,102=>128,130=>0,178=>128,216=>0,
            266=>128,296=>0,332=>2,338=>0,366=>128,404=>0,510=>128,525=>0}
    prefixe=File.join(s.dossier,'couronne')
    args=gestes.flat_map{|t,v|['--joy-at',(s.origine+t).to_s,'%02x'%v]}
    debut=s.origine+490
    fin=s.origine+534
    trace=s.execute('--gemdos-ro','--frames',fin.to_s,*args,'--shot-from',debut.to_s,
      '--shot-every','1',prefixe,'--probe-every','1',*s.lectures(%i[RoiVie RoiPas Bilan PasScene]))
    raise 'No victory walk' unless trace.lines.last.include?('RoiVie=0x0000 RoiPas=0x000F Bilan=0x0001 PasScene=0x0003')
    # Le fragment à droite de Bram ne doit changer sur aucune des quatre
    # pages entre le bilan et les premiers pas vers le port.
    armure=(debut..fin).map do |t|
      image=rendu(prefixe,t)
      (150...169).map{|y|image.byteslice(960*y+3*239,3*55)}.join
    end
    raise 'Armor flicker during victory' unless armure.uniq.size==1
    puts "#{machine}: collapsed king stable through victory and exit OK"
  end
end
