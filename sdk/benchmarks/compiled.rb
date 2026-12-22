require 'tmpdir'
require_relative '../benchmarks/pose_compiler'
require_relative '../tools/pack'
require_relative '../tests/probe'
require_relative 'regions'

# Oracle pixel par pixel à partir de la seule phase zéro. Les huit octets de
# chaque groupe touché sont ensuite contrôlés et remis à leur valeur initiale.
def reference(rows,x,y)
  words = Hash.new{|h,k|h[k]=[0xa55a,0x55aa,0xa55a,0x55aa]}
  rows.each_with_index do |row,j|
    next unless (y+j).between?(0,199)
    row.each_with_index do |color,i|
      next if color<0 || !(x+i).between?(0,319)
      bits = words[(y+j)*160+(x+i)/16*8]
      bit = 1<<(15-(x+i)%16)
      4.times{|p|bits[p] = color[p]==1 ? bits[p]|bit : bits[p]&~bit}
    end
  end
  [words.size,*words.to_a.flatten]
end

def column_regions(rows)
  # Une colonne par groupe écran occupé après décalage. Ne restaurer que
  # l'intervalle de lignes compris entre les deux pixels extrêmes.
  16.times.map do |shift|
    (0..rows.first.size/16).filter_map do |g|
      left = g*16-shift
      ys = rows.each_index.select do |j|
        rows[j].each_index.any?{|i|i.between?(left,left+15) && rows[j][i]>=0}
      end
      [left,ys.first,16,ys.last-ys.first+1] unless ys.empty?
    end
  end
end

def footprint(w,pose,source)
  %w[Masked Sparse Compiled].to_h do |kind|
    asm = "    section text\n"
    asm << "    include \"asm/common/#{kind=='Sparse' ? 'sparse' : 'silhouette'}.i\"\n"
    asm << source if kind=='Compiled'
    asm << "    section data\n    incbin \"#{kind=='Sparse' ? 'sparse' : 'masked'}\"\n"
    File.write("#{w}/size.s",asm)
    system(ENV.fetch('VASM','vasmm68k_mot'),'-quiet','-m68000','-Ftos','-no-opt','-nosym',
           '-o',"#{w}/size.prg","#{w}/size.s",exception:true)
    binary = File.binread("#{w}/size.prg")
    code,data = binary.unpack('@2N2')
    raise 'Unexpected data size' unless data==(kind=='Sparse' ? pose.sparse.size : pose.masked.size)
    payload = binary.byteslice(28,code+data)
    [kind,[code,data,RaidPack.compresse(payload).size]]
  end
end

def measure(path,frame)
  pose = CompiledPose.new(File.binread(path),frame)
  rows = pose.rows
  shapes = regions(rows)
  rect,bands = shapes.fetch('Rect').first,shapes.fetch('Bands')
  columns = column_regions(rows)
  y0 = [60,200-pose.height].min
  cases = [80..95,-16..-1,304..319].flat_map{|xs|xs.map{|x|[x,y0]}}
  cases += [[-pose.width,y0],[320,y0],[-512,y0],[512,y0],[88,-pose.height],[88,200],
            [83,-2],[87,199],[-1,-1],[317,198]]
  Dir.mktmpdir do |w|
    source = pose.source('FastPose')
    File.write("#{w}/fast.i",source)
    File.binwrite("#{w}/masked",pose.masked)
    File.binwrite("#{w}/sparse",pose.sparse)
    records = cases.flat_map do |x,y|
      [x+pose.px,y+pose.py,*reference(rows,x,y)]
    end
    File.binwrite("#{w}/cases",records.pack('n*'))
    tables = {'Rect'=>[1,*rect],'Bands'=>[bands.size,*bands.flatten]}
    index = []
    data = []
    columns.each do |list|
      index << 32+data.size*2
      data.push(list.size,*list.flatten)
    end
    tables['Columns'] = index+data
    tables.each{|name,list|File.binwrite("#{w}/#{name}",list.pack('n*'))}
    puts "#{File.basename(path)} #{pose.width}x#{pose.height} pivot=#{pose.px},#{pose.py} visible=#{rows.flatten.count{|c|c>=0}}"
    footprint(w,pose,source).each{|k,(c,d,z)|puts "#{k} code=#{c} data=#{d} raw=#{c+d} packed=#{z}"}
    config = {Px:pose.px,Py:pose.py,Groups:pose.groups,Height:pose.height,
              CasesCount:cases.size,NG_TRACE_MAX:[bands.size,pose.groups].max}
    File.write("#{w}/test.s",config.map{|k,v|"#{k} equ #{v}\n"}.join+File.read('benchmarks/compiled.s'))
    kinds = %w[Masked Sparse Compiled]
    tables['BlitCols'] = tables.fetch('Columns')
    labels = tables.keys.map{|k|"Recorded#{k}"} + %w[Hardware Measure] + (kinds+tables.keys).flat_map{|k|[k,"End#{k}"]}
    probe(w,labels,350+pose.height*pose.groups*3) do |m,t|
      # Le vecteur du bureau ne désigne plus Vertical après NgSortiePAL.
      start = t['Measure'].first
      finish = t['Succes'].first
      labels.each{|label|t[label].select!{|c|c.between?(start,finish)}}
      raise 'Unexpected Blitter path' unless t['Hardware'].size==(m=='ste' ? 16 : 0)
      (kinds+tables.keys).each do |k|
        n = k=='Compiled' ? cases.size : kinds.include?(k) ? 50 : 16
        keys = [k,"End#{k}"]
        keys << "Recorded#{k}" if tables.key?(k)
        raise "Invalid #{k} counts #{t.transform_values(&:size)}" unless keys.all?{|label|t[label].size==n}
        lengths = t["End#{k}"].zip(t[k]).map{|a,b|a-b}
        center = lengths.take(16)
        details = if kinds.include?(k)
                    ' edges=%.1f'%(lengths[16,32].sum/32.0)
                  else
                    bytes = tables[k].pack('n*')
                    recording = t["Recorded#{k}"].zip(t[k]).sum{|a,b|a-b}/16.0
                    " record=#{recording.round(1)} table=#{bytes.size} packed=#{RaidPack.compresse(bytes).size}"
                  end
        puts "%s %-8s cycles mean=%.1f max=%d%s"%[m,k,center.sum/16.0,center.max,details]
      end
    end
  end
end

abort 'Usage: ruby benchmarks/compiled.rb POSE.nga ...' if ARGV.empty?
ARGV.each{|path|measure(path,Integer(ENV.fetch('FRAME','0'),10))}
