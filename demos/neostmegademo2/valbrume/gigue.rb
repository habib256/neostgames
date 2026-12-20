# « La porte d’ambre », variation pour la démo. Deux périodes de huit
# mesures, une reprise ornée et une coda réduite au bourdon et à la flûte.
require_relative '../instruments'
accords=[[38,45,53],[34,41,50],[36,43,52],[38,45,53],
         [41,48,57],[36,43,52],[31,38,46],[33,40,49]]
air=[[74,77,81,81,79,77],[74,70,69,67,69,70],[72,76,79,84,83,79],[81,77,74,nil,72,74],
     [77,81,84,84,81,77],[76,79,84,83,79,76],[74,70,67,70,74,72],[69,73,76,81,79,76]]
pont=[[65,69,74,77,76,74],[70,74,77,74,70,nil],[67,72,76,79,76,72],[74,69,65,62,nil,64],
      [65,69,72,77,76,72],[67,72,76,79,nil,76],[74,70,67,62,67,70],[69,73,76,73,69,nil]]
File.open('out/ballade.ym','wb') do |f|
  32.times do |mes|
    a=accords[mes%8]
    phrase=(mes/8==1 ? pont : air)[mes%8]
    phrase=[69,73,76,74,nil,nil] if mes==31
    phrase.each_with_index do |n,k|
      corde=a[[1,2,1,0,2,1][k]]+12
      12.times do |t|
        age=k%3*12+t
        bruit=(k%3==1 && t<3 && mes/8!=1 ? 9 : 0)
        basse=a[k<3 ? 0 : 1]
        flute=n && n+0.13*Math.sin(t*0.68)
        flute=n+2 if n && mes/8==2 && k%3==0 && t<2
        pince=bruit>0 ? 12-t*2 : 11-t*2/3
        pince=0 if mes>=28 && k%3!=0
        f.write Instruments.trame([basse,corde,flute],
          [11-age/4,pince,n ? [7,10,12,12,11,11,10,10,9,8,7,5][t] : 0],bruit)
      end
    end
  end
end
