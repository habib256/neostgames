require_relative 'manifest'
require_relative 'probe'
Dir.mktmpdir do |w|
  list = asset_project(w)
  File.binwrite("#{w}/c/BAD.NGB",File.binread("#{w}/c/B.NGB").chop)
  bad = File.binread("#{w}/c/B.NGB")
  bad.setbyte(-1,bad.getbyte(-1)^1)
  File.binwrite("#{w}/c/CRC.NGB",bad)
  budget = IO.popen([NGTOOL,'budget','--transition',list,'1','2','--ram','1m','--screens','96000',
                     '--audio','1180','--stack','4k','--scratch','8k'], &:read)
  raise 'Invalid transition budget' unless $?.success?
  peak = Integer(budget[/Total ram=(\d+)/,1])-96000-1180-4096-8192
  File.write("#{w}/test.s",File.read('tests/assets_scene.s'))
  trace = {start:'Open',finish:'Logged',seed:'D0',state:(1..7).map{|i|["D#{i}",0xffffffff]}}
  probe(w,%w[Open Opened Fast Found Logged Switch],140,replay:trace) do |m,t,samples|
    record = samples.fetch(0)
    log = "#{w}/#{m}.log"
    masks = record[:state].first(5)
    raise 'Peak mismatch' unless record[:state].last(2)==[peak,peak-File.size("#{w}/c/B.NGB")]
    File.binwrite(log,[record[:seed],*masks].pack('N*'))
    report,status = Open3.capture2(NGTOOL,'audit',list,log)
    raise "Missing undeclared dependency #{report}" unless status.exitstatus==2 &&
      report.include?('undeclared RARE scenes=00000002') && report.include?('unseen EXIT scenes=00000004') &&
      masks==[7,2,1,2,0]
    puts "#{m}: shared assets, A/B/A and audit OK, peak=#{peak} bytes, cycles open=#{t['Opened'][0]-t['Open'][0]} lookup=#{t['Found'][0]-t['Fast'][0]}"
  end
end

# Dernier identifiant, bit de scène fort et double sélection NG_BANK/NG_ASSET.
# L'index de descripteur tient encore dans le déplacement signé du 68000.
Dir.mktmpdir do |w|
  n = 4096
  names = n.times.map{|i|"R#{i}"}
  entries = names.map.with_index{|name,i|[name,12+24*n+2*i,1].pack('a16N2')}.join
  File.binwrite("#{w}/ALL.NGB",['NGB1',n,12+26*n].pack('a4NN')+entries+"x\0"*n)
  File.write("#{w}/max.txt",names.map{|name|"ALL #{name} RAW 2147483648"}.join("\n"))
  system(NGTOOL,'manifest',"#{w}/max.txt",'--format','asm','-o',"#{w}/ids.i",out:File::NULL,exception:true)
  File.write("#{w}/max.s",<<~ASM)
    NG_BANK equ 1
    NG_ASSET equ 1
        include "ids.i"
        section text
        include "include/asm/neost.i"
        move.l #NG_ID_R4095,d0
        move.l #NG_MASK_R4095,d2
        section data
        NgAssetTables
  ASM
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
         '-o',"#{w}/max.prg","#{w}/max.s",exception:true)
  puts 'NG_ASSET: 4096 entries, scene bit 31 and NG_BANK co-selection assembled'
end
