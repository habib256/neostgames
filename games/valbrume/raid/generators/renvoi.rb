require_relative '../../mouvements/gobelin'

# Brisecroc vu de profil, emporté vers la droite. Il ramène les genoux
# au remontant et déploie les jambes lorsque le marteau le reprend.
class GobelinEnVol < Toile
  # Nez relevé, œil écarquillé et bouche ouverte entre les deux crocs.
  VISAGE = %w[
    ............0000000
    ..........005a543220
    .........05a543322110
    .000....00954322982110
    0fe0...099b3229822110
    0fed000966b799321110
    0feddce6666b77766600
    .0feee0aaa06b66660
    ..0dec0a0a00eeddc00
    ...0cc0000feeeddcc0.......00
    ..0eeecddfeeddcccc0000000fe0
    .0edcc0a0dddcccccdeeeeeeed0
    .0c0a00a00dcccccdddc877dc0
    .000a00000dccc00cdc867dc0
    ..0000bb00edc09a0ccddc00
    .0edc0bba0edc090000000
    .0feeeeeeddcc0890
    ..0eeddddccc0000
    ...0ccccc000
    ....00000
  ].freeze
  BOTTE = %w[
    .0000
    05a530
    034320000
    022207890
    012267aa0
    012676890
    .01126780
    ..000000
  ].freeze

  def motif(x,y,lignes)
    lignes.each_with_index do |ligne,j|
      ligne.chars.each_with_index{|c,i|p(x+i,y+j,c.hex) if c.match?(/[0-9a-f]/)}
    end
  end

  def jambe(genou,pied,loin)
    membre(28,29,*genou,4,0)
    membre(*genou,*pied,3,0)
    membre(28,29,*genou,3,loin ? 1 : 3)
    membre(*genou,*pied,2,loin ? 12 : 13)
    x,y=genou
    r(x-2,y-2,5,3,2)
    r(x-2,y-2,4,1,loin ? 3 : 5)
    p(x+2,y,7)
    motif(pied[0]-7,pied[1]-5,BOTTE)
  end

  def initialize(tendu)
    super(64,48)
    # La main lointaine se détache du nez, doigts écartés.
    x=26
    membre(35,24,x,13,3,0)
    membre(35,24,x,13,2,13)
    motif(x-4,6,%w[...00 0..0f0.00 0f00e00e0 0ee0e0e0 .0feeed00 .0edddce0 ..0dcc00 ..08990])
    jambe(tendu ? [22,23] : [21,21],tendu ? [15,17] : [18,13],true)
    # Tunique, ceinture en travers et boucle de cuivre.
    y=25
    membre(28,29,38,y,7,0)
    membre(28,29,38,y,6,6)
    membre(28,27,37,y,4,7)
    fil(28,24,36,y-4,8)
    membre(27,24,31,34,2,0)
    fil(26,24,30,34,7)
    motif(25,24,%w[09990 096790 08990])
    jambe(tendu ? [20,29] : [20,26],tendu ? [12,31] : [15,34],false)
    # Le bandeau suit l'oreille. Le bras libre pend sous la cuirasse.
    fil(47,y-6,60,y-8,11)
    fil(47,y-5,58,y-7,7)
    motif(33,y-16,VISAGE)
    membre(37,y+3,42,35,3,0)
    membre(37,y+3,42,35,2,13)
    motif(33,y-1,Gobelin::EPAULE)
    motif(39,32,%w[.00000 0987800 0789ded00 00eeedcfe0 .0edcd000 ..0e000e0 ..0d0.00 ...0])
  end
end

# Le 68000 réfléchit le profil avec PeintVol. Ranger les groupes
# identiques (visage, bras, cuirasse) dans une troisième liste commune.
encres=[0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14]
blocs={}
poses=[false,true].map do |tendu|
  flux={}
  GobelinEnVol.new(tendu).l.each_with_index do |ligne,y|
    ligne.each_slice(16).with_index do |pixels,x|
      next if pixels.all?(&:negative?)
      flux[160*y+8*x]=blocs[pixels] ||= blocs.size*20
    end
  end
  flux
end
commun=poses.first.select{|adr,bloc|poses.last[adr]==bloc}
listes=[*poses.map{|p|p.except(*commun.keys)},commun].map do |p|
  [*p.to_a.flatten,-1].pack('n*')
end
File.open('out/renvoi.dat','wb') do |f|
  debut=10*blocs.size
  f.write([debut,debut+listes[0].size,debut+listes[0].size+listes[1].size].pack('n3'))
  blocs.each_key do |pixels|
    plans=(-1..3).map{|j|pixels.reduce(0){|m,v|m*2+(v<0 ? 0 : j<0 ? 1 : encres[v][j])}}
    f.write(plans.pack('n5'))
  end
  f.write(*listes)
end
