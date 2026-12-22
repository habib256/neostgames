# Dictionnaire glissant de 65 535 octets. La distance, en gros-boutiste,
# peut être impaire. Aucun alignement n'est imposé aux banques du jeu.
module RaidPack
  module_function

  def longueur(flux,n)
    while n>=255
      flux << 255
      n-=255
    end
    flux << n
  end

  def compresse(data, lazy: false, depth: 32)
    flux=''.b
    positions={}
    precedent=Array.new(65536)
    i=debut=0
    while i+4<=data.size
      mot=data.byteslice(i,4)
      ancien=positions[mot]
      precedent[i&65535]=ancien
      positions[mot]=i
      unless ancien && i-ancien<=65535
        i+=1
        next
      end
      meilleur=3
      distance=nil
      limite=[65535,data.size-i].min
      depth.times do
        break unless ancien && i-ancien<=65535
        if data.getbyte(ancien+meilleur)==data.getbyte(i+meilleur)
          n=4
          n+=1 while n<limite && data.getbyte(ancien+n)==data.getbyte(i+n)
          if n>meilleur
            meilleur=n
            distance=i-ancien
            break if n==limite
          end
        end
        ancien=precedent[ancien&65535]
      end
      # Un littéral supplémentaire peut débloquer une copie plus longue.
      # La position courante est déjà dans le dictionnaire du tour suivant.
      if lazy && meilleur<64 && i+meilleur+2<data.size
        suivant=positions[data.byteslice(i+1,4)]
        avance=false
        depth.times do
          break unless suivant && i+1-suivant<=65535
          if data.byteslice(suivant,meilleur+2)==data.byteslice(i+1,meilleur+2)
            avance=true
            break
          end
          suivant=precedent[suivant&65535]
        end
        if avance
          i+=1
          next
        end
      end
      brut=i-debut
      flux << ([brut,15].min*16+[meilleur-4,15].min)
      longueur(flux,brut-15) if brut>=15
      flux << data.byteslice(debut,brut) << [distance].pack('n')
      longueur(flux,meilleur-19) if meilleur>=19
      (i+1...[i+meilleur,data.size-3].min).each do |j|
        mot=data.byteslice(j,4)
        precedent[j&65535]=positions[mot]
        positions[mot]=j
      end
      i+=meilleur
      debut=i
    end
    brut=data.size-debut
    flux << ([brut,15].min*16)
    longueur(flux,brut-15) if brut>=15
    flux << data.byteslice(debut,brut)
    raise 'Compression mismatch' unless verifie(flux)==data.b
    flux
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
end

if __FILE__==$PROGRAM_NAME
  require 'tmpdir'
  asm,source,cible,*zones=ARGV
  asm=File.absolute_path(asm) if asm.include?('/')
  original=File.binread(source)
  magic,texte,donnees,bss,symboles,_,options,absolu=original.unpack('nN6n')
  raise 'Invalid TOS program' unless magic==0x601a && symboles==0 && absolu==0
  image=texte+donnees
  memoire=image+bss
  charge=original.byteslice(28..)
  # Les littéraux ajoutent au plus un octet pour 255, plus un jeton.
  # Pour une suite de petites copies, chacune récupère au moins un octet.
  raise 'Unsafe BSS margin' unless image.even? && bss.even? && memoire-charge.size>4096+charge.size/255
  table=nil
  dense=zones.delete('--dense')
  rasters=zones.delete('--rasters')
  raise 'Raster loading requires dense mode' if rasters && !dense
  if dense
    require_relative 'dense'
    raise 'Dense expects a plain PRG' unless zones.empty?
    flux=NgDense.compress(charge)
    # Même dans le pire cas, la fin de la tranche courante ne rattrape
    # pas la source. Une tranche brute occupe 16 Kio et un mot d'entête.
    marge=NgDense::WORKSPACE+NgDense::BLOCK+4096+2*(charge.size/NgDense::BLOCK)
    raise 'Unsafe dense margin' unless memoire-charge.size>marge
  else
    flux=RaidPack.compresse(charge,lazy: !!zones.delete('--lazy'))
  end
  unless zones.empty?
    require_relative 'prediction'
    filtre=Prediction.new(charge)
    zones.each do |zone|
      # Les positions partent du début de TEXT, sans les 28 octets TOS.
      valeurs=zone.split(':').map { |v| Integer(v,10) }
      raise 'Expected offset:length:stride:neighbor' unless valeurs.size==4
      raise 'Predictor outside TEXT/DATA' if valeurs[0]+valeurs[1]>image
      filtre.ajouter(*valeurs)
    end
    essai=RaidPack.compresse(filtre.encoder)
    # Réserver également le coût du décodeur et de la table embarquée.
    if essai.size+filtre.table.size+128<flux.size
      flux=essai
      table=filtre.table
    end
  end
  Dir.mktmpdir do |w|
    File.binwrite("#{w}/flux.bin",flux)
    File.write("#{w}/tailles.i","Memoire equ #{memoire}\nTailleImage equ #{image}\nTailleFlux equ #{flux.size}\n")
    if dense
      File.open("#{w}/tailles.i",'a'){|f|f.puts "DENSE equ 1", "ReserveDense equ #{NgDense::WORKSPACE}"}
    end
    File.open("#{w}/tailles.i",'a'){|f|f.puts 'RASTERS equ 1'} if rasters
    if table
      File.binwrite("#{w}/prediction.bin",table)
      File.open("#{w}/tailles.i",'a') { |f| f.puts 'PREDICTION equ 1' }
    end
    system(asm,'-m68000','-Fbin','-no-opt',"-I#{__dir__}","-I#{__dir__}/../asm/common",'pack.s',
           '-o','stub.bin',chdir:w,out:File::NULL,exception:true)
    stub=File.binread("#{w}/stub.bin")
    raise 'Unexpected stub length' if stub.size-flux.size>1024
    entete=[magic,stub.size,0,memoire-stub.size,0,0,options,0].pack('nN6n')
    File.binwrite(cible,entete+stub+"\0"*4)
    puts "Packed #{source}: #{original.size} -> #{File.size(cible)} bytes"
  end
end
