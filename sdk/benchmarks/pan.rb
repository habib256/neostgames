require 'tmpdir'
require_relative '../tests/probe'
Dir.mktmpdir do |w|
  pans = (0..4).map{|i|[i,i]}+[[0,4]]
  a = Array.new(512){|i|i%16<8 ? 127 : -128}
  b = Array.new(512){|i|i%32<16 ? 127 : -128}
  reference = pans.flat_map do |x,y|
    mono = a.zip(b).map{|u,v|(u+v)>>1}
    stereo = a.zip(b).flat_map{|u,v|[(u*(4-x)+v*(4-y))>>3,(u*x+v*y)>>3]}
    mono+stereo
  end
  File.binwrite("#{w}/pans.bin",pans.flatten.pack('n*'))
  File.binwrite("#{w}/a.bin",a.pack('c*'))
  File.binwrite("#{w}/b.bin",b.pack('c*'))
  File.binwrite("#{w}/ref.bin",reference.pack('c*'))
  File.write("#{w}/test.s",File.read('benchmarks/pan.s'))
  probe(w,%w[Mono MonoEnd Stereo StereoEnd],220,ym:true,sound:true) do |m,t|
    if m=='st'
      raise 'Unexpected DMA' unless t['Stereo'].empty?
      next
    end
    rows = File.binread("#{w}/ste.ym").byteslice(34..).split("\0",4).last.bytes.each_slice(16).to_a
    wav = File.binread("#{w}/ste.wav")
    raise 'Unexpected WAV format' unless wav.start_with?('RIFF') &&
      wav.unpack('v2V',offset:20)==[1,2,48000]
    data = wav.byteslice(wav.index('data')+8..).unpack('s<*')
    levels = pans.each_index.map do |i|
      start = rows.index{|r|r.first(4)==[180+i,3,7,2]}
      raise 'No marker' unless start
      channels = data.slice((start+1)*1920,2*1920).each_slice(2).to_a.transpose
      raise 'Clipping or incomplete WAV' unless channels.size==2 &&
        channels.all?{|ch|ch.size==1920 && ch.all?{|v|v.abs<32767}}
      if i==5
        # A et B aux deux extrêmes, périodes de 16 puis 32 échantillons.
        crossings = channels.map{|ch|ch.each_cons(2).count{|x,y|x<0 && y>=0}}
        raise "Channel order #{crossings}" unless (15..16).cover?(crossings[0]) &&
          (7..8).cover?(crossings[1])
      end
      channels.map{|ch|Math.sqrt(ch.sum{|v|v*v}.to_f/ch.size)}
    end
    full = levels.first.first
    raise 'Missing sound' unless full>1000
    levels.take(5).each_with_index do |(left,right),i|
      raise "Pan #{i} mismatch" unless (left/full-(4-i)/4.0).abs<0.03 &&
        (right/full-i/4.0).abs<0.03 && (left-levels[4-i].last).abs<full*0.02
      puts "ste pan=#{i}/4 left=%.3f right=%.3f" % [left/full,right/full]
    end
    %w[Mono Stereo].each do |op|
      costs = t[op+'End'].zip(t[op]).map{|z,s|z-s}
      raise 'Incomplete timing' unless costs.size==pans.size && costs.all?{|c|c.between?(1,160256)}
      puts "ste #{op} 512 frames mean=%.1f worst=%d" % [costs.sum.to_f/costs.size,costs.max]
    end
  end
end
