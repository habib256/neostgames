require_relative '../scrolling/mesure'
(ARGV.size>1 ? ARGV.drop(1) : %w[st ste]).each do |m|
  d=File.join(ARGV.fetch(0),m)
  bandes=[[101,42,2],[145,31,4],[183,16,1]]
  # Deux repères indépendants de la lave animée. Le front du colosse
  # et les yeux du pilier permettent de compter les pas réellement affichés.
  motifs={15=>['442200000000cc6644884422000000ee2200ee2200ee2200ee2200ee2200ee2200442200442200442200442200442200442200442200000000884422cc6644'].pack('H*'),
          44=>['000000000000ee2200ee2200ee2200000000442200eeaa66442200442200000000ee2200ee2200ee2200000000'].pack('H*')}
  points={15=>[],44=>[]}
  depart=m=='ste' ? 3600 : 3100
  pas=bandes.map{[]}
  a=nil
  (depart..depart+1240).each do |n|
    b=NgHeadless.screen(format("%s/f%05d.ppm",d,n))
    motifs.each do |y,motif|
      x=NgHeadless.line(b,y).index(motif)
      points[y]<<[n,x/3] if x
    end
    bandes.each_with_index do |(y,h,_),i|
      next unless a
      if i==1
        pas[i]<<n if MesureDefilement.avance?(a,b,y,h,pas:5)
      else
        # Rivets du tablier et du parvis, indépendants du cycle de lave.
        rang=i==0 ? 140 : 191
        u=NgHeadless.line(a,rang)
        v=NgHeadless.line(b,rang)
        next if u==v
        raise "Tear at #{m} #{n} y=#{y}" unless u.byteslice(3,957)==v.byteslice(0,957)
        pas[i]<<n
      end
    end
    a=b
  end
  points.each do |y,xs|
    mouvements=xs.each_cons(2).select{|(_,x),(_,u)| x!=u}
    raise "Sprite jump at #{y}" unless mouvements.size>=80 &&
      mouvements.all?{|(n,x),(k,u)|k==n+1 && x-u==1} &&
      mouvements.each_cons(2).all?{|a,b| b.last.first-a.last.first==4}
    puts "#{m} y=#{y} steps=#{mouvements.size} interval=4"
  end
  bandes.each_with_index do |(y,_,periode),i|
    ecarts=pas[i].each_cons(2).map{|a,b|b-a}
    raise "Timing error at #{y}" unless pas[i].size==1240/periode && ecarts.uniq==[periode]
    puts "#{m} y=#{y} steps=#{pas[i].size} intervals=#{ecarts.group_by{|a|a}.transform_values(&:size)}"
  end
end
