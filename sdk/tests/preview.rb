require_relative 'ngfixture'

# Suivre le centre de la pose puis son déplacement et la sortie bureau.
root = ENV.fetch('NEOST_ROOT')
Dir.mktmpdir do |w|
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  rows = Array.new(32){|y| Array.new(16,y<16 ? 2 : 3)}
  File.binwrite("#{w}/grid.png",indexed_png(rows))
  [['st',104,250,'masked','8'],['ste',162,750,'sparse','16']].each do |m,rom,t,format,shifts|
    system(NGTOOL,'anim',"#{w}/grid.png",'--frame','16x16','--format',format,
           '--shifts',shifts,'-o',"#{w}/grid.nga",exception:true)
    system({'PREVIEW_OUT'=>"#{w}/c/VIEW.PRG"},'ruby','examples/preview/build.rb',"#{w}/grid.nga",exception:true)
    system("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
           '--machine',m,'--mem','1m','--disk',disk,'--disk-ro',
           '--gemdos',"#{w}/c",'--gemdos-ro','--auto','VIEW.PRG',
           '--frames',(t+160).to_s,'--shot-from',t.to_s,'--shot-every','2',"#{w}/#{m}",
           '--key-hold','6','--scancode-at',(t+20).to_s,'39',
           '--scancode-at',(t+30).to_s,'3b','--scancode-at',(t+74).to_s,'3b',
           '--scancode-at',(t+112).to_s,'3b',
           '--joy-at',(t+46).to_s,'02','--joy-at',(t+50).to_s,'00',
           '--scancode-at',(t+56).to_s,'13',
           '--scancode-at',(t+65).to_s,'25',
           '--joy-at',(t+66).to_s,'08','--joy-at',(t+82).to_s,'00',
           '--scancode-at',(t+88).to_s,'13','--scancode-at',(t+98).to_s,'19',
           '--scancode-at',(t+138).to_s,'01',out:File::NULL,err:"#{w}/log",exception:true)
    badges = []
    frames = Dir["#{w}/#{m}*.ppm"].sort.map do |path|
      data = File.binread(path)
      raise 'Unexpected screen' unless data.start_with?("P6\n416 285\n255\n")
      badges << [1,9].map{|x|data.byteslice(15+3*(235*416+48+x),3).bytes.min>200}
      [[160,100],[192,100],[50,100],[192,112]].map{|x,y|data.byteslice(15+3*((38+y)*416+48+x),3).bytes}
    end
    [[20,true],[42,false],[63,true]].each do |i,force|
      expected = [true,force && m=='ste']
      raise "#{m}: F1 page rotation #{badges[i,4]}" unless badges[i,4]==[expected]*4
    end
    colors = frames[0..9].map(&:first).uniq
    raise 'No animation' unless colors.size==2 && colors.all?{|r,g,b|b==0 && [r,g].min==0 && [r,g].max>200}
    raise 'Pause ignored' unless frames[14..21].map(&:first).uniq.size==1
    raise 'Step ignored' unless frames[27][0]!=frames[20][0] && frames[27][0]==frames[31][0]
    raise 'Move or restoration failed' unless frames[44][3]==frames[31][0] && frames[44][0,3].uniq.size==1
    raise 'Replay did not rewind' unless frames[52]==frames[31]
    raise 'Replay did not restore movement' unless frames[64]==frames[44]
    raise 'Escape ignored' if frames.last[2]==frames.first[2]
    puts "#{m} preview: playback, pause, step, movement, replay, restoration and exit OK"
  end
end
