require_relative 'pack'

module Pack68
  CODECS=%w[lz4-fastest lz4-normal lz4-smallest zx0 deflate arj7 strinkler lzma].freeze

  # Une ligne JSON par essai terminé pour reprendre les mesures longues.
  def self.compare(name,data,codecs=ARGV)
    raise 'Build probe before benchmarking' unless File.executable?("#{HOME}/probe")
    (codecs.empty? ? CODECS : codecs).each do |codec|
      info=pack(codec,data)
      puts JSON.generate(info.merge(file:name,seconds_8mhz:info[:cycles]/8e6))
      STDOUT.flush
    end
  end
end

if $PROGRAM_NAME==__FILE__
  input=ARGV.shift or abort 'Usage: bench.rb INPUT [CODEC ...]'
  Pack68.compare(input,File.binread(input))
end
