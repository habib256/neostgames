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
raise 'Expected demos, release, snapshot or check' unless %w[demos release snapshot check].include?(mode)
# releases ne contient que les productions terminées. Les autres disquettes
# vont dans out/tests et les candidates numérotées dans out/rc, hors de Git.
RELEASES=%w[Megademo]
{
 'VibeDemo'=>'demos/vibedemo/out/VibeDemo.st',
 'Megademo'=>'demos/neostmegademo/out/NeoST Megademo.st',
 'IronDawn'=>'demos/neostmegademo-belier/out/NeoST - Iron Dawn.st',
 'MegademoII'=>'demos/neostmegademo2/out/NeoST Megademo II.st',
 'Scrolling'=>'demos/neostmegademo2/out/Scrolling.st',
 'Valbrume'=>'games/valbrume/out/Raid.st',
 'Valbrume-II'=>'games/valbrume/out/Iles.st',
 'Etincelle'=>'games/etincelle/out/Etincelle.st'
}.each do |nom,image|
  publiee=RELEASES.include?(nom)
  next if mode=='check' && ENV['VALBRUME_I']=='1' && nom!='Valbrume'
  next if mode=='demos' && image.start_with?('games/')
  next if mode=='release' && !publiee
  next if mode=='snapshot' && publiee
  # Valbrume se compare à sa dernière candidate, pas à l'instantané de test.
  cible=if publiee then "releases/#{nom}.st"
        elsif mode=='check' && nom=='Valbrume' then 'out/rc/Valbrume-RC26.4.st'
        else "out/tests/#{nom}.st"
        end
  copie=%w[release snapshot].include?(mode)
  actuel=contenu(image)
  if !publiee && !copie && !File.file?(cible)
    # Un clone neuf ne possède pas les références locales de développement.
    puts "#{nom}: #{actuel.size} files, no local reference (#{cible})"
    next
  end
  identique=File.file?(cible) && contenu(cible)==actuel
  unless identique
    unless copie
      abort "Disk mismatch: #{cible}" if publiee
      # Une production en développement s'écarte normalement de sa référence.
      puts "#{nom}: #{actuel.size} files, differs from #{cible} (in development)"
      next
    end
    FileUtils.mkdir_p(File.dirname(cible))
    FileUtils.cp(image,cible)
  end
  puts "#{nom}: #{actuel.size} files OK (#{cible})"
end
