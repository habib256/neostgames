require_relative '../scrolling/mesure'
%w[st ste].each do |m|
  d=File.join(ARGV.fetch(0),m)
  bandes=[[104,17,2],[130,20,2],[172,10,3],[185,13,1]]
  pas=bandes.map{[]}
  fond=[]
  # Les trois fenêtres du donjon se suivent à six pixels d’écart.
  motif=['eeeeaa442222eeeeaa'].pack('H*')
  donjon=[]
  a=nil
  (2600..3392).each do |n|
    b=NgHeadless.screen(format("%s/f%05d.ppm",d,n))
    bandes.each_with_index{|(y,h,_),i|pas[i]<<n if a && MesureDefilement.avance?(a,b,y,h)}
    ligne=NgHeadless.line(b,39)
    x=ligne.index(motif)
    donjon<<[n,x/3] if x && ligne.byteslice(x+18,9)==motif && ligne.byteslice(x+36,9)==motif
    debut=(38+45)*416*3
    fond<<n if a && a.byteslice(debut,416*3*10)!=b.byteslice(debut,416*3*10)
    a=b
  end
  raise "Background jitter on #{m}" unless fond.size==198 && fond.each_cons(2).all?{|a,b| b-a==4}
  pas_fort=donjon.each_cons(2).select{|(_,x),(_,y)| x!=y}
  raise "Castle jump on #{m}" unless pas_fort.size>=30 &&
    pas_fort.all?{|(n,x),(k,y)|k==n+1 && y==x-1} &&
    pas_fort.each_cons(2).all?{|a,b| b.last.first-a.last.first==4}
  puts "#{m} castle steps=#{pas_fort.size} interval=4"
  bandes.each_with_index do |(y,_,periode),i|
    cycle=y==172 ? [1,2] : [periode]
    ecarts=pas[i].each_cons(2).map{|a,b|b-a}
    raise "Timing error at #{y}" unless pas[i].size==792*cycle.size/cycle.sum &&
      ecarts.each_slice(cycle.size).all?{|paire|paire.size<cycle.size || paire.sort==cycle}
    puts "#{m} y=#{y} steps=#{pas[i].size} intervals=#{pas[i].each_cons(2).map{|a,b|b-a}.group_by{|a|a}.transform_values(&:size)}"
  end
end
