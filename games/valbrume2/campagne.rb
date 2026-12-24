require_relative 'etapes'
require_relative 'enigmes'
require_relative '../../sdk/tools/dense'
require_relative '../valbrume/raid/generators/compagne'

# La police de la première aventure s'arrêtait au chiffre quatre.
FONT.merge!('5'=>[31,16,30,1,1,17,14],'6'=>[6,8,16,30,17,17,14],
            '7'=>[31,1,2,4,8,8,8],'8'=>[14,17,17,14,17,17,14],'9'=>[14,17,17,15,1,2,12])

module Voyage
  AURORE=7
  def self.encres(k)
    Paysage::SALLES.fetch(k)
  end

  # Une seule conversion de la planche de motifs pour toutes les salles.
  class Salle < Gravure
    include Littoral
    attr_reader :annexes,:motifs

    def initialize(k,fond,cache,fin=false)
      super(320,200,0)
      @vignettes=cache
      @plan=PLANS.fetch(k)
      @mine=k>=9
      @rng=Random.new(771+k)
      @annexes=[]
      @motifs=[]
      treuil=k==TREUIL[0] && !fin ? @plan.sols[TREUIL[1]] : nil
      # Les voiles de l'aurore demandent une trame plus riche.
      l[14,173]=Paysage.fondu(fond,Voyage.encres(k),k==AURORE ? 75 : Paysage::CONTRASTE)
      # Ignorer seulement les points isolés dont les quatre voisins
      # sont de même couleur. Garder les arêtes et les lueurs claires.
      avant=l.map(&:dup)
      (15..185).each do |y|
        rang=avant[y]
        (1..318).each do |x|
          c=rang[x-1]
          next if rang[x]==c || rang[x].between?(5,7)
          l[y][x]=c if c==rang[x+1] && c==avant[y-1][x] && c==avant[y+1][x]
        end
      end
      return reunion if fin
      numero='%02d/10'%(@mine ? k-8 : k+2)
      nom=(@mine ? 'MINE ' : 'COAST ')+numero+'  '+@plan.nom
      frise(self,187,nom,'UP JUMP / CLIMB    FIRE ATTACK    DOWN CROUCH')
      # Le bandeau inférieur, commun à la crique, est ajouté après décodage.
      if @mine
        r(208,2,42,9,0)
        texte(l,218,3,'GEMS',1,10)
      end
      # Accrocher les plateaux aux parois, puis peindre leurs arêtes.
      @plan.sols.each do |sol|
        a,b,h,mat=sol
        next if %i[rouge bleu].include?(mat)
        # Les chaînes du treuil courent jusqu'au point bas du plateau.
        support(a,b,sol.equal?(treuil) ? TREUIL[3] : h,mat,sol.equal?(treuil))
      end
      x,y=@plan.sortie
      dessine(:porte,x-43,y-56,87,56)
      @plan.sols.each do |sol|
        a,b,h,mat=sol
        # Les sols de couleur sont peints par le jeu, voir enigmes.i.
        next if %i[rouge bleu].include?(mat)
        next plateau(a,b,h,mat) unless sol.equal?(treuil)
        # Ce plateau n'est pas gravé dans le fond. Le jeu le pose lui-même.
        fond_intact=l[h-1,13].map(&:dup)
        plateau(a,b,h,mat)
        @motifs<<l[h-1,13].map{|row|row[a,64]}
        l[h-1,13]=fond_intact
      end
      @plan.echelles.each{|cx,bas,haut|dessine(:echelle,cx-11,haut-2,23,bas-haut+3)}
      if @plan.coffre
        cx,cy=@plan.butin[1]
        coffre(cx,cy,true)
        @annexes=l[cy-24,24].map{|row|row[cx-16,32]}
        coffre(cx,cy,false)
      else
        @annexes=Array.new(24){[0]*32}
      end
      @annexes+=l[y-32,32].map{|row|row[x-10,32]}
      fer=Voyage.plan('herse',32).first(32)
      fer.each_with_index{|row,i|l[y-32+i][x-10,22]=row.take(22)}
      manche_a_air if k==MOULINS
      plaques if k==FORGE
    end

    # Au repos la manche pend, dans le fond. Quatre vues opaques la
    # remplacent quand le vent se lève, deux par direction.
    def manche_a_air
      r(217,49,3,40,0)
      r(218,49,1,40,15)
      r(217,48,3,2,6)
      propre=l[48,14].map(&:dup)
      [1,-1].each do |sens|
        2.times do |phase|
          20.times do |i|
            x=218+sens*(i+1)
            h=4-i/8
            y=54+(i>7 ? (phase==0 ? -1 : 1) : 0)+(i>14 ? (phase==0 ? 1 : -1) : 0)
            r(x,y-h-1,1,2*h+3,0)
            r(x,y-h,1,2*h+1,i/5%2==0 ? 14 : 7)
          end
          @motifs<<l[48,14].map{|row|row[192,48]}
          l[48,14]=propre.map(&:dup)
        end
      end
      r(218,51,7,11,0)
      [14,7,14].each_with_index{|c,i|r(219,52+3*i,5-i,3,c)}
    end

    # Les trois plaques partagent le même dessin. Tiède puis incandescente.
    def plaques
      # La ligne 187 appartient déjà au bandeau : douze lignes suffisent.
      froid=l[175,12].map{|row|row[96,48]}
      autres=[[176,175],[128,91]].map{|x,y|l[y,12].map{|row|row[x,48]}}
      raise 'Forge plates differ' unless autres.all?{|m|m==froid}
      [{2=>13,8=>13,3=>14,5=>15,6=>5},{2=>15,8=>15,3=>5,5=>7,6=>7,15=>6}].each do |teintes|
        @motifs<<froid.map{|row|row.map{|c|teintes.fetch(c,c)}}
      end
    end

    def support(a,b,y,mat,treuil=false)
      if mat==:s || y>=170 && (a==0 || b==319)
        r(a,y+2,b-a+1,185-y,1)
      elsif a==0 || b==319
        x=a==0 ? 0 : 302
        3.times do |j|
          r(x,y+7+6*j,18,6,1)
          r(x+2,y+7+6*j,14,5,8)
          p(x+3,y+8+6*j,2)
        end
      elsif y>=149
        [a+10,b-10].each do |x|
          [0,14,13,1,0].each_with_index{|c,i|r(x+i-2,y+4,1,183-y,c)}
          r(x-3,y+13,7,2,1)
          r(x-2,y+13,4,1,15)
          r(x-5,182,12,1,8)
        end
      else
        [a+6,b-7].each do |x|
          plafond=@plan.sols.filter_map{|u,v,h,_|h if x.between?(u,v) && h<y}.max || 14
          r(x,plafond,2,y-plafond,1)
          plafond.step(y-1,4){|j|r(x,j,1,2,@mine ? 3 : 15)}
          next if treuil
          r(x-2,y-2,6,3,0)
          r(x-1,y-2,4,1,5)
        end
      end
    end

    def plateau(a,b,y,mat)
      w=b-a+1
      case mat
      when :s
        r(a,y,w,187-y,5)
        r(a,y+6,w,3,15)
        (w/3).times{p(a+@rng.rand(w),y+2+@rng.rand(6),@rng.rand(2)==0 ? 6 : 14)}
        dessine(:feuilles,a==0 ? -9 : 299,y-22,31,24,a!=0)
      when :h
        dessine(:herbe,a-2,y-4,w+4,21)
        dessine(:feuilles,a==0 ? -6 : 296,y-22,30,23,a!=0) if a==0 || b==319
      when :r
        dessine(:rondins,a-1,y-1,w+2,15)
      when :b
        dessine(:quai,a-1,y-1,w+2,16)
      when :f
        r(a,y,w,12,0)
        r(a+1,y+1,w-2,9,2)
        r(a+1,y+3,w-2,6,8)
        (a+2).step(b-5,10) do |x|
          fil(x,y+3,x+4,y+8,3)
          fil(x+4,y+8,x+8,y+3,2)
          p(x+1,y+2,5)
        end
        r(a+2,y+9,w-4,1,3)
      when :g
        # Une croûte claire et des stalactites distinguent la glace du sable.
        dessine(:pierre,a-1,y-1,w+2,17)
        r(a,y,w,4,10)
        r(a,y+1,w,1,7)
        (a+1).step(b-6,7) do |x|
          n=3+@rng.rand(5)
          n.times{|j|r(x+j/3,y+4+j,[3-j/2,1].max,1,j<2 ? 10 : 7)}
        end
      else
        dessine(:pierre,a-1,y-1,w+2,17)
      end
      r(a,y-1,w,1,0)
      return r(a,y,w,1,7) if mat==:g
      r(a,y,w,1,mat==:h ? 12 : 6)
      (a+9).step(b-1,19){|x|p(x,y,mat==:h ? 11 : 15)}
    end

    def coffre(x,y,ouvert)
      # Deux états du même coffre de la crique, détachés de leur fond.
      source=ouvert ? Voyage.plan('coffres',32) : Voyage.plan('crique',320)[138,24].map{|r|r[32,32]}
      r(x-15,y-21,30,20,1)
      21.times do |i|
        gauche=i<5 ? 7-i : 2
        l[y-22+i][x-16+gauche,32-2*gauche]=source[i+2][gauche,32-2*gauche]
      end
    end

    def reunion
      # La compagne de la première aventure n'apparaît qu'après la dernière grille.
      frise(self,187,'BRAM AND EIRA','TOGETHER AGAIN    20/20    FIRE FOR MENU')
      r(203,2,53,9,0)
      dessine(:pierre,46,161,228,26)
      r(50,162,220,1,6)
      dessine(:porte,-43,35,111,125)
      dessine(:porte,255,35,111,125)
      encres=[0,1,8,2,3,10,6,7,15,5,14,13,4,6,11,12]
      compagne(1).l.each_with_index do |row,j|
        row.each_with_index{|c,i|p(204-i,116+j,encres.fetch(c)) if c>=0}
      end
    end
  end

  def self.plan(nom,largeur)
    @plans||={}
    @plans[nom] ||= File.binread("out/#{nom}.bin").unpack('n*').each_slice(4).flat_map do |a,b,c,d|
      15.downto(0).map{|i|a[i]+b[i]*2+c[i]*4+d[i]*8}
    end.each_slice(largeur).to_a
  end

  # Une seule description des sols pour le dessin, les collisions et les sprites.
  def self.fiche(i,s)
    cx,cy=s.coffre ? s.butin[1] : [0,0]
    x,y=s.sortie
    raise s.nom unless cx%16==0 && (x-10)%16==0
    [s.depart,s.sortie,*s.butin].each do |u,v|
      raise "#{s.nom}: unsupported #{u},#{v}" unless s.sols.any?{|a,b,h,_|u.between?(a,b) && h==v}
    end
    if s.archer
      u,v=s.archer
      raise "Exposed start in #{s.nom}" unless v<s.depart.last && u%16==0 && u.between?(32,288) && v.between?(56,186)
      raise "No archer platform in #{s.nom}" unless s.sols.any?{|a,b,h,_|v==h && u.between?(a+6,b-6)}
    end
    gardes=s.gardes.flat_map{|a,b,h,v|[(a+b)*8,v,a*16,b*16,h*16,0]}
    gardes+=[0]*6 if gardes.size==6
    sols=s.sols.flat_map{|a,b,h,_|[(a-3)*16,(b+3)*16,h*16]}
    data=[encres(i).map(&:hex),[*s.depart,x,y,cx,cy].map{|n|n*16},
          [s.coffre ? (cy-24)*160+(cx-16)/2 : 0,(y-32)*160+(x-10)/2],gardes,
          (s.archer || [0,0]).map{|n|n*16},sols,0,s.echelles.flatten.map{|n|n*16},0,s.butin.flat_map{|u,v|[u,v-27]}]
    "Salle#{i+1}\n"+data.flatten.each_slice(10).map{|line|"    dc.w "+line.join(',')}.join("\n")
  end

  # Huit points de lumière par paysage. Les rides suivent la surface,
  # les poussières remontent dans les puits et les cristaux scintillent.
  # Chaque paire indique l'abscisse et la ligne dans l'écran complet.
  REFLETS=[
    [:eau, 38,168, 202,169, 97,159, 271,165, 150,162, 63,164, 220,172, 126,170],
    [:eau, 80,169, 174,166, 42,164, 111,171, 235,167, 130,163, 62,171, 210,163],
    [:brume, 155,65, 182,38, 163,100, 198,52, 148,82, 176,68, 190,88, 123,53],
    [:eau, 175,163, 83,168, 214,164, 50,170, 147,167, 122,163, 200,171, 97,166],
    [:eau, 74,171, 206,168, 121,165, 43,168, 150,173, 180,168, 107,170, 238,163],
    [:etoile, 238,40, 281,66, 122,51, 260,26, 217,162, 178,145, 253,154, 298,168],
    [:etoile, 117,45, 122,40, 91,87, 124,55, 180,43, 107,41, 136,42, 242,62],
    [:etoile, 43,27, 154,45, 69,41, 284,28, 180,26, 139,72, 254,43, 84,52],
    [:etoile, 146,35, 83,82, 121,55, 226,50, 37,68, 154,63, 180,49, 236,76],
    [:brume, 145,130, 232,57, 178,154, 193,119, 205,85, 114,122, 251,66, 151,76],
    [:etoile, 164,33, 99,115, 214,104, 151,54, 247,118, 130,91, 178,62, 42,87],
    [:brume, 124,58, 241,46, 70,51, 192,79, 212,136, 158,51, 262,104, 105,122],
    [:eau, 164,159, 85,156, 229,154, 126,161, 41,155, 151,150, 73,164, 200,163],
    [:brume, 125,65, 204,48, 158,117, 91,37, 183,87, 230,140, 111,79, 174,51],
    [:brume, 168,74, 204,112, 142,151, 185,58, 123,122, 188,159, 156,98, 217,62],
    [:etoile, 174,46, 152,105, 235,51, 79,76, 195,154, 123,134, 174,93, 274,129],
    [:brume, 136,107, 192,76, 151,143, 239,119, 104,74, 178,156, 217,105, 121,132],
    [:etoile, 130,103, 191,70, 235,111, 152,108, 284,45, 181,47, 105,58, 67,42],
    [:brume, 118,115, 186,85, 136,154, 160,62, 200,114, 152,122, 174,153, 113,68]
  ]

  def self.reflets(f)
    f.puts 'Lueurs'
    REFLETS.each do |type,*points|
      # Les rayons restent dans un groupe de seize, sans débordement.
      pixels=points.each_slice(2).map do |x,y|
        x=x/16*16+(x%16).clamp(3,12)
        y*320+x
      end
      f.puts '    dc.w '+([%i[eau brume etoile].index(type)]+pixels).join(',')
    end
  end

  # Motifs opaques des mécanismes, puis deux flammes masquées. Les adresses
  # du sol et du trésor mobiles sont prises dans la fiche de la salle.
  def self.mecanismes(motifs)
    noms={TREUIL[0]=>%w[Plateau],MOULINS=>%w[VentDroite0 VentDroite1 VentGauche0 VentGauche1],FORGE=>%w[Tiede Ardente]}
    raise 'Missing mechanism art' unless motifs.transform_values(&:size)==noms.transform_values(&:size)
    s=PLANS[TREUIL[0]]
    a,_,h,=s.sols[TREUIL[1]]
    rang=s.butin.index{|x,y|y==h && x.between?(a,a+63)}
    raise 'Winch must be aligned' unless a%16==0 && rang
    sols=2*(16+6+2+12+2)
    butin=sols+6*s.sols.size+2+6*s.echelles.size+2
    equs=["TreuilSol equ Salle#{TREUIL[0]+1}+#{sols+6*TREUIL[1]+4}","TreuilTresor equ Salle#{TREUIL[0]+1}+#{butin+4*rang+2}",
          "TreuilX equ #{a}","TreuilDepart equ #{h}","TreuilHaut equ #{TREUIL[2]}","TreuilBas equ #{TREUIL[3]}"]
    File.open('out/mecas.bin','wb') do |f|
      noms.each do |k,liste|
        liste.zip(motifs.fetch(k)) do |nom,rangs|
          equs<<"#{nom} equ Mecas+#{f.pos}"
          t=Toile.new(rangs.first.size,rangs.size,0)
          t.l.replace(rangs)
          t.export(f)
        end
      end
      equs<<"Flammes equ Mecas+#{f.pos}"
      [%w[..e.........e... ..e....e....e... .fe...ef...fe... .fef..fe..eff.e. .f6fe.f6f.f6f.fe f676fe676f676f6f f6776f676f67766f 6777767776777766],
       %w[......e......... .e....fe...e.... .ef...ef...ef..e .fe..ef6f..f6e.f ef6f.f66f.f66f.f f676f6766f676f6f 67766777667766f6 7777677767777667]].each do |m|
        t=Toile.new(16,8)
        motif(t,0,0,m)
        t.export(f,true)
      end
    end
    File.write('out/mecas.i',equs.join("\n")+"\n")
  end

  # Trois sols de couleur par énigme, leur levier et la clé. Les adresses
  # visent la fiche de la salle, que le jeu modifie en mémoire.
  def self.enigmes
    File.open('out/enigmes.i','w') do |f|
      f.puts "NombreEnigmes equ #{ENIGMES.size}",'    section data','Enigmes'
      ENIGMES.each do |k,(lx,ly)|
        s=PLANS[k]
        sols=2*(16+6+2+12+2)
        butin=sols+6*s.sols.size+2+6*s.echelles.size+2
        f.puts "    dc.w #{k+1}","    dc.l Salle#{k+1}+#{butin+8}","    dc.w #{s.butin[2][0]},#{s.butin[2][1]-27},#{lx*16},#{ly*16}"
        couleurs=s.sols.each_with_index.select{|(_,_,_,m),_|%i[rouge bleu].include?(m)}
        raise "#{s.nom}: three coloured floors" unless couleurs.size==3 && !s.archer
        couleurs.each do |(a,b,h,m),i|
          raise "#{s.nom}: coloured floor #{a}" unless a%16==0 && b==a+63
          f.puts "    dc.l Salle#{k+1}+#{sols+6*i+4}","    dc.w #{h*16},#{m==:rouge ? 0 : 1},#{h*160+a/2},#{a}"
        end
      end
      f.puts '    section text'
    end
    File.open('out/enigmes.bin','wb') do |f|
      # Orange puis bleu : plein, puis contour. Ensuite levier et clé.
      [[14,15,6],[3,10,7]].each do |fonce,clair,arete|
        [true,false].each do |plein|
          t=Toile.new(16,12)
          if plein
            t.r(0,0,16,12,0)
            t.r(0,0,16,1,arete)
            t.r(0,1,16,8,fonce)
            t.r(0,2,16,2,clair)
            t.r(2,5,4,2,clair)
            t.r(10,5,4,2,clair)
          else
            # Tirets clairs cernés de noir, lisibles sur tous les fonds.
            [0,8].each do |x|
              [0,9].each{|y|t.r(x+1,y,6,3,0);t.r(x+2,y+1,4,1,y==0 ? arete : clair)}
            end
          end
          t.export(f,true)
        end
      end
      [14,10].each_with_index do |c,k|
        t=Toile.new(16,12)
        t.r(2,8,12,4,0)
        t.r(3,9,10,2,5)
        7.times do |i|
          x=k==0 ? 7-i/2 : 7+i/2
          t.r(x-1,8-i,4,1,0)
          t.r(x,8-i,2,1,6)
        end
        x=k==0 ? 2 : 9
        t.r(x-1,0,7,6,0)
        t.r(x,1,5,4,c)
        t.r(x,1,2,1,7)
        t.export(f,true)
      end
      t=Toile.new(16,12)
      motif(t,0,0,%w[
        ................ ..0000.......... .0e66e0......... 0e6006e000000000
        0660066666666660 0660066eeeeee6e0 0e6006e0000e0e00 .0e66e0..0600600
        ..0000...0600600 .........0000000 ................ ................
      ])
      t.export(f,true)
    end
  end

  def self.compile
    fonds=Paysage.source('littoral',3,3)+Paysage.source('souterrains',2,5)
    cache={}
    adresses=[]
    atlas=''.b
    motifs={}
    Dir.mktmpdir do |w|
      exe=File.join(w,'dense')
      system(ENV.fetch('HOSTCC','cc'),'-std=c99','-O3','../../sdk/tools/dense.c','-o',exe,exception:true)
      21.times do |i|
        lignes=if i==19
          plan('vallee',320)
        else
          k=i==20 ? 18 : i
          s=Salle.new(k,fonds.fetch(k),cache,i==20)
          motifs[k]=s.motifs unless s.motifs.empty?
          i==20 ? s.l : s.l.take(187)+s.annexes
        end
        raw=[lignes.flatten.map{|c|c.to_s(16)}.join].pack('H*')
        raise "Bad screen #{i}" unless raw.bytesize==(i<19 ? 30816 : 32000)
        # Le brasero du col voyage avec sa vue. Il occupe ensuite la fin
        # de la réserve commune, au lieu de rester en mémoire partout.
        raw << File.binread('out/etincelles.bin') if i==19
        flux,err,ok=Open3.capture3(exe,stdin_data:raw,binmode:true)
        raise "Screen #{i}: #{err}" unless ok.success? && NgDense.unpack(flux)==raw
        adresses<<"Atlas+#{atlas.bytesize}"
        atlas<<flux
        atlas<<"\0" if atlas.bytesize.odd?
      end
    end
    File.binwrite('out/cartes.bin',atlas)
    puts "21 scenes: #{atlas.bytesize} bytes"
    File.open('out/cartes.i','w') do |f|
      reflets(f)
      f.puts 'Cartes'
      adresses.each_slice(5){|a|f.puts '    dc.l '+a.join(',')}
      f.puts 'Reperes'
      (1..19).each_slice(5){|a|f.puts '    dc.l '+a.map{|n|"Salle#{n}"}.join(',')}
      PLANS.each_with_index{|s,i|f.puts fiche(i,s)}
    end
    mecanismes(motifs)
    enigmes
    # Une paire de pixels en quatre octets, un par plan du Shifter.
    table=256.times.map{|x|4.times.reduce(0){|v,b|(v<<8)|x[b+4]*2|x[b]}}
    File.binwrite('out/paires.bin',table.pack('N*'))
  end
end

# Refuser une énigme sans solution ou avec un cul-de-sac.
Voyage::Enigme.verifie
Voyage.compile

# Scarabées du sous-sol et cristaux en deux poses.
File.open('out/mines.bin','wb') do |f|
  2.times do |k|
    t=Toile.new(16,12)
    motif(t,0,0,%w[
      ...0........0... ..0f0.0000.0f0.. ..0e00f55f00e0..
      ...00ffffff00... ..00377766a300.. .003a6aa3a69300.
      .00aa3000033a00. 0f090f7007f090f0 0e000fe00ef000e0
    ])
    motif(t,0,9,k==0 ? %w[0.0d00....00d0.0 ..0d0......0d0.. ..00........00..] :
                          %w[.00.0d0..0d0.00. ....0d0..0d0.... .....00..00.....])
    t.export(f,true)
  end
  cristaux=3.times.map do |k|
    t=Toile.new(16,12)
    motif(t,1,0,%w[....000000.... ...07766aa0... ..076a7aa330..
                  .076aa7aaa930. .00aa6aaaa300. ..03aa6aa390..
                  ...03aa6a90... ....03aa90.... .....0390.....
                  ......00......])
    t.l.each{|row|row.map!{|c|c<=0 ? c : 8}} if k==0
    if k==2
      t.r(11,0,1,5,7)
      t.r(9,2,5,1,7)
    end
    t.export(f,true)
    t
  end
  8.times do |etat|
    t=Toile.new(64,12,0)
    3.times do |i|
      cristaux[etat[i]].l.each_with_index do |row,y|
        row.each_with_index{|c,x|t.p(x+i*18,y,c) if c>=0}
      end
    end
    t.export(f)
  end
end

File.open('out/coeurs.bin','wb') do |f|
  3.times do |perdus|
    t=Toile.new(32,8,0)
    3.times do |i|
      motif(t,1+11*i,0,%w[.ff...ff. f67feefff f5ffffeee fffffeeee .feeeeee. ..eeeee.. ...ded... ....d....])
      next if i<3-perdus
      t.l.each{|row|(1+11*i..9+11*i).each{|x|row[x]=2 if row[x]>0}}
    end
    t.export(f)
  end
end
