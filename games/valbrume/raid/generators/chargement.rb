# Le premier écran reste dans la mémoire vidéo du TOS. Le jeu y
# remplacera les 108 lignes de la peinture et le nom de la destination.
require_relative '../../../../sdk/tools/select'
require_relative 'panorama'
require_relative '../../../../assets/valbrume/lettres'

# Bas de casse propre au générique. Les jambages passent sous la ligne.
MINUSCULES={
  'v'=>[0,0,17,17,17,10,4],
  'o'=>[0,0,14,17,17,17,14], 'a'=>[0,0,14,1,15,17,15],
  'd'=>[1,1,15,17,17,17,15], 'i'=>[4,0,12,4,4,4,14],
  'n'=>[0,0,22,25,17,17,17], 'g'=>[0,0,15,17,17,17,15,1,14],
  'l'=>[12,4,4,4,4,4,14], 'e'=>[0,0,14,17,31,16,14],
  's'=>[0,0,15,16,14,1,30], 'w'=>[0,0,17,17,21,21,10],
  't'=>[0,8,30,8,8,9,6], '.'=>[0,0,0,0,0,12,12]
}
def bande_attente(version=nil)
  t=Toile.new(320,25,0)
  [10,13,11].each_with_index{|c,y|t.r(0,y,320,1,c)}
  alphabet=FONT.merge(MINUSCULES)
  encre=[6,6,6,14,14,14,13,13,12]
  ecrit=lambda do |phrase,x,y|
    phrase.each_char.with_index do |lettre,k|
      alphabet.fetch(lettre).each_with_index do |m,j|
        5.times do |i|
          next if m[4-i].zero?
          t.p(x+k*6+i+1,y+j+1,1)
          t.p(x+k*6+i,y+j,encre[j])
        end
      end
    end
  end
  phrase='Loading  ... Please wait'
  ecrit.call(phrase,169-phrase.size*3,9)
  # Disquette de 3,5 pouces et deux filets terminés par des cabochons.
  t.r(77,7,14,14,1)
  t.r(76,6,14,14,3)
  t.r(76,6,13,1,5)
  t.p(89,6,0)
  t.r(76,7,1,12,4)
  t.r(79,6,8,6,1)
  t.r(79,6,7,5,5)
  t.r(79,6,7,1,6)
  t.r(83,7,2,3,1)
  t.r(78,13,10,6,14)
  t.r(78,13,10,2,15)
  t.r(80,16,6,1,12)
  t.p(77,18,0)
  t.p(88,18,0)
  2.times do |cote|
    66.times do |i|
      x=cote.zero? ? i+1 : 318-i
      t.p(x,13,i<20 ? 10 : i<44 ? 11 : 13)
      t.p(x,14,10)
    end
    x=cote.zero? ? 66 : 253
    [[3,11],[2,14],[1,15]].each do |r,c|
      (-r..r).each{|j|a=r-j.abs;t.r(x-a,13+j,1+2*a,1,c)}
    end
    t.p(x-1,12,6)
  end
  # Interrompre le filet de droite pour le numéro du premier épisode.
  if version
    raise 'Invalid version' unless version.match?(/\A\d+\.\d+\z/)
    numero="v#{version}"
    x=286-numero.size*3
    raise 'Version overlaps ornament' if x<262
    t.r(x-4,13,numero.size*6+8,2,0)
    ecrit.call(numero,x,10)
  end
  StringIO.new(''.b).tap{|f|t.export(f)}.string
end

# La palette du lanceur peut réserver les tons de peau ou d'écume
# à la peinture, tout en gardant les indices du blason du menu.
COULEURS_AUBE=[0x001,0x112,0x223,0x335,0x546,0x665,0x777,0x310,
               0x531,0x154,0x211,0x422,0x642,0x753,0x775,0x712]
COULEURS_LARGE=[0x001,0x112,0x124,0x235,0x456,0x667,0x777,0x012,
                0x346,0x521,0x211,0x422,0x642,0x753,0x775,0x712]
['','2'].each_with_index do |suffixe,i|
  next if i==1 && ENV['VALBRUME_I']=='1'
  titre=File.binread("out/titre#{suffixe}.dat")
  raise 'Invalid logo size' unless titre.size==64*160
  teintes=i.zero? ? COULEURS_AUBE : COULEURS_LARGE
  palette=teintes.map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
  tableau=morceau('ouvertures',0,i*512+2,1536,508,320,108,palette)
  flux=StringIO.new(''.b)
  flux.write(titre)
  [11,13,10].each{|c|flux.write(4.times.map{|p|c[p]*65535}.pack('n4')*20)}
  tableau.export(flux)
  version=i.zero? ? File.read(File.expand_path('../../VERSION',__dir__)).strip : nil
  flux.write(bande_attente(version))
  raise 'Invalid loading screen' unless flux.size==32000
  File.binwrite("out/attente#{suffixe}.pal",teintes.pack('n*'))
  if i.zero?
    # Le lecteur RaidPack consomme toute l'image avant que le filtre
    # n'emprunte sa place. Aucun tampon supplémentaire dans le lanceur.
    essais=NgSelect.candidates(flux.string,strides:[],filters:%w[plain pairs-wide],
                               codecs:%w[optimal-fast lazy-fast raid-fast])
    choix=NgSelect.choose(essais.select{|c|c.work<=c.stored})
    raise 'No compatible loading screen' unless choix
    NgSelect.write(choix,'out/peinture','Peinture')
    puts "Loading screen: #{choix.codec} #{choix.layout.name}, #{choix.total} bytes including loader"
    File.binwrite('out/attente.vue',flux.string)
  else
    code=RaidPack.compresse(flux.string,lazy:true)
    raise 'Loading screen mismatch' unless RaidPack.verifie(code)==flux.string
    File.binwrite('out/attente2.dat',code)
  end
end

# La fuite du navire rouge et la traversée de Bram forment deux tableaux
# continus. Une palette commune permet de conserver le blason et le texte.
nuit=COULEURS_LARGE.map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
File.binwrite('out/quais.pal',COULEURS_LARGE.pack('n*'))
%w[quais au-large].each_with_index do |nom,i|
  next if i==1 && ENV['VALBRUME_I']=='1'
  # L'encre 9 est verte dans la démo et brune au chargement.
  # Ne jamais la mettre sur la voile, la lune ou les reflets du port.
  encres=nuit.dup
  encres[9]=encres[11] if i.zero?
  scene=morceau('escales-mer',0,i*512+2,1536,508,320,108,encres)
  scene.l.each{|l|l.map!{|c|c==9 ? 11 : c}} if i.zero?
  File.open("out/#{nom}.dat",'wb'){|f|scene.export(f)}
  raise "Invalid preview #{nom}" unless File.size("out/#{nom}.dat")==108*160
end
