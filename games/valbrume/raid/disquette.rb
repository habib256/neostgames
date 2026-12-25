# Démarrage par AUTO avec le lecteur A émulé, sans accélération FDC.
require 'fileutils'
require 'open3'
require 'tmpdir'
require_relative 'controle_quais'

root = ENV.fetch('NEOST_ROOT')
source = File.expand_path('../out/Raid.st', __dir__)

# Le premier épisode se construit et se teste sans les banques du II.
images={'Continent'=>%w[VAL.PAK PORT.PAK]}
images['Iles']=%w[MER.PAK MINES.PAK] unless ENV['VALBRUME_I']=='1'
images.each do |nom,banques|
  disque=File.join(File.dirname(source),"#{nom}.st")
  banques.each do |bank|
    bytes, status = Open3.capture2('mtype', '-i', disque, "::#{bank}", binmode: true)
    path = bank=='VAL.PAK' ? 'continent/VAL.PAK' : bank
    expected = File.binread(File.join(File.dirname(source), path))
    abort "Invalid disk bank: #{bank}" unless status.success? && !bytes.empty? && bytes == expected
  end
end

# Vérifier les deux destinations des escales (bas des vues, puis hauts).
# La disquette réserve la place à zéro, le banc GEMDOS garde ses images.
def escales(path)
  data=File.binread(File.join(__dir__,'../out',path))
  offset=512
  blocs=4.times.map do |i|
    size=data.unpack1("@#{4+8*i}N")
    offset+=size
    bloc=RaidPack.verifie(data.byteslice(offset-size,size))
    i<3 ? ControleQuais.plans(bloc) : bloc
  end
  blocs[2].byteslice(128*160..)+blocs[3]
end
vide="\0"*(6144+30720)
abort 'Unexpected sea artwork on disk' unless escales('continent/VAL.PAK')==vide
attendu=if ENV['VALBRUME_I']=='1'
  vide
else
  File.binread(File.join(__dir__,'../out/val.vue'),6144,3*128*160)+
    File.binread(File.join(__dir__,'../out/escales.dat'))
end
abort 'Wrong GEMDOS sea artwork' unless escales('VAL.PAK')==attendu

def capture(prefix, frame)
  data = File.binread(format('%s%05d.ppm', prefix, frame))
  header = data[/\AP6\n416 (?:285|276)\n255\n/]
  height = header&.split&.fetch(2).to_i
  raise "Invalid capture at frame #{frame}" unless header &&
    data.bytesize == header.bytesize + 416 * height * 3

  # Écarter les bordures et conserver les triplets RVB alignés.
  Array.new(200) do |y|
    data.byteslice(header.bytesize + ((height-247+y)*416+48)*3,320*3)
  end.join.scan(/.../mn)
end

# Entre l'arrivée des ravisseurs et leur sortie, chaque dessin dure
# quatre VBL ou un multiple. Les bornes peuvent couper une pose en deux.
def check_prologue(trace, machine, t)
  frames = trace.scan(/^probe frame=(\d+) screen=(\h+)/).to_h
  shots = (t-520...t-20).map { |n| frames.fetch(n.to_s) }
  runs = shots.chunk(&:itself).map { |_, group| group.length }
  raise "#{machine}: frozen prologue" if runs.size < 80
  bad = runs[1...-1].find { |n| n % 4 != 0 }
  raise "#{machine}: partial prologue frame (#{bad} VBL)" if bad
  puts "#{machine}: prologue cadence OK (#{runs.size-2} complete poses)"
end

# Vérifier la géométrie à l'écran indépendamment du générateur.
# Le cartouche commence juste après le filet de gauche et finit avant
# celui de droite. L'ombre d'un pixel fait partie du lettrage.
def check_subtitle(image,y0)
  fond=image[(y0+50)*320+98]
  encre=(98..221).select do |x|
    (50..59).any?{|y|image[(y0+y)*320+x]!=fond}
  end
  raise "Off-center subtitle: #{encre.first}..#{encre.last}" unless
    encre.first==101 && encre.last==218 && encre.first+encre.last==319
end

def check_loading(prefix, machine, t)
  titre=File.binread(File.join(__dir__,'../out/titre.dat'))
  tableau=File.binread(File.join(__dir__,'../out/attente.vue'))
  raise 'Invalid packed title' unless tableau.start_with?(titre) && tableau.bytesize==32000
  image=capture(prefix,t-2500)
  encres=check_picture(image,tableau,'opening artwork')
  check_subtitle(image,0)
  # La décompression anime uniquement la couleur de fond et les bordures.
  suite=capture(prefix,t-1500)
  raise "#{machine}: damaged loading title" unless image.each_index.all? do |i|
    image[i]==encres.fetch(0) || image[i]==suite[i]
  end
  bandes=(t-3300...t).step(100).any? do |n|
    pixels=File.binread(format('%s%05d.ppm',prefix,n)).split("\n",4).last
    (pixels.size/1248).times.map{|y|pixels.byteslice(y*1248,3)}.uniq.size>=5
  end
  raise "#{machine}: missing unpack rasters" unless bandes
  champs=capture(prefix,t+200)
  vue=File.binread(File.join(__dir__,'../out/val.vue'),108*160)
  check_picture(champs[67*320,108*320],vue,'fields preview')
  check_picture(champs.last(25*320),tableau.byteslice(175*160,25*160),'loading footer')
  raise "#{machine}: unstable fields preview" unless champs==capture(prefix,t+400)
  puts "#{machine}: opening artwork, fields and loading caption OK"
end

# Les lignes du menu sont centrées : chercher le texte sur toute la
# rangée. Le fond se lit dans la marge de la barre de sélection.
def check_text(image,y,text)
  font=File.binread(File.join(__dir__,'../out/runes.fnt'))
  attendu=text.chars.map{|c|font.byteslice(8*(c.ord-32),8).bytes}.transpose.map{|r|r.pack('C*').unpack1('B*')}
  rangs=8.times.map do |j|
    ligne=image[(y+2+j)*320,320]
    ligne.map{|rgb|rgb==ligne[56] ? '0' : '1'}.join
  end
  trouve=(0..320-text.size*8).any?{|x|8.times.all?{|j|rangs[j][x,text.size*8]==attendu[j]}}
  raise "Wrong caption #{text.inspect}" unless trouve
end

[['st',104,'uk',3600],['ste',162,'uk',4100],
 ['st',104,'us',4300],['ste',162,'us',4900]].each do |machine,rom,zone,t|
  Dir.mktmpdir('valbrume-') do |dir|
    disk = File.join(dir, 'game.st')
    FileUtils.cp(source, disk)
    prefix = File.join(dir, machine)
    h=zone=='uk' ? 50 : 60
    debut=t+(h==50 ? 700 : 900)
    trace,log,status = Open3.capture3("#{root}/build/neost-headless", "#{root}/roms/tos#{rom}#{zone}.img",
           '--machine',machine,'--quartz','auto','--mem','1m','--disk',disk,'--disk-ro',
           '--frames',(debut+1450).to_s,'--shot-from',(t-3300).to_s,'--shot-every','100',prefix,
           '--joy-at', t.to_s, '80', '--joy-at', (t+8).to_s, '00',
           '--joy-at',(debut+220).to_s,'80','--joy-at',(debut+320).to_s,'00',
           '--joy-at',(debut+350).to_s,'02','--joy-at',(debut+420).to_s,'00',
           '--key-hold','10','--scancode-at',(debut+440).to_s,'50',
           # OPTIONS, puis DIFFICULTY sur la page des réglages.
           '--joy-at',(debut+460).to_s,'80','--joy-at',(debut+468).to_s,'00',
           '--joy-at',(debut+480).to_s,'02','--joy-at',(debut+488).to_s,'00',
           '--joy-at',(debut+520).to_s,'08','--joy-at',(debut+570).to_s,'00',
           '--joy-at',(debut+610).to_s,'04','--joy-at',(debut+630).to_s,'00',
           # BACK, puis PLAY.
           '--joy-at',(debut+640).to_s,'02','--joy-at',(debut+646).to_s,'00',
           '--joy-at',(debut+655).to_s,'02','--joy-at',(debut+661).to_s,'00',
           '--joy-at',(debut+670).to_s,'80','--joy-at',(debut+676).to_s,'00',
           '--joy-at',(debut+690).to_s,'80','--joy-at',(debut+700).to_s,'00',
           '--scancode-at',(debut+920).to_s,'01',
           '--joy-at',(debut+1030).to_s,'01','--joy-at',(debut+1040).to_s,'00',
           # QUIT rend le titre par défaut : choisir le bureau.
           '--joy-at',(debut+1060).to_s,'08','--joy-at',(debut+1070).to_s,'00',
           '--joy-at',(debut+1120).to_s,'80','--joy-at',(debut+1130).to_s,'00',
           '--probe-every','1','--probe','vbl=70:4')
    raise log unless status.success? && !log.include?('halted') && log.include?("@ #{h} Hz")
    check_prologue(trace, machine, t)
    check_loading(prefix, machine, t)

    # La vallée, les lettres du titre et le ciel du pont occupent des zones distinctes.
    prologue = capture(prefix, t-400)
    check_picture(prologue.first(68*320),File.binread(File.join(__dir__,'../out/matin.dat'),68*160),'windmill skyline')
    t=debut
    title=capture(prefix,t+200)
    check_picture(title[16*320,64*320],File.binread(File.join(__dir__,'../out/titre.dat')),'title')
    check_subtitle(title,16)
    check_text(capture(prefix,t+300),74,'PLAY')
    arena=capture(prefix,t+400)
    check_text(arena,98,'ARENA')
    check_text(arena,98,'< 1  FIELDS >')
    check_text(arena,183,'RANDOM FOES')
    check_text(capture(prefix,t+500),98,'NORMAL')
    check_text(capture(prefix,t+600),98,'HARD')
    game=capture(prefix,t+800)
    check_text(capture(prefix,t+1000),74,'PLAY')
    check_text(capture(prefix,t+1100),146,'QUIT')
    check_text(capture(prefix,t+1100),146,'DESKTOP')
    desktop=capture(prefix,t+1400)
    raise "#{machine}: missing prologue" unless prologue.uniq.size>=12
    raise "#{machine}: missing fields" unless title[84*320, 60*320].uniq.size>=12
    raise "#{machine}: path stopped" if title.last(16*320)==capture(prefix,t+100).last(16*320)
    raise "#{machine}: game did not start" unless game[32*320, 48*320].uniq.size>=12
    raise "#{machine}: not in the fields" unless game[84*320,60*320].zip(title[84*320,60*320]).count{|a,b|a==b}>17000
    green = machine == 'st' ? "\x00\xee\x00".b : "\x00\xff\x00".b
    raise "#{machine}: no desktop" unless desktop.count(green) > 40000
    puts "#{machine} #{h} Hz: floppy boot, prologue, title, menu, difficulty, play, ESC and quit OK"
  end
end
