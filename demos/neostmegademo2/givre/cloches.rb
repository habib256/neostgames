# « Dernière benne ». Célesta, cordes étouffées et écho sur la seconde voix.
require_relative '../instruments'
accords=[[38,45,53,52],[34,41,50,45],[41,48,57,55],[36,43,52,50],
         [31,38,46,53],[34,41,50,53],[33,40,49,55],[38,45,53,52]]
theme=[[81,77,74,nil],[76,77,81,84],[86,81,77,nil],[76,72,69,nil],
       [70,74,79,81],[82,77,74,nil],[73,76,81,85],[86,81,74,nil]]
reprise=[[74,76,77,81],[82,81,77,74],[72,77,81,79],[76,nil,74,72],
         [70,74,77,79],[77,74,70,nil],[69,73,76,79],[77,76,74,nil]]
File.open('out/givre.ym','wb') do |f|
  128.times do |n|
    m=n/8%8
    a=accords[m]
    phrase=n<64 ? theme : reprise
    note=phrase[m][n%8/2]
    echo=n.odd? && note && (n>=64 || n%8==5)
    corde=echo ? note-12 : a[[0,1,2,1,3,2,1,2][n%8]]+12
    16.times do |t|
      age=n%2*16+t
      basse=a[n%8<4 ? 0 : 1]
      cloche=note && note+(age<2 ? 0.24 : 0.08*Math.sin(age*0.52))
      f.write Instruments.trame([basse,corde,cloche],
        [10-(n%4*16+t)/10,(echo ? 10 : 9)-t/2,note ? 13-age/3 : 0])
    end
  end
end
