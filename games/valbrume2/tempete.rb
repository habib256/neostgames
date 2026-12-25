# Les deux images et les motifs du large se partagent la réserve du
# clapot. La palette du large conserve les indices de la voile et de l'or.
require_relative '../../sdk/tools/dense'
require_relative 'chenal'

module Tempete
  module_function
  FURIE=%w[000 101 112 224 436 657 567 777 013 025 146 267 477 311 621 753]
  LARGE=%w[000 112 224 335 546 754 775 777 012 024 036 157 477 312 711 743]

  def plans(t)
    flux=StringIO.new(''.b)
    t.export(flux)
    flux.string
  end

  def fond(nom,h,palette)
    t=Toile.new(320,h)
    vue=Paysage.source(nom,1,1,h).first
    t.l.replace(nom=='large' ? Paysage.fondu(vue,palette) : Paysage.reduit(vue,palette))
    t
  end

  # Montée progressive, mur d'eau, creux serré puis longue glissade
  # vers l'accalmie. Même rythme spatial que les quatre paires côtières.
  LARGE_MER=[
    [[64,16,14,16,-8],[192,-45,30,16,48],[312,20,12,24,-84],[448,-35,32,32,12]],
    [[64,15,12,14,-8],[192,-54,20,16,42],[336,28,16,18,-61],[464,-34,36,26,12]],
    [[64,16,14,12,-8],[192,-50,13,20,27],[312,26,10,12,-56],[432,-33,34,40,12]],
    [[64,17,20,14,-8],[192,-52,32,20,62],[336,24,16,12,-58],[472,-32,44,26,12]]
  ].freeze
  def lames
    raise 'Crest mismatch' unless LARGE_MER.zip(Chenal::COTE).all?{|p,q|[1,3].all?{|i|p[i][0]==q[i][0]}}
    File.binwrite('out/sommets.bin',LARGE_MER.flat_map{|p|[-p[1][1],-p[3][1]]}.pack('n*'))
    File.binwrite('out/ocean.bin',Chenal.train(LARGE_MER,16))
  end

  def ecume
    # Les arêtes sont masquées jusqu'au plus bas des deux points.
    # Les 26 lignes opaques reprennent le lecteur du premier niveau.
    flux=StringIO.new(''.b)
    flux.write("\0"*66)
    table=(-16..16).map do |p|
      t=Toile.new(16,26+p.abs,8)
      16.times do |x|
        y=(p*x/16.0).round-[p,0].min
        t.r(x,0,1,y,-1)
        # Reflets étirés dans le sens de la pente. La limite des
        # aplats profonds ne dessine pas de dents sous les grandes lames.
        u=(x+p)%16
        a=(Math.sin(u*Math::PI/8)).round
        b=(1.6*Math.cos((x-2*p)*Math::PI/8)).round
        # Un fil clair, de l'écume sur les faces raides et des
        # veines obliques qui s'allongent sous la zone de réception.
        t.r(x,y,1,24-a,9)
        t.r(x,y,1,14+b,10)
        t.r(x,y,1,6-a,11)
        t.r(x,y,1,3,12)
        t.r(x,y,1,u<8 ? 2 : 1,7)
        t.p(x,y+3,7) if u.between?(3,5)
        t.p(x,y+4,12) if u<10
        t.p(x,y+5+a,7) if p < -6 && u.between?(9,11)
        t.p(x,y+6-a,12) if u>=12
        t.p(x,y+8+b,11) if u>4
        t.p(x,y+10+b,12) if u<3
        t.r(x,y+12+a,1,2,11) if u.between?(4,9)
        t.r(x,y+17+a,1,2,10) if u<9
        t.p(x,y+19+b,10) if u>10
        t.p(x,y+21-a,8) if u>5
      end
      pos=flux.pos
      masque=Toile.new(16,p.abs)
      masque.l.replace(t.l.shift(p.abs))
      masque.export(flux,true)
      t.export(flux)
      pos
    end
    flux.rewind
    flux.write(table.pack('n*'))
    flux.string
  end

  # Une seconde houle arrive plus vite devant la caméra. Le sombre
  # contre-jour laisse la grande crête navigable seule en blanc.
  def ressac
    phases=(-5..5).map do |p|
      t=Toile.new(16,26+p.abs,1)
      16.times do |x|
        y=(p*x/16.0).round-[p,0].min
        a=(Math.sin(x*Math::PI/8)*1.2).round
        t.r(x,0,1,y,-1)
        t.r(x,y,1,16+a,8)
        t.r(x,y,1,7-a,9)
        t.r(x,y,1,3,10)
        t.p(x,y,x<9 ? 11 : 10)
        t.p(x,y+3+a,11) if x<=5
        t.r(x,y+8+a,1,2,8) if x<12
        t.p(x,y+12+a,9) if x>7
        t.p(x,y+17-a,8) if x>4
        t.p(x,y+21+a,8) if x<6
      end
      flux=StringIO.new(''.b)
      masque=Toile.new(16,p.abs)
      masque.l.replace(t.l.shift(p.abs))
      masque.export(flux,true)
      t.export(flux)
      flux.string
    end
    Chenal.indexe(phases)
  end

  def esquif(nef)
    angles=(-7..7).map{|n|n*6}
    inclinaisons=(-112..112).map do |i|
      a=Math.asin(i/112.0)*180/Math::PI
      angles.each_index.min_by{|k|(angles[k]-a).abs}*2
    end
    poses=angles.map{|a|nef.tourne(a,22.0/7)}
    inclinaisons.pack('n*')+Chenal.indexe(poses)
  end

  def compile(nef,taille_eau,taille_clapot)
    scene=fond('furie',200,FURIE)
    t=fond('large',104,LARGE)
    t.l.unshift(*Array.new(16){[1]*320})
    centre(t,7,'II   THE OPEN SEA',6,7)
    t.r(0,15,320,1,2)
    t.r(72,15,176,1,3)
    t.r(112,15,96,1,5)
    Chenal.piece(0).l.each_with_index{|l,y|l.each_with_index{|c,x|t.p(x,y+5,c) if c>=0}}
    # Le talus de premier plan et le rappel des commandes.
    bas=File.binread('out/cap.bin',2*2240)
    lames
    banque=''.b
    File.open('out/large.i','w') do |f|
      {'ToileLarge'=>plans(t),'EcumeLarge'=>ecume,'Esquif'=>esquif(nef),'BasLarge'=>bas,'RessacLarge'=>ressac}.each do |nom,data|
        f.puts "#{nom} equ #{banque.size}"
        banque << data
      end
      f.puts "TailleClapot equ #{taille_clapot}"
      f.puts "Relief equ #{[taille_eau,banque.size].max}"
    end
    photo=NgDense.compress([scene.l.flatten.map{|c|c.to_s(16)}.join].pack('H*'))
    ciel=NgDense.compress(banque)
    File.binwrite('out/furie.bin',photo)
    File.binwrite('out/large.bin',ciel)
    # Le dernier éclair laisse filtrer la lueur chaude de la crique.
    soleil=%w[001 112 325 546 645 754 775 777 013 025 036 157 477 312 711 743]
    retour=LARGE.zip(soleil).map{|a,b|a.chars.zip(b.chars).map{|x,y|(x.to_i+y.to_i+1)/2}.join}
    File.binwrite('out/teintes.bin',(FURIE+LARGE+retour+soleil).map(&:hex).pack('n*'))
    puts "Open sea: #{banque.size} bytes, packed #{ciel.size}, cutscene #{photo.size}"
  end
end
