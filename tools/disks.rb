# Vérifier le contenu FAT sans dépendre de l'heure ni du numéro de série.
require 'open3'
require 'fileutils'
require 'digest'
Dir.chdir(File.expand_path('..',__dir__))
def contenu(disque)
  raise "Wrong geometry: #{disque}" unless File.size(disque)==720*1024
  liste,rc=Open3.capture2('mdir','-i',disque,'-b','-s','::')
  raise disque unless rc.success?
  noms=liste.lines.map(&:strip).reject{|s|s.end_with?('/')}.sort
  raise "Missing AUTO program" unless noms.any?{|s|s.match?(%r{^::/AUTO/\w+\.PRG$}i)}
  noms.map do |nom|
    data,rc=Open3.capture2('mtype','-i',disque,nom,binmode:true)
    raise nom unless rc.success? && !data.empty?
    [nom,Digest::SHA256.hexdigest(data)]
  end
end
mode=ARGV.fetch(0)
raise 'Expected demos, release or check' unless %w[demos release check].include?(mode)
FileUtils.mkdir_p('releases') if mode=='release'
{
 'VibeDemo'=>'demos/vibedemo/out/VibeDemo.st',
 'Megademo'=>'demos/neostmegademo/out/NeoST Megademo.st',
 'IronDawn'=>'demos/neostmegademo-belier/out/NeoST - Iron Dawn.st',
 'MegademoII'=>'demos/neostmegademo2/out/NeoST Megademo II.st',
 'Scrolling'=>'demos/neostmegademo2/out/Scrolling.st',
 'Valbrume'=>'games/valbrume/out/Raid.st',
 'Etincelle'=>'games/etincelle/out/Etincelle.st'
}.each do |nom,image|
  next if mode=='check' && ENV['VALBRUME_I']=='1' && nom!='Valbrume'
  next if mode=='demos' && image.start_with?('games/')
  # La RC25 garde sa propre référence pendant que Valbrume.st distribue
  # encore la campagne précédente. Une publication conserve son nom usuel.
  reference=mode=='check' && nom=='Valbrume' ? 'Valbrume-RC25' : nom
  cible="releases/#{reference}.st"
  actuel=contenu(image)
  identique=File.file?(cible) && contenu(cible)==actuel
  unless identique
    abort "Disk mismatch: #{reference}" unless mode=='release'
    FileUtils.cp(image,cible)
  end
  puts "#{reference}: #{actuel.size} files OK"
end
