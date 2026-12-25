require_relative 'nga'

# Format interne de NgColumns, pour une banque assemblée avec le programme.
# Le dictionnaire est commun aux poses et aux décalages.
module NgColumns
  # Déplacements signés par multiples de 12, de -32760 à +32760.
  CENTER = 32760
  module_function

  def encode(frames, width, height, shifts: 16)
    raise ArgumentError, 'Invalid sprite geometry' unless width.between?(16,320) &&
      width%16==0 && height.between?(1,200) && [8,16].include?(shifts)
    raise ArgumentError, 'Invalid frame count' unless frames.size.between?(1,65535)
    groups = width/16+1
    table = ''.b
    start = 12+frames.size*shifts*4
    streams = ''.b
    seen = {}
    blocks = {}
    dictionary = ''.b
    frames.each do |frame|
      raise ArgumentError, 'Invalid masked frame' unless frame.bytesize==groups*height*shifts*10
      shifts.times do |phase|
        data = ''.b
        groups.times do |x|
          column = height.times.map do |y|
            pos = ((phase*height+y)*groups+x)*10
            frame.byteslice(pos,10)
          end
          top = column.index{|g|g.unpack1('n')!=65535}
          unless top
            data << [-1].pack('n')
            next
          end
          bottom = column.rindex{|g|g.unpack1('n')!=65535}
          data << [bottom-top,top*160].pack('n2')
          column[top..bottom].each do |g|
            offset = blocks[g] ||= begin
              mask,a,b = g.unpack('nN2')
              mask *= 65537
              raise ArgumentError, 'Colour under mask' unless ((a|b)&mask).zero?
              delta = dictionary.size-CENTER
              raise ArgumentError, 'Split the sprite bank (dictionary exceeds 64 KiB)' if delta>32767
              dictionary << [mask,a,b].pack('N3')
              delta
            end
            data << [offset].pack('n')
          end
        end
        table << (seen[data] ||= begin
          offset = start+streams.size
          streams << data
          [offset].pack('N')
        end)
      end
    end
    header = [frames.size,groups-1,start+streams.size+CENTER,0].pack('n2N2')
    header << table << streams << dictionary
  end

  # Variante préparée au chargement. Le groupe de la phase précédente
  # fournit quatorze ou quinze bits par mot, masque compris.
  def pack(bank, shifts: 16)
    raise ArgumentError, 'Invalid shift count' unless [8,16].include?(shifts)
    count,last,base,packed,first = bank.unpack('n2N3')
    raise ArgumentError, 'Expected a direct column bank' unless packed==0 &&
      count>0 && last.between?(1,20) && first==12+count*shifts*4 && base>=CENTER+first+2*(last+1)
    start = base-CENTER
    size = bank.bytesize-start
    raise ArgumentError, 'Invalid column dictionary' unless start.even? && size.between?(0,65532) && size%12==0
    step = 16/shifts
    keep = 65535>>step
    dictionary = bank.byteslice(start..)
    data = bank.byteslice(0,start)
    data[4,8] = [0,start].pack('N2')
    data << [dictionary.size/12].pack('n')
    previous = {}
    dictionary.unpack('n*').each_slice(6).with_index do |words,i|
      words.shift
      match = previous[words.map{|v|v&keep}]
      # À seize phases, le même mot tient la distance en unités de
      # quatre octets et les cinq bits à injecter. À huit phases, les
      # dix bits occupent un second mot et la distance est en octets.
      if match && i-match<=(step==1 ? 341 : 2730)
        pixels = words.each_with_index.sum{|v,j|(v>>(16-step))<<(step*j)}
        if step==1
          data << [((i-match)*3<<5)|pixels].pack('n')
        else
          data << [(i-match)*12,pixels].pack('n2')
        end
      else
        data << [32768,*words].pack('n6')
      end
      previous[words.map{|v|v>>step}] = i
    end
    [data,dictionary.bytesize]
  end

  def from_nga(bank, packed: false)
    anim = bank.is_a?(Nga) ? bank : Nga.new(bank)
    raise ArgumentError, 'Expected a masked NGA1' unless anim.sparse.zero?
    frames = anim.n.times.lazy.map{|i|anim.pose(i)}
    data = encode(frames,anim.width,anim.height,shifts:anim.shifts)
    packed ? pack(data,shifts:anim.shifts) : data
  end
end

if __FILE__==$PROGRAM_NAME
  require 'optparse'
  packed = false
  prefix = nil
  options = OptionParser.new do |opts|
    opts.banner = 'Usage: ruby tools/columns.rb [--packed] [--asm NAME] input.nga output.bin'
    opts.on('--packed'){packed = true}
    opts.on('--asm NAME'){|name|prefix = name}
  end
  options.parse!
  source,dest = ARGV
  abort options.to_s unless ARGV.size==2 && !File.identical?(source,dest)
  abort 'Invalid label prefix' if prefix && !/\A[A-Za-z][A-Za-z0-9_]*\z/.match?(prefix)
  anim = Nga.new(File.binread(source))
  data,bytes = NgColumns.from_nga(anim,packed:packed)
  File.binwrite(dest,data)
  log = prefix ? $stderr : $stdout
  log.puts "Columns: #{File.size(source)} -> #{data.size} bytes, dictionary BSS: #{bytes || 0}"
  if prefix
    {Width:anim.width,Height:anim.height,PivotX:anim.px,PivotY:anim.py,
     Frames:anim.n,Shifts:anim.shifts,DictionaryBytes:bytes || 0}.each do |field,value|
      puts "#{prefix}#{field} equ #{value}"
    end
  end
end
