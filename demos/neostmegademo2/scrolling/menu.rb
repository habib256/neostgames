# Lettres 5 × 7, vignettes extraites des quatre tableaux et ramenées
# dans la même palette pour conserver les couleurs durant le défilement.
ENCRES=%w[001 112 223 335 457 567 777 027 057 077 605 735 620 753 775 057]
require_relative '../../../assets/valbrume/lettres'
def ecrit(f,l)
  l.each do |ligne|
    ligne.each_slice(16){|bloc|f.write(4.times.map{|b|bloc.reduce(0){|m,c|m*2+c[b]}}.pack('n4'))}
  end
end
srand(35)
fond=Array.new(200){[0]*320}
200.times{|n|fond[rand(43)][rand(320)]=[2,3,4].sample}
[42,171,184,197].each{|y|fond[y]=[3]*320}
texte(fond,105,2,'NEOST  MEGADEMO II',1,5)
titre='SCROLLING'
texte(fond,56,15,titre,4,7)
texte(fond,54,12,titre,4,[6,6,5,5,5,4,4,4,3,3,3,2,2,1,11,10,7,7,8,8,9,9,5,5,6,6,5,4])
[0,1].each do |i|
  4.times do |j|
    x=i==0 ? 14+j*8 : 300-j*8
    16.times{|k|fond[17+k][x+(i==0 ? 1 : -1)*(8-(k-8).abs)/2,4]=[7,8,9,6][j].then{|c|[c]*4}}
  end
end
texte(fond,25,175,'UP / DOWN    RETURN   1 2 3 4   ESC TO EXIT',1,5)
# Le losange double reste immobile lorsque les fiches glissent.
(0...15).each do |i|
  a=8-(7-i).abs
  fond[100+i][3,a]=[15]*a
  fond[100+i][317-a,a]=[15]*a
end
palette=ENCRES.take(15).map{|m|m.chars.map{|c|34*c.to_i}}
cartes=%w[neon valbrume forges givre].each_with_index.map do |nom,i|
  l=Array.new(42){[0]*288}
  c=[9,11,13,5][i]
  (2..39).each{|y|l[y]=[1]*288;l[y][0]=c;l[y][287]=3}
  l[2]=[3]*288;l[39]=[2]*288
  File.binread("scrolling/#{nom}.rgb").bytes.each_slice(3).with_index do |rgb,n|
    l[4+n/160][126+n%160]=palette.each_index.min_by{|k|3.times.sum{|u|(rgb[u]-palette[k][u])**2}}
  end
  texte(l,10,8,"0#{i+1} / "+['CYBER CITY','HIGH KEEP','IRON HALL','ALPINE SNOW'][i],1,c)
  texte(l,10,20,nom.upcase,2,[6,6,6,6,6,5,5,5,5,4,4,4,4,3])
  l
end
ruban='   WELCOME TO SCROLLING     /     FOUR WORLDS ON ONE DISK     /     PRESS SPACE TO RETURN TO THE MENU     /     '
taille=(ruban.size*6+15)/16*16
l=Array.new(7){[0]*taille}
texte(l,0,0,ruban,1,[6,5,9,9,8,8,7])
File.open('out/accueil.bin','wb') do |f|
  ecrit(f,fond)
  ecrit(f,(cartes.rotate(-1)*2).flatten(1))
  16.times{|i|ecrit(f,l.map{|r|(r.rotate(i)*2).take(taille+320)})}
end
File.write('out/ruban.i',"Periode equ #{taille}\nPas equ #{(taille+320)/2}\n")
