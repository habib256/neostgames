require_relative 'sample'
require_relative 'probe'
require_relative '../benchmarks/mix_plot'
Dir.mktmpdir do |w|
  entries = []
  assets = []
  [1022,1024,1026].each_with_index do |length,i|
    a = Array.new(length){|j|j%16<8 ? 127 : -128}
    b = Array.new(3072){|j|j%32<16 ? 91 : -90}
    a,b = b,a if i==1
    ref = Array.new(6000){|j|((a[j] || 0)+(b[j] || 0))>>1}
    [a,b].each_with_index do |voice,v|
      data = convert(w,wav(voice.map{|x|x+128}.pack('C*')))
      File.binwrite("#{w}/s#{i}#{v}",data)
      assets << "S#{i}#{v} incbin \"s#{i}#{v}\""
    end
    File.binwrite("#{w}/r#{i}",ref.pack('c*'))
    assets << "R#{i} incbin \"r#{i}\""
    entries << "    dc.l S#{i}0,#{a.size+12},S#{i}1,#{b.size+12},R#{i}"
  end
  File.write("#{w}/cases.i",(['Cases']+entries+assets).join("\n")+"\n")
  File.write("#{w}/test.s",File.read('tests/mix.s'))
  trace = {machine:'ste',start:'Block',finish:'Done',seed:'D4',state:[['D0',65535],['D1',65535],['D2',65535],['D3',65535],['D5',65535]]}
  probe(w,%w[Block Done Next Loop Unavailable Fail],285,ym:true,sound:true,replay:trace) do |m,t,samples|
    if m=='st'
      raise unless t['Unavailable'].size==1 && samples.empty?
      puts 'st: unavailable mixer OK'
      next
    end
    raise 'Missing DMA updates' unless samples.size==117
    trials = samples.each_slice(39).to_a
    trials.each_with_index do |trial,i|
      previous = 378
      low = 378
      trial.zip((1..40).to_a-[6]).each do |sample,frame|
        count,read,written,step,minimum = sample[:state]
        low = [low,previous-read].min
        raise "Invalid DMA block #{sample}" unless sample[:seed]&65535==i && step==frame &&
          written-previous==count && written-read==378 && low==minimum && low>0 &&
          (frame==7 ? (240..252) : (100..132)).cover?(count)
        previous = written
      end
      costs = trial.map{|s|s[:cycles]}
      raise 'PAL budget exceeded' if costs.max>=160256
      puts "ste #{1022+i*2}: min=#{low} bytes, cycles mean=%.1f max=%d, late=1, underruns=0" %
        [costs.sum.to_f/costs.size,costs.max]
    end
    rows = File.binread("#{w}/#{m}.ym").byteslice(34..).split("\0",4).last.bytes.each_slice(16).to_a
    starts = rows.each_index.select{|i|rows[i].first(4)==[101,2,43,3]}
    audio = File.binread("#{w}/#{m}.wav")
    peaks = audio.byteslice(audio.index('data')+8..).unpack('s<*').each_slice(1920).map{|slice|slice.map(&:abs).max}
    raise 'Missing YM markers' unless starts.size==3
    starts.each do |first|
      40.times do |i|
        row = rows.fetch(first+i).first(11)
        row[7] &= 63
        step = i+1
        raise "YM6 mismatch #{i}: #{row}" unless row==[100+step,2,43,3,0,0,11,60,step<4 ? 5 : 0,0,0]
      end
      # Mesurer après les trois premières trames accompagnées au YM.
      raise 'Missing mixed voices' unless peaks[first+3,2].min>8000
      raise 'Missing solo voice' unless peaks[first+9,12].all?{|v|v.between?(2000,7000)}
      raise 'Missing final silence' unless peaks[first+30,8].max<10
    end
    mix_plot(trials,'out/dma-mix.svg')
    puts 'ste: reference bytes, guards, delayed update, fault stop, YM6 and WAV OK (out/dma-mix.svg)'
  end
end
