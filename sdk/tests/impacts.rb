require_relative 'sample'
require_relative 'probe'
Dir.mktmpdir do |w|
  {'short'=>[128]*900,'long'=>[128]*3000,'impact'=>Array.new(256){|i|i%16<8 ? 255 : 0}}.each do |name,pcm|
    File.binwrite("#{w}/#{name}.ngp",convert(w,wav(pcm.pack('C*'))))
  end
  File.write("#{w}/test.s",File.read('tests/impacts.s'))
  labels = %w[Burst Begin Sync Output Ym Direct Deferred Render NgMixRequest NgMixService]
  probe(w,labels,190,ym:true,sound:true) do |m,t|
    rows = File.binread("#{w}/#{m}.ym").byteslice(34..).split("\0",4).last.bytes.each_slice(16).to_a
    first = rows.index{|r|r.first(4)==[90,2,43,3]}
    audio = File.binread("#{w}/#{m}.wav")
    values = audio.byteslice(audio.index('data')+8..).unpack('s<*').each_slice(2).map(&:first)
    raise "#{m}: missing markers" unless first && t['Sync'].size==2 && t['Output'].size==56
    55.times do |i|
      row = rows.fetch(first+i).first(11)
      row[7] &= 63
      expected = [90+i,2,43,3,0,0,11,60,4,0,0]
      expected[10] = 15 if [0,52].include?(i)
      if [12,13].include?(i)
        expected[4,2],expected[7],expected[10] = [64,1],56,15
      end
      raise "#{m}: music mismatch at #{i}: #{row}" unless row==expected
    end
    # Caler les horloges vidéo et WAV sur deux impulsions YM. Le seuil
    # dépasse le niveau de la musique seule. Un échantillon vaut 1/48 ms.
    onset = lambda do |frame|
      start = (first+frame-4)*960
      (start...start+960*8).find{|i|values.fetch(i).abs>2000} or raise "No pulse at #{frame}"
    end
    base = onset.call(0)
    ratio = (onset.call(52)-base).to_f/(t['Output'][52]-t['Output'][0])
    raise 'Unexpected WAV clock' unless (0.0059..0.0061).cover?(ratio)
    latency = lambda do |label,frame|
      at = t[label].fetch(0)
      # Origine commune : début de la macro de transmission du marqueur YM.
      ms = (onset.call(frame)-base-(at-t['Output'][0])*ratio)/48.0
      cost = t['Render'].fetch(frame)-at
      puts "%s %-8s onset=%.3f ms request=%d cycles" % [m,label,ms,cost]
      ms
    end
    raise 'YM impact delayed' unless (-0.1..2).cover?(latency.call('Ym',12))
    if m=='ste'
      raise 'Missing burst' unless t['Burst'].size==1
      direct = latency.call('Direct',24)
      deferred = latency.call('Deferred',36)
      raise 'Unexpected DMA lead' unless (50..70).cover?(direct)
      raise 'Unexpected queue delay' unless (32..48).cover?(deferred-direct)
    else
      raise 'DMA request on ST' unless t['Direct'].empty? && t['Deferred'].empty?
    end
  end
end
