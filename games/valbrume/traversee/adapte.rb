# Conserver les couleurs du paysage. L'acier et le cuivre de la salle
# empruntent les encres de la pierre et des toits de Valbrume.
def teinte(source,cible,taille)
  encres=[0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
  File.open("out/#{cible}",'wb') do |f|
    File.binread("out/#{source}").unpack('n*').each_slice(taille*5) do |bloc|
      sortie=bloc.first(taille)+[0]*(taille*4)
      taille.times do |i|
        16.times do |b|
          c=4.times.sum{|j|bloc[(j+1)*taille+i][b]<<j}
          4.times{|j|sortie[(j+1)*taille+i]|=encres[c][j]<<b}
        end
      end
      f.write(sortie.pack('n*'))
    end
  end
end
teinte('orbes.dat','sort.dat',6)

# Sur la route les deux orientations sont séparées. La seconde banque
# conserve les blocs fréquents. Les autres sont retournés au décodage.
require_relative '../salle/miroirs'
%w[actifs campagne].each do |source|
  cible=source=='actifs' ? 'route' : 'raid'
  miroir=source=='actifs' ? 'reflets' : 'miroirs'
  teinte("#{source}.blc","#{cible}.blc",1)
  # 40 miroirs de moins libèrent 400 octets pour la fin de l'uppercut.
  separe_miroirs(cible,cible,miroir,source=='campagne' ? 1360 : 3600)
end
File.write('out/miroirs.i',"TailleReflets equ #{File.size('out/miroirs.blc')}\n")
