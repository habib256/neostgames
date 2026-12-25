require 'tmpdir'
require_relative '../tests/probe'
require_relative '../tools/pack'

# Programme minimal identique, sélection du pilote à l'assemblage.
def footprint(w,blitter)
  File.write("#{w}/size.s",<<~ASM)
    NG_SYSTEME equ 1
    NG_PAL equ 1
    NG_RESTORE equ 1
    NG_TRACES equ 1
    #{'NG_TRACE_UNROLL equ 1' if ENV['UNROLL']=='1'}
    #{'NG_BLITTER equ 1' if blitter}
        section text
        include "include/asm/neost.i"
    Demarre
        NgEntreePAL Retour
        lea Page,a0
        lea Fond,a1
        lea Liste,a2
        bsr #{blitter ? 'NgBlitTraces' : 'NgRestaureTraces'}
        NgSortiePAL
    Retour
        rts
        section bss
    EtatSysteme ds.b NG_SYSTEM_BYTES
    EtatExtensions ds.b NG_RESTORE_BYTES
    #{'EtatBlitter ds.b NG_BLITTER_BYTES' if blitter}
    Liste ds.b NG_TRACE_BYTES
    Page ds.b 32000
    Fond ds.b 32000
  ASM
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-nosym','-no-opt',
         '-o',"#{w}/size.prg","#{w}/size.s",exception:true)
  data = File.binread("#{w}/size.prg")
  puts "#{blitter ? 'blitter' : 'cpu'} prg=#{data.size} packed=#{RaidPack.compresse(data).size} bss=#{data.unpack1('N',offset:10)}"
end

# Même surface sur des largeurs différentes. La dernière bande touche la
# fin de la page. Les listes sont dupliquées avant chaque mesure.
cases = {}
[[1,1],[1,4],[1,8],[1,16],[1,32],[1,64],[1,100],[1,200],[16,2],[8,4],[7,32],[20,200]].each do |width,height|
  cases["#{width}x#{height}"] = [[(200-height)*160+160-width*8,width,height]]
end
16.times do |phase|
  cases["bands#{phase}"] = 8.times.map do |i|
    x = 80+phase+i*12
    [(1+i*4+i%2)*160+x/16*8,(x+11)/16-x/16+1,4-i%2]
  end
end
cases['overlap'] = [[0,5,8],[656,6,9],[320,3,2]]
cases['overflow'] = nil

Dir.mktmpdir do |w|
  [false,true].each{|flag|footprint(w,flag)}
  modes = cases.keys.to_h{|name|[name,2]}
  {'auto32'=>[1,'1x32'],'auto64'=>[1,'1x64'],'autoWide'=>[1,'16x2'],
   'autoFull'=>[1,'overflow'],'off'=>[0,'1x64'],'unknown'=>[3,'1x64']}.each do |name,(mode,source)|
    cases[name] = cases.fetch(source)
    modes[name] = mode
  end
  tables = cases.map do |name,list|
    words = list ? [list.size,*list.flatten] : [-1]
    [modes[name]].pack('n')+words.pack('n*').ljust(50,"\0")
  end.join
  File.binwrite("#{w}/tables.bin",tables)
  File.binwrite("#{w}/background.bin",Random.new(68000).bytes(32000))
  options = "Cases equ #{cases.size}\n"
  options << "NG_TRACE_UNROLL equ 1\n" if ENV['UNROLL']=='1'
  File.write("#{w}/test.s",options+File.read('benchmarks/blitter.s'))
  labels = %w[Cpu EndCpu Blit EndBlit NgBlitStart NgBlitIdle Hardware Serial EndSerial Blocking EndBlocking Parallel Work Barrier EndParallel
              CpuMask EndCpuMask BlitMask EndBlitMask CpuClear EndCpuClear BlitClear EndBlitClear]
  probe(w,labels,420,ym:true,joystick:true) do |m,t|
    ym = File.binread("#{w}/#{m}.ym").byteslice(34..).split("\0",4).last
    frames = ym.bytes.each_slice(16).count do |regs|
      regs[7] &= 63 if regs.size==16
      regs.first(11)==[91,1,14,2,63,3,7,56,8,7,6]
    end
    raise "#{m}: missing YM playback" unless frames>=100
    %w[Serial Blocking Parallel].each do |name|
      starts = t[name]
      ends = t["End#{name}"]
      raise "Missing #{name} samples" unless starts.size==16 && ends.size==16
      elapsed = ends.zip(starts).map{|a,b|a-b}
      puts "#{m} #{name} mean=%.1f worst=%d over_budget=%d" %
        [elapsed.sum/16.0,elapsed.max,elapsed.count{|c|c>160256}]
    end
    %w[Parallel Work Barrier EndParallel].each_cons(2) do |a,b|
      costs = t[b].zip(t[a]).map{|to,from|to-from}
      puts "#{m} #{a} to #{b} mean=%.1f worst=%d" % [costs.sum/16.0,costs.max]
    end
    if m=='ste'
      %w[Mask Clear].each do |op|
        costs = %w[Cpu Blit].map{|k|t["End#{k}#{op}"].fetch(0)-t[k+op].fetch(0)}
        puts "#{m} #{op} cpu=%d blitter=%d" % costs
      end
    end
    bands = []
    cases.each_with_index do |(name,list),i|
      cpu = t['EndCpu'].fetch(i)-t['Cpu'].fetch(i)
      start,finish = t['Blit'].fetch(i),t['EndBlit'].fetch(i)
      hardware = m=='ste' && (modes[name]==2 || name=='auto64')
      reported = t['Hardware'].any?{|c|c.between?(finish,t['Cpu'][i+1] || t['Serial'].first)}
      raise "#{m} #{name}: wrong indicator" unless hardware==reported
      inside = ->(label){t[label].select{|cycle|cycle.between?(start,finish)}}
      launches = inside.call('NgBlitStart')
      idle = inside.call('NgBlitIdle')
      # Le dernier lancement revient par NgBlitWait, inclus dans la mesure.
      idle << finish if hardware
      count = hardware ? (list || [nil]).size : 0
      raise "#{m} #{name}: wrong path" unless launches.size==count && idle.size==count
      busy = idle.zip(launches).sum{|a,b|a-b}
      sample = [cpu,finish-start,finish-start-busy,busy]
      if name.start_with?('bands')
        bands << sample
      else
        puts "#{m} #{name} cpu=%d selected=%d setup=%d launch_to_idle=%d" % sample
      end
    end
    puts "#{m} bands cpu=%.1f selected=%.1f setup=%.1f launch_to_idle=%.1f worst=%d" %
      [*bands.transpose.map{|v|v.sum/16.0},bands.map{|v|v[1]}.max]
  end
end
