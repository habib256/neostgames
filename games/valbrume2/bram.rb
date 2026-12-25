# Les mêmes cycles que la salle et la campagne. Leur générateur écrit
# aussi les banques du premier épisode, les isoler du répertoire du jeu.
require 'tmpdir'
Dir.mktmpdir('valbrume-gestes') do |dir|
  Dir.chdir(dir) do
    Dir.mkdir('out')
    require_relative '../valbrume/salle/banques'
  end
end

# Les indices de la salle restent stables. Ajouter le saut libre de
# l'atlas (marteau au dos) après les 560 poses jouables du premier jeu.
sauts=NAIN.fetch(3).map.with_index do |t,k|
  ValbrumeEdits.pixels('Jump',k) || t.l
end
poses=BANQUES_NAIN.flatten.map(&:l)+sauts
raise 'Unexpected Bram atlas' unless poses.size==576

# Dans cet épisode, Bram grimpe de dos : les huit poses d'echelle.js prennent
# la place des seize du premier, deux indices chacune. Seize dessins distincts
# coûteraient 5 Ko de plus et ne tiendraient pas dans 1 Mo.
dos=IO.popen(['node',File.join(__dir__,'echelle.js')],&:read).split
raise 'Bad ladder cycle' unless $?.success? && dos.size==8 && dos.all?{|l|l.size==64*48}
poses[224,16]=dos.flat_map{|l|[l,l]}.map{|l|l.chars.map{|c|c=='.' ? -1 : c.hex}.each_slice(64).to_a}

# Une ligne de l'atlas référence de trois à huit motifs de huit pixels.
# Les six bits libres des trois premiers mots donnent la position et la
# longueur. Réunir les lignes identiques entre gestes et retirer les
# marges transparentes sans modifier un seul pixel ni les points d'appui.
motifs={}
lignes={}
flux=[]
index=[]
cadres={}
adresses=poses.map do |pixels|
  cadres[pixels] ||= begin
    adresse=index.size*2
    haut=pixels.index{|l|l.max>=0}
    bas=pixels.rindex{|l|l.max>=0}
    index << haut << (bas-haut)
    pixels[haut..bas].each do |ligne|
      index << (lignes[ligne] ||= begin
        pos=flux.size
        debut=[(ligne.index{|c|c>=0}||0)/8,5].min
        fin=[(ligne.rindex{|c|c>=0}||0)/8,debut+2].max
        ids=ligne[debut*8..fin*8+7].each_slice(8).map{|part|motifs[part] ||= motifs.size}
        code=(debut<<3)|(ids.size-1)
        3.times{|n|ids[n]|=((code>>(n*2))&3)<<14}
        flux.concat(ids)
        pos
      end)
    end
    adresse
  end
end
# Ranger les motifs par silhouette puis par dessin : la banque se comprime
# bien mieux et l'ordre est indifférent au jeu.
rang={}
motifs.keys.sort_by{|part|[part.map{|c|c<0 ? 1 : 0},part]}.each_with_index{|part,i|rang[motifs[part]]=i}
flux.map!{|id|(id&0xc000)|rang.fetch(id&0x3fff)}
motifs=motifs.sort_by{|_,i|rang.fetch(i)}.to_h
raise 'Bram bank overflow' if index.size>32768 || flux.size>65536 || motifs.size>16384
# Correspondance de la palette acier, cuir et or avec les encres du rivage.
encres=[0,1,8,2,3,10,13,14,15,5,6,14,11,12,4,7]
masques=[]
plans=[]
motifs.each_key do |part|
  masques << part.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
  4.times{|i|plans << part.reduce(0){|m,c|m*2+(c<0 ? 0 : encres[c][i])}}
end
# Relire les masques et les quatre plans pour vérifier chaque pose,
# y compris les rangées transparentes au milieu d'un cadre.
lus=masques.each_with_index.map do |m,i|
  7.downto(0).map{|b|m[b]==1 ? -1 : 4.times.sum{|j|plans[i*4+j][b]<<j}}
end
adresses.each_with_index do |adr,k|
  a=adr/2
  y,n=index[a,2]
  image=Array.new(48){Array.new(64,-1)}
  index[a+2,n+1].each_with_index do |p,j|
    code=3.times.sum{|i|(flux[p+i]>>14)<<(2*i)}
    rangee=flux[p,1+(code&7)].flat_map{|id|lus[id&16383]}
    image[y+j][(code>>3)*8,rangee.size]=rangee
  end
  raise "Bram mismatch at #{k}" unless image==poses[k].map{|l|l.map{|c|c<0 ? -1 : encres[c]}}
end
File.binwrite('out/bram.bin',(adresses+index).pack('n*'))
File.binwrite('out/lignes.bin',flux.pack('n*'))
File.binwrite('out/motifs.bin',plans.pack('C*'))
# Les motifs entièrement opaques sont déjà en tête. Leur masque nul
# est implicite dans les deux lecteurs. Ne garder que les contours.
pleins=masques.index{|m|m!=0}
masques=masques.drop(pleins)
raise 'Solid patterns must come first' if masques.include?(0)
File.write('out/pleins.i',"MotifsPleins equ #{pleins}\n")
# Longueur paire : la banque ferme les données des programmes.
masques << 255 if masques.size.odd?
File.binwrite('out/masques.bin',masques.pack('C*'))
File.binwrite('out/miroir.bin',256.times.map{|x|x.to_s(2).rjust(8,'0').reverse.to_i(2)}.pack('C*'))
puts "Bram: #{poses.size} frames, #{lignes.size} rows, #{motifs.size} patterns"

# Comme à la salle, Entrée permet d'essayer les gestes d'occasion
# directement sur place. Les noms utilisent les lettres existantes du jeu.
require_relative '../../assets/valbrume/lettres'
gestes={'SWING'=>64,'BLOCK'=>96,'MINE'=>112,'LIFT'=>128,'DRINK'=>144,
        'TORCH'=>160,'VICTORY'=>176,'FORGE'=>192,'HURT'=>208,'OVERHEAD'=>320,
        'SHIELD BASH'=>424,'FEINT'=>384,'KICK'=>408,'SALUTE'=>432,
        'TAUNT'=>440,'LOW GUARD'=>448,'DAZED'=>456,'FALL'=>464,'RISE'=>472,
        'WINDED'=>480,'INSPECT'=>488,'WAR CRY'=>496,'QUAKE'=>504,
        'FIRE ORB'=>512,'LOW SWEEP'=>288,'LOW THRUST'=>400,'BACK DODGE'=>368,
        'LOW DODGE'=>376,'CANCEL'=>0}
File.open('out/gestes.bin','wb') do |f|
  gestes.each do |nom,id|
    f.write([id,id.between?(352,511) ? 16 : 32].pack('n2'))
    f.write(nom.center(12))
  end
end
File.binwrite('out/petites.bin',('A'..'Z').flat_map{|c|FONT.fetch(c).map{|n|n<<2}+[0]}.pack('C*'))
File.write('out/gestes.i',"NbGestes equ #{gestes.size}\n")
