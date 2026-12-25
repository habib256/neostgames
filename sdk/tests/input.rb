require 'tmpdir'
require_relative 'probe'

Dir.mktmpdir do |w|
  File.write("#{w}/test.s",File.read('tests/input.s'))
  calls = %w[Key Stick Read]
  probe(w,calls+calls.map{|op|"End#{op}"},155) do |m,times|
    costs = calls.map do |op|
      elapsed = times.fetch("End#{op}").zip(times.fetch(op)).map{|last,first|last-first}
      "#{op}=#{elapsed.min}..#{elapsed.max}"
    end
    puts "#{m}: shared actions, taps, directions and NGR1 OK (cycles #{costs.join(' ')})"
  end
end
