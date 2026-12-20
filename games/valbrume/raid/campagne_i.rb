# Traversée complète du premier disque sans accès direct, sans sondes
# d'écriture et sans instantané. Le seul périphérique utilisé est le manche.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

SondeValbrume.essai('st') do |s|
  champs=%i[Bilan Secteur Vague Port Reprises Coeurs NiveauMax Mana ForceSort
            Tempete Flacon Panneau RoiVie FilmMer Points PauseRecit Page]
  a=s.parcours(11879,RouteValbrume.recit,champs)
  actif=a.select{|f|f[:Bilan]==0 && f[:Vague].between?(1,6) && f[:Coeurs]>0}
  niveaux=actif.map{|f|[f[:Port]==1 ? 5 : f[:Secteur],f[:Vague]]}.uniq
  trajet=(1..5).flat_map{|s| (1..(s==4 ? 6 : 5)).map{|v|[s,v]}}
  raise "Incomplete campaign #{niveaux}" unless niveaux==trajet
  raise 'Lost a retry' unless actif.all?{|f|f[:Reprises]==3}
  raise 'Wrong unlock order' unless a.map{|f|f[:NiveauMax]}.uniq==[1,2,3,4,5]
  raise 'Missing potions' unless actif.map{|f|f[:Flacon]}.uniq.sort==[0,1,2]
  raise 'Missing magic levels' unless actif.map{|f|f[:Mana]}.uniq.sort==[0,1,2,3]
  raise 'King not defeated' unless a.any?{|f|f[:Bilan]==1 && f[:RoiVie]==0 && f[:NiveauMax]==5}
  raise 'Wrong ship sequence' unless a.map{|f|f[:FilmMer]}.uniq==[0,1,2,4]
  raise 'Lost score or no menu' unless a.last.values_at(:Panneau,:NiveauMax,:Points)==[1,5,39450]
  puts 'st: 25 waves, king, all five levels open, harbor ending and menu, 39450 points OK'
end
