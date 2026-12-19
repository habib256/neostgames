# Lire les messages et les chiffres dans les captures, sans accéder à la RAM.
hud=File.binread('out/raid-hud.dat')
def empreinte(data)
  data.bytes.each_slice(3).map{|r,g,b|r+g+b>350}
end
def extrait(data,x,w,haut=0,h=16)
  empreinte(h.times.map{|y|data.byteslice(15+((38+haut+y)*416+48+x)*3,w*3)}.join)
end
def reference(hud,offset,w,h=16)
  couleurs=File.binread('out/route.pal').unpack('n*')
  hud.byteslice(offset,w*h/2).unpack('n*').each_slice(4).flat_map do |plans|
    15.downto(0).map do |b|
      c=couleurs[4.times.sum{|i|plans[i][b]<<i}]
      ((c>>8)+(c>>4&7)+(c&7))*34>350
    end
  end
end
arcade=File.binread('out/arcade.dat')
{344=>4,364=>3}.each do |image,ruban|
  data=File.binread(format('%s/strike%05d.ppm',ARGV.fetch(0),image))
  raise "Missing combat banner #{ruban}" unless extrait(data,224,96,16,12)==reference(arcade,656+ruban*576,96,12)
end
puts "Parry and thunder OK"
vagues=(1..5).map{|n|reference(hud,2688+128*n,16)}
bilans=%w[win loss start].zip([3456,4736,6016].map{|o|reference(hud,o,160)}).to_h
# La jauge de garde recouvre les lignes 13 et 14 sous le nom du roi.
roi=reference(hud,7936,64,13)
fins=[]
%w[st ste].each do |m|
  base=ARGV.fetch(0)+'/'+m
  raise 'CPU halt' if File.read(base+'.log').include?('halted')
  etats=[]
  t=m=='st' ? 250 : 750
  ((t+11)/12*12...t+2850).step(12) do |n|
    path=format('%s%05d.ppm',base,n)
    data=File.binread(path)
    msg=extrait(data,80,160)
    etat=bilans.key(msg) || vagues.index(extrait(data,192,16))&.succ
    etat="king" if !etat && extrait(data,160,64,0,13)==roi
    next if etat.nil? && etats.last=="win"
    next if etat==etats.last
    etats << etat
    print "#{m} #{n} #{etat.inspect} "
  end
  puts
  raise "Missing waves #{m}" unless etats.take(7)==["start",1,2,3,4,5,"king"]
  fin=etats.find_index{|v|%w[win loss].include?(v)}
  raise "Missing restart #{m}" unless fin && etats[fin+1]==1
  fins << etats[fin]
end
raise "Missing outcome" unless fins.sort==%w[loss win]
