require 'zlib'
require 'stringio'
require 'tmpdir'
require_relative '../tools/toile'

NGTOOL = File.expand_path('../out/bin/ngtool', __dir__)

def png_chunk(type, bytes)
  [bytes.bytesize].pack('N') + type + bytes + [Zlib.crc32(type + bytes)].pack('N')
end

# Palette à indices stables. L'indice zéro est opaque, le dernier transparent.
def indexed_png(rows, depth=4)
  n = 1 << depth
  head = [rows.first.size, rows.size, depth, 3, 0, 0, 0].pack('NNC5')
  colors = n.times.flat_map{|i| [i*16, 255-i*16, 0]}.pack('C*')
  alpha = ([255]*(n-1)+[0]).pack('C*')
  data = rows.map do |row|
    "\0".b + [row.map{|c| (c < 0 ? n-1 : c).to_s(2).rjust(depth,'0')}.join].pack('B*')
  end.join
  "\x89PNG\r\n\x1a\n".b + png_chunk('IHDR',head) + png_chunk('PLTE',colors) +
    png_chunk('tRNS',alpha) + png_chunk('IDAT',Zlib.deflate(data)) + png_chunk('IEND','')
end

def fixture
  t = Toile.new(32, 13)
  t.r(0,0,16,1,0)
  t.disque(23,7,5,11)
  t.fil(9,3,14,9,5)
  t.p(31,12,8)
  t
end
