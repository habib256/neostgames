require_relative 'ngfixture'
require_relative '../tools/strips'
require_relative '../tools/runs'

def reject_input
  yield
  raise 'Invalid input accepted'
rescue ArgumentError
end

# Relire les limites depuis les variantes complètes, indépendamment du
# décalage 68000, y compris les colonnes exclusivement transparentes.
def check_strips(frames,width,height,shifts)
  data,reserve,save = NgStrips.encode(frames,width,height,shifts:shifts)
  groups = width/16+1
  n,last,base,stride,unique,start = data.unpack('n2Nn2N')
  raise 'Bad strip header' unless [n,last,base,stride,unique]==[frames.size,groups-1,0,height*10,frames.uniq.size-1]
  blank = [65535,0,0].pack('nN2')*height
  raise 'Left guard' unless data.byteslice(start,stride)==blank
  seen = {}
  bounds = 16+n*shifts*4
  pixels = start+stride
  stream = maximum = 0
  frames.each_with_index do |frame,i|
    offsets = data.unpack("N#{shifts}",offset:16+i*shifts*4)
    if seen[frame]
      raise 'Duplicate frame' unless offsets==seen[frame]
      next
    end
    seen[frame] = offsets
    offsets.each_with_index do |offset,phase|
      raise 'Wrong strip offset' unless offset==stream
      used = 0
      groups.times do |x|
        column = height.times.map{|y|frame.byteslice(((phase*height+y)*groups+x)*10,10)}
        if phase.zero? && x<groups-1
          raise 'Wrong strip source' unless data.byteslice(pixels,stride)==column.join
          pixels += stride
        end
        rows = column.each_index.reject{|j|column[j].unpack1('n')==65535}
        length = rows.empty? ? 0 : rows.last-rows.first+1
        raise 'Wrong strip span' unless data.unpack('CC',offset:bounds)==[rows.first || 0,length]
        bounds += 2
        stream += length>0 ? 4+length*12 : 2
        used += 6+length*8 if length>0
      end
      maximum = [maximum,used].max
    end
  end
  raise 'Wrong strip budget' unless [bounds,pixels,stream,maximum]==[start,data.size,reserve,save]
  # La même description avec des renvois sur deux octets. L'ordre des
  # poses est conservé même si deux répétitions ne sont pas consécutives.
  small,arena,undo = NgStrips.encode(frames,width,height,shifts:shifts,compact:true)
  expected = ''.b
  at = 16+n*shifts*4
  frames.each_with_index do |frame,i|
    prev = frames.index(frame)
    expected << [i-prev].pack('n')
    next unless prev==i
    expected << data.byteslice(at,groups*shifts*2)
    at += groups*shifts*2
  end
  raise 'Invalid frame references' unless small.byteslice(16,expected.size)==expected &&
    small.unpack1('@12N')==16+expected.size && small.byteslice(16+expected.size..)==data.byteslice(start..)
  raise 'Invalid compact budget' unless undo==save && arena==reserve+n*shifts*4 &&
    small.size==data.size-n*(shifts*4-2)
  [data,reserve,save]
end

def check_runs(planar)
  data = NgRuns.encode(planar)
  raise 'Wrong group count' unless data.unpack1('n')*8==planar.size
  bytes = data.bytes.drop(2).each
  pixels = []
  while pixels.size<planar.size*2
    token = bytes.next
    first = second = token>>4
    count = 1+(token&15)
    if count==16
      extra = bytes.next
      if extra==255
        word = bytes.next*256+bytes.next
        second = word>>12
        count = word&4095
        raise 'Invalid pair run' if count<6
      else
        count += extra
      end
    end
    count.times{pixels << (pixels.size.even? ? first : second)}
  end
  begin
    bytes.next
    raise 'Trailing run data'
  rescue StopIteration
    # La dernière suite doit se terminer sur le dernier octet.
  end
  image = Toile.new(16,planar.size/8)
  image.l.replace(pixels.each_slice(16).to_a)
  io = StringIO.new(''.b)
  image.export(io)
  raise 'Run mismatch' unless io.string==planar
  data
end

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    tool = File.expand_path('../tools/strips.rb',__dir__)
    File.binwrite('sprite.png',indexed_png(fixture.l))
    [8,16].each do |shifts|
      system(NGTOOL,'anim','sprite.png','--frame','32x13','--pivot','7,8','--shifts',shifts.to_s,
             '-o','bank',exception:true,out:File::NULL)
      anim = Nga.new(File.binread('bank'))
      frame = anim.pose(0)
      blank = [65535,0,0].pack('nN2')*(frame.size/10)
      check_strips([blank,frame,frame,blank],32,13,shifts)
      data,reserve,save = check_strips([frame],32,13,shifts)
      system('ruby',tool,'--asm','Ship','bank','ship.bin',out:'ship.i',err:File::NULL,exception:true)
      constants = File.read('ship.i').scan(/^Ship(\w+) equ (\d+)$/).to_h.transform_values(&:to_i)
      raise 'CLI conversion' unless File.binread('ship.bin')==data && constants=={
        'Width'=>32,'Height'=>13,'PivotX'=>7,'PivotY'=>8,'Frames'=>1,
        'Shifts'=>shifts,'StripBytes'=>reserve,'SaveBytes'=>save}
      system('ruby',tool,'--compact','bank','small.bin',out:File::NULL,exception:true)
      raise 'Compact CLI' unless File.binread('small.bin')==NgStrips.from_nga(anim,compact:true).first
      reject_input{NgStrips.from_nga(anim,compact:true,cache:true)}
      raise 'Same file accepted' if system('ruby',tool,'bank','./bank',err:File::NULL)
      edited = frame.dup
      edited.setbyte(-1,edited.getbyte(-1)^1)
      [edited,frame.chop].each{|bad|reject_input{NgStrips.encode([bad],32,13,shifts:shifts)}}
      masked = blank.dup
      masked.setbyte(3,255)
      reject_input{NgStrips.encode([masked],32,13,shifts:shifts)}
    end
    # Déplacements de phase dépassant 64 Kio et compte de 200 lignes.
    large = StringIO.new(''.b)
    Toile.new(48,200,0).decalages(large)
    check_strips([large.string],48,200,16)
    planar = Random.new(68).bytes(800)+"\xff".b*32776+"\0".b*136+
      [0x5555,0xaaaa,0,0xffff].pack('n4')*512
    runs = check_runs(planar)
    File.binwrite('scene',planar)
    system('ruby',File.expand_path('../tools/runs.rb',__dir__),'scene','scene.rle',exception:true,out:File::NULL)
    raise 'Runs CLI mismatch' unless File.binread('scene.rle')==runs
    [0,7,65536*8].each{|size|reject_input{NgRuns.encode("\0"*size)}}
  end
end
puts 'Strips and planar runs: offsets, shared frames, save buffers and round trips OK'
