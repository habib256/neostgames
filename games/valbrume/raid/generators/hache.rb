require_relative '../../../../sdk/tools/toile'
# Un quart de tour par quatre pixels parcourus. Le décalage horizontal
# et l'angle partagent ainsi quatre motifs masqués de 32 × 16.
File.open('out/hache.dat','wb') do |f|
  4.times do |k|
    t=Toile.new(32,16)
    %w[........00000... .......05555a0.. ......0533345a0. ......0422234a0. .......08982250. ......079980040. .....078870..00. ....078870...... ...078870....... ..078870........ .078870......... 078870.......... 07870........... .090............ ..0............. ................].each_with_index do |row,y|
      row.chars.each_with_index do |c,x|
        next if c=='.'
        u,v=x,y
        k.times{u,v=15-v,u}
        t.p(u+4*k,v,c.hex)
      end
    end
    t.export(f,true)
  end
end
