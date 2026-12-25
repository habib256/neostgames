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
  fond=titre=='attente' ? File.binread('out/attente.vue') : RaidPack.verifie(File.binread("out/#{titre}.dat"))
  check_picture(pixels.last(25*320),fond.byteslice(175*160,25*160),"#{nom} footer")
end

# Captures du ST PAL, hors bordures du Shifter.
def rendu(prefix,t)
  data=File.binread(format('%s%05d.ppm',prefix,t)).split("\n",4).last
  200.times.map{|y|data.byteslice(((38+y)*416+48)*3,320*3)}.join
end

def legende(image,y,texte,x=0,centre:false)
  police=File.binread('out/runes.fnt')
  8.times do |rang|
    ligne=image.byteslice((y+2+rang)*960+x*3,(320-2*x)*3)
    fond=image.byteslice(y*960+x*3,3)
    pixels=ligne.scan(/.../mn).map{|rgb|rgb==fond ? '0' : '1'}.join
    attendu=texte.bytes.map{|c|police.byteslice((c-32)*8+rang,1).unpack1('B*')}.join
    if centre
      raise "Off-center caption: #{texte}" unless pixels==attendu.center(pixels.size,'0')
    else
      raise "Missing caption: #{texte}" unless pixels.include?(attendu)
    end
  end
end
