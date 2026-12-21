# Conversion des planches originales en quatre plans entrelacés du ST.
# La couleur 15 scintille avec les torches, on la réserve aux effets.
require 'open3'
require 'stringio'
require_relative 'vallee'
require_relative 'reliefs'
require_relative 'pignons'
require_relative 'quais'
PALETTE_ST=File.binread('out/route.pal').unpack('n*').take(15).map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
PALETTE_ST[9]=[110,218,73]
def morceau(source,x,y,w,h,largeur,hauteur,palette=PALETTE_ST)
  octets,statut=Open3.capture2('magick',"raid/art/#{source}.png",'-crop',"#{w}x#{h}+#{x}+#{y}",'+repage',
    '-filter','Lanczos','-resize',"#{largeur}x#{hauteur}!",'-unsharp','0x0.65+0.75+0.02','-depth','8','rgb:-',binmode:true)
  raise 'Invalid art sheet' unless statut.success? && octets.size==largeur*hauteur*3
  t=Toile.new(largeur,hauteur)
  octets.bytes.each_slice(3).with_index do |(r,g,b),i|
    # Légère trame ordonnée dans les demi-teintes.
    d=[-5,3,5,-3][(i&1)+2*(i/largeur%2)]
    t.l[i/largeur][i%largeur]=palette.each_index.min_by do |c|
      u,v,w=palette[c]
      3*(u-r-d)**2+4*(v-g-d)**2+2*(w-b-d)**2
    end
  end
  t
end

# Les trois encres du lointain changent aux vagues 3 et 5.
# Garder les blancs des lames et le rouge des impacts hors de la trame.
CIELS=[
  [0x335,0x546,0x665, 0x335,0x534,0x755, 0x236,0x325,0x557],
  [0x135,0x367,0x576, 0x134,0x356,0x565, 0x124,0x346,0x467],
  [0x335,0x546,0x756, 0x325,0x535,0x745, 0x224,0x435,0x656],
  [0x235,0x456,0x567, 0x235,0x446,0x656, 0x224,0x345,0x557]
].freeze

def paysage(i)
  pal=PALETTE_ST.dup
  pal[3,3]=CIELS.fetch(i).take(3).map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
  pal
end

def panoramas
  File.binwrite('out/ciels.pal',CIELS.flatten.pack('n*'))

  ['citadelle','port','mines','large'].each_with_index do |nom,i|
    next if i>=2 && ENV['VALBRUME_I']=='1'
    pal=PALETTE_ST.dup
    pal[3,3]=[[73,146,219],[146,219,255],[219,255,255]] if i.odd?
    pal[7,2]=[[255,73,0],[255,182,36]] if i==2
    next if i.zero? # Le ciel des ponts est exporté avec les pignons.
    ciel=morceau('royaumes',0,256*i+2,1536,252,320,68,pal)
    File.open("out/#{nom}.ciel",'wb'){|f|ciel.export(f)}
  end
  # Le talus et les arches partagent la perspective de la forteresse.
  pignons
  pont=morceau('ouvrages',375,514,780,252,128,46)
  pont.l.map!{|l|l+l.take(16)}
  File.open('out/arches.dat','wb'){|f|pont.export(f)}
  data=File.binread("out/rive.dat")
  File.binwrite("out/rive.pair",8.times.map{|i|data[i*6656,3328]}.join)
  nuit=PALETTE_ST.dup
  nuit[3,3]=[[73,146,219],[146,219,255],[219,255,255]]
  rade(nuit)
  File.open('out/quai.plans','wb'){|f|export_relief(f,:quai)}
  unless ENV['VALBRUME_I']=='1'
    navire=morceau('ouvrages',0,770,1536,252,320,99,nuit)
    File.open('out/navire.dat','wb'){|f|navire.export(f)}
  end
  visages=StringIO.new(''.b)
  4.times do |i|
    portrait=if i==2
      morceau('eira',0,0,1254,1254,64,60)
    else
      morceau('portraits',i%2*627+2,i/2*627+2,623,623,64,60)
    end
    portrait.export(visages)
  end
  File.binwrite('out/portraits.dat',visages.string)
  %w[val ile].each_with_index do |nom,chapitre|
    next if chapitre==1 && ENV['VALBRUME_I']=='1'
    frises=StringIO.new(''.b)
    File.open("out/#{nom}.vue",'wb') do |f|
      3.times do |n|
        i=chapitre*3+n
        # Le cadre entier tient à l'écran. Les 18 lignes du bas se
        # prolongent sous la première frise pendant le défilement.
        t=case i
        when 1,2
          morceau('clairiere',0,i==1 ? 1 : 419,1254,414,320,136,paysage(i==1 ? 1 : 3))
        else
          morceau('horizons',i%2*768+4,[3,344,685][i/2],760,334,320,146)
        end
        fond=Toile.new(320,128)
        fond.l.replace(t.l.take(128))
        fond.export(f)
        export_relief(frises,i)
      end
      # Les anciennes marges du défilement accueillent le bas des escales.
      f.write("\0"*6144)
    end
    data=frises.string
    raise 'Panorama overflow' unless data.size==24000
    File.binwrite("out/#{nom}.plans",data)
  end
end
