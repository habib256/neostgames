require_relative 'manifest'
require_relative 'probe'

Dir.mktmpdir do |w|
  list = asset_project(w)
  File.binwrite("#{w}/walk",['NGS1',1,0,0,1,0,0,0].pack('a4n*'))
  system(NGTOOL,'bank',"WALK=#{w}/walk",'-o',"#{w}/c/ANIM.NGB",out:File::NULL,exception:true)
  File.open(list,'a'){|f|f.puts 'ANIM WALK NGS1 1'}
  system(NGTOOL,'manifest',list,'--format','asm','-o',"#{w}/ids.i",out:File::NULL,exception:true)
  compile = lambda do |script,bit=1|
    File.write("#{w}/script",script)
    system(NGTOOL,'cutscene',"#{w}/script",'--manifest',list,'--scene',bit.to_s,
           '-o',"#{w}/scene.ngc",out:File::NULL,err:File::NULL)
  end
  ['call 1','wait 1','dialogue 2 RARE','sound 1 RARE','animate 1 HALL','fade 1 SHOP',
   'move 1 RARE -32769 0','wipe 1 MISSING',"fade 1 RARE\nwait 2","fade 1 RARE\ndelay 0",
   "fade 1 RARE\n"*2,"fade 1 RARE\n"+"wait 1\n"*4096].each do |bad|
    raise "Accepted #{bad[0,60]}" if compile.call(bad)
  end
  raise if compile.call('fade 1 RARE',3)
  raise unless compile.call((1..256).map{|i|"fade #{i} RARE"}.join("\n"))
  File.rename("#{w}/scene.ngc","#{w}/burst.ngc")
  raise unless compile.call(<<~SCRIPT)
    dialogue 1 RARE
    move 2 RARE 3 -3
    wait 2
    sound 3 HALL
    wait 1
    animate 4 WALK
    wait 3
    fade 5 RARE
    wait 4
    wait 5
    wipe 6 RARE
    delay 2
    backdrop 7 RARE
  SCRIPT
  File.write("#{w}/test.s",File.read('tests/cutscene.s'))
  probe(w,%w[Overlap Interrupted Finished],170) do |m,t|
    raise 'Unexpected timeline' unless t['Overlap'].size==7 && t['Interrupted'].size==7 && t['Finished'].size==2
    puts "#{m}: concurrent text and motion, waits, pause, 7 interruptions, replay and 256 operations OK"
  end
end
