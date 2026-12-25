require_relative 'nga'

# Format interne de NgStrips. Garder la phase zéro et les limites visibles
# de chaque colonne. Les offsets dans la réserve sont connus à l'assemblage.
module NgStrips
  EMPTY = [65535,0,0,0,0].freeze
  module_function

  def encode(frames,width,height,shifts: 16,cache: false,compact: false)
    raise ArgumentError, 'Choose compact or cache' if compact && cache
    raise ArgumentError, 'Invalid sprite geometry' unless width.between?(16,320) &&
      width%16==0 && height.between?(1,200) && [8,16].include?(shifts)
    raise ArgumentError, 'Invalid frame count' unless frames.size.between?(1,65535)
    last = width/16
    stride = height*10
    blank = EMPTY.pack('n5')*height
    pixels = blank.dup
    table = ''.b
    bounds = ''.b
    bytes = save = largest = 0
    seen = {}
    frames.each_with_index do |frame,index|
      raise ArgumentError, 'Invalid masked frame' unless frame.bytesize==(last+1)*stride*shifts
      # Format compact. La distance à la première pose suffit pour une
      # répétition. Zéro annonce la description d'une pose inédite.
      if compact
        if seen.key?(frame)
          bounds << [index-seen.fetch(frame)].pack('n')
          next
        end
        bounds << "\0\0"
      end
      unless seen.key?(frame)
        location = [16+8*frames.size+bounds.size,pixels.size-stride]
        # Une seule colonne vide en tête fournit les deux bords de chaque pose.
        columns = [Array.new(height,EMPTY)]
        last.times do |x|
          columns << height.times.map do |y|
            words = frame.unpack('n5',offset:(y*(last+1)+x)*10)
            raise ArgumentError, 'Colour under mask' unless words.drop(1).all?{|v|(v&words.first).zero?}
            words
          end
          pixels << columns.last.flatten.pack('n*')
        end
        columns << columns.first
        offsets = ''.b
        shifts.times do |phase|
          start = bytes
          offsets << [start].pack('N') unless cache || compact
          dx = phase*(16/shifts)
          saved = 0
          columns.each_cons(2).with_index do |(left,right),x|
            top = bottom = nil
            height.times do |y|
              pos = ((phase*height+y)*(last+1)+x)*10
              words = frame.unpack('n5',offset:pos)
              # Toute variante dessinée à la main doit rester dans sa banque.
              unless 5.times.all?{|i|words[i]==(((left[y][i]<<16 | right[y][i])>>dx)&65535)}
                raise ArgumentError, 'Sprite shifts differ from phase zero'
              end
              next if words.first==65535
              top ||= y
              bottom = y
            end
            length = top ? bottom-top+1 : 0
            bounds << (top || 0) << length
            bytes += 2
            next if length.zero?
            bytes += 2+12*length
            saved += 6+8*length
          end
          save = [save,saved].max
          largest = [largest,bytes-start].max
        end
        seen[frame] = compact ? index : (cache ? location.pack('N2') : offsets)
      end
      table << seen.fetch(frame) unless compact
    end
    bytes += frames.size*shifts*4 if compact
    raise ArgumentError, 'Split the sprite bank (offset overflow)' if bytes>0x7fffffff
    count = compact ? frames.size : seen.size
    header = [frames.size,last,0,stride,cache ? largest : count-1,16+table.size+bounds.size].pack('n2Nn2N')
    bytes = 16+2*largest if cache
    [header << table << bounds << pixels,bytes,save]
  end

  def from_nga(bank,cache: false,compact: false)
    anim = bank.is_a?(Nga) ? bank : Nga.new(bank)
    raise ArgumentError, 'Expected a masked NGA1' unless anim.sparse.zero?
    encode(anim.n.times.lazy.map{|i|anim.pose(i)},anim.width,anim.height,shifts:anim.shifts,cache:cache,compact:compact)
  end
end

if __FILE__==$PROGRAM_NAME
  require 'optparse'
  prefix = nil
  cache = false
  compact = false
  options = OptionParser.new do |opts|
    opts.banner = 'Usage: ruby tools/strips.rb [--compact | --cache] [--asm NAME] input.nga output.bin'
    opts.on('--cache'){cache = true}
    opts.on('--compact'){compact = true}
    opts.on('--asm NAME'){|name|prefix = name}
  end
  options.parse!
  source,dest = ARGV
  abort options.to_s unless ARGV.size==2 && !File.identical?(source,dest)
  abort 'Invalid label prefix' if prefix && !/\A[A-Za-z][A-Za-z0-9_]*\z/.match?(prefix)
  anim = Nga.new(File.binread(source))
  data,bytes,save = NgStrips.from_nga(anim,cache:cache,compact:compact)
  File.binwrite(dest,data)
  log = prefix ? $stderr : $stdout
  log.puts "Strips: #{File.size(source)} -> #{data.size} bytes, BSS: #{bytes}, optional save per draw: #{save}"
  if prefix
    {Width:anim.width,Height:anim.height,PivotX:anim.px,PivotY:anim.py,
     Frames:anim.n,Shifts:anim.shifts,StripBytes:bytes,SaveBytes:save}.each do |field,value|
      puts "#{prefix}#{field} equ #{value}"
    end
  end
end
