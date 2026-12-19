# « La porte d’ambre ». Gigue à six croches. Bourdon, cordes pincées,
# flûte avec vibrato et frappe de tambourin sur les temps deux et cinq.
accords=[[38,45,53],[34,41,50],[36,43,52],[38,45,53],
         [41,48,57],[36,43,52],[31,38,46],[33,40,49]]
air=[[74,77,81,81,79,77],[74,70,69,67,69,70],[72,76,79,84,83,79],[81,77,74,0,72,74],
     [77,81,84,84,81,77],[76,79,84,83,79,76],[74,70,67,70,74,72],[69,73,76,81,79,76]]
File.open('out/ballade.ym','wb') do |f|
  32.times do |mes|
    a=accords[mes%8]
    6.times do |k|
      n=air[mes%8][k]
      n-=12 if n>0 && mes.between?(8,15)
      n=74 if mes==31 && k>=3
      corde=a[[1,2,1,0,2,1][k]]+12
      12.times do |t|
        tambour=(k==1 || k==4) && t<3
        basse=a[0]+(k>=3 && mes%4!=3 ? 7 : 0)
        notes=[basse,corde,n+0.12*Math.sin(t*0.68)]
        reg=notes.flat_map do |note|
          v=note<1 ? 1 : (125000/(440*2**((note-69)/12.0))).round
          [v&255,v>>8]
        end
        age=k%3*12+t
        reg+=[tambour ? 9 : 1,tambour ? 0x2a : 0x38,
              [11-age/4,0].max,tambour ? 12-t*2 : 12-t*2/3,
              n==0 ? 0 : [6,10,11,11,11,10,10,10,9,8,7,5][t]]
        f.write(reg.pack('C*'))
      end
    end
  end
end
