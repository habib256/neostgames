require 'tmpdir'
require 'json'
require 'fileutils'
require_relative '../tests/probe'
require_relative '../tools/profile'
require_relative '../tools/pack'

# Oracle indépendant des registres 68000, arithmétique modulo 2^32.
def draw(state,increment)
  state = (state+increment)&0xffffffff
  value = (state^(state<<7))&0xffffffff
  value ^= value>>16
  [state,(value^(value<<5))&0xffffffff]
end

def verify_replay(machine,samples)
  raise 'Expected two 12-step runs' unless samples.size==24
  samples.each_slice(12).with_index do |run,pass|
    score = 0
    logic = 0xfeedbeef
    visual = logic^0xa5a5a5a5
    run.each_with_index do |sample,i|
      sample.merge!(pass:pass,step:i)
      score += {0=>2,4=>128,5=>1}.fetch(i,0)
      8.times do
        logic,value = draw(logic,0x9e3779b9)
        score = (score+value)&0xffffffff
      end
      24.times{visual = draw(visual,0x6d2b79f5).first} if pass==1
      expected = [machine=='ste' ? 1 : 0,visual,logic,score]
      raise "Replay divergence #{sample}" unless sample[:state]==expected && sample[:seed]==0xfeedbeef
    end
  end
end

def raster(times)
  edges = times.fetch('Raster').map{|r|[r,r-times.fetch('Vertical').reverse.find{|v|v<r}]}
  # La référence précède le lancement du mixage. Écarter le retour au bureau.
  start = times.fetch('Video').find{|v|v>times.fetch('Restart').first}
  inside = edges.select{|r,_|r>=start && r<times.fetch('Succes').first}
  idle = edges.select{|r,_|r<start}.map(&:last)
  raise 'Missing timer B samples' unless idle.size>=5 && inside.size>=24
  loaded = inside.map(&:last)
  waiting = times.fetch('WaitColumn').zip(times.fetch('ColumnDone'))
  overlap = inside.count{|r,_|waiting.any?{|a,b|r.between?(a,b)}}
  {during_wait:overlap,reference_min:idle.min,loaded_max:loaded.max,max_delta:loaded.max-idle.min,samples:loaded.size}
end

Dir.mktmpdir do |w|
  File.write("#{w}/test.s",File.read('benchmarks/profile.s'))
  replay = {start:'Tick',finish:'Checkpoint',seed:'D6',state:{'D2'=>65535,'D3'=>0xffffffff,'D4'=>0xffffffff,'D5'=>0xffffffff}}
  labels = %w[Tick Checkpoint Video Capture Music Vertical Raster Restart WaitColumn ColumnDone]
  results = {}
  probe(w,labels,145,replay:replay,profile:->(sym){NgProfile.new(sym)}) do |machine,t,samples,profile|
    verify_replay(machine,samples)
    rows = profile.report(samples)
    raise "Missing calls #{rows.keys}" unless rows.fetch('Rare')[:calls]==2 && rows.fetch('NgRandomLogic')[:calls]==192
    raise 'Profile lost nested calls' unless rows.fetch('Game')[:children_cycles]>0 && rows.fetch('Rare')[:irq_cycles]>0
    raise 'Unexpected worst frame' unless rows.fetch('Tick')[:overruns]==2 && rows['Tick'][:worst][:step]==7
    tick = rows.fetch('Tick')
    raise 'Cycle accounting mismatch' unless tick.values_at(:self_cycles,:children_cycles,:irq_cycles).sum==samples.sum{|s|s[:cycles]}
    prg = File.binread("#{w}/c/TEST.PRG")
    resident = prg.unpack('@2N3').sum
    timer = raster(t)
    vbl = t['Video'].select{|v|v>t['Restart'].first && v<t['Succes'].first}
    raise 'Wrong VBL cadence' unless vbl.size>=26
    vbl.each do |v|
      dma,ym = %w[Capture Music].map{|k|t[k].find{|x|x>v}}
      raise 'Unexpected VBL order' unless dma && ym && dma<ym && ym-v<1500
    end
    raise 'Timer B never interrupted a Blitter wait' if machine=='ste' && timer[:during_wait]==0
    results[machine] = {prg_bytes:prg.size,packed_bytes:RaidPack.compresse(prg).size,
      resident_bytes:resident,stack_peak_bytes:profile.stack_peak,peak_bytes:resident+profile.stack_peak,
      timer_b:timer,routines:rows,steps:samples}
    puts "#{machine}: 24 steps, max=#{tick[:max_cycles]} cycles, timer B delta=#{timer[:max_delta]} cycles, stack=#{profile.stack_peak} bytes"
  end
  FileUtils.mkdir_p('out')
  File.write(ENV.fetch('PROFILE_REPORT','out/profile.json'),JSON.pretty_generate(results)+"\n")
end
