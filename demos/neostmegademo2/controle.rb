# Une couleur de cuivre pulse sur la noire. Pour mesurer le mouvement seul,
# retenir le rouge, invariant sur ces pistes, hors des lignes de changement de palette.
require 'digest'
%w[st ste].each do |modele|
  dir = File.join(ARGV.fetch(0),modele)
  decalage = modele == "ste" ? 500 : 0
  pages = {}
  debut = nil
  (200..2450).each do |t|
    ecran = File.binread(format('%s/f%05d.ppm',dir,t+decalage))
    raise 'Unexpected format' unless ecran.start_with?("P6\n416 285\n255\n")
    debut ||= t if ecran.byteslice(15,3)=="\x00\x00\x22".b && ecran.include?("\x00\x44\x44".b)
    next unless debut
    lignes = (0...200).step(5).map { |y| ecran.byteslice(15+((41+y)*416+48)*3,960) }
    rouge = lignes.join.unpack('Cxx'*12800).pack('C*')
    pages[t] = Digest::SHA256.digest(rouge)
  end
  raise 'No playback' unless debut && debut+1536<2100
  2.times do |tour|
    a = debut+tour*768
    durees = (a...a+768).chunk { |t| pages.fetch(t) }.map { |_,g| g.length }
    puts format('%s from frame %d, %d pages, %.2f fps, longest hold %d',modele,a+decalage,durees.size,durees.size/15.36,durees.max)
    raise 'Slow 3D rendering' if durees.size<192 || durees.max>6
  end
  raise 'Pause failed' unless (2150..2199).map{|t|pages[t]}.uniq.size == 1
  raise 'No camera response' if pages[2190]==pages[2320]
  bureau = File.binread(format('%s/f%05d.ppm',dir,2750+decalage))
  raise 'No desktop' unless bureau.scan(/\x00[\xee\xff]\x00/n).size > 40000
  wav = File.binread(dir+'/son.wav')
  28.times do |j|
    bloc = wav.byteslice((debut+decalage+25+j*25)*3830,96000).unpack('s<*')
    raise 'Silent audio' if bloc.max-bloc.min < 100
  end
  puts "#{modele} camera, audio and desktop OK"
end
