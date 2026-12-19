# Vérifier le format TOS et les bornes du tampon commun avant assemblage.
File.open('out/catalogue.i','w') do |f|
  noms=%w[MENU NEON VALBRUME FORGES GIVRE]
  f.puts 'Fichiers'
  noms.each do |nom|
    fichier="out/#{nom}.PRG"
    prg=File.binread(fichier)
    entete=prg.unpack('nN4')
    raise nom unless entete[0]==0x601a && entete[4]==0 && prg[28,2]=="\x48\x79".b
    raise nom unless 28+entete[1,3].sum<=916000
    system('lz4','-q','-12','-B7','--no-frame-crc','-f',fichier,fichier+'.lz4') or abort
    flux=File.binread(fichier+'.lz4')
    taille=flux[7,4].unpack1('V')
    raise nom unless flux.getbyte(4)==0x60 && taille+15==flux.size && prg.size+taille<=916000
    File.binwrite("out/#{nom}.LZ",flux[11,taille])
    f.puts "    dc.l Nom#{nom},#{taille}"
  end
  noms.each{|nom|f.puts "Nom#{nom} dc.b 92,'#{nom}.LZ',0"}
  f.puts '    even'
end
