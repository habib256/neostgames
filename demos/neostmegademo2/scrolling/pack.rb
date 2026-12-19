# Les PRG complets gardent leur en-tête et leur table de relogement.
require_relative 'banques'
require 'open3'
collection = ARGV == ['--collection']
repertoire = collection ? 'out/mega' : 'out'
Dir.mkdir(repertoire) unless Dir.exist?(repertoire)
noms = %w[MENU NEON VALBRUME FORGES GIVRE]
noms += %w[INSIDE VIBE SPARK] if collection

if collection
  ENV['PACK68_HOME'] ||= File.expand_path('~/.cache/pack68')
  require_relative '../../../sdk/tools/pack68/pack'
  require 'fileutils'
  abort 'Run sh sdk/tools/pack68/setup.sh first' unless File.executable?("#{Pack68::HOME}/lp/L-Packer")
  decodeurs={}
  # Une copie de chaque routine dans AUTO pour les sept programmes.
  %w[lz4-fastest zx0].each do |codec|
    FileUtils.cp("#{Pack68::HOME}/#{codec}.bin",repertoire)
  end
end

# La recherche ZX0 peut durer plusieurs minutes. Ne reprendre un bloc
# que si source, compresseur, décodeur et flux comprimé sont inchangés.
def bloc68(codec,data,base)
  cle=Digest::SHA256.new.update(data).update(codec)
  %W[lp/L-Packer #{codec}.bin].each { |n| cle.file("#{Pack68::HOME}/#{n}") }
  bloc="#{base}.LZ"
  cache="#{base}.sha256"
  if File.file?(bloc) && File.file?(cache)
    ancien=File.binread(bloc)
    return ancien if cle.dup.update(ancien).hexdigest==File.read(cache)
  end
  Dir.mktmpdir do |tmp|
    dossier="#{tmp}/bloc"
    info=Pack68.pack(codec,data,dossier)
    # La garde de huit octets est réservée en RAM par le chargeur.
    flux=File.binread("#{dossier}/data.bin",info[:packed])
    File.write(cache,cle.update(flux).hexdigest)
    flux
  end
end

def lz4(data)
  # Un seul bloc de 4 Mio, sans taille de contenu ni somme de trame.
  flux,rc=Open3.capture2('lz4','-q','-12','-B7','--no-frame-crc','-c',stdin_data:data,binmode:true)
  raise 'LZ4 failed' unless rc.success?
  taille=flux[7,4].unpack1('V')
  raise 'Unexpected LZ4 frame' unless flux.getbyte(4)==0x60 && taille+15==flux.size
  flux[11,taille]
end

File.open(collection ? 'out/collection.i' : 'out/catalogue.i','w') do |f|
  f.puts 'Fichiers'
  noms.each do |nom|
    if collection && nom=='MENU'
      f.puts '    dc.l 0,0'
      next
    end
    prg=File.binread("out/#{nom=='INSIDE' ? 'SHOW' : nom}.PRG")
    entete=prg.unpack('nN4')
    raise nom unless entete[0]==0x601a && entete[4]==0 && prg[28,2]=="\x48\x79".b
    if nom!='MENU'
      entree=28+prg[30,4].unpack1('N')
      raise "Missing launch slot: #{nom}" unless prg[entree-6,6]=="MDII\0\0"
    end
    raise nom unless 28+entete[1,3].sum<=916000
    if collection
      filtre=predictions(nom,prg)
      data=prg
      unless filtre.blocs.empty?
        candidat=filtre.encoder
        if lz4(candidat).size+filtre.table.size < lz4(prg).size
          data=candidat
        else
          filtre=Prediction.new(prg)
        end
      end
      # Mesures en trames depuis une disquette ST, voir docs/COMPRESSION.md.
      codec=nom=='VIBE' ? 'zx0' : 'lz4-fastest'
      decodeurs[nom]=codec=='zx0' ? 'DeplieZX0' : 'DeplieLZ4'
      flux=bloc68(codec,data,"#{repertoire}/#{nom}")
      File.binwrite("#{repertoire}/#{nom}.tbl",filtre.table)
      File.write("#{repertoire}/#{nom}.codec",codec)
      puts "#{nom}: #{prg.size} bytes, #{codec} #{flux.size}, table #{filtre.table.size}"
    else
      flux=lz4(prg)
    end
    raise "Overlapping buffers: #{nom}" unless prg.size+flux.size+flux.size%2<=916000
    File.binwrite("#{repertoire}/#{nom}.LZ",flux)
    f.puts "    dc.l Nom#{nom},#{flux.size}"
  end
  noms.each { |nom| f.puts "Nom#{nom} dc.b 92,'#{nom}.LZ',0" }
  f.puts '    even'
  if collection
    f.puts 'Decodeurs','    dc.l 0'
    noms.drop(1).each { |n| f.puts "    dc.l #{decodeurs.fetch(n)}" }
    f.puts 'Filtres','    dc.l 0'
    noms.drop(1).each { |n| f.puts "    dc.l Filtre#{n}" }
    noms.drop(1).each { |n| f.puts "Filtre#{n} incbin \"#{repertoire}/#{n}.tbl\"" }
  end
end
