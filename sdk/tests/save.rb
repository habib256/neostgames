require 'tmpdir'
require 'fileutils'
require 'zlib'

# Référence indépendante du code 68000, y compris pour les données
# incohérentes dont le CRC reste correct.
def record(game,version,generation,data)
  raw = [game,version,16+data.bytesize,generation].pack('a4nnN')+data
  raw+[Zlib.crc32(raw)].pack('N')
end

def ranks(rows)
  [rows.size].pack('n')+rows.map{|v,k|[v,k].pack('na2')}.join.ljust(12,"\0")
end

def coast(generation,speed:0,hold:2,colors:0,scores:[],times:[],game:'CRAD',version:1)
  record(game,version,generation,[speed,hold,colors].pack('n3')+ranks(scores)+ranks(times))
end

root = ENV.fetch('NEOST_ROOT')
Dir.mktmpdir do |w|
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  system({'COAST_MENU'=>'1','UI_OUT'=>"#{w}/ui"},'ruby','examples/ui/build.rb',out:File::NULL,exception:true)
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-no-opt','-nosym',
         '-o',"#{w}/SAVE.PRG",'tests/save.s',exception:true)
  [['st',104,270],['ste',162,770]].each do |m,rom,t|
    dir = "#{w}/#{m}"
    Dir.mkdir(dir)
    FileUtils.cp(["#{w}/ui/UI.PRG","#{w}/SAVE.PRG"],dir)
    base = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",'--machine',m,
            '--mem','1m','--disk',disk,'--disk-ro','--gemdos',dir]
    console = "#{w}/#{m}.txt"
    system(*base,'--auto','SAVE.PRG','--frames',(t+100).to_s,'--console-log',console,
           out:File::NULL,err:"#{w}/log",exception:true)
    raise "#{m}: commit status" unless File.binread(console).include?('SAVE OK')
    {'A'=>3,'B'=>2}.each do |name,n|
      raise "#{m}: slot #{name}" unless File.binread("#{dir}/#{name}.SAV")==record('TEST',3,n,[7+n].pack('n'))
    end
    a,b = [1,2].map{|i|"#{dir}/COAST#{i}.SAV"}
    run = lambda do |keys=[],ro:false,at:90|
      cmd = base+['--auto','UI.PRG','--frames',(t+at+110).to_s,'--key-hold','4',
                  '--screenshot',"#{w}/desktop"]
      cmd << '--gemdos-ro' if ro
      keys.each_with_index{|k,i|cmd.push('--scancode-at',(t+10+i*18).to_s,k)}
      cmd.push('--scancode-at',(t+at).to_s,'01')
      system(*cmd,out:File::NULL,err:"#{w}/log",exception:true)
      green = m=='st' ? "\x00\xee\x00".b : "\x00\xff\x00".b
      raise "#{m}: desktop not restored" unless File.binread("#{w}/desktop").scan(green).size>6000
      [a,b].map{|f|File.binread(f) if File.exist?(f)}
    end
    faster = %w[50 50 4d]
    longer = %w[50 50 50 4d]
    first = coast(1,speed:1)
    second = coast(2,speed:1,hold:3)
    raise "#{m}: idle write" unless run.call==[nil,nil]
    raise "#{m}: initial settings" unless run.call(faster)==[first,nil]
    raise "#{m}: saturated setting" unless run.call(faster)==[first,nil]
    raise "#{m}: settings not reloaded" unless run.call(longer)==[first,second]
    raise "#{m}: protected drive" unless run.call(longer,ro:true)==[first,second]
    # Le ST garde la préférence STE en mémoire sans l'activer.
    old = coast(3,colors:1,scores:[[6250,'BL']],times:[[12,'CU']])
    next_save = coast(4,colors:1,speed:1,scores:[[6250,'BL']],times:[[12,'CU']])
    File.binwrite(a,old)
    corrupt = coast(4,hold:5)
    corrupt.setbyte(15,4)
    [coast(4)[0,33],corrupt,coast(4)+"X",coast(4,hold:6),coast(4,scores:[[1250,'??']]),
     coast(4,scores:[[1250,'CU'],[2500,'CH']]),coast(4,times:[[90,'DS'],[80,'DG']])].each_with_index do |bad,i|
      File.binwrite(b,bad)
      raise "#{m}: recovery case #{i}" unless run.call(faster)==[old,next_save]
    end
    [coast(5,version:2),coast(5,game:'DEMO')].each do |other|
      File.binwrite(b,other)
      raise "#{m}: foreign data overwritten" unless run.call(faster)==[old,other]
    end
    File.binwrite(a,coast(0xffffffff,hold:5))
    File.binwrite(b,coast(0))
    raise "#{m}: generation rollover" unless run.call(faster)==[first,coast(0)]
    # Sélectionner la dernière scène. Vérifier la fusion avec les deux
    # classements chargés puis relancer sans rien modifier.
    File.binwrite(a,old)
    File.binwrite(b,next_save)
    saved,previous = run.call(%w[50 1c 48 48 1c],at:370)
    elapsed = saved&.unpack1('@38n')
    raise "#{m}: missing time" unless elapsed && elapsed>12
    expected = coast(5,speed:1,colors:1,scores:[[7500,'DG'],[6250,'BL']],times:[[12,'CU'],[elapsed,'DG']])
    raise "#{m}: ranks" unless [saved,previous]==[expected,next_save] && run.call==[expected,next_save]
    puts "#{m}: repeated commits, no-op, slot recovery, rollover, protected media and rankings OK"
  end
end
