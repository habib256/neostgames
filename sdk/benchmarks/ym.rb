require 'tmpdir'
require_relative '../tests/probe'
require_relative '../tools/pack'
require_relative 'ym_queue'

NGTOOL = File.expand_path('../out/bin/ngtool',__dir__)

FRAMES = 48
# Durée, période tonale, bruit, volume. La deuxième priorité peut
# interrompre la première, y compris au milieu d'un pas.
EFFECTS = {
  1 => [[2,280,8,12],[3,350,0,6],[1,0,0,7]],
  2 => [[3,0,19,15],[2,513,10,11],[3,730,0,7],[1,0,0,0]]
}

def score(name)
  if ENV[name]
    data = File.binread(ENV[name])
    raise "Expected at least #{FRAMES} raw YM frames" unless data.size%11==0 && data.size>=11*FRAMES
    return data.bytes.each_slice(11).map do |r|
      raise 'Invalid R0-R10 score' unless r.zip([255,15,255,15,255,15,31,63,31,31,31]).all?{|v,max| v<=max}
      r
    end
  end
  Array.new(FRAMES) do |i|
    # A, B ou aucun ne réserve le générateur de bruit.
    mixer = name=='ANIM_MUSIC' ? 56 : [48,40,56][i/4%3]
    [30+i,1,80,2,200-i,3,1+i%30,mixer,10,8,5+i%6]
  end
end

# Oracles calculés sur l'hôte sans relire les NGF1 du programme.
def mix(score,cues)
  pending = []
  priority = 0
  score.map.with_index do |row,i|
    event = cues[i]
    if event && (pending.empty? || event>=priority)
      priority = event
      pending = EFFECTS.fetch(event).flat_map{|ticks,*step| [step]*ticks}
    end
    next row if pending.empty?
    tone,noise,volume = pending.shift
    regs = row.dup
    regs[4,2] = [tone%256,tone/256] unless tone.zero?
    regs[6] = noise if noise>0 && (row[7]&24)==24
    regs[7] = (row[7]&27) | (tone.zero? ? 4 : 0) | (noise.zero? ? 32 : 0)
    regs[10] = tone.zero? && noise.zero? ? 0 : volume
    regs
  end
end

def check_dump(path,expected)
  ym = File.binread(path)
  magic,n,flags,drums,clock,hz,_,extra = ym.unpack('a12NNnNnNn')
  raise 'Expected raw PAL YM6' unless magic=='YM6!LeOnArD!' && flags==0 && drums==0 &&
    clock>0 && hz==50 && extra==0
  data = ym.byteslice(34..).split("\0",4)[3]
  raise 'Incomplete YM6 dump' unless data && data.size==n*16+4 && data.end_with?('End!')
  rows = data.byteslice(0,n*16).bytes.each_slice(16).to_a
  marks = rows.each_index.select{|i|rows[i].first(7)==[173,11,206,9,237,7,17]}
  raise "Unexpected sync markers #{marks}" unless marks.size==1 && marks.first>0
  start = marks.first
  original = rows[start-1][7]
  ports = original&192
  expected.each_with_index do |row,i|
    actual = rows.fetch(start+1+i)
    raise 'Unexpected port change' unless actual[14,2]==rows[start-1][14,2]
    raise 'Unexpected envelope write' unless actual[11,2]==rows[start][11,2] && actual[13]==255
    row.each_with_index do |v,r|
      v |= ports if r==7
      raise "#{path} frame #{i} R#{r}: #{actual[r]} != #{v}" unless actual[r]==v
    end
  end
  envelope = start+expected.size+1
  3.times do |i|
    actual = rows.fetch(envelope+i)
    wanted = [90,1,0,0,120,1,1,58|ports,16,0,16,52,1,i.zero? ? 10 : 255]
    raise "Envelope tick #{i}: #{actual.inspect}" unless actual.first(14)==wanted
  end
  tail = rows.fetch(envelope+3)
  raise 'Envelope period not restored' unless tail[11,2]==rows[start-1][11,2]
  raise 'PSG not restored' unless tail[7,4]==[original,0,0,0]
end

def run(w,animation,cues)
  name = animation ? 'animation' : 'replay'
  music = score(animation ? 'ANIM_MUSIC' : 'REPLAY_MUSIC')
  study_queue(music,EFFECTS)
  music = music.first(FRAMES)
  File.binwrite("#{w}/music.bin",music.flatten.pack('C*'))
  if animation
    commands = ['NGS1',FRAMES,0].pack('a4nn')
    FRAMES.times{|i|commands << [i%2,1,cues.fetch(i,0),0,0].pack('n5')}
  else
    commands = ['NGR1',0,50,FRAMES].pack('a4Nnn')
    FRAMES.times{|i|commands << [1,0,cues.fetch(i,0)].pack('nCC')}
  end
  File.binwrite("#{w}/commands.bin",commands)
  File.write("#{w}/test.s",(animation ? "ANIMATION equ 1\n" : '')+File.read('benchmarks/ym.s'))
  labels = %w[DebutReference FinReference DebutAudio Lance FinLance Mixage Ecrit FinAudio]
  probe(w,labels+%w[Enveloppe FinEnveloppe],250,ym:true) do |machine,t|
    check_dump("#{w}/#{machine}.ym",music+mix(music,cues))
    labels.each do |label|
      raise "Missing #{label}" unless t[label].size==(label.end_with?('Lance') ? cues.size : FRAMES)
    end
    durations = ->(a,b){t[b].zip(t[a]).map{|finish,start|finish-start}}
    base = durations.call('DebutReference','FinReference')
    audio = durations.call('DebutAudio','FinAudio')
    play = durations.call('Lance','FinLance')
    fx = durations.call('Mixage','Ecrit')
    periods = t['DebutAudio'].each_cons(2).map{|a,b|b-a}
    raise 'Skipped PAL frame' unless periods.all?{|p|p.between?(160000,161000)}
    raise 'Incomplete envelope probe' unless t['Enveloppe'].size==1 && t['FinEnveloppe'].size==1
    envelope = durations.call('Enveloppe','FinEnveloppe').fetch(0)
    printf "%s %-9s YM6 OK baseline=%.1f audio=%.1f peak=%d (%.2f%% VBL) play=%d..%d mix=%d..%d envelope=%d cycles\n",
           machine,name,base.sum.fdiv(FRAMES),audio.sum.fdiv(FRAMES),audio.max,
           100.0*audio.max/periods.min,*play.minmax,*fx.minmax,envelope
  end
end

Dir.mktmpdir do |w|
  effects = %w[step hit].map.with_index do |name,i|
    File.write("#{w}/fx.txt",EFFECTS.fetch(i+1).map{|row|row.join(' ')}.join("\n"))
    system(NGTOOL,'fx',"#{w}/fx.txt",'-o',"#{w}/#{name}.ngf",exception:true)
    File.binread("#{w}/#{name}.ngf")
  end.join
  system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Fbin','-no-opt',
         '-o',"#{w}/code.bin",'asm/common/ymfx.i',exception:true)
  code = File.binread("#{w}/code.bin")
  {'NG_YMFX'=>code,'NGF1'=>effects,'combined'=>code+effects}.each do |name,data|
    puts "#{name} raw=#{data.size} raidpack=#{RaidPack.compresse(data).size} bytes"
  end
  run(w,true,{2=>1,12=>1,22=>1,32=>1})
  run(w,false,{1=>1,3=>2,5=>1,8=>2,21=>1,34=>2})
end
