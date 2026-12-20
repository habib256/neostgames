# Une cadence élevée ne détecte pas les retours en arrière. Vérifier la
# translation des arches et du sol sur 128 paires de trames successives.
require 'open3'
require 'tmpdir'
root=ENV.fetch('NEOST_ROOT')
disque=File.expand_path('../out/Continent.st',__dir__)
Dir.mktmpdir('valbrume-pont-') do |dir|
  prefix="#{dir}/pont"
  _,log,status=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos104uk.img",
    '--machine','st','--mem','1m','--disk',disque,'--disk-ro',
    '--joy-at','3600','80','--joy-at','3608','00','--key-hold','10','--scancode-at','4300','20',
    '--frames','6628','--shot-from','6500','--shot-every','1',prefix)
  raise log unless status.success? && !log.include?('halted')
  lignes=(6500..6628).map do |t|
    image=File.binread(format('%s%05d.ppm',prefix,t)).split("\n",4).last
    [130,190].map{|y|image.byteslice(((38+y)*416+48)*3,960)}
  end
  pont,sol=lignes.transpose.map do |bande|
    bande.each_cons(2).map.with_index do |(a,b),i|
      pas=[0,1].find{|d|a.byteslice(d*3,300*3)==b.byteslice(0,300*3)}
      raise "Scroll discontinuity at frame #{6501+i}" unless pas
      pas
    end
  end
  raise 'Bridge stopped' unless sol.sum==128
  raise 'Wrong bridge speed' if (pont.sum*2-sol.sum).abs>1
  puts "Bridge OK: #{pont.sum} px, ground #{sol.sum} px, no reverse or skipped steps"
end
