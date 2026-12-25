# Chaque bloc contient le masque et les quatre plans, puis leur miroir.
# Le lecteur 68000 retourne à la volée les motifs absents de la seconde table.
def separe_miroirs(source,normal,reflets,limite)
  donnees=File.binread("out/#{source}.blc")
  raise "Incomplete sprite block: #{source}" unless donnees.bytesize%20==0
  blocs=donnees.scan(/.{20}/m)
  nombre=[limite,blocs.size].min
  File.binwrite("out/#{normal}.blc",blocs.map{|b|b[0,10]}.join)
  File.binwrite("out/#{reflets}.blc",blocs.take(nombre).map{|b|b[10,10]}.join)
  puts "#{normal}: resident mirrors #{nombre}/#{blocs.size}, saved #{(blocs.size-nombre)*10} bytes"
end
