require 'fileutils'

# Relevés par trame. Les compteurs absolus restent disponibles dans le titre
# de chaque point, les positions sur le graphe sont modulo 1024.
def mix_plot(trials,path)
  FileUtils.mkdir_p(File.dirname(path))
  File.open(path,'w') do |f|
    f.puts <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="960" height="800" viewBox="0 0 960 800">
        <rect width="960" height="800" fill="#101d2c"/>
        <g font-family="sans-serif" font-size="14" fill="#eaf3fb">
        <text x="64" y="41" font-size="23">STE DMA · 6,258 Hz mono</text>
        <text x="476" y="40" fill="#5cf0d1">● Read</text>
        <text x="574" y="40" fill="#ffb562">● Write</text>
        <text x="686" y="40" fill="#df9cf2">Frame 6 · skipped update</text>
    SVG
    trials.each_with_index do |trial,i|
      y = 110+i*227
      f.puts %(<text x="64" y="#{y-18}">Short voice · #{1022+i*2} bytes</text>)
      [0,512,1024].each do |v|
        row = y+152-v*152/1024
        f.puts %(<path d="M64 #{row}H904" stroke="#30455b"/><text x="56" y="#{row+5}" text-anchor="end">#{v}</text>)
      end
      f.puts %(<rect x="179.5" y="#{y}" width="21" height="152" fill="#df9cf2" opacity=".18"/>)
      [0,10,20,30,40].each do |tick|
        f.puts %(<text x="#{64+tick*21}" y="#{y+174}" text-anchor="middle">#{tick}</text>)
      end
      %w[#5cf0d1 #ffb562].each_with_index do |color,j|
        prev = nil
        trial.each do |s|
          pos = s[:state][1+j]
          frame = s[:state][3]
          x = 64+frame*21
          h = y+152-(pos%1024)*152.0/1024
          if prev && prev[2]/1024==pos/1024 && prev[0]+21==x
            f.puts %(<path d="M#{prev[0]} #{prev[1]}L#{x} #{h}" stroke="#{color}" stroke-width="2"/>)
          end
          f.puts %(<circle cx="#{x}" cy="#{h}" r="3" fill="#{color}"><title>Frame #{frame}, byte #{pos}, #{s[:cycles]} cycles</title></circle>)
          prev = [x,h,pos]
        end
      end
    end
    f.puts '<text x="480" y="784" text-anchor="middle">PAL frame</text></g></svg>'
  end
end
