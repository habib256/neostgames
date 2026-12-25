# Le jeu ne stocke que les lignes avec relief. Une ligne a exactement
# la largeur de l'écran, le moteur boucle le panorama à la colonne 20.
require_relative 'encres'
W,H=320,188
CIEL=30 # lignes toujours vides, comme CIEL_VIDE dans rendu.i
RACCORD=40
# marge : bords à rogner. seuil : écart de couleur admis dans le ciel.
def panorama(nom,haut,contree,marge=0,seuil=45)
  flux=IO.popen(['magick',"art/#{nom}.png",'-crop',"#{1536-2*marge}x902+#{marge}+#{haut}",'+repage','-filter','Lanczos',
    '-resize',"#{W+RACCORD}x#{H}!",'-unsharp','0x0.6+0.6+0.02','-modulate','100,112','-depth','8','rgb:-'],'rb',&:read)
  raise 'Panorama conversion' unless flux.bytesize==(W+RACCORD)*H*3
  px=flux.bytes.each_slice(3).each_slice(W+RACCORD).to_a
  # Fondre les 40 dernières colonnes dans les premières.
  img=px.map do |l|
    W.times.map do |x|
      next l[x] if x>=RACCORD
      t=(x+0.5)/RACCORD
      l[W+x].zip(l[x]).map{|a,b|a+(b-a)*t}
    end
  end
  # Le ciel est la région reliée au bord supérieur et proche de sa couleur.
  ref=img[1][W/2]
  ciel=Array.new(H){Array.new(W,false)}
  pile=W.times.map{|x|[x,0]}
  until pile.empty?
    x,y=pile.pop
    x%=W
    next if y<0 || y>=H || ciel[y][x]
    next if img[y][x].zip(ref).sum{|a,b|(a-b)**2}>seuil**2
    ciel[y][x]=true
    pile.push([x+1,y],[x-1,y],[x,y+1],[x,y-1])
  end
  # Le timer B quitte le ciel à la ligne 75 de l'écran, 63 dans le panorama.
  bas=H.times.select{|y|ciel[y].any?}.max
  # Plus bas, entre deux sommets, l'horizon passe à la neige pâle.
  (63...H).each{|y|W.times{|x|(ciel[y][x]=false;img[y][x]=contree==GROTTE ? [36,0,36] : [182,219,255]) if ciel[y][x]}}
  raise "#{nom}: mountains in the empty sky" unless ciel.first(CIEL).all?(&:all?)
  # Réserver les contours les plus sombres, le rouge des balises et
  # l'or des runes au premier plan. La brume ne touche que le panorama.
  niveaux=[2,3,5,6,7,8,11,12,14,15].map{|i|[i,rvb(encres(contree)[i]).map{|v|v*255/7.0}]}
  brume,part=contree==GROTTE ? [[100,108,178],0.13] : [[182,194,235],0.23]
  bayer=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
  sortie=img.each_with_index.map do |l,y|
    l.each_with_index.map do |c,x|
      next 0 if ciel[y][x]
      d=(bayer[y&3][x&3]-7.5)*0.75
      r,g,b=mele(c,brume,part).map{|v|v+d}
      niveaux.min_by{|_,(u,v,w)|3*(r-u)**2+5*(g-v)**2+2*(b-w)**2}.first
    end
  end
  File.open("out/#{nom}.bin",'wb') do |f|
    sortie.drop(CIEL).each do |l|
      l.each_slice(16){|b|f.write(4.times.map{|p|b.reduce(0){|m,c|m*2+c[p]}}.pack('n4'))}
    end
  end
  pal=encres(contree).map{|s|rvb(s).map{|v|v*36}}
  File.binwrite("out/#{nom}.ppm","P6\n#{W} #{H}\n255\n"+sortie.flatten.flat_map{|c|pal[c]}.pack('C*'))
  puts "#{nom}: sky down to line #{bas}"
end
[['foret',100,0],['glacier',84,1],['royaume',108,2],['grotte',72,3,22,24]].map{|a|fork{panorama(*a)}}.each do |pid|
  Process.wait(pid)
  raise 'Panorama failed' unless $?.success?
end
