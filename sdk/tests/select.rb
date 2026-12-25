require_relative '../tools/select'
require 'tmpdir'

# Un dernier fragment ne forme ni un groupe de pixels ni une ligne.
random=Random.new(68000)
odd=random.bytes(4103)
layout=NgSelect.columns(odd,160)
result=layout.data.dup
25.times do |y|
  20.times{|x|result[y*160+8*x,8]=layout.data[(x*25+y)*8,8]}
end
raise 'Bad column order' unless result==odd && layout.work==4000

# Motifs par colonnes, avec des blocs inégaux et une dernière ligne.
data=33.times.map{|y|16.times.map{|x|[x,x+y,0,x].pack('n4')}.join}.join
list=NgSelect.candidates(data,pitch:128,sector:512,strides:[2])
raise 'Incomplete codec set' unless list.map(&:codec).uniq.sort==
  %w[dense lazy lazy-direct lazy-fast optimal optimal-direct optimal-fast raid raid-direct raid-fast]
%w[plain pairs pairs-wide delta-2 delta-2+bytes columns-128 pairs+columns-128 split-2048 delta-2+split-2048].each do |filter|
  raise 'Missing layout' unless list.any?{|c|c.layout.name==filter}
end
strides=[2,4,6,8]
combined=NgSelect.candidates(odd,codecs:['optimal-direct'],strides:strides,
                             filters:strides.map{|s|"delta-#{s}+split-2048"})
raise 'Combined filter budget' unless combined.size==4 && combined.all?{|c|c.work==1024} &&
  combined.last.layout.data[-7..]==Prediction.new(odd).tap{|f|f.ajouter(0,4102,8,0)}.encoder[-7..]
# Au-delà de 65 536 tours, les deux adresses avancent en parallèle.
large=NgSelect.delta_inverse(65534+524288+2,65534)
raise 'Delta counter overflow' unless large.include?('adda.l #65534') &&
  large.scan(/move.w #(\d+),d3\s+bsr NgDelta4\+(\d+)/)==[%w[65535 0],%w[0 12]]
list.each do |c|
  raise 'Bad sector count' unless c.stored%512==0 && (c.stored-c.stream.size).between?(0,511)
  raise 'Bad memory count' unless c.ram==c.total+data.size+c.work+c.stack
  restored=c.codec=='dense' ? NgDense.unpack(c.stream) : RaidPack.verifie(c.stream)
  raise 'Bad candidate encoding' unless restored==c.layout.data
end
best=NgSelect.choose(list)
limited=NgSelect.candidates(data,codecs:%w[optimal-fast lazy-fast],filters:%w[plain pairs-wide])
raise 'Unsupported loaders considered' unless limited.map{|c|[c.layout.name,c.codec]}.sort==
  %w[pairs-wide plain].product(%w[lazy-fast optimal-fast])
limited.each do |legacy|
  direct=list.find{|c|c.layout.name==legacy.layout.name && c.codec==legacy.codec.sub('-fast','-direct')}
  raise 'Direct reader changed stream or grew' unless direct.stream==legacy.stream && direct.code.size<legacy.code.size
end
raise 'Size objective' unless best.total==list.map(&:total).min
raise 'RAM cap ignored' if NgSelect.choose(list,ram:list.map(&:ram).min-1)
raise 'Exact RAM cap' unless NgSelect.choose(list,ram:list.map(&:ram).min)
begin
  NgSelect.choose(list,max_ms:2)
  raise 'Missing timings silently ignored'
rescue RuntimeError=>e
  raise unless e.message=='Missing cycle measurements'
end
if ARGV.include?('--video')
  require_relative '../benchmarks/select'
  NgSelect.timed(list){|set|NgSelectBench.measure(data,set)}
  NgSelectBench.measure(odd,combined)
  raise 'Missing target' unless list.all?{|c|c.cycles.keys.sort==%w[st ste] && c.ms>0}
else
  # Durées synthétiques pour la politique seule, sans émulateur.
  list.sort_by(&:total).each_with_index{|c,i|c.cycles={'st'=>list.size-i,'ste'=>2*(list.size-i)}}
end
fastest=NgSelect.choose(list,fastest:true)
raise 'Wrong fastest' unless fastest.ms==list.map(&:ms).min
raise 'Worst target ignored' if NgSelect.choose(list,max_ms:fastest.ms*0.99)
raise 'Exact time cap' unless NgSelect.choose(list,max_ms:fastest.ms)
raise 'Read model' unless NgSelect.choose(list,rate:24).cost(24)==list.map{|c|c.ms+1000.0*c.total/24576}.min
copy=best.dup
copy.cycles=nil
NgSelect.timed([copy],{best.key=>best.cycles}){raise 'Unexpected remeasurement'}
raise 'Missing cached cycles' unless copy.cycles==best.cycles
copy=best.dup
copy.cycles=nil
copy.code=best.code+"\0\0"
NgSelect.timed([copy],{best.key=>best.cycles}){|fresh|raise unless fresh==[copy]; copy.cycles=best.cycles}
raise 'Stale loader cache' unless copy.cycles
Dir.mktmpdir do |w|
  NgSelect.write(best,"#{w}/scene",'Scene')
  src=File.binread("#{w}/scene.PAK")
  raise 'Stored size' unless src==best.stream.ljust(best.stored,"\0")
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Fbin','-no-opt',
         '-o',"#{w}/reader","#{w}/scene.i",exception:true)
  raise 'Loader binary' unless File.binread("#{w}/reader")==best.code
end
puts "Asset selection: #{list.size} candidates, alignment, memory, timing and loader OK"
