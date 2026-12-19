require_relative 'sample'
require_relative 'probe'
Dir.mktmpdir do |w|
  pcm = Array.new(2048){|i|i%16<8 ? 216 : 40}.pack('C*')
  convert(w,wav(pcm))
  File.write("#{w}/test.s",File.read('tests/dma.s'))
  probe(w,%w[Tick Trigger Playing Fallback],210,ym:true,sound:true) do |m,t|
    raise "#{m}: wrong driver" unless t['Playing'].size==(m=='ste' ? 2 : 0) && t['Fallback'].size==(m=='st' ? 2 : 0)
    rows = File.binread("#{w}/#{m}.ym").byteslice(34..).split("\0",4).last.bytes.each_slice(16).to_a
    first = rows.index{|r|r.first(4)==[120,2,43,3]}
    raise "#{m}: missing score" unless first
    51.times do |i|
      r = rows.fetch(first+i).first(11)
      r[7] &= 63
      effect = m=='st' && ((4...10).cover?(i) || (15...31).cover?(i))
      expected = [120+i,2,43,3,0,0,11,60,i<8 ? 6 : 0,0,0]
      expected[4,2],expected[7],expected[10] = [64,1],56,13 if effect
      raise "#{m}: YM drift at #{i}: #{r}" unless r==expected
    end
    audio = File.binread("#{w}/#{m}.wav")
    samples = audio.byteslice(audio.index('data')+8..).unpack('s<*')
    peaks = samples.each_slice(1920).map{|slice|slice.map(&:abs).max}
    raise "#{m}: expected stereo 48 kHz" unless audio.start_with?('RIFF') &&
      audio.byteslice(8,4)=='WAVE' && audio.unpack('v2V',offset:20)==[1,2,48000]
    # Le WAV et le journal vidéo ont des origines décalées de 1 à 2 trames.
    raise "#{m}: no sound" unless [5,6,16,24,27].all?{|i|peaks.fetch(first+i)>1000}
    raise "#{m}: stop ignored" unless peaks.fetch(first+12)<100
    raise "#{m}: missing silence" unless peaks.fetch(first+40)<10 && peaks[first+56,10].max<10
    # Le créneau DMA et le repli YM doivent tous deux produire environ 391 Hz.
    signal = samples.slice((first+16)*1920,10*1920).each_slice(2).map(&:first)
    crossings = signal.each_cons(2).count{|x,y|x<0 && y>=0}
    raise "#{m}: wrong playback rate #{crossings}" unless (75..81).cover?(crossings)
    puts "#{m}: #{m=='ste' ? 'DMA' : 'YM fallback'}, stop, restart, pitch, silence, YM6 and exit OK"
  end
end
