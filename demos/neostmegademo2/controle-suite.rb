# Échantillons toutes les deux secondes, à distance des fondus au noir.
require 'digest'
dates = File.read('spectacle.h')[/^#define DATES (.*)$/,1].split(',').map(&:to_i)
%w[st ste].each do |modele|
  dossier = File.join(ARGV.fetch(0),modele)
  lire = lambda do |n|
    image = File.binread(format('%s/f%05d.ppm',dossier,n))
    raise 'Unexpected screen format' unless image.start_with?("P6\n416 285\n255\n")
    image.byteslice(15..-1)
  end
  origine = (2400..3600).step(100).find { |n| lire.call(n).start_with?("\x00\x00\x22".b) } - dates[1]
  son = File.binread(dossier+'/son.wav')
  raise 'Short audio' unless son.size > 120_000_000
  dates.each_cons(2).with_index do |(a,b),i|
    images = []
    son_present = false
    (origine+a+150..origine+b-150).step(100) do |t|
      n = (t/100)*100
      pixels = lire.call(n)
      images << Digest::SHA256.digest(pixels)
      bloc = son.byteslice(44+n*3835,19200).unpack('s<*')
      son_present ||= bloc.max-bloc.min > 100
      if [15,16].include?(i) && t>origine+a+600
        [20,250].each do |y|
          ligne = pixels.byteslice(y*416*3,416*3)
          raise "Missing border at #{n}, y=#{y}" if ligne==ligne.byteslice(0,3)*416
        end
      end
    end
    raise "Frozen scene #{i}" if images.uniq.size < 3
    raise "Silent scene #{i}" unless son_present
    puts "#{modele} scene #{i+1} OK (#{images.uniq.size} distinct samples)"
  end
  # Le point bouge, le décor autour du moniteur redevient identique.
  repere = origine/100*100+200
  decor = lire.call(repere).byteslice(180*416*3,416*3*40)
  raise 'Loop mismatch' unless decor==lire.call(repere+30000).byteslice(180*416*3,416*3*40)
  raise 'No desktop' unless lire.call(33000).scan(/\x00[\xee\xff]\x00/n).size > 40000
  puts "#{modele} loop and desktop OK"
end
