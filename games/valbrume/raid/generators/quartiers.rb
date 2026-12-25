# Les quartiers du port. Une seule phase de chaque plan voyage sur la
# disquette. Le 68000 compose les autres au changement de quartier.
require_relative '../../../../sdk/tools/pack'
require_relative 'transport'
require_relative '../../../../sdk/tools/storage'

module Quartiers
  # Les trois encres du ciel sont aussi celles des reflets mobiles.
  # Les chairs, le cuir, le métal et le vert des gobelins restent communs.
  VUES=[
    ['market', 'arsenal',   1,338, 0x236,0x457,0x667],
    ['yard',   'arsenal', 344,332, 0x235,0x457,0x677],
    ['forge',  'arsenal', 683,339, 0x334,0x620,0x740],
    ['grotto', 'ecluse',    1,335, 0x325,0x156,0x377],
    ['lock',   'ecluse',  341,338, 0x235,0x457,0x667],
    ['beacon', 'ecluse',  684,338, 0x435,0x744,0x764]
  ].freeze

  class Frise < Toile
    def initialize(w,h,c,n)
      super(w,h,c)
      @n=n
      @rng=Random.new(7907+n*100+w)
    end

    def bande(x,y,couleurs,h)
      couleurs.each_with_index{|c,i|r(x+i,y,1,h,c)}
    end

    def rangs(x,y,couleurs,w)
      couleurs.each_with_index{|c,j|r(x,y+j,w,1,c)}
    end

    def corde(x,y,d,b,c)
      d.times do |i|
        v=y+(4*i*(d-i)*b)/(d*d)
        r(x+i,v,1,2,0)
        p(x+i,v,i%3==0 ? c.last : c.first)
      end
    end

    def tonneau(x,y)
      r(x-5,y+2,11,8,0)
      r(x-4,y,9,12,0)
      bande(x-4,y+2,[11,12,11,10,11,10,11,10,1],8)
      [3,8].each{|j|r(x-4,y+j,9,1,1);r(x-3,y+j,3,1,3)}
      r(x-3,y+1,7,1,12)
      r(x-2,y+2,5,1,10)
      r(x-3,y+10,7,1,10)
    end

    def caisse(x,y)
      r(x,y,13,12,0)
      r(x+1,y+1,11,10,10)
      r(x+1,y+1,11,1,12)
      [1,10].each{|i|r(x+i,y+2,2,9,11)}
      fil(x+2,y+9,x+9,y+2,11)
      p(x+2,y+2,13)
      p(x+10,y+9,2)
    end

    def lanterne(x,y)
      r(x-3,y,7,2,0)
      r(x-2,y+1,5,6,0)
      bande(x-1,y+2,[12,15,12],4)
      p(x,y+3,14)
      r(x-1,y+6,3,1,11)
      p(x,y,13)
    end

    def cristal(x,y,h,b)
      # Deux facettes froides et une arête de lumière.
      (0...h).each do |j|
        u=x+(h-j)*b/h
        a=[j*4/h+1,(h-j+1)/2+1,3].min
        r(u-a,y-h+j,a*2+1,1,0)
        r(u-a+1,y-h+j,a,1,j<h*3/4 ? 4 : 3)
        r(u+1,y-h+j,a-1,1,3)
        p(u-a+1,y-h+j,5) if j<h*2/3
      end
      p(x+b,y-h,6)
    end

    def flotte
      # Chaque silhouette dure au plus quinze lignes devant le fond.
      # Le clapot opaque des seize suivantes cache la ligne d'eau.
      r(0,16,w,16,7)
      eclats(16,16)
      case @n
      when 1
        [30,162].each_with_index do |x,i|
          5.times{|j|r(x-32+3*j,15+j,64-6*j,1,[0,12,10,1,0][j])}
          fil(x-32,15,x-36,11,0)
          fil(x-32,16,x-36,12,11)
          r(x+23,4,2,13,0)
          r(x+16,3,9,2,0)
          lanterne(x+17,4)
          if i==0
            caisse(x-15,4);tonneau(x+2,4)
          else
            [-16,5].each{|a|r(x+a,6,2,10,0)}
            5.times{|j|r(x-18-j,5+j,26+2*j,1,[0,11,13,11,0][j])}
            5.times{|j|r(x-20+j*7,8,4,2,14)}
          end
          4.times{|j|r(x+15-j,21+j*3,5+j*3,1,11+j%2)}
        end
      when 2
        # Pieux de cale et radeaux de rondins.
        [14,94,174].each do |x|
          [0,42].each do |u|
            bande(x+u,6,[0,11,10,0],14)
            rangs(x+u-1,5,[0,12,10],6)
          end
          corde(x+3,9,40,4,[10,11])
          3.times{|j|r(x-8+j*4,15+j*2,60-j*7,2,0);r(x-6+j*4,15+j*2,56-j*7,1,11)}
          [10,33].each{|i|r(x+i,14,2,7,1)}
        end
        fil(139,1,167,16,0);fil(139,2,166,16,10)
        r(135,2,7,3,0);r(137,4,1,6,1)
        r(134,10,7,5,10);r(134,10,7,1,12)
      when 3
        # Au pied des hauts fourneaux, des bennes de métal incandescent.
        [22,102,202].each do |x|
          [0,33].each{|i|bande(x+i,6,[0,2,1,0],13)}
          corde(x+3,6,31,5,[1,3])
          r(x-4,17,45,2,0)
          r(x-4,17,45,1,11)
          7.times{|i|r(x+7+i,11+i,24-2*i,1,[5,14,4,10,1,1,0][i])}
          [12,25].each{|i|disque(x+i,19,3,0);disque(x+i,19,2,2);p(x+i,19,12)}
          4.times{|i|r(x+9+i*2,22+i*2,15,1,[4,11,10,10][i])}
        end
      when 4
        [6,14,46,99,112,185,203,222].each_with_index do |x,i|
          10.times{|j|r(x-j,10+j,j*2+1,1,j<4 ? 1 : 0)}
          cristal(x,17,9+i%3*3,i.even? ? -5 : 3)
          cristal(x+6,18,6,3)
          r(x-7,20,19,1,4)
        end
      when 5
        # Jetée des vannes. Les trous entre les pilotis sont transparents.
        [16,144].each do |x|
          [0,50].each do |i|
            bande(x+i,6,[0,3,2,2,1,0],15)
            rangs(x+i-1,5,[0,4,2,0],8)
          end
          r(x+6,12,44,3,0);r(x+6,12,44,1,3)
          6.times{|i|r(x+8+i*7,10,4,2,1);r(x+8+i*7,10,4,1,3)}
          4.times{|i|r(x+9+i*11,15,3,5,1);p(x+9+i*11,15,3)}
          r(x-3,21,62,1,2)
        end
      when 6
        [22,151,213].each_with_index do |x,i|
          h=i==2 ? 9 : 14
          r(x,16-h,1,h,0)
          (h-3).times do |j|
            r(x-j-2,18-h+j,j+1,1,14)
            r(x+1,18-h+j,j/2+1,1,12)
          end
          4.times{|j|r(x-h-1+2*j,15+j,h*2-j*4+2,1,[0,11,10,0][j])}
          r(x-5,16-h,5,1,11)
          r(x-h+4,20,h*2-3,1,12)
        end
      end
      self
    end

    # Une seule nappe en perspective, partagée par la frise lointaine et
    # l'eau proche. P est la profondeur, zéro au pied du décor. Au loin,
    # des rides fines et serrées. Vers le quai, des houles plus longues,
    # plus espacées et plus sombres, qui laissent lire les combattants.
    def eclats(y,h)
      loin=h==16 ? 0 : 16
      ombre,fond,ride,crete=[[0,7,1,3],[0,7,1,3],[0,1,10,11],
                             [0,7,2,4],[0,7,2,3],[0,7,2,11]][@n-1]
      lueur=[[11,12,13],[2,3,5],[11,12,14],[3,4,5],[2,3,4],[12,13,14]][@n-1]
      h.times do |j|
        prof=loin+j
        r(0,y+j,w,1,fond)
        # Clarté rasante au loin, eau profonde au ras du quai.
        teinte=prof<9 ? ride : ombre
        pas=prof<3 ? 2 : prof<9 ? 4 : prof<38 ? 0 : prof<48 ? 4 : 2
        (0...w).step(pas){|x|p(x+(prof.even? ? 0 : pas/2),y+j,teinte)} if pas>0
      end
      prof=1.0
      rang=0
      while prof<62
        force=prof/62
        if prof>=loin-3 && prof<loin+h+3
          houle(y+prof-loin,y,h,force,rang,ombre,force<0.55 ? crete : ride,ride)
        end
        prof+=2.7+force*8
        rang+=1
      end
      scintille(y,h,loin,lueur)
      # Liseré d'écume contre les coques et les pilotis.
      (0...w).step(16){|x|r(x+x/16%2*3,y,9,1,crete)} if loin.zero?
      self
    end

    # Une crête sinueuse. Le creux sombre passe juste dessous. Le motif
    # revient tous les 64 pixels : la banque des six quartiers est pleine.
    def houle(base,haut,h,force,rang,ombre,crete,ride)
      n=[4,3,2,1][(force*3.99).floor]
      a=0.4+1.9*force
      w.times do |x|
        t=2*Math::PI*(x%64)/64
        v=Math.sin(t*n+rang*2.3)+0.5*Math.sin(t*(n+1)+rang*1.1)
        q=(base+a*v).round
        next unless q.between?(haut,haut+h-1)
        # La crête s'efface dans les creux et ne trace jamais de barre.
        next if v>0.75
        r(x,q+1,1,1,ombre) if q+1<haut+h && force>0.12
        p(x,q,v<-0.35 ? crete : ride)
      end
    end

    # Éclats de lumière semés sur toute la largeur, plus longs et plus
    # rares en approchant. La frise et l'eau proche défilent à des vitesses
    # différentes : une colonne de lumière dessinée sur les deux se coupe à
    # leur jonction dès que la caméra bouge. Aucun alignement d'une ligne à
    # la suivante, donc rien à couper. Même période que la houle.
    def scintille(y,h,loin,tons)
      h.times do |j|
        prof=loin+j
        next if prof>44 || (prof>8 && prof%3==2) || (prof>26 && prof.odd?)
        long=4+prof/6+prof*5%3
        x=(prof*39+11)%64
        (0...w).step(64) do |bloc|
          # Reboucler sur la largeur du motif, sans tronquer au raccord.
          long.times do |i|
            coeur=prof<30 && i.between?(long/4,long*3/4-1)
            p((bloc+x+i)%w,y+j,coeur ? tons[prof<14 ? 2 : 1] : tons[0])
          end
        end
      end
    end

    def flot
      r(0,0,w,h,7)
      eclats(0,h)
      case @n
      when 1
        3.times{|i|r(i*32+4,0,2,11-i,1);r(i*32+7,2,3,7-i,10)}
      when 2
        3.times{|i|fil(18+i*24,9,38+i*24,0,1)}
      when 3
        # Sous la passerelle, les canaux de coulée.
        [14,75].each do |x|
          bande(x,0,[1,0,1,3,2,1,0,1],36)
          rangs(x-2,4,[0,11,10,0],12)
          4.times{|i|r(x-4+i,33+i,18,1,10)}
        end
      when 4
        [30,110].each do |x|
          15.times{|i|r(x-i,29+i,i*2,1,1)}
          cristal(x,43,15,-5);cristal(x+6,44,7,5)
        end
      when 5
        [37,96].each do |x|
          4.times{|i|fil(x+i*5,0,x+i*5-15,11,[2,3,2,1][i])}
        end
      when 6
        [8,58,98].each do |x|
          fil(x,24,x+9,21,2);r(x+8,21,12,1,3)
          r(x+11,20,5,1,12)
        end
      end
      self
    end

    def parapet
      case @n
      when 1,2
        # Un bord continu sous la ligne des pieds, sans faux obstacles.
        rangs(0,10,@n==1 ? [11,10,1] : [3,2,1],w)
        (w/32).times{|i|p(32*i,10,1);p(32*i+1,11,2)}
      when 3
        8.times do |i|
          x=i*64
          bande(x,0,[0,3,2,1,0],13)
          8.times{|j|r(x+j*8,6,6,4,0);r(x+j*8,6,6,1,3)}
          rangs(x,10,[1,2,0],64)
          if i.odd?
            r(x+19,3,24,10,0)
            4.times{|j|bande(x+21+j*5,5,[1,11,4,5],7)}
            r(x+20,3,22,1,11)
          end
        end
      when 4,5
        rangs(0,9,[3,2,1,1],w)
        (w/32).times{|i|r(i*32,9,1,4,0)}
      when 6
        8.times do |i|
          x=i*64
          corde(x+3,3,61,6,[11,12])
          bande(x,3,[0,12,11,10,10,0],10)
          rangs(x-1,2,[0,14,11,0],8)
        end
      end
      self
    end

    def sol
      # Chaque travée de 128 pixels rejoint la suivante à la ligne 183.
      case @n
      when 1,5
        d=@n==1 ? 16 : 32
        (w/d).times do |i|
          x=i*d
          a=@n==1 ? [12,11,10,11,10,1] : [4,3,2,2,2,1]
          rangs(x+1,0,a,d-1)
          rangs(x-d/2+1,7,a,d-1)
          p(x+1,1,a.first);p(x+5,8,a.first)
          r(x+7,4,6,1,1)
          r(x,13,d,1,2)
        end
      when 2,6
        c=@n==2 ? [12,11,11,10,1,12,11,11,10,10,1,0,2,1] : [13,12,11,11,10,0,11,10,10,1,0,2,1,0]
        rangs(0,0,c,w)
        4.times do |i|
          x=i*32
          r(x,0,1,5,0);r(x+16,5,1,6,0)
          r(x+4,2,11,1,10);r(x+6,1,7,1,12)
          r(x+13,11,5,5,1);r(x+13,11,4,1,3);p(x+15,13,12)
        end
      when 3
        rangs(0,0,[3,2,2,1,1,1,2,1,1,0,1,2,1],w)
        16.times{|i|x=i*8;r(x,3,5,3,0);r(x+1,4,3,1,11);p(x,1,4)}
        4.times{|i|x=i*32;r(x,8,5,7,0);r(x+1,8,3,5,2);p(x+2,9,13)}
      when 4
        rangs(0,0,[3,2,2,2,1,1,1,1,7,1,0,0,1],w)
        8.times do |i|
          x=i*16;r(x,1,6,1,3);fil(x+7,1,x+4,6,1)
          r(x+6,6,6,1,2);p(x+12,2,4);fil(x+4,9,x+9,13,0)
        end
      end
      self
    end
  end

  module_function

  def palette(couleurs)
    encres=File.binread('out/route.pal',32).unpack('n*')
    encres[3,3]=couleurs
    raise 'Repeated harbor color' unless encres.uniq.size==16
    pal=PALETTE_ST.dup
    pal[3,3]=couleurs.map{|v|[8,4,0].map{|s|((v>>s)&7)*255/7}}
    pal[9]=[0,0,36]
    pal
  end

  def paysage(n,source,y,h,pal)
    # Le HUD occupe les lignes 0..27. Les douze lignes entre la légende
    # et la vue ne sont découvertes que pendant le dialogue.
    vue=morceau(source,0,y,1536,h,320,80,pal)
    t=Toile.new(320,92,0)
    t.l[12,80]=vue.l
    t.r(0,5,320,1,1)
    7.times do |i|
      x=40+i*40
      t.r(x-19,5,39,1,i<=n ? 11 : 2)
      t.disque(x,5,4,0)
      t.disque(x,5,3,i<=n ? 12 : 2)
      t.disque(x,5,2,i==n ? 14 : 1)
      t.p(x,5,i<n ? 13 : 6)
    end
    t
  end

  # Une même archive, deux plans de rangement. Au titre, le 68000
  # fabrique une phase à la demande. Les autres phases et la quatrième
  # page d'écran sont libres jusqu'au premier combat.
  def adresse(part,bases)
    b,offset=part
    "#{bases.fetch(b)}+#{offset}"
  end

  def table(plan,bases,blocs)
    plan.parts.each_with_index.map do |parts,i|
      base=parts.size==1 ? adresse(parts.first,bases) : 'FinVuePort'
      "    dc.l #{base}\n    dc.w #{blocs[i].size}"
    end
  end

  def construit
    teintes=StringIO.new(''.b)
    vues=VUES.each_with_index.map do |(nom,source,y,h,*couleurs),i|
      n=i+1
      teintes.write(couleurs.pack('n*'))
      fond=StringIO.new(''.b)
      paysage(n,source,y,h,palette(couleurs)).export(fond)
      bateaux=StringIO.new(''.b)
      ecrit_pignons(bateaux,Frise.new(256,32,-1,n).flotte,fond.string,1)
      data=StringIO.new(''.b)
      data.write(fond.string[0,68*160],bateaux.string)
      Frise.new(512,13,0,n).parapet.export(data)
      [[Frise.new(128,46,0,n).flot,16],[Frise.new(128,17,0,n).sol,64]].each do |t,raccord|
        t.l.each{|l|l.concat(l.first(raccord))}
        t.export(data)
      end
      raise 'Invalid harbor layout' unless data.size==10880+8448+3328+3312+1632
      File.binwrite("out/port/#{nom}.dat",data.string)
      # Rapprocher les pixels voisins avant la recherche de répétitions.
      # Le même rangement est réversible sur les masques de la frise.
      data.string
    end
    # Banc SDK PAL des deux lectures de la grotte, hors FDC. Les autres
    # quartiers ont un seul format, leur coût commun ne pèse pas sur le choix.
    grotte=VUES.index{|vue|vue.first=='grotto'}
    variantes={}
    RaidPack.with_optimal do |encoder|
      vues.each_with_index do |data,i|
        code=encoder.call(Transport.paires(data))
        variantes[i]=[{stream:code,bytes:code.size+code.size%2,ms:i==grotte ? 313 : 0}]
        next unless i==grotte
        brut=encoder.call(data)
        variantes[i]<<{stream:brut,bytes:brut.size+brut.size%2,ms:118,direct:true}
      end
    end
    stockage=NgSelect::Storage
    budget=stockage.align(variantes.values.sum{|v|v.first[:bytes]},1024)+1024
    choix=stockage.select(variantes,files:{port:[[0,variantes.keys]]},budget:budget) do |selection|
      tailles=selection.values.map{|v|v[:bytes]}
      jeu=stockage.place(tailles,[23680,26624,25726],variable:2,fragment:true)
      visite=stockage.place(tailles,[7*4608,7*3328,30720])
      [jeu,visite] if jeu && visite
    end
    raise 'District storage overflow' unless choix
    jeu,balade=choix.placement
    direct=choix.choices.find{|_,v|v[:direct]}&.first || -1
    blocs=choix.choices.values.map{|v|v[:stream]}
    blocs.each_with_index{|code,i|puts "Harbor #{VUES[i].first} #{vues[i].size} -> #{code.size} bytes"}
    File.binwrite('out/marees.pal',teintes.string)
    bases=%w[ReserveMarche ReserveCale Couronnebas]
    table=table(jeu,bases,blocs)
    visite=table(balade,%w[Village+4608 Berges+3328 Escales],blocs)
    pos=jeu.used
    fragments=jeu.parts.find{|parts|parts.size>1} || []
    raise 'Split district exceeds bridge' if fragments.sum(&:last)>47104-27600
    raise 'Too many split districts' if jeu.parts.count{|parts|parts.size>1}>1
    flux=blocs.map{|b|b.ljust(b.size+b.size%2,"\0")}.join
    flux << "\0"*(-flux.size%512)
    somme=Transport.somme(flux)
    File.open('out/marees.i','w') do |f|
      f.puts "LectureMarees equ #{flux.size}", "SommeMarees equ $#{somme.to_s(16)}"
      f.puts "StockRoi equ #{pos[2]}", "StockCale equ #{pos[1]}", "StockMarche equ #{pos[0]}"
      f.puts table
      f.puts 'PlansBalade',visite
      f.puts "QuartierDirect equ #{direct}", "NbFragments equ #{fragments.size}"
      f.puts 'ChargementPort'
      jeu.parts.each do |parts|
        f.puts 'FragmentsPort' if parts.size>1
        parts.each{|part|f.puts "    dc.l #{adresse(part,bases)}", "    dc.w #{part.last}"}
      end
    end
    File.binwrite('out/marees.dat',flux)
    puts "Harbor district bank #{flux.size} bytes"
  end
end
