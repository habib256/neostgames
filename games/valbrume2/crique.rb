require_relative 'paysage'

# Les indices du cuir et du métal restent communs à Bram et aux décors.
RIVAGE=Paysage::CRIQUE
SOMMETS=Paysage::COL
File.binwrite('out/rivage.bin',(RIVAGE+SOMMETS).map(&:hex).pack('n*'))

# Découpe hors ligne. Une seule palette de seize encres par vue.
module Littoral
  MOTIFS={
    herbe:[22,58,575,190], quai:[639,84,873,160],
    pierre:[20,326,728,174], rondins:[788,325,728,138],
    echelle:[82,540,186,438], porte:[331,542,665,425], feuilles:[992,559,502,407]
  }
  TEINTES=RIVAGE.map{|s|s.chars.map{|c|34*c.to_i}}

  def encre(r,g,b)
    # Conserver les reflets d'or sur les biseaux et sur les cordages.
    if r>g*1.35 && g>b
      return 6 if g>189
      return 5 if g>133
      return 15 if g>86
      return 14 if g>56
      return 13 if g>29
      return 1
    end
    return 0 if r+g+b<85
    TEINTES.each_index.min_by do |i|
      a,v,c=TEINTES[i]
      3*(r-a)**2+5*(g-v)**2+2*(b-c)**2
    end
  end

  def vignette(nom,largeur,hauteur)
    unless MOTIFS.key?(nom)
      source=Paysage.source(nom.to_s,1,1,hauteur).first
      return Paysage.reduit(source,nom==:crique ? RIVAGE : SOMMETS,3)
    end
    @vignettes||={}
    @vignettes[[nom,largeur,hauteur]] ||= begin
      x,y,w,h=MOTIFS.fetch(nom)
      args=['magick','art/passerelles.png','-crop',"#{w}x#{h}+#{x}+#{y}",'+repage']
      args+=['-filter','Lanczos','-resize',"#{largeur}x#{hauteur}!",
             '-unsharp','0x0.65+0.65+0.025','-depth','8','rgba:-']
      pixels,err,ok=Open3.capture3(*args,binmode:true)
      raise "Cannot read #{nom} #{err}" unless ok.success? && pixels.bytesize==largeur*hauteur*4
      pixels.each_byte.each_slice(4).map do |r,g,b,a|
        a<112 ? -1 : encre(r,g,b)
      end.each_slice(largeur).to_a
    end
  end

  def dessine(nom,x,y,w,h,miroir=false)
    vignette(nom,w,h).each_with_index do |row,j|
      row.each_with_index{|c,i|p(miroir ? x+w-1-i : x+i,y+j,c) if c>=0}
    end
  end
end

class Crique < Gravure
  include Littoral
  attr_reader :laisse

  def initialize
    super(320,275,0)
    @rng=Random.new(158)
    dessine(:crique,0,-74,320,261)
    plage
    bateau
    jetee
    falaises
    ECHELLES.each{|x,bas,haut|dessine(:echelle,x-12,haut-2,25,bas-haut+3)}
  end

  def p(x,y,c)
    super(x,y+88,c)
  end

  def plage
    # La marge humide s'élargit autour de la pointe du banc de sable.
    debut,_,sol=PLANCHES.first
    @laisse=[]
    320.times do |x|
      y=(151+17*Math.exp((60-x)/81.0)+1.4*Math.sin(x*0.095)+@rng.rand).round
      @laisse << y
      r(x,y,1,190-y,5)
      r(x,y-2,1,3,10)
      r(x,y,1,5,6)
      r(x,y+4,1,2,15) if x%21>2
      p(x,y-3,7) if @rng.rand(4)==0
      p(x,y,7) if x%17>2
      p(x,y+8+@rng.rand(2),6) if @rng.rand(3)>0
      next if x<debut
      b=sol+4+(1.6*Math.sin(x*0.056)).round+@rng.rand(2)
      r(x,b,1,7,15)
      p(x,b-1,6) if x%21<11
    end
    260.times do
      x=@rng.rand(58..319)
      y=@rng.rand(157..186)
      next unless l[88+y][x]==5
      r(x,y,@rng.rand(1..5),1,[6,6,15,4,5].sample(random:@rng))
    end
    # Petits galets baignés par le ressac.
    [[44,181,4],[53,178,2],[36,184,3],[140,182,2],[118,185,3],
     [220,181,2],[233,183,4],[282,180,4],[290,177,7]].each do |x,y,a|
      r(x-a-2,y+1,2*a+6,1,14)
      disque(x,y,a,1)
      disque(x,y-1,a-1,2)
      r(x-a+1,y-a+1,a,1,4)
      p(x-1,y-a,6)
      r(x-a,y+1,2*a+1,a,15)
    end
  end

  def bateau
    nef=Nef.new(ENCRES,ORAGE,marin:false)
    encres=[0,1,2,3,4,5,6,7,8,9,9,10,10,13,14,15]
    48.times do |y|
      80.times do |x|
        c=nef.encre(nef.l[2*y,2].flat_map{|row|row[2*x,2]}*4)
        p(x-1,109+y,encres[c]) unless c<0
      end
    end
    r(13,156,49,1,6)
    r(20,157,35,1,10)
    trait(1,63,149,67,156,78,160,91,157)
    trait(5,63,148,67,155,78,159,91,156)
  end

  # Madriers enfoncés dans le sable, avec jambettes et ligatures.
  def pilotis(x,y,bas,sens)
    r(x-8,bas-1,23,2,15)
    r(x-5,bas-2,16,2,14)
    [0,5,14,13,13,1].each_with_index do |c,i|
      fil(x,y+29+i,x+sens*24,y+5+i,c)
    end
    [0,15,14,13,14,13,1,1,0].each_with_index{|c,i|r(x-4+i,y,1,bas-y,c)}
    r(x-3,y+11,7,7,1)
    r(x-1,bas-7,1,4,1)
    r(x-4,bas-2,9,2,1)
    [y+16,y+19,bas-7].each do |j|
      fil(x-5,j+2,x+4,j,0)
      fil(x-5,j+1,x+4,j-1,14)
      fil(x-4,j,x,j-1,5)
    end
    p(x-2,y+24,6)
  end

  def jetee
    _,quai,ponton=PLANCHES
    dessine(:feuilles,293,quai[2]-44,55,46,true)
    pilotis(89,ponton[2],172,1)
    pilotis(137,ponton[2],174,-1)
    pilotis(215,quai[2],173,1)
    pilotis(296,quai[2],173,-1)
    dessine(:quai,quai[0]-1,quai[2]-1,130,23)
    dessine(:rondins,ponton[0]-1,ponton[2]-1,ponton[1]-ponton[0]+3,16)
    dessine(:feuilles,288,139,52,43,true)
    [quai,ponton].each do |a,b,y|
      a.upto(b) do |x|
        p(x,y-1,0)
        p(x,y,x%19<17 ? 6 : 14)
      end
    end
  end

  def suspension(x,y,bas)
    (y..bas).each do |j|
      k=x+(j%6<3 ? 0 : 1)
      r(k-1,j,4,1,1)
      p(k,j,j%3==0 ? 13 : 15)
      p(k+1,j,j%3==0 ? 5 : 13)
    end
    r(x-2,bas-4,7,5,0)
    2.times{|i|fil(x-1,bas-1-i*2,x+3,bas-2-i*2,5)}
  end

  # Une voûte de blocs prolonge le seuil dans la paroi. Décaler
  # les joints et laisser le centre de la sculpture à découvert.
  def soubassement(x,y)
    6.times do |j|
      a=x+((j+1)%2)*6+j*3
      b=y+j*9
      a.step(319,18) do |u|
        r(u,b,18,10,1)
        r(u+1,b+1,16,7,8)
        r(u+1,b+1,15,1,2)
        r(u+1,b+1,2,6,2)
        p(u+1,b+1,4)
        p(u+1,b+2,3)
        fil(u+3,b+6,u+6,b+3,2) if @rng.rand(4)==0
      end
    end
    dessine(:feuilles,x+5,y+16,27,19)
    dessine(:feuilles,x+15,y+25,41,33,true)
  end

  def liane(x,y,n)
    n.times do |i|
      k=x+(Math.sin(i*0.26)*1.6).round
      r(k,y+i,2,1,1)
      p(k,y+i,11)
      next unless i%4==0
      s=i%8==0 ? 1 : -1
      fil(k,y+i,k+s*3,y+i+2,1)
      fil(k+s,y+i,k+s*3,y+i+1,11)
      p(k+s,y+i-1,12)
    end
  end

  # Une branche traverse le haut du champ. Les deux cordes emportent
  # les pierres et leur échelle dans le même défilement que la falaise.
  def canopee
    forme(1,82,-76,240,-76,229,-67,201,-62,165,-61,138,-54,122,-59)
    trait(13,93,-74,146,-63,180,-70,220,-69,235,-73)
    trait(13,126,-61,141,-59,162,-64,192,-65)
    trait(14,150,-61,162,-64,173,-64)
    liane(136,-58,30)
    liane(222,-69,22)
    [[106,-61,28],[133,-53,33],[163,-59,16],[205,-63,24],[226,-69,29]].each do |x,y,w|
      dessine(:feuilles,x,y-w*3/4,w,w*3/4,true)
    end
    [[45,12],[61,9],[74,17]].each do |x,y|
      trait(6,x-4,y,x-1,y+1,x,y+2,x+2,y,x+4,y)
    end
  end

  def falaises
    rive,roc,haut,porte=PLANCHES.last(4)
    canopee
    soubassement(280,porte[2]+9)
    dessine(:herbe,-23,rive[2]+9,63,29)
    dessine(:feuilles,-15,rive[2]-50,61,51)
    dessine(:feuilles,26,rive[2]-17,24,18,true)
    dessine(:herbe,-8,rive[2]-5,rive[1]+10,29)
    # Un palan à deux étages laisse le milieu de l'échelle dégagé.
    [haut[0]+5,haut[1]-5].each do |x|
      suspension(x,-74,haut[2])
      suspension(x,haut[2]+5,roc[2])
    end
    liane(11,rive[2]+17,15)
    liane(44,rive[2]+15,19)
    liane(140,roc[2]+7,14)
    liane(193,roc[2]+8,9)
    dessine(:herbe,roc[0]-2,roc[2]-4,roc[1]-roc[0]+5,21)
    dessine(:pierre,haut[0]-1,haut[2]-1,haut[1]-haut[0]+3,16)
    liane(234,porte[2]+14,17)
    liane(259,porte[2]+13,11)
    dessine(:porte,231,porte[2]-65,102,65)
    dessine(:pierre,porte[0]-1,porte[2]-1,107,24)
    dessine(:feuilles,303,-6,32,28,true)
    [haut,porte].each do |a,b,y|
      a.upto(b){|x|p(x,y,x%22==0 ? 14 : 6)}
    end
  end
end

# Les deux frises encadrent la vue et restent fixes pendant la montée.
def frise(t,bas,titre,aide)
  t.r(0,0,320,1,13)
  t.r(0,12,320,1,13)
  t.r(0,13,320,1,15)
  t.r(0,bas,320,1,5)
  t.r(0,bas+12,320,1,13)
  ornement(t,12,6)
  ornement(t,12,bas+6)
  ornement(t,307,bas+6)
  texte(t.l,24,3,titre,1,[6,6,6,5,5,5,15])
  if bas==14
    texte(t.l,124,3,'3 SHELLS OPEN GATE',1,6)
  else
    texte(t.l,212,3,'SHELLS',1,6)
  end
  centre(t,bas+3,aide,6)
end
cadre=Gravure.new(320,27,0)
frise(cadre,14,'01/10 CORAL COVE','UP JUMP / CLIMB    FIRE ATTACK    DOWN CROUCH')
File.open('out/cadre.bin','wb'){|f|cadre.export(f)}

# Un seul plan par conseil. Le 68000 le duplique dans les deux plans
# de l'ivoire pour ne pas composer le texte pendant le défilement.
aides={Frappe:'FACE THE CHEST AND TAP FIRE',Palme:'TAKE THE SHELL BY THE PALM',
       Sable:'FIND THE SHELL ON THE SAND',Coffre:'BREAK THE CHEST BY THE PALM',
       Bond:'JUMP ACROSS FOR THE SHELL',Sortie:'GATE OPEN    WALK RIGHT',
       Grille:'GATE OPEN    REACH THE ARCH'}
File.open('out/aide.bin','wb') do |f|
  File.open('out/aide.i','w') do |adresses|
    aides.each do |nom,s|
      adresses.puts "Aide#{nom} equ #{f.pos}"
      t=Gravure.new(320,7,0)
      centre(t,0,s,1,7)
      f.write([t.l.flatten.join].pack('B*'))
    end
  end
end
crique=Crique.new

# Le coffre est posé au pied du palmier. Les deux états contiennent
# aussi leur fond, pour remplacer le couvercle sans effacer le feuillage.
File.open('out/coffres.bin','wb') do |f|
  [1,0].each do |ouvert|
    t=Gravure.new(32,24)
    t.l.replace(crique.l[88+50,24].map{|row|row[32,32]})
    t.r(1,22,30,2,1)
    t.r(2,12,28,11,0)
    t.r(3,14,26,8,13)
    [14,15,14,13,14,13].each_with_index{|c,i|t.r(4,14+i,24,1,c)}
    t.r(3,21,26,1,14)
    # Couvercle cerclé d'or et ferrures rivetées.
    haut=ouvert==0 ? 5 : 1
    t.forme(0,2,13,2,haut+4,6,haut,25,haut,29,haut+4,29,13)
    t.r(4,haut+3,24,10-haut,13)
    t.r(5,haut+2,22,1,14)
    if ouvert==0
      [5,15,14,14].each_with_index{|c,i|t.r(5,haut+i+1,22,1,c)}
    else
      t.r(5,haut+3,22,8,1)
      t.r(7,haut+5,18,6,0)
      [7,11,17,22].each{|x|t.disque(x,12,2,15);t.r(x-1,10,3,2,5);t.p(x,10,7)}
    end
    [6,22].each do |x|
      t.r(x,haut,4,22-haut,1)
      t.r(x+1,haut+1,2,21-haut,15)
      t.r(x+1,haut+1,1,19-haut,5)
      t.r(x+1,haut+2,2,2,6)
      t.p(x+2,18,1)
    end
    t.r(3,13,26,1,5)
    t.r(3,14,26,1,13)
    t.disque(16,14,4,0)
    t.disque(16,14,3,15)
    t.disque(16,13,2,5)
    t.p(16,12,7)
    t.r(15,13,2,2,1)
    t.p(16,15,1)
    if ouvert==0
      t.l.each_with_index{|row,i|crique.l[88+50+i][32,32]=row}
    else
      t.export(f)
    end
  end
end

# La herse glisse sous la voûte. Ses barreaux occupent les 22 pixels
# sombres de l'ouverture. Les dix autres pixels gardent la pierre.
File.open('out/herse.bin','wb') do |f|
  t=Gravure.new(32,32)
  5.times do |i|
    x=i*5
    t.r(x,0,2,28,2)
    t.r(x,0,1,27,3)
    t.r(x,26,2,4,5)
    t.p(x,30,15)
  end
  [5,22].each do |y|
    t.r(0,y,22,4,13)
    t.r(0,y,22,1,15)
    5.times{|i|t.p(i*5,y+1,6)}
  end
  t.disque(10,14,7,1)
  t.disque(10,14,6,15)
  t.disque(10,14,5,5)
  t.disque(10,13,2,13)
  t.r(9,14,3,4,13)
  t.r(8,10,4,1,6)
  t.export(f)
  # Garder le passage libre dans le deuxième motif et graver les deux
  # objets fermés dans le fond. Aucune copie supplémentaire à l'arrivée.
  fond=Gravure.new(32,32)
  fond.l.replace(crique.l[88-10,32].map{|row|row[272,32]})
  fond.export(f)
  t.l.each_with_index{|row,i|crique.l[88-10+i][272,22]=row.take(22)}
end
File.open('out/crique.bin','wb'){|f|crique.export(f)}

# Les deux petites fenêtres animées restent alignées sur des mots ST.
# La chute part de la lèvre du rocher et se brise derrière la jetée.
File.open('out/cascade.bin','wb') do |f|
  8.times do |k|
    t=Toile.new(16,44)
    t.l.replace(crique.l[88+78,44].map{|row|row[208,16]})
    44.times do |y|
      (5..11).each do |x|
        next unless [7,10].include?(t.l[y][x])
        j=(y+x*x*3-k*(x.even? ? 4 : 2))%16
        t.p(x,y,j<3 ? 7 : j>13 && x<8 ? 9 : 10)
      end
    end
    t.export(f)
  end
end

# Le ressac avance sur le sable puis se retire. Les pilotis et l'amarre
# masquent chaque phase, pour garder les mêmes appuis pendant la montée.
# Les seize phases du ressac partagent des groupes de 32 pixels.
# Les adresses de 16 bits sont relatives au début du dictionnaire.
def range_bord(poses)
  blocs={}
  index=poses.scan(/.{16}/mn).map{|part|blocs[part] ||= blocs.size*16}
  raise 'Invalid surf bank' unless index.size==16*14*4 && blocs.size*16<32768
  File.binwrite('out/bord.bin',index.pack('n*')+blocs.keys.join)
end
StringIO.open(''.b) do |f|
  16.times do |k|
    t=Gravure.new(128,14)
    t.l.replace(crique.l[88+157,14].map{|row|row.take(128)})
    128.times do |x|
      a=Math::PI*(k/8.0-x/45.0)
      y=(1.5*Math.sin(a)+7).round
      # Reflets de la nef dans le creux de la vague.
      if x.between?(13,57) && (x+k*2)%16<12
        t.p(x,y-5,x%6<3 ? 8 : 13)
        t.p(x,y-4,9)
      end
      if x<55
        t.p(x,y,10)
        t.p(x,y+1,7) if (x+k*3)%16<11
        t.p(x,y+4,10) if (x+k*3)%8<5
      end
      next unless x.between?(44,125) && !x.between?(84,94)
      # La vague s'amortit aux deux extrémités de la fenêtre.
      force=[(x-44)/14.0,(125-x)/12.0,1.0].min
      ligne=crique.laisse[x]-157
      next unless ligne.between?(1,13)
      front=ligne+(force*(2.3*Math.sin(a)+0.6)).round
      (ligne-2..[front+2,ligne+1].max).each do |j|
        c=case j-front
        when -5..-2 then 10
        when -1 then (x+2*k)%8<6 ? 7 : 10
        when 0 then 7
        else 6
        end
        t.p(x,j,c)
      end
    end
    t.export(f)
  end
  range_bord(f.string)
end

# Deux vasques devant les piliers. Les mèches ne brûlent pas en phase.
File.open('out/braseros.bin','wb') do |f|
  8.times do |k|
    t=Gravure.new(32,16)
    t.l.replace(crique.l[88-20,16].map{|row|row[240,16]+row[304,16]})
    [12,24].each_with_index do |x,n|
      phase=(k+3*n)%8
      haut=[4,5,6,5,3,2,4,6][phase]
      vent=[-1,-1,0,1,1,0,0,-1][phase]
      t.forme(15,x-3,13,x-2,9,x-1,10,x+vent,haut,x+2,9,x+3,13)
      t.forme(5,x-2,13,x+vent,haut+2,x+2,13)
      t.disque(x,12,1,6)
      t.p(x,12,7)
      t.p(x-2+phase/3,8-phase,phase<4 ? 6 : 15)
      t.r(x-3,14,7,1,5)
    end
    t.export(f)
  end
end
