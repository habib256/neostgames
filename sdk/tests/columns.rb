require_relative 'ngfixture'
require_relative '../tools/columns'

# Reconstruire tous les mots de la banque sans réutiliser l'encodeur.
def check_columns(bank,shifts,frames,groups,height)
  count,last,base,packed = bank.unpack('n2N2')
  raise 'Invalid header' unless count==frames.size && last+1==groups && packed.zero?
  frames.each_with_index do |frame,i|
    shifts.times do |phase|
      pos = bank.unpack1('N',offset:12+(i*shifts+phase)*4)
      groups.times do |x|
        length = bank.unpack1('s>',offset:pos)+1
        pos += 2
        first = 0
        if length>0
          first = bank.unpack1('n',offset:pos)/160
          pos += 2
        end
        height.times do |y|
          block = [65535,0,0].pack('nN2')
          if y.between?(first,first+length-1)
            at = base+bank.unpack1('s>',offset:pos)
            raise 'Invalid dictionary mask' unless bank[at,2]==bank[at+2,2]
            block = bank[at+2,10]
            pos += 2
          end
          raise 'Column mismatch' unless block==frame[((phase*height+y)*groups+x)*10,10]
        end
      end
    end
  end
  compressed,bytes = NgColumns.pack(bank,shifts:shifts)
  source = compressed.unpack1('@8N')
  result = ''.b
  pos = source+2
  compressed.unpack1('n',offset:source).times do
    token = compressed.unpack1('n',offset:pos)
    pos += 2
    if token>=32768
      words = compressed.unpack('n5',offset:pos)
      pos += 10
    elsif shifts==8
      pixels = compressed.unpack1('n',offset:pos)
      pos += 2
      at = result.size-token
      words = result.unpack('n5',offset:at+2).each_with_index.map{|v,k|(v>>2)|(((pixels>>(2*k))&3)<<14)}
    else
      at = result.size-(token>>5)*4
      words = result.unpack('n5',offset:at+2).each_with_index.map{|v,k|(v>>1)|(token[k]<<15)}
    end
    result << [words.first,*words].pack('n6')
  end
  raise 'Packed dictionary mismatch' unless pos==compressed.size && result.size==bytes && result==bank[source..]
end

def pixels(anim,i)
  anim.rows(i).each_with_index.flat_map do |row,y|
    row.each_with_index.filter_map{|v,x|[x-anim.px,y-anim.py,v] if v>=0}
  end
end

Dir.mktmpdir do |w|
  Dir.chdir(w) do
    # La seconde case donne le bord droit, la troisième est vide.
    sheet = Toile.new(64,96)
    sheet.r(17,8,7,9,0)
    sheet.fil(21,46,36,51,9)
    File.binwrite('grid.png',indexed_png(sheet.l))
    %w[masked sparse].product([8,16]).each do |format,shifts|
      args = %W[anim grid.png --frame 64x32 --pivot 26,15 --format #{format} --shifts #{shifts}]
      [[],%w[--mirror --rotate -15 --steps 4],%w[--first 2]].each do |extra|
        full,small = [[],['--trim']].map do |crop|
          system(NGTOOL,*args,*extra,*crop,'-o','bank',exception:true,out:File::NULL)
          system(NGTOOL,'phases','bank',exception:true,out:File::NULL)
          Nga.new(File.binread('bank'))
        end
        raise 'Invalid crop' unless small.n==full.n && small.width<full.width && small.height<full.height
        raise 'X parity changed' if shifts==8 && (full.px-small.px).odd?
        raise 'Empty frame size' if full.n==1 && [small.width,small.height]!=[16,1]
        full.n.times do |i|
          raise 'Pixels moved relative to pivot' unless pixels(full,i)==pixels(small,i)
        end
        next unless format=='masked'
        data = NgColumns.from_nga(File.binread('bank'))
        check_columns(data,shifts,small.n.times.map{|i|small.pose(i)},small.width/16+1,small.height)
      end
    end
    # Cas limite à droite, où l'arrondi au groupe ne peut déborder de la source.
    sheet.p(63,31,0)
    File.binwrite('grid.png',indexed_png(sheet.l))
    system(NGTOOL,*%w[anim grid.png --frame 64x32 --count 1 --pivot 63,31 --trim -o bank],
           exception:true,out:File::NULL)
    edge = Nga.new(File.binread('bank'))
    raise 'Right edge lost' unless edge.rows(0).last.last==0 && edge.px==edge.width-1
    cli = ['ruby',File.expand_path('../tools/columns.rb',__dir__)]
    raw = NgColumns.from_nga(edge)
    packed,bytes = NgColumns.pack(raw)
    system(*cli,'bank','direct',out:File::NULL,exception:true)
    system(*cli,'--packed','--asm','Actor','bank','compact',out:'actor.i',err:File::NULL,exception:true)
    raise 'CLI conversion mismatch' unless File.binread('direct')==raw && File.binread('compact')==packed
    symbols = File.read('actor.i').scan(/^Actor(\w+) equ (\d+)$/).to_h.transform_values(&:to_i)
    raise 'Incorrect constants' unless symbols=={'Width'=>edge.width,'Height'=>edge.height,'Frames'=>1,
      'PivotX'=>edge.px,'PivotY'=>edge.py,'Shifts'=>16,'DictionaryBytes'=>bytes}
    raise 'Input overwritten' if system(*cli,'bank','./bank',err:File::NULL)
    [[packed,16],[raw.chop,16],['',16],[raw,8]].each do |bad,shifts|
      begin
        NgColumns.pack(bad,shifts:shifts)
        raise 'Invalid column bank accepted'
      rescue ArgumentError
        next
      end
    end
    repeated = NgColumns.encode([edge.pose(0)]*4,edge.width,edge.height)
    raise 'Repeated phases not shared' unless repeated.size==raw.size+3*16*4
    # Forcer les déplacements positifs et négatifs du dictionnaire.
    rng = Random.new(68)
    random_frame = ->{Array.new(3*70*16){[0,rng.rand(1<<32),rng.rand(1<<32)].pack('nN2')}.join}
    frame = random_frame.call
    check_columns(NgColumns.encode([frame],32,70),16,[frame],3,70)
    begin
      NgColumns.encode([frame,random_frame.call],32,70)
      raise 'Dictionary overflow accepted'
    rescue ArgumentError => error
      raise unless error.message.include?('dictionary')
    end
  end
end
puts 'Columns: cropped pivots, shifts, dictionary round trip and limits OK'
