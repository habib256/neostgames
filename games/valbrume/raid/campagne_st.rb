# Démarrage AUTO sur une copie de la disquette, sans profil préparé,
# sans adresses de sondes et sans accès en écriture au disque d'origine.
require_relative 'sonde'
require_relative 'route_i'
require_relative 'controle_quais'

source=File.expand_path(ARGV.fetch(0,File.join(__dir__,'../out/Continent.st')))
Dir.chdir(File.expand_path('..',__dir__))
root=ENV.fetch('NEOST_ROOT')
r=RouteValbrume
# Les captures tombent sur les multiples de 50. Aligner la fenêtre
# sur la capture précédant Feu, puis monter de Start Game à Quit.
fin=r::FIN/50*50
gestes=r.lecteur.merge(fin+190=>1,fin+198=>0,fin+240=>r::FEU,fin+250=>0)
Dir.mktmpdir('valbrume-story-') do |dir|
  disque=File.join(dir,'valbrume.st')
  FileUtils.cp(source,disque)
  args=gestes.sort.flat_map{|t,v|['--joy-at',t.to_s,'%02x'%v]}
  images=File.join(dir,'depart')
  trace,log,ok=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos104uk.img",
    '--machine','st','--quartz','auto','--mem','1m','--disk',disque,'--frames',(fin+990).to_s,
    '--probe-every','1','--probe','v=70:4','--shot-from',(fin-450).to_s,'--shot-every','50',images,*args)
  raise log unless ok.success? && log.include?('@ 50 Hz') && !log.include?('halted')
  legende(rendu(images,fin-100),184,'VALBRUME   -   THE END')
  # La grande voile passe devant le phare. Contrôler aussi les derniers
  # pixels de la coque lorsqu'elle sort du côté droit.
  depart=(fin-450..fin-200).step(50).map{|t|ControleQuais.navire(rendu(images,t),false)}
  raise 'Frozen ship' unless depart.each_cons(2).all?{|u,v|u<v}
  frames=trace.scan(/^probe frame=(\d+) screen=(\h+)/).to_h
  cadence=(fin-450..fin-250).map{|t|frames.fetch(t.to_s)}.each_cons(2).count{|x,y|x!=y}/4.0
  puts "st: ship ticks #{depart}, #{cadence} fps"
  raise 'Slow departure' if cadence<30
  legende(rendu(images,fin-100),185,'FIRE OR ESC FOR MENU')
  legende(rendu(images,fin+100),68,'START GAME',48)
  legende(rendu(images,fin+100),81,'11 BEACON',48)
  profil,etat=Open3.capture2('mtype','-i',disque,'::VALBRM1.SAV',binmode:true)
  raise 'Missing profile after full disk playthrough' unless etat.success?
  # Le profil distingue le record final du butin acquis à la mort du roi.
  raise 'Missing V5 records' unless profil.bytesize==74
  rangs=profil[30,11].bytes
  faits=profil[64,2].unpack1('n')
  raise 'Invalid stage records' unless rangs.all?{|r|r.between?(1,4)} && faits<=0x7ff
  attendu=SondeValbrume.profil(11,1,96450,butin:31050,rangs:rangs,medailles:[faits,0,0])
  raise "Wrong harbor profile #{profil.unpack('a4nnNn9C34n3N')}" unless profil==attendu
  puts 'st: disk boot, story, harbor ending, menu, quit and saved level 11 with 96450 points OK'
end
