# Lire les messages et les chiffres dans les captures, sans accéder à la RAM.
require_relative 'controle_attente'
require_relative 'mesure'
hud=File.binread('out/raid-hud.dat')
def empreinte(data)
  data.bytes.each_slice(3).map{|r,g,b|r+g+b>350}
end
def extrait(data,x,w,h=16)
  empreinte(NgHeadless.region(data,x,16,w,h))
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
  data=NgHeadless.screen(format('%s/strike%05d.ppm',ARGV.fetch(0),image))
  raise "Missing combat banner #{ruban}" unless extrait(data,224,96,12)==reference(arcade,656+ruban*576,96,12)
end
puts "Parry and thunder OK"
vagues=(1..5).map{|n|reference(hud,2688+128*n,16)}
# Le score et le ruban recouvrent chacun seize pixels du cadre.
bilans=%w[win loss].zip([3456,4736].map do |o|
  reference(hud,o,160).each_slice(160).flat_map{|ligne|ligne[16,128]}
end).to_h
# La jauge de garde recouvre les lignes 13 et 14 sous le nom du roi.
roi=reference(hud,7936,64,13)
%w[st ste].each do |m|
  base=File.join(ARGV.fetch(0),m)
  raise 'CPU halt' if File.read(base+'.log').include?('halted')
  dt=m=='st' ? 0 : 500
  pas=MesureRaid::PAS_CAPTURE
  depart=(250+dt)/pas*pas
  image=NgHeadless.screen(format('%s%05d.ppm',base,depart))
  check_picture(NgHeadless.region(image,0,16,320,64).scan(/.../mn),File.binread('out/titre.dat'),"#{m} title")
  etats=[]
  fin=nil
  (depart+pas..MesureRaid::FIN+dt).step(pas) do |n|
    data=NgHeadless.screen(format('%s%05d.ppm',base,n))
    etat=bilans.key(extrait(data,96,128)) || vagues.index(extrait(data,192,16))&.succ
    etat='king' if !etat && extrait(data,160,64,13)==roi
    # Pendant le récit et les transitions, le compteur de vague est masqué.
    next unless etat && etat!=etats.last
    etats << etat
    print "#{m} #{n} #{etat.inspect} "
    fin ||= n if bilans.key?(etat)
  end
  puts
  attendu=(1..5).to_a*4+['king']
  raise "Missing waves #{m}" unless etats.take(attendu.size)==attendu
  raise "Missing outcome #{m}" unless etats[attendu.size]==(m=='st' ? 'win' : 'loss')
  raise "Missing restart #{m}" unless etats[attendu.size+1]==1
  MesureRaid.cadence(base,260+dt,fin) if ENV['MESURE']=='1'
end
