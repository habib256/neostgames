# Coût des routines à plusieurs hauteurs, sur ST et STE émulés.
# Construire avant avec BANC=1 sh build.sh.
require_relative 'essai'
Dir.mktmpdir do |dir|
  %w[st ste].map do |m|
    fork do
      e=Essai.new(m,dir)
      {depart:[0x0c00,0],cle:[0xd000,7],levier:[0x5800,12],plateau:[0x7800,17],rafale:[0x9800,21],hub:[0x2000,25],sommet:[0x0800,30],pic:[0xd7e0,5]}.each do |nom,(a,z)|
        {'Angle'=>a,'Cote'=>z*384,'Appui0'=>z*384,'SauveAngle'=>a,'SauveCote'=>z*384}.each{|n,v|e.pose(n,v)}
        e.avance(120)
        e.pose('BancPret',1)
        # Deux cents appels par routine : 800 cycles près.
        e.envoie('run 3000')
        base=Essai::SYM['Couts']
        c=9.times.map{|i|e.envoie("peek #{(e.base+base+2*i).to_s(16)} 2").split.last.hex*160256/200}
        puts "%-3s %-7s dessin %6d decor %6d portes %6d couronnes %6d objets %5d flocons %5d bram %6d pas %5d musique %5d total %d"%[m,nom,*c,c[0]+2*c[7]+c[8]]
      end
      e.ferme
    end
  end.each{|p|Process.wait(p)}
end
