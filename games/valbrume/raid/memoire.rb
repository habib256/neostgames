# Budget mémoire et disquette du premier épisode. À lancer après la
# construction : un dépassement sort en erreur au lieu de laisser un
# écran blanc au lancement.
#
# Les plafonds sont des mesures, pas des calculs. Les refaire avec
# MESURE=1 après un changement de TOS, de lanceur ou d'émulateur.
require 'tmpdir'
require 'open3'
Dir.chdir(File.expand_path('..',__dir__))

ASM=[ENV['VASM'],'../../tools/bin/vasmm68k_mot'].compact.find{|a|File.executable?(a)} || 'vasmm68k_mot'
BASE=%w[-DROUTE=1 -DRAID=1 -DCONTINENT=1 -m68000 -Ftos -nosym -no-opt].freeze
# Texte + données + BSS, en octets, sur une machine PAL de 1 Mo.
PLAFONDS={
  # Programme des essais. raid/sonde.rb le lance par raid/amorce.s depuis
  # le dossier AUTO, avant le bureau, comme la disquette du jeu. Mesure
  # du 23 décembre 2026 à 940 576 octets : 31 014 octets de pile sur TOS
  # 1.04 et 30 946 sur TOS 1.62. Le plafond garde 4 096 octets de pile.
  # Lancé depuis le bureau GEM, le même programme s'arrêtait à 940 590.
  essais: {options: [], plafond: 967_426, reserve: 2048},
  # Programme de la disquette, déployé par le lanceur depuis AUTO. Sa
  # pile part du haut de la TPA, juste après le BSS. Mesure du 23 décembre
  # 2026 à 957 526 octets : 11 672 octets de pile sur TOS 1.04 et 11 604
  # sur TOS 1.62. Le plafond garde 4 096 octets de pile sur le pire cas.
  disquette: {options: %w[-DDISQUETTE=1 -DLANCEUR=1], plafond: ENV.fetch('PLAFOND_DISQUETTE','965034').to_i, reserve: 2048}
}.freeze
# Deux profils alternés d'une grappe chacun, plus la marge de fin de volume.
GRAPPES_LIBRES=4

def taille(options,extra=[])
  Dir.mktmpdir do |w|
    base=options.include?('-DLANCEUR=1') ? BASE.map{|v|v=='-no-opt' ? '-opt-size' : v} : BASE
    sortie,etat=Open3.capture2e(ASM,*base,*options,*extra,'-o',"#{w}/t.prg",'salle/salle.s')
    abort "Budget: assembly failed\n#{sortie}" unless etat.success?
    File.binread("#{w}/t.prg",12,2).unpack('N3')
  end
end

echec=false
PLAFONDS.each do |nom,regle|
  texte,donnees,bss=taille(regle[:options])
  total=texte+donnees+bss
  if regle[:plafond].zero?
    puts format('Budget %-9s %7d bytes (text %d, data %d, bss %d), ceiling not measured',nom,total,texte,donnees,bss)
    next
  end
  marge=regle[:plafond]-total
  puts format('Budget %-9s %7d bytes, %d below the 1 MB ceiling of %d',nom,total,marge,regle[:plafond])
  if marge<0
    warn "Budget: #{nom} program exceeds 1 MB by #{-marge} bytes"
    echec=true
  elsif marge<regle[:reserve]
    warn "Budget: #{nom} program keeps only #{marge} bytes, below the #{regle[:reserve]}-byte reserve"
  end
end

image='out/Continent.st'
if File.exist?(image)
  secteur=File.binread(image,512)
  octets_secteur,secteurs_grappe,reserves,fats,racine,total,_,par_fat=secteur.unpack('@11vCvCvvCv')
  debut=reserves+fats*par_fat+(racine*32+octets_secteur-1)/octets_secteur
  grappes=(total-debut)/secteurs_grappe
  fat=File.binread(image,par_fat*octets_secteur,reserves*octets_secteur).bytes
  libres=(2...grappes+2).count do |n|
    i=n*3/2
    v=fat[i]|fat[i+1]<<8
    (n.odd? ? v>>4 : v&0xfff).zero?
  end
  puts "Budget floppy    #{libres} free clusters, #{libres*secteurs_grappe*octets_secteur} bytes, #{GRAPPES_LIBRES} required for the two profiles"
  if libres<GRAPPES_LIBRES
    warn "Budget: floppy keeps #{libres} free clusters, #{GRAPPES_LIBRES} required"
    echec=true
  end
end
abort 'Budget exceeded' if echec
