# Démarrage par AUTO avec le lecteur A émulé, sans accélération FDC.
require 'fileutils'
require 'open3'
require 'tmpdir'

root = ENV.fetch('NEOST_ROOT')
source = File.expand_path('../out/Raid.st', __dir__)

# Le parcours s'arrête au village. Vérifier aussi les banques des actes suivants.
%w[PORT.PAK MINES.PAK].each do |bank|
  bytes, status = Open3.capture2('mtype', '-i', source, "::#{bank}", binmode: true)
  expected = File.binread(File.join(File.dirname(source), bank))
  abort "Invalid disk bank: #{bank}" unless status.success? && !bytes.empty? && bytes == expected
end

def capture(prefix, frame)
  data = File.binread(format('%s%05d.ppm', prefix, frame))
  header = "P6\n416 285\n255\n"
  raise "Invalid capture at frame #{frame}" unless data.start_with?(header) &&
    data.bytesize == header.bytesize + 416 * 285 * 3

  # Écarter les bordures et conserver les triplets RVB alignés.
  Array.new(200) do |y|
    data.byteslice(header.bytesize + ((38 + y) * 416 + 48) * 3, 320 * 3)
  end.join.scan(/.../mn)
end

[['st', 104, 3000], ['ste', 162, 3500]].each do |machine, rom, t|
  Dir.mktmpdir('valbrume-') do |dir|
    disk = File.join(dir, 'game.st')
    FileUtils.cp(source, disk)
    prefix = File.join(dir, machine)
    system("#{root}/build/neost-headless", "#{root}/roms/tos#{rom}uk.img",
           '--machine', machine, '--mem', '1m', '--disk', disk, '--disk-ro',
           '--frames', (t+1100).to_s, '--shot-from', (t-100).to_s, '--shot-every', '100', prefix,
           '--joy-at', t.to_s, '80', '--joy-at', (t+8).to_s, '00',
           '--joy-at', (t+400).to_s, '80', '--joy-at', (t+408).to_s, '00',
           '--scancode-at', (t+850).to_s, '01', exception: true)

    # La vallée, les lettres du titre et le ciel du pont occupent des zones distinctes.
    prologue = capture(prefix, t-100)
    title = capture(prefix, t+200)
    game = capture(prefix, t+600)
    desktop = capture(prefix, t+1000)
    raise "#{machine}: missing prologue" unless prologue.count("\x22\x66\x66".b) > 5000
    raise "#{machine}: missing title" unless title[20*320, 48*320].count("\x88\x44\x44".b) > 900
    raise "#{machine}: missing fields" unless title[124*320, 16*320].count("\x66\xaa\x66".b) > 1400
    raise "#{machine}: path stopped" if title.last(16*320) == capture(prefix, t+300).last(16*320)
    raise "#{machine}: game did not start" unless game[20*320, 48*320].count("\xee\xaa\x66".b) > 3000
    green = machine == 'st' ? "\x00\xee\x00".b : "\x00\xff\x00".b
    raise "#{machine}: no desktop" unless desktop.count(green) > 40000
    puts "#{machine}: floppy boot, prologue, title, game and desktop OK"
  end
end
