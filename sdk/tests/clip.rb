require_relative 'ngfixture'
require_relative 'probe'

# Reconstituer les quatre plans du fond $55aa1234 à partir des indices.
# La référence utilise directement les pixels source, sans lire les
# décalages, les masques ou la carte sparse produits par NGTool.
def visible_rows(source,x,y,step,output)
  x = x.div(step)*step
  first = [0,y].max
  height = [200,y+source.h].min-first
  return [0,0] if height<=0 || x>=320 || x+source.w<=0
  page = Toile.new(320,height)
  pattern = 16.times.map{|i|5*0x55aa[15-i]+10*0x1234[15-i]}
  page.l.each_with_index do |row,j|
    row.replace(pattern*20)
    source.l[first+j-y].each_with_index do |color,i|
      row[x+i]=color if color>=0 && (x+i).between?(0,319)
    end
  end
  page.export(output)
  [first*160,height*40]
end

Dir.mktmpdir do |w|
  [8,16].each do |shifts|
    sources = {'Hero'=>fixture}
    # Toutes les phases au centre, puis des lignes manquantes avant ou
    # après la partie visible. Varier le reste modulo 16 de la carte.
    cases = (80..95).map{|x|['Hero',x,73]}
    16.times do |i|
      cases << ['Hero',-16+i,-1-i%12] << ['Hero',288+i,188+i%12]
    end
    [[-31,-12],[319,199],[319,-12],[-1,199],[-32,0],[320,0],[0,-13],[0,200],
     [-32768,0],[32767,0],[0,-32768],[0,32767],[512,50],[-512,50]].each do |x,y|
      cases << ['Hero',x,y]
    end
    if shifts==8
      # 199 lignes de 21 groupes représentent 41 790 octets masqués.
      # La carte contient des mots vides et des mots pleins.
      wide = Toile.new(320,200)
      [0,32,151,192,199].each_with_index{|y,i|wide.r(0,y,320,1,1+i)}
      wide.fil(15,152,289,199,9)
      sources['Wide'] = wide
      [[-198,-192],[-317,-199],[14,-199],[0,199],[-320,0]].each{|x,y|cases << ['Wide',x,y]}
    end
    assets = sources.flat_map do |name,source|
      File.binwrite("#{w}/sprite.png",indexed_png(source.l))
      %w[Masked Sparse].map do |format|
        file = "#{w}/#{name}#{format}.bin"
        system(NGTOOL,'sprite',"#{w}/sprite.png",'--shifts',shifts.to_s,
               '--format',format.downcase,'-o',file,exception:true)
        %Q{#{name}#{format} incbin "#{file}"}
      end
    end
    output = StringIO.new(''.b)
    positions = cases.map do |name,x,y|
      source = sources.fetch(name)
      offset,count = visible_rows(source,x,y,16/shifts,output)
      "    dc.w #{x},#{source.w/16+1},#{source.h},#{y}\n"+
      "    dc.l #{name}Masked,#{name}Sparse\n    dc.w #{offset},#{count}"
    end
    # Même au centre, une géométrie invalide doit laisser le fond intact.
    invalid = [[0,13],[1,13],[22,13],[-1,13],[3,0],[3,201],[3,-1]]
    invalid.each do |groups,height|
      positions << "    dc.w 80,#{groups},#{height},73\n"+
                   "    dc.l HeroMasked,HeroSparse\n    dc.w 0,0"
    end
    File.binwrite("#{w}/expected.bin",output.string)
    File.write("#{w}/test.s",<<~ASM)
      #{shifts==8 ? 'NG_SPRITE_PAIRS equ 1' : ''}
          include "tests/clip.s"
          section data
      Cases
      #{positions.join("\n")}
      EndCases
      Expected incbin "#{w}/expected.bin"
      EndExpected
      #{assets.join("\n")}
    ASM
    probe(w,%w[Masked EndMasked Sparse EndSparse],220) do |machine,times|
      %w[Masked Sparse].each do |kind|
        start,finish = times.fetch(kind),times.fetch("End#{kind}")
        raise 'Missing draws' unless start.size==positions.size && finish.size==start.size
        cycles = finish.zip(start).map{|last,first|last-first}
        center = cycles.first(16)
        puts "#{machine} #{kind} #{shifts} shifts: #{cases.size} renders, #{invalid.size} invalid sizes and guards OK, "+
             "center cycles mean=#{center.sum/16.0} max=#{center.max}, clipped max=#{cycles[16,32].max}"
      end
    end
  end
end
