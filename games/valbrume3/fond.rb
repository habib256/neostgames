# Le jeu ne stocke que les lignes avec relief. Une ligne a exactement
# la largeur de l'écran, le moteur boucle le panorama à la colonne 20.
require_relative 'encres'
require_relative 'paysages'
require_relative '../../sdk/tools/pack'
W,H=320,188
CIEL=30 # lignes toujours vides, comme CIEL_VIDE dans rendu.i
RACCORD=22
def panorama(nom,_,contree,haut,decalage=0,gauche=0,largeur=1536,hauteur=902)
  flux=IO.popen(['magick',"art/#{nom}.png",'-crop',"#{largeur}x#{hauteur}+#{gauche}+#{haut}",'+repage','-filter','Lanczos',
    '-resize',"#{W+RACCORD}x#{H}!",'-unsharp','0x0.65+0.4+0.02','-modulate','100,108','-depth','8','rgb:-'],'rb',&:read)
  raise 'Panorama conversion' unless flux.bytesize==(W+RACCORD)*H*3
  px=flux.bytes.each_slice(3).each_slice(W+RACCORD).to_a
  # Fondre les dernières colonnes dans les premières.
  img=px.each_with_index.map do |l,y|
    W.times.map do |x|
      next l[x] if x>=RACCORD
      t=(x+0.5)/RACCORD
      # Prolonger la corniche en diagonale au raccord du glacier.
      t=((x-((y-33)*0.48).clamp(0,15))/6.0).clamp(0,1) if nom=='arche'
      l[W+x].zip(l[x]).map{|a,b|a+(b-a)*t}
    end
  end
  # Partir du ciel en haut de l’image, ainsi que du jour sous l’arche.
  ref=img[1][W/2]
  ciel=Array.new(H){Array.new(W,false)}
  pile=W.times.map{|x|[x,0]}
  pile << [251,70] if nom=='arche' # ciel dans l'ouverture du glacier
  until pile.empty?
    x,y=pile.pop
    x%=W
    next if y<0 || y>=H || ciel[y][x]
    next if img[y][x].zip(ref).sum{|a,b|(a-b)**2}>42**2
    ciel[y][x]=true
    pile.push([x+1,y],[x-1,y],[x,y+1],[x,y-1])
  end
  # Le timer B quitte le ciel à la ligne 105 de l'écran, 93 dans le panorama.
  bas=H.times.select{|y|ciel[y].any?}.max
  # Plus bas, entre deux sommets, l'horizon passe à la neige pâle.
  (93...H).each{|y|W.times{|x|(ciel[y][x]=false;img[y][x]=[175,218,255]) if ciel[y][x]}}
  raise "#{nom}: mountains in the empty sky" unless ciel.first(CIEL).all?(&:all?)
  # Réserver les contours les plus sombres, le rouge des balises et
  # l'or des runes au premier plan. La brume ne touche que le panorama.
  niveaux=[2,3,5,6,7,8,11,12,14,15].map{|i|[i,rvb(jour(contree)[i]).map{|v|v*255/7.0}]}
  brume,part=[181,215,253],0.06
  bayer=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
  sortie=img.each_with_index.map do |l,y|
    l.each_with_index.map do |c,x|
      next 0 if ciel[y][x]
      d=(bayer[y&3][x&3]-7.5)*0.75
      r,g,b=mele(c,brume,part).map{|v|v+d}
      niveaux.min_by{|_,(u,v,w)|3*(r-u)**2+5*(g-v)**2+2*(b-w)**2}.first
    end
  end
  sortie.each{|l|l.rotate!(decalage)}
  File.open("out/#{nom}.bin",'wb') do |f|
    sortie.drop(CIEL).each do |l|
      l.each_slice(16){|b|f.write(4.times.map{|p|b.reduce(0){|m,c|m*2+c[p]}}.pack('n4'))}
    end
  end
  pal=jour(contree).map{|s|rvb(s).map{|v|v*36}}
  File.binwrite("out/#{nom}.ppm","P6\n#{W} #{H}\n255\n"+sortie.flatten.flat_map{|c|pal[c]}.pack('C*'))
  puts "#{nom}: sky down to line #{bas}"
end
# Borner le nombre de conversions simultanées, quelle que soit la taille du jeu.
PAYSAGES.each_slice(4) do |lot|
  enfants=lot.map{|a|fork{panorama(*a)}}
  raise 'Panorama failed' unless enfants.map{|pid|Process.wait2(pid).last}.all?(&:success?)
end

# Garder le dictionnaire sur toute la vue, mais produire au plus huit
# lignes par image. Le vérificateur s'arrête après les littéraux puis
# après la copie. Seule la fin d'un jeton permet de suspendre la lecture.
MAX_BANDE=8*160
def bandes(brut,flux)
  fins=[]
  copie=false
  RaidPack.verifie(flux) do |lu,ecrit|
    fins << [lu,ecrit] if copie || lu==flux.bytesize
    copie=!copie
  end
  blocs=[]
  src=dst=0
  while dst<brut.bytesize
    fin=fins.reverse_each.find{|_,n|n>dst && n<=dst+MAX_BANDE}
    unless fin
      # Une seule copie peut couvrir tout un champ de neige uniforme.
      # Recompresser cette fin en bandes autonomes pour borner le coût.
      brut.byteslice(dst..).bytes.each_slice(MAX_BANDE) do |octets|
        blocs << RaidPack.compresse(octets.pack('C*'),lazy:true)
      end
      break
    end
    bloc=flux.byteslice(src...fin.first)
    src,dst=fin
    bloc << 0 if src<flux.bytesize # jeton final sans littéraux
    blocs << bloc
  end
  blocs
end
index=[]
RaidPack.with_optimal do |compresse|
  File.open('out/paysages.bin','wb') do |f|
    PAYSAGES.each do |nom,*|
      index << f.pos
      brut=File.binread("out/#{nom}.bin")
      raise 'Unexpected panorama size' unless brut.bytesize==160*(H-CIEL)
      blocs=bandes(brut,compresse.call(brut))
      f.write([blocs.size].pack('n'))
      blocs.each do |bloc|
        f.write([bloc.bytesize].pack('n'),bloc)
        f.write("\0") if bloc.bytesize.odd?
      end
    end
    puts "Landscapes: #{index.size} views, #{f.pos} bytes"
  end
end
File.open('out/paysages.i','w') do |f|
  f.puts "VueCol equ #{RANG_COL}",'Panoramas'
  index.each{|v|f.puts "    dc.l Vues+#{v}"}
  f.puts 'PalettesVues'
  PAYSAGES.each{|_,_,p,*|f.puts "    dc.w #{p}*NbLumieres*64"}
  f.puts 'Itineraires'
  ITINERAIRES.each_with_index{|vue,i|f.puts "    dc.b #{(vue+[ITINERAIRES[(i+1)%ITINERAIRES.size].first]).join(',')}"}
  f.puts 'Vues incbin "out/paysages.bin"'
end
