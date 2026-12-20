require_relative '../../../sdk/tools/pack'

# Vérifier les quatre plans indépendamment des différences de DAC ST/STE.
def check_picture(pixels,data,nom)
  couleurs={}
  i=0
  data.unpack('n*').each_slice(4) do |plans|
    15.downto(0) do |b|
      index=4.times.sum{|p|plans[p][b]<<p}
      couleur=pixels.fetch(i)
      couleurs[index]||=couleur
      raise "Wrong #{nom} at pixel #{i}" unless couleurs[index]==couleur
      i+=1
    end
  end
  raise "Incomplete #{nom}" unless i==pixels.size && couleurs.values.uniq.size==couleurs.size
  couleurs
end

# Comparer la totalité du dessin et les 25 lignes du message.
def check_preview(image,vue,titre,nom)
  pixels=image.scan(/.../mn)
  check_picture(pixels[67*320,108*320],File.binread("out/#{vue}",108*160),nom)
  fond=RaidPack.verifie(File.binread("out/#{titre}.dat"))
  check_picture(pixels.last(25*320),fond.byteslice(175*160,25*160),"#{nom} footer")
end
