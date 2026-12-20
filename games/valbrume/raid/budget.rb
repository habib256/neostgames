# Mesure hors ligne. Chaque banque est indépendante, décompressable de
# gauche à droite avec une fenêtre de 65 535 octets dans le tampon cible.
Dir.chdir(File.expand_path('..',__dir__))

def longueur(flux,n)
  while n>=255
    flux << 255
    n-=255
  end
  flux << n
end

def compresse(data)
  flux=''.b
  positions={}
  i=debut=0
  while i+4<=data.size
    mot=data.byteslice(i,4)
    ancien=positions[mot]
    positions[mot]=i
    unless ancien && i-ancien<=65535
      i+=1
      next
    end
    n=4
    n+=1 while n<65535 && i+n<data.size && data.getbyte(ancien+n)==data.getbyte(i+n)
    brut=i-debut
    flux << ([brut,15].min*16+[n-4,15].min)
    longueur(flux,brut-15) if brut>=15
    flux << data.byteslice(debut,brut) << [i-ancien].pack('n')
    longueur(flux,n-19) if n>=19
    i+=n
    debut=i
  end
  brut=data.size-debut
  flux << ([brut,15].min*16)
  longueur(flux,brut-15) if brut>=15
  flux << data.byteslice(debut,brut)
end

def verifie(flux)
  sortie=''.b
  i=0
  lit=lambda do |n|
    if n==15
      loop do
        x=flux.getbyte(i)
        i+=1
        n+=x
        break if x<255
      end
    end
    n
  end
  loop do
    code=flux.getbyte(i)
    i+=1
    n=lit.call(code>>4)
    sortie << flux.byteslice(i,n)
    i+=n
    return sortie if i==flux.size
    recul=flux.byteslice(i,2).unpack1('n')
    i+=2
    raise 'Invalid distance' unless recul.between?(1,sortie.size)
    (4+lit.call(code&15)).times{sortie << sortie.getbyte(sortie.size-recul)}
  end
end

# Un bloc regroupe le masque et les quatre plans, puis leur miroir.
# Sur disque, ne stocker qu'une orientation et regrouper les plans.
def sans_miroir(bloc)
  plans=bloc.unpack('n*').each_slice(10).map{|ligne|ligne.take(5)}.transpose
  plans.flatten.pack('n*')
end

def avec_miroir(data)
  inverse=256.times.map{|x|('%08b'%x).reverse.to_i(2)}
  data.unpack('n*').each_slice(data.size/10).to_a.transpose.flat_map do |ligne|
    ligne+ligne.map{|x|(inverse[x&255]<<8)|inverse[x>>8]}
  end.pack('n*')
end

prg=File.binread('out/RAID.PRG')
texte,donnees,bss=prg.byteslice(2,12).unpack('N3')
banques={
  'scenery'=>%w[route.pal horizon.dat citadelle.ciel maisons.pair rive.pair arches.dat rempart.dat torche.dat quais.dat val.plans champs.dat],
  'dwarf'=>%w[lourd.dat fers.dat campagne.lig campagne.dat raid.blc miroirs.blc inverse.dat sort.dat],
  'enemies'=>%w[horde.dat horde.blc horde.idx pleins.dat roi.dat onde.dat hache.dat fuite.idx],
  'falls'=>%w[envol.dat chute.dat chute.blc],
  'interface'=>%w[raid-hud.dat arcade.dat orage.dat titre.dat conseils.dat],
  'music'=>%w[pont.mus]
}
# Retirer seulement les fichiers réellement présents dans le segment DATA.
# Le code généré du roi, les relogements et le programme restent bruts.
reste=prg.byteslice(28+texte,donnees)
total=prg.size
banques.each do |nom,fichiers|
  originaux=fichiers.map do |f|
    bloc=case f
         when 'horizon.dat' then File.binread("out/#{f}",2560)
         when 'champs.dat' then File.binread("out/#{f}",1152,16640)
         else File.binread("out/#{f}")
         end
    pos=reste.index(bloc) or raise "Rebuild RAID.PRG before measuring #{f}"
    reste[pos,bloc.size]=''.b
    bloc
  end
  data=originaux.zip(fichiers).map do |bloc,f|
    next bloc unless %w[chute.blc].include?(f)
    compact=sans_miroir(bloc)
    raise "Mirror mismatch #{f}" unless avec_miroir(compact)==bloc
    compact
  end.join
  brut=originaux.sum(&:size)
  flux=compresse(data)
  raise "Mismatch #{nom}" unless verifie(flux)==data
  taille=[flux.size,data.size].min
  total+=taille-brut
  printf "%-12s %7d -> %7d bytes\n",nom,brut,taille
end
puts "PRG estimate #{prg.size} -> #{total} bytes, before loader and bank headers"
puts "Resident segments #{texte+donnees+bss} bytes"
