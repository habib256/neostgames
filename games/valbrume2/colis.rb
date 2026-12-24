# Range le jeu en trois paquets ZX0 pour lanceur.s : chaque programme sans
# les dessins de Bram, puis ces dessins une seule fois. Demande Pack68.
# Les flux sont gardés dans out/zx0, nommés d'après leur contenu.
Dir.chdir(__dir__)
abort 'Set PACK68_HOME, see sdk/tools/pack68/UTILISATION.md' unless ENV['PACK68_HOME'] && File.directory?(ENV['PACK68_HOME'])
require_relative '../../sdk/tools/pack68/pack'
require 'fileutils'
FileUtils.mkdir_p('out/zx0')
FileUtils.cp("#{Pack68::HOME}/zx0.bin",'out/zx0.bin')

def flux(donnees)
  nom="out/zx0/#{Digest::SHA256.hexdigest(donnees)[0,24]}"
  unless File.file?(nom)
    Dir.mktmpdir do |d|
      # Pack68 ajoute huit octets de garde, remis plus bas.
      Pack68.pack('zx0',donnees,"#{d}/flux")
      File.binwrite(nom,File.binread("#{d}/flux/data.bin")[0..-9])
    end
  end
  FileUtils.touch(nom)
  File.binread(nom)
end
def somme(octets) = octets.unpack('N*').sum&0xffffffff
def complete(octets) = octets+"\0"*(-octets.bytesize%4)
# Sept longs puis le flux et ses huit octets de garde.
def colis(nom,texte,donnees,reserve,brut,trou)
  brut=complete(brut)
  f=flux(brut)+"\0"*8
  File.binwrite("out/#{nom}.PAK",[texte,donnees,reserve,brut.size,f.size,trou,somme(brut)].pack('N7')+f)
  puts "#{nom}: #{brut.size} -> #{f.size+28} bytes"
end

images,lignes,motifs,masques=%w[bram lignes motifs masques].map{|n|File.binread("out/#{n}.bin")}
raise 'Uneven banks' unless images.size.even? && motifs.size%4==0
bram=images+lignes+motifs+masques
bram << "\0" if bram.size.odd?
# Octets de même poids côte à côte : les flux y gagnent beaucoup.
range=->(b,n){n.times.map{|k|(k...b.size).step(n).map{|i|b.getbyte(i)}.pack('C*')}.join}
colis('BRAM',0,0,0,range[images,2]+lignes+range[motifs,4]+masques+"\0"*(masques.size%2),0)
File.write('out/colis.i',"TailleImages equ #{images.size}\nPlaceMotifs equ #{images.size+lignes.size}\nTailleMotifs equ #{motifs.size}\n")
{'SEA'=>'out/MER.PRG','CLIMB'=>'montee/out/CLIMB.PRG'}.each do |nom,prg|
  o=File.binread(prg)
  magic,texte,donnees,reserve,symboles,_,_,absolu=o.unpack('nN6n')
  raise "Bad program #{prg}" unless magic==0x601a && symboles==0 && absolu==0
  image=texte+donnees
  trou=image-bram.size
  raise "Bram must close the data of #{prg}" unless o.byteslice(28+trou,bram.size)==bram && trou.even?
  table=o.byteslice(28+image..)
  # Aucun relogement dans les dessins.
  place=table.unpack1('N')
  table.byteslice(4..).each_byte{|b|break if b==0;place+=b==1 ? 254 : b}
  raise "Relocation inside Bram in #{prg}" unless place<trou
  colis(nom,texte,donnees,reserve,o.byteslice(28,trou)+table,trou)
end
# Ne garder que les flux récents.
Dir['out/zx0/*'].sort_by{|f|-File.mtime(f).to_f}.drop(12).each{|f|File.delete(f)}
