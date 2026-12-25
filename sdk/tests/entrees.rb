# Vérifier le résultat vidéo sans lire ni modifier la RAM du programme.
require 'tmpdir'
root=ENV.fetch('NEOST_ROOT')
Dir.mktmpdir do |w|
  disk="#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c")
  File.binwrite("#{w}/c/PAD.PRG",File.binread('examples/entrees/out/PAD.PRG'))
  [['st',104,250],['ste',162,750]].each do |m,rom,t|
    system("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
           '--machine',m,'--mem','1m','--disk',disk,'--disk-ro',
           '--gemdos',"#{w}/c",'--gemdos-ro','--auto','PAD.PRG',
           '--frames',(t+180).to_s,'--shot-from',t.to_s,'--shot-every','2',"#{w}/#{m}",
           '--joy-at',(t+2).to_s,'09','--joy-at',(t+18).to_s,'00',
           '--joy-at',(t+32).to_s,'80','--joy-at',(t+33).to_s,'00',
           '--key-hold','1','--scancode-at',(t+56).to_s,'39',
           '--scancode-at',(t+80).to_s,'4b','--scancode-at',(t+104).to_s,'1c',
           '--scancode-at',(t+126).to_s,'01',exception:true)
    frames=Dir["#{w}/#{m}*.ppm"].sort.map do |path|
      data=File.binread(path)
      raise 'Unexpected screen' unless data.start_with?("P6\n416 285\n255\n")
      [[120,76],[120,124],[88,100],[152,100],[216,100],[50,50]].map do |x,y|
        data.byteslice(15+3*((38+y)*416+48+x),3).bytes
      end
    end
    raise 'Missing frames' unless frames.size>=90
    lit=lambda{|rgb|rgb[0]==0 && rgb[1]>210 && rgb[2]>210}
    fire=lambda{|rgb|rgb[0]>210 && rgb[1]>130 && rgb[2]==0}
    raise 'Diagonal ignored' unless frames[7][0,4].map(&lit)==[true,false,false,true]
    raise 'Stuck input' unless frames[15]==frames.first
    raise 'Lost fire edge' unless frames[16..25].any?{|f|fire.call(f[4])}
    raise 'Stuck fire' if fire.call(frames[27][4])
    raise 'Space ignored' unless frames[28..37].any?{|f|fire.call(f[4])}
    raise 'Left ignored' unless frames[40..49].any?{|f|lit.call(f[2])}
    raise 'Enter ignored' unless frames[52..61].any?{|f|fire.call(f[4])}
    raise 'Stuck key' unless frames.values_at(39,51,62).all?{|f|f==frames.first}
    raise 'Escape ignored' if frames.last[5]==frames.first[5]
    puts "#{m} diagonal, release and one-frame fire, space, left, enter and escape OK"
  end
end
