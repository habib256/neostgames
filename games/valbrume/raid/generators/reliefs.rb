# Frises de 256 pixels. La crête est masquée, puis la matière est
# entièrement opaque. Éviter les trous de détourage au pied des objets.
def frise(i,proche)
  if proche
    haut,bas=[[34,159],[189,322],[360,491],[524,662],[695,827],[854,991]].fetch(i)
    source='talus'
    h=24
    masque=8
  else
    haut,bas=[[10,159],[174,327],[344,501],[516,681],[696,835],[850,1007]].fetch(i)
    source='traversees'
    h=30
    masque=6
  end
  # Conserver la silhouette basse des racines sans tronc tronqué.
  if !proche && i==1
    source='racines'
    taille='2172x229+0+239'
  else
    taille="1536x#{bas-haut}+0+#{haut}"
  end
  brut=IO.popen(['magick',"raid/art/#{source}.png",'-crop',taille,'+repage','-filter','Lanczos',
                 '-resize',"256x#{h}!",'-unsharp','0x0.65+0.65+0.02','-depth','8','rgba:-'],'rb', &:read)
  raise 'Invalid silhouette' unless $?.success? && brut.size==256*h*4
  t=Toile.new(256,h)
  # Les masses proches passent dans l'ombre pour détacher les combattants.
  brut.bytes.each_slice(4).with_index do |(r,g,b,a),p|
    y,x=p.divmod(256)
    next if a<150
    gain=proche ? 0.76-y*0.006 : (i==1 ? 1.07 : 0.89)-y*0.004
    # Garder le liseré des racines, assombrir le fond derrière les armes.
    gain*=0.68 if i==1 && (proche || y>=masque)
    r,g,b=[r,g,b].map{|v|v*gain}
    t.p(x,y,PALETTE_ST.each_index.min_by do |c|
      u,v,w=PALETTE_ST[c]
      3*(u-r)**2+4*(v-g)**2+2*(w-b)**2
    end)
  end
  256.times do |x|
    haut=t.l.index{|l|l[x]>=0} || h
    [haut,masque].min.upto(h-1) do |y|
      next if t.l[y][x]>=0
      voisin=[haut,y-1].max.clamp(0,h-1)
      t.p(x,y,[0,t.l[voisin][x]].max)
    end
  end
  [t,masque]
end

def export_relief(f,i)
  debut=f.pos
  opaques=[false,true].map do |proche|
    t,h=i==:quai ? frise_du_quai(proche) : frise(i,proche)
    raise 'Unexpected strip height' unless h==(proche ? 8 : 6)
    raise 'Opaque outline' unless t.l.take(h).flatten.include?(-1)
    raise 'Hole below overlap' if t.l.drop(h).flatten.any?(&:negative?)
    t.l.each_with_index do |l,y|
      ligne=Toile.new(t.w+16,1)
      ligne.l[0]=l+l.take(16)
      ligne.export(f,y<h)
    end
    # Le bit testé par DBRA descend de h-1 à 0. Le raccord de seize
    # pixels est une copie de la ligne, identique pour toute rotation.
    t.l.take(h).reduce(0){|bits,l|2*bits+(l.any?(&:negative?) ? 0 : 1)}
  end
  raise 'Wrong strip size' unless f.pos-debut==7820
  f.write(opaques.pack('C2').ljust(8000-7820,"\0"))
end
