require_relative '../tests/sample'
require_relative '../tests/probe'

[6258,12517,25033,50066].each_with_index do |hz,mode|
  Dir.mktmpdir do |w|
    convert(w,wav(Random.new(68000).bytes(32768),hz),hz)
    File.write("#{w}/test.s","NG_MIX_MODE equ #{mode}\n"+File.read('benchmarks/mix_rates.s'))
    probe(w,%w[Prime Ready Block Done],160) do |m,t|
      if m=='st'
        raise 'Unexpected DMA' unless t['Block'].empty?
        next
      end
      costs = t['Done'].zip(t['Block']).map{|a,b|a-b}
      raise 'Missing samples or missed deadline' unless costs.size==23 && costs.max<160256
      recovery = costs.delete_at(9)
      puts "ste #{hz} Hz prime=%d mean=%.1f worst=%d recovery=%d" %
        [t['Ready'].first-t['Prime'].first,costs.sum.to_f/costs.size,costs.max,recovery]
    end
  end
end
