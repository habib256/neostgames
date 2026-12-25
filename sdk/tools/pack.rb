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

  # Réutiliser le même programme hôte pour plusieurs blocs ou filtres.
  def with_optimal
    require 'open3'
    require 'tmpdir'
    Dir.mktmpdir do |w|
      exe=File.join(w,'optimal')
      system(ENV.fetch('HOSTCC','cc'),'-std=c99','-O3',File.join(__dir__,'optimal.c'),'-o',exe,exception:true)
      yield lambda{|bytes|
        stream,log,status=Open3.capture3(exe,stdin_data:bytes,binmode:true)
        raise "Optimal parse failed: #{log}" unless status.success?
        raise 'Optimal round trip failed' unless verifie(stream,expected:bytes.bytesize)==bytes.b
        stream
      }
    end
  end

  def compresse(data, lazy: false, depth: 32, optimal: false)
    data=data.b
    return with_optimal{|encode|encode.call(data)} if optimal
    raise ArgumentError,'Expected positive search depth' unless depth.is_a?(Integer) && depth.positive?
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
    raise 'Compression mismatch' unless verifie(flux,expected:data.size)==data
    flux
  end

  # Déplacer le flux (complété à un nombre pair d'octets) en haut de
  # la zone, puis déplier à partir de la base avec Decompacte. Le nombre
  # d'octets utiles donné au décodeur ne comprend jamais le bourrage.
  def in_place_bytes(flux, alignment: 16)
    raise ArgumentError, 'Expected even alignment' unless alignment>0 && alignment.even?
    lead=0
    verifie(flux){|read,written|lead=[lead,written-read].max}
    (lead+flux.bytesize+flux.bytesize%2+alignment-1)/alignment*alignment
  end

  # Mêmes contrôles que DecompacteSur si la taille de sortie est connue.
  # Vérifier les bornes avant chaque copie, y compris les extensions de 255.
  def verifie(flux,expected:nil)
    flux=flux.b
    sortie=''.b
    i=0
    lit=lambda do |n|
      if n==15
        loop do
          x=flux.getbyte(i)
          raise 'Truncated RaidPack length' unless x
          i+=1
          n+=x
          break if x<255
        end
      end
      n
    end
    loop do
      code=flux.getbyte(i)
      raise 'Missing RaidPack token' unless code
      i+=1
      n=lit.call(code>>4)
      raise 'Truncated RaidPack literals' if i+n>flux.size
      raise 'RaidPack output too large' if expected && sortie.size+n>expected
      sortie << flux.byteslice(i,n)
      i+=n
      yield i,sortie.size if block_given?
      if i==flux.size
        raise 'Invalid final RaidPack token' unless (code&15).zero?
        raise 'Short RaidPack output' if expected && sortie.size!=expected
        return sortie
      end
      raise 'Truncated RaidPack distance' if i+2>flux.size
      recul=flux.unpack1('n',offset:i)
      i+=2
      raise 'Invalid distance' unless recul.between?(1,sortie.size)
      n=4+lit.call(code&15)
      raise 'RaidPack output too large' if expected && sortie.size+n>expected
      n.times{sortie << sortie.getbyte(sortie.size-recul)}
      yield i,sortie.size if block_given?
    end
  end
end

if __FILE__==$PROGRAM_NAME
  require 'tmpdir'
  require_relative 'prg'
  asm,source,cible,*zones=ARGV
  asm=File.absolute_path(asm) if asm.include?('/')
  original=File.binread(source)
  source_prg=NgPrg.new(original)
  raise 'Invalid TOS program' unless source_prg.symbols.zero? && source_prg.relocatable?
  image=source_prg.size
  memoire=source_prg.ram
  charge=original.byteslice(NgPrg::HEADER..)
  # Les littéraux ajoutent au plus un octet pour 255, plus un jeton.
  # Pour une suite de petites copies, chacune récupère au moins un octet.
  best=zones.delete('--best')
  sector=1
  if option=zones.find{|v|v.start_with?('--sector=')}
    sector=Integer(zones.delete(option).split('=',2).last,10)
    raise 'Expected --best with --sector=1..65536' unless best && sector.between?(1,65536)
  end
  raid_ok=memoire-charge.size>4096+charge.size/255
  raise 'Unsafe BSS margin' unless image.even? && source_prg.bss.even? && (raid_ok || best)
  dense=zones.delete('--dense')
  deep=zones.delete('--dense-deep')
  dense ||= deep
  rasters=zones.delete('--rasters')
  optimal=zones.delete('--optimal')
  fast=zones.delete('--fast-raid')
  auto=zones.delete('--auto-filters') || best
  lazy=zones.delete('--lazy')
  raise 'Select one of --best, --dense, --optimal or --lazy' if [best,dense,optimal,lazy].compact.size>1
  raise 'Raster loading requires dense mode' if rasters && !dense
  raise 'Fast RaidPack requires a RaidPack stream' if fast && dense
  if dense || best
    require_relative 'dense'
    # Même dans le pire cas, la fin de la tranche courante ne rattrape
    # pas la source. Une tranche brute occupe 16 Kio et un mot d'entête.
    marge=NgDense::WORKSPACE+NgDense::BLOCK+4096+2*(charge.size/NgDense::BLOCK)
    dense_ok=memoire-charge.size>marge
    raise 'Unsafe dense margin' if dense && !dense_ok
  end
  require_relative 'prediction'
  ranges=zones.map do |zone|
    values=zone.split(':',-1).map{|v|Integer(v,10)}
    raise 'Expected offset:length:stride:neighbor' unless values.size==4
    raise 'Predictor outside TEXT/DATA' if values[0]+values[1]>image
    values
  end
  # Après restitution du flux, l'espace avant le décodeur est libre.
  # Laisser 1 Kio pour le chargeur et 1 Kio de marge en fin de mémoire.
  scratch=charge.size+charge.size%2
  build=lambda do |w,flux,table,layout,dense:,fast:,wide:|
    File.binwrite("#{w}/flux.bin",flux)
    File.write("#{w}/tailles.i","Memoire equ #{memoire}\nTailleImage equ #{image}\nTailleFlux equ #{flux.size}\n")
    File.open("#{w}/tailles.i",'a'){|f|f.puts 'NG_PACK_FAST equ 1'} if fast
    if dense
      File.open("#{w}/tailles.i",'a'){|f|f.puts "DENSE equ 1", "ReserveDense equ #{NgDense::WORKSPACE}"}
    end
    File.open("#{w}/tailles.i",'a'){|f|f.puts 'RASTERS equ 1'} if rasters
    if auto && table && table.size==14 && table.unpack1('@6n').zero?
      start,stride,_,last=table.unpack('Nnnn')
      step=fast && last>=3 ? 4 : 1
      File.open("#{w}/tailles.i",'a') do |f|
        f.puts "DeltaStart equ #{start}","DeltaStride equ #{stride}",
               "DeltaWords equ #{last+1}","DeltaStep equ #{step}"
      end
    elsif table
      File.binwrite("#{w}/prediction.bin",table)
      File.open("#{w}/tailles.i",'a') { |f| f.puts 'PREDICTION equ 1' }
    end
    if layout
      unit=layout.fetch(:unit)
      pairs=unit==8
      File.open("#{w}/tailles.i",'a') do |f|
        f.puts 'LAYOUT equ 1',"LayoutWork equ #{scratch}",(pairs ? 'PAIRS equ 1' : 'SPLIT equ 1')
        f.puts 'NG_PAIRS_WIDE equ 1' if wide
      end
      File.open("#{w}/layout.i",'w') do |f|
        f.puts "    move.w ##{unit/32-1},d6" unless pairs
        layout.fetch(:groups).each do |offset,length|
          while length>0
            n=[length/unit,65536].min
            f.puts '    movea.l a6,a0',"    adda.l ##{offset},a0"
            f.puts '    movea.l a0,a1' if pairs
            f.puts "    move.w ##{n-1},d7",pairs ? '    bsr NgPairs' : '    bsr NgInterleave'
            length-=unit*n
            offset+=unit*n
          end
        end
      end
    end
    system(asm,'-m68000','-Fbin','-no-opt',"-I#{__dir__}","-I#{__dir__}/../asm/common",'pack.s',
           '-o','stub.bin',chdir:w,out:File::NULL,exception:true)
    stub=File.binread("#{w}/stub.bin")
    next if stub.size-flux.size>1024
    entete=[0x601a,stub.size,0,memoire-stub.size,0,0,source_prg.flags,0].pack('nN6n')
    entete+stub+"\0"*4
  end
  # Ne jamais agrandir un programme en mode automatique. À occupation
  # disque égale, préférer le programme natif, puis le décodeur rapide.
  order=%w[raw optimal-fast optimal dense-deep-fast dense-deep]
  result=best ? original : nil
  selected='raw'
  name='plain'
  score=lambda do |prg,codec,filter|
    # Sur la même variante, éviter un inverse à espace disque égal.
    # Les paires larges ne sont essayées que si leur coût est amorti.
    priority={'plain'=>0,'pairs-wide'=>2,'pairs'=>3}.fetch(filter,1)
    [(prg.size+sector-1)/sector,order.index(codec) || 0,priority,prg.size]
  end
  consider=lambda do |encode,codec|
    use_dense=codec.start_with?('dense')
    workspace=memoire-scratch-2048-(use_dense ? NgDense::WORKSPACE : 0)
    # Deux lecteurs possibles pour le même flux, sans refaire l'analyse.
    readers=best && !fast && sector>1 ? [false,true] : [!!fast]
    Dir.mktmpdir do |w|
      trial=lambda do |stream,tag,table,layout|
        readers.each do |quick|
          kind=quick ? "#{codec}-fast" : codec
          prg=build.call(w,stream,table,layout,dense:use_dense,fast:quick,wide:tag=='pairs-wide')
          next unless prg
          puts "Filter #{best ? kind+' ' : ''}#{tag}: #{prg.size}" if auto
          if !result || (score.call(prg,kind,tag)<=>score.call(result,selected,name))<0
            result,selected,name=prg,kind,tag
          end
        end
      end
      flux=encode.call(charge)
      trial.call(flux,'plain',nil,nil)
      raise 'Unexpected stub length' unless result
      Prediction.each_layout(charge,ranges,source_prg.text,source_prg.data,auto:auto,workspace:workspace) do |tag,data,table,layout|
        # Conserver le seuil et le parseur des anciennes constructions.
        legacy=!auto && !use_dense && !optimal
        stream=legacy ? RaidPack.compresse(data) : encode.call(data)
        next if legacy && stream.size+table.size+128>=flux.size
        trial.call(stream,tag,table,layout)
        if best && sector>1 && tag=='pairs' && workspace>=4096 && layout[:groups].sum(&:last)>=4096
          trial.call(stream,'pairs-wide',table,layout)
        end
      end
    end
  end
  if best
    RaidPack.with_optimal{|encode|consider.call(encode,'optimal')} if raid_ok
    NgDense.with_encoder(deep:true){|encode|consider.call(encode,'dense-deep')} if dense_ok && !fast
    puts "Selected codec: #{selected}"
  elsif dense
    NgDense.with_encoder(deep:!!deep){|encode|consider.call(encode,deep ? 'dense-deep' : 'dense')}
  elsif optimal
    RaidPack.with_optimal{|encode|consider.call(encode,'optimal')}
  else
    consider.call(->(bytes){RaidPack.compresse(bytes,lazy: !!lazy)},lazy ? 'lazy' : 'raid')
  end
  puts "Selected filter: #{name}" if auto
  File.binwrite(cible,result)
  puts "Packed #{source}: #{original.size} -> #{File.size(cible)} bytes"
end
