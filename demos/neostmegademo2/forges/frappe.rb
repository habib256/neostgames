# Deux marteaux alternent toutes les seize trames. La basse porte le coup,
# la voix médiane passe du bruit à la résonance métallique.
require_relative '../instruments'
accords=[[38,3],[38,3],[34,4],[36,4],[38,3],[41,4],[31,3],[33,4]]
appels=[[0,nil,7,10],[12,7,3,nil],[4,7,12,11],[7,nil,4,2],
        [0,3,7,12],[12,7,4,nil],[3,7,10,7],[4,nil,7,4]]
reponses=[[12,10,7,3],[7,nil,10,12],[16,12,7,4],[7,12,14,nil],
          [15,12,10,7],[4,7,12,7],[10,7,3,0],[4,7,12,16]]
File.open('out/frappe.ym','wb') do |f|
  128.times do |i|
    tour,m=i/32,i/4%8
    fond,tierce=accords[m]
    motif=tour.odd? ? reponses : appels
    n=motif[m][i%4]
    # Rupture centrale, puis reprise avec réponses à contretemps.
    creux=tour==2 && m<4
    16.times do |t|
      k=t%8
      roulement=m==7 && i%4==3 && t>=8
      choc=t<3 || (roulement && t%4<2)
      bruit=choc ? (i.even? ? 17 : 9) : (t==8 && !creux ? 2 : 0)
      basse=fond+(t<4 ? [24,14,7,2][t] : (i%4==3 && t>=10 ? 7 : 0))
      arp=fond+12+[0,tierce,7,12,7,tierce,12,7][i%4*2+t/8]
      lead=n && fond+24+n+(t<2 ? 0.35 : 0)
      volume=choc ? 15-2*(t%4) : (bruit>0 ? 10 : 11-k)
      chant=n && !creux && i>=8 ? 12-t/3 : 0
      chant=0 if tour==3 && t.between?(6,9)
      f.write Instruments.trame([basse,arp,lead],[14-t/3,volume,chant],bruit)
    end
  end
end
