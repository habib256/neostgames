# Dessins des dalles, vues d'un peu plus haut que le nez : deux lignes de
# dessus, le nez éclairé, cinq lignes de face, puis deux de dessous où les
# corbeaux de pierre sortent de l'ombre. Vingt colonnes par dalle, la largeur
# réelle au milieu du pilier. L'arrondi serre les colonnes vers les bords.
module Dalles
  LARGE=20
  HAUT=10
  # 0 bronze, 1 fragile, 2 neige, 3 braise, 4 quartz, 5 monte-charge.
  MOTIFS=[
    # Bronze de la forge : rivets, tresse, corbeau.
    %w[0eefffffeffffeffffee 0f5555f5555555f5555f 06666666666666666665
       0fffffffffffffffffee 0f5efffe5ff5efffe5fe 0feffe5fe55ef5effefe
       0eeeeeefeffefeeeeeeb 0bbbbbbbbbbbbbbbbbbb 1100deeeeeeeeeedb011 81110dbbbbbbbbd01118],
    # Fragile : pierre fendue, sans corbeau, un éclat déjà parti.
    %w[0333a333033333a30333 0a7aaa0aaaa7aaa0aa7a 077777007777770a7770
       033a3330333a30333a32 0333330333330333333c 0c33303333330333300c
       022cc02c33c0cc3c0122 0122201222012212010c 1010110022010110001c 81181011011811811c18],
    # Neige : congère sur le nez, face de glace, glaçons.
    %w[a7777777777777777777 77777777777777777777 77777a77777777a77777
       a77aaa777aa777aa777a 3a7a33a7a33aa7a33aa3 03a33333a3333a333a33
       0c3c333c33c33c333c32 02a2c2222a22c2a22222 13a1022a2222a222013a 18310011220022a01831],
    # Braise : pierre rouge, le triangle couve sous la surface.
    %w[0bbeeeeeeeeeeeeeeebb 0eeffffffffffffffeee 0f55555555555555555f
       0eeeeeee0660eeeeeeeb 0beeeee066660eeeeebb 0bbeee06666660eeebbb
       0bbbb0066666600bbbbb 0dbbbb00000000bbbbbd 1100dbbbbbbbbbbdd011 81110ddddddddd011118],
    # Quartz : cristal bleu, losange clair.
    %w[02233333333333333322 03aaaaaaaaaaaaaaaaa3 0a777777777777777777
       033333330770333333c2 0c3333307777033333c2 0cc33330777703333cc2
       02cccccc0770cccccc22 0222222220022222222d 11002cccccccccc22011 81110222222222011118],
    # Monte-charge : tôle sombre, flèche d'or, galets de guidage.
    %w[02222222222222222222 0cc33333333333333cc2 06666666666666666665
       02222222066022222228 02622220666602222628 02222206666660222228
       022ccc000660002ccc28 08888888066088888881 100eed100550011deed0 810dbb0110011110bbd1]
  ]
  # Un ton plus sombre, encre par encre.
  SOMBRE={7=>10,6=>5,5=>15,15=>14,14=>11,11=>13,13=>1,10=>3,3=>12,12=>2,2=>8,9=>13,8=>1,4=>12,1=>0,0=>0}
  # Pour chaque colonne : place dans le motif au quart de colonne, puis ton
  # des lignes paires et impaires. 255 hors du nez. Lumière en haut à gauche,
  # tramée entre deux tons.
  def self.colonnes(rayon)
    224.times.map do |x|
      r=(x+0.5-112)/rayon
      next [0,255,255] if r.abs>=1
      a=Math.asin(r)
      clair=Math.cos(a+0.45)
      place=(a*512/(2*Math::PI)*LARGE*4/16).floor%(LARGE*4)
      [place,*2.times.map{|y|pair=(x+y).even?;(clair<(pair ? 0.62 : 0.42) ? 1 : 0)+(clair<(pair ? 0.12 : -0.02) ? 1 : 0)}]
    end
  end
  def self.tons
    un=16.times.map{|c|SOMBRE.fetch(c)}
    [16.times.to_a,un,un.map{|c|SOMBRE.fetch(c)}]
  end
  # La banque entière, comme couronne.i la calcule. Le test les compare.
  def self.banque(rayon)
    cols,t=colonnes(rayon),tons
    MOTIFS.map do |m|
      16.times.map do |cran|
        img=Toile.new(224,HAUT,0)
        cols.each_with_index do |(p,*n),x|
          next if n[0]==255
          u=((p+5*cran)%80)/4
          HAUT.times{|y|img.l[y][x]=t[n[y&1]][m[y][u].hex]}
        end
        s=StringIO.new(''.b);img.export(s);s.string
      end
    end.join
  end
end
