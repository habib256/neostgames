# Parcours au joystick. Les bancs choisissent uniquement le départ.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))
STDOUT.sync=true

def passage(s)
  noms=%i[ObjetPort X ObstacleX FaitLieu PV PV2 PV3 PV4 Coeurs Interactions
          RetourFut Hauteur AlertePort TempsGlace GlaceY]
  s.serveur(noms) do |io|
    avance=lambda do |j,n|
      io.puts 'joy %02x'%j
      raise 'Joystick failed' unless io.gets.start_with?('ok')
      io.puts "run #{n}"
      io.gets.scan(/(\w+)=0x(\h+)/).to_h.transform_keys(&:to_sym).transform_values(&:hex)
    end
    f=avance[0,s.origine+6]
    350.times do
      o=f[:ObjetPort]
      break if o.zero?
      d=f[:ObstacleX]-f[:X]
      if o==1 && d<=32
        avance[128,6]
        f=avance[0,21]
      elsif o==5 && f[:TempsGlace]>=36
        # Le fer atteint la pointe pendant la chute, jamais au plafond.
        raise 'Ice outside hammer arc' unless f[:GlaceY].between?(50,80)
        avance[129,6]
        f=avance[0,18]
      elsif [6,7].include?(o) && d<=(o==6 ? 48 : 38) && f[:RetourFut]==0
        avance[130,6]
        f=avance[0,18]
      elsif [8,10].include?(o) && d.between?(0,39) && f[:Hauteur]==0
        f=avance[9,14]
      else
        f=avance[o==4 && d<40 ? 10 : 8,4]
      end
    end
    io.puts 'quit'
    f
  end
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'uk',32) do |s|
    course=RouteValbrume.marche(6,8).transform_keys{|t| t==6 ? t : t-34}
    [0,80].each do |retard|
      a=s.parcours(525+retard,course.transform_keys{|t|t+retard},
        %i[ChronoQuai FaitLieu ObjetPort PV4 Artificier])
      raise 'Missing race clock' unless a.first[:ChronoQuai]>500
      attendu=retard.zero? ? [0,1,0,0,0] : [0,0,0,1,1]
      raise "Race result #{a.last}" unless a.last.values==attendu
    end
  end
  # Interactions, réussite, message, puis PV des quatre postes.
  [[3,1,10,2,1,0,1],[2,1,11,4,3,0,0],[2,1,12,2,0,0,1],[1,0,13,4,4,0,1]].each_with_index do |attendu,i|
    SondeValbrume.essai(machine,'uk',33+i) do |s|
      f=passage(s)
      raise "Patrol #{33+i}: #{f}" unless f.values_at(:Interactions,:FaitLieu,:AlertePort,
        :PV,:PV2,:PV3,:PV4,:Coeurs,:ObjetPort)==attendu+[6,0]
    end
  end
  SondeValbrume.essai(machine,'uk',37) do |s|
    a=s.parcours(80,{},%i[Mode PV Coeurs DureeChoc])
    raise 'Trap did not stun' unless a.any?{|f|f[:Mode]==6 && f[:DureeChoc]>0}
    raise 'Trap hit twice' unless a.map{|f|f[:PV]}.uniq==[3,2] && a.last[:Coeurs]==6
  end
  puts "#{machine}: race, timeout, fire, ice, barrels, beacon and enemy stun OK"
end
