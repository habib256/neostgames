require 'tmpdir'
require 'digest'

root = ENV.fetch('NEOST_ROOT')
Dir.mktmpdir do |w|
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  [['st',104,200],['ste',162,700]].each do |m,rom,t|
    build = {'TARGET'=>m,'UI_OUT'=>"#{w}/c"}
    system(build,'ruby','examples/ui/build.rb',exception:true)
    command = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
               '--machine',m,'--mem','1m','--disk',disk,'--disk-ro',
               '--gemdos',"#{w}/c",'--gemdos-ro','--auto','UI.PRG']
    system(*command,'--frames',(t+1100).to_s,'--shot-from',t.to_s,'--shot-every','10',"#{w}/#{m}_",
           out:File::NULL,err:"#{w}/log",exception:true)
    # Les six pauses durent une seconde chacune. Comparer les images stables
    # et compter les scores distincts sans fixer la durée du démarrage TOS.
    frames = Dir["#{w}/#{m}_*.ppm"].sort.map{|path| File.binread(path)}
    stable = frames.chunk{|s|Digest::SHA256.digest(s)}.filter_map do |_,run|
      run.first if run.size>=4 && run.first!=frames.last
    end
    raise "#{m}: expected six scenes, got #{stable.size}" unless stable.size==6
    strip = ->(s,y,h){ s.byteslice(15+3*(38+y)*416,3*h*416) }
    raise 'Static score' unless stable.map{|s|strip.call(s,7,8)}.uniq.size==6
    raise 'Missing dialogue' unless stable.map{|s|strip.call(s,155,20)}.uniq.size==6
    raise 'Unexpected scenery' unless stable.map{|s|strip.call(s,24,120)}.uniq.size==2
    raise 'Unexpected palette' unless stable.first.byteslice(15+3*(70*416+50),3).bytes==
      (m=='st' ? [238,238,170] : [255,255,187])
    system(*command,'--frames',(t+220).to_s,'--scancode-at',(t+120).to_s,'39',
           '--shot-from',(t+210).to_s,'--shot-every','10',"#{w}/exit#{m}",
           out:File::NULL,err:"#{w}/log",exception:true)
    desktop = File.binread(Dir["#{w}/exit#{m}*.ppm"].last)
    raise 'Space exit mismatch' unless strip.call(desktop,60,120)==strip.call(frames.last,60,120)
    if ENV['COAST_SCRIPT']=='1'
      system(build.merge('COAST_SCRIPT'=>'0'),'ruby','examples/ui/build.rb',exception:true)
      system(*command,'--frames',(t+1100).to_s,'--shot-from',t.to_s,'--shot-every','10',"#{w}/ref#{m}_",
             out:File::NULL,err:"#{w}/log",exception:true)
      reference = Dir["#{w}/ref#{m}_*.ppm"].sort.map{|path|Digest::SHA256.file(path).digest}
      actual = frames.map{|frame|Digest::SHA256.digest(frame)}
      # Le retour au bureau dépend du chargement TOS. Comparer les six scènes et les deux premiers relevés du fondu final.
      last = frames.rindex(stable.last)+2
      differences = (0..last).reject{|i|reference[i]==actual[i]}
      raise "Playback differences #{m} #{differences}" unless differences.empty? && reference.size==actual.size
    end
    puts "#{m} UI: six scenes, scores, dialogue, palette and desktop exits OK"
  end
end
