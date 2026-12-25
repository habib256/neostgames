# Transcoder un décor planaire ST en suites horizontales d'indices.
# Une suite peut traverser les limites des mots et les fins de ligne.
module NgRuns
  module_function

  def encode(planar)
    raise ArgumentError, 'Expected 1..65535 complete planar groups' unless
      planar.bytesize.between?(8,65535*8) && planar.bytesize%8==0
    data = [planar.bytesize/8].pack('n')
    pixels = ''.b
    planar.unpack('n*').each_slice(4) do |a,b,c,d|
      15.downto(0) do |bit|
        pixels << (a[bit]+2*b[bit]+4*c[bit]+8*d[bit])
      end
    end
    i = 0
    while i<pixels.size
      first = second = pixels.getbyte(i)
      n = 1
      n += 1 while n<4095 && pixels.getbyte(i+n)==first
      if n==1 && i+1<pixels.size
        k = 2
        k += 1 while k<4095 && pixels.getbyte(i+k)==pixels.getbyte(i+k-2)
        if k>=6
          second = pixels.getbyte(i+1)
          n = k
        end
      end
      if n>270 || first!=second
        # L'alternance est calée sur les bits des plans, même si la suite
        # commence sur un pixel impair. Les aplats longs ont deux tons égaux.
        first,second = second,first if i.odd?
        data << (16*first+15) << 255 << (16*second+(n>>8)) << (n&255)
      elsif n>=16
        data << (16*first+15) << (n-16)
      else
        data << (16*first+n-1)
      end
      i += n
    end
    data
  end
end

if __FILE__==$PROGRAM_NAME
  src,dest = ARGV
  abort 'Usage: ruby tools/runs.rb input.bin output.rle' unless ARGV.size==2 && !File.identical?(src,dest)
  data = NgRuns.encode(File.binread(src))
  File.binwrite(dest,data)
  puts "Runs: #{File.size(src)} -> #{data.size} bytes"
end
