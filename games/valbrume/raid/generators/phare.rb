# Le phare, le beffroi et la traversée. Une palette commune aux quatre
# plans conserve les couleurs du nain et de la nef.
require_relative 'depart'
require_relative 'transport'

class Phare < Toile
  # Ordre des encres identique à celui de Bram et du bateau.
  COULEURS=%w[00051b 121434 343467 6470a0 a69ebd ecd0b6 ffffff 04104a 172b79 4155a2 2f1211 76332a be5819 ff9d32 ffe18a c12336].map{|s|[s].pack('H*').bytes}
  def self.plan(cadre,w=320,h=200)
    brut=IO.popen(['magick','raid/art/beffroi.png','-crop',cadre,'+repage','-filter','Box','-resize',"#{w}x#{h}!",'-depth','8','rgb:-'], 'rb', &:read)
    raise 'Invalid lighthouse artwork' unless $?.success? && brut.size==w*h*3
    t=Toile.new(w,h)
    memo={}
    brut.bytes.each_slice(3).with_index do |rgb,i|
      c=memo[rgb]||=COULEURS.each_index.min_by do |n|
        r,g,b=COULEURS[n]
        (r-rgb[0])**2+2*(g-rgb[1])**2+(b-rgb[2])**2
      end
      t.p(i%w,i/w,c)
    end
    t
  end
  def self.cloche
    t=plan('508x478+933+497',112,112)
    t.l.each_with_index do |row,y|
      row.map!.with_index{|c,x| c==0 && (y<20 || x<56 && row[0..x].all?{|v|v<=0} || x>=56 && row[x..].all?{|v|v<=0}) ? -1 : c}
    end
    t
  end

  # Un octet par paire. Écarter les points isolés après réduction,
  # sauf sur les ors du phare et les petites lumières.
  def self.fond(cadre,w)
    l=plan(cadre).l
    if w==160
      # Suspension de la cloche à x=168, après réflexion du demi-décor.
      3.times do |i|
        y=27+7*i
        10.times{|j| l[y+j][148,7]=[0,11,13,10,10,12,0]}
        [y,y+8].each{|v|l[v][149,5]=[12,14,13,12,11]}
      end
    end
    pixels=l.each_with_index.flat_map do |row,y|
      row.take(w).map.with_index do |c,x|
        next c unless y.between?(1,198) && x.between?(1,318)
        freq=l[y-1,3].flat_map{|line|line[x-1,3]}.tally
        v,n=freq.max_by(&:last)
        freq[c]<=3 && n>=4 && (c<12 || n>=7) ? v : c
      end
    end
    # Grouper les demi-teintes froides du large par paires, garder
    # les reflets chauds et la pierre à la résolution du Shifter.
    pixels.each_slice(2).map.with_index do |(a,b),i|
      y,x=(i*2).divmod(w)
      mer=cadre.end_with?('+498') || (w==320 ? x<180 && y<158 : x>94 && y.between?(43,173))
      b=a if mer && a<10 && b<10
      a*16+b
    end.pack('C*')
  end

  # Deux bandeaux sur la mer du plan précédent. Le voilier reste visible.
  def self.adieu
    t=Toile.new(320,80,0)
    [30,34,76].each do |y|
      t.r(22,y,276,1,11)
      t.r(48,y,224,1,12)
      [22,160,297].each{|x|t.disque(x,y,3,10);t.disque(x,y,2,13);t.p(x,y-1,14)}
    end
    texte(t.l,64,5,'VALBRUME II',3,11)
    texte(t.l,63,4,'VALBRUME II',3,[6,14,13,14,14,14,13,13,12,11,11,14,13,13,12,12,12,11,11,12,13])
    texte(t.l,94,42,'BRAM WILL CROSS THE SEA',1,5)
    texte(t.l,85,52,'TO FIND HIS BELOVED EIRA.',1,6)
    texte(t.l,94,66,'VALBRUME   -   THE END',1,14)
    s=StringIO.new(''.b)
    t.export(s)
    s.string
  end

  def self.plans
    [fond('790x493+1+1',320),fond('790x493+795+1',160),fond('790x493+1+498',320),adieu]
  end

  # L’index conserve les seize phases de roulis. Deux phases peuvent
  # partager une même voile. Le bracelet reste sur le pont à chaque taille.
  def self.fuite
    t=depart(:eira){|image|image}
    f=StringIO.new(''.b)
    tailles={}
    poses=[112,112,88,88,68,68,52,52,40,40,32,28,24,20,16,8].map do |w|
      tailles[w] ||= begin
        h=(73*w+56)/112
        b=Toile.new((w+15)/16*16,h)
        h.times{|y|w.times{|x|b.p(x,y,t.l[31+y*73/h][x*112/w])}}
        entree=[f.size+16*8,(53*w/112),b.w/16,h-1]
        b.export(f,true)
        entree
      end
    end
    poses.flatten.pack('n*')+f.string
  end
  # Six visages pour les adieux : Bram puis Eira, de la peine au sursaut.
  # Chaque image a ses seize encres. L'encre 0 reste le noir du cadre et
  # l'encre 14 celle des lettres. Les planches viennent d'ImageGen.
  LARGEUR_ADIEU=80
  HAUTEUR_ADIEU=70
  CADRES_ADIEU={'bram'=>[[40,20,640],[60,60,620],[20,0,700]],'eira'=>[[60,120,600],[90,150,560],[80,110,600]]}.freeze
  def self.adieux
    w=LARGEUR_ADIEU
    h=HAUTEUR_ADIEU
    teintes=[]
    images=3.times.flat_map do |temps|
      %w[bram eira].map do |nom|
        x,y,l=CADRES_ADIEU.fetch(nom)[temps]
        cadre="#{l}x#{[l*h/w,724-y].min}+#{temps*724+x}+#{y}"
        brut=IO.popen(['magick',"raid/art/adieux-#{nom}.png",'-crop',cadre,'+repage','-filter','Box','-resize',"#{w}x#{h}!",
          '-posterize','8','+dither','-colors','14','-posterize','8','-depth','8','rgb:-'],'rb',&:read)
        raise 'Invalid farewell artwork' unless $?.success? && brut.size==w*h*3
        pixels=brut.bytes.each_slice(3).map{|rgb|rgb.map{|v|(v*7+127)/255}}
        encres=pixels.tally.sort_by{|c,n|[c.sum,-n]}.map(&:first)
        raise "Too many inks in farewell #{nom} #{temps}: #{encres.size}" if encres.size>14
        rang=encres.each_with_index.to_h{|c,i|[c,i<13 ? i+1 : 15]}
        palette=Array.new(16,0)
        rang.each{|c,i|palette[i]=c[0]<<8|c[1]<<4|c[2]}
        palette[14]=temps==2 ? 0x775 : 0x667
        teintes << palette
        t=Toile.new(w,h)
        pixels.each_with_index{|c,i|t.p(i%w,i/w,rang[c])}
        s=StringIO.new(''.b)
        t.export(s)
        raise 'Invalid farewell size' unless s.string.size==w*h/2
        s.string
      end
    end
    data=Transport.optimise([Transport.paires(images.join)]).first
    taille=data.size
    data << "\0"*(-data.size%512)
    File.write('out/adieux.i',"FluxAdieux equ #{taille}\nTailleAdieux equ #{data.size}\nSommeAdieux equ $#{Transport.somme(data).to_s(16)}\nTailleVisage equ #{w*h/2}\nHauteurVisage equ #{h}\nTeintesAdieux\n"+
      teintes.map{|p|'    dc.w '+p.map{|v|format('$%03x',v)}.join(',')}.join("\n")+"\n")
    # Quatre visages après les cloches balancées, deux après le lot du phare.
    raise 'Farewell exceeds actor memory' if 4*w*h/2+fuite.size+cloche_taille+2*8960>File.size('out/horde.blc')
    data
  end
  def self.cloche_taille
    bronze=StringIO.new(''.b)
    cloche.export(bronze,true)
    bronze.string.size
  end

  def self.banque
    cale=fuite
    bronze=StringIO.new(''.b)
    cloche.export(bronze,true)
    sprites=cale+bronze.string
    images=plans
    images[3]=Transport.paires(images[3])
    parts=Transport.optimise(images+[Prediction.columns(sprites,2)])
    images.each_with_index{|brut,k|puts "Lighthouse #{k}: #{brut.size} -> #{parts[k].size}"}
    pos=20
    index=parts.map{|s|debut=pos;pos+=s.size;[debut,s.size]}
    data=index.flatten.pack('n*')+parts.join
    data << "\0"*(-data.size%512)
    puts "Bell and ship: #{parts.last.size}, total #{data.size}"
    raise 'Finale exceeds actor memory' if data.size+2*LARGEUR_ADIEU*HAUTEUR_ADIEU/2>File.size('out/horde.dat') || sprites.size+2*8960>File.size('out/horde.blc')
    somme=Transport.somme(data)
    File.write('out/phare.i',"TaillePhare equ #{data.size}\nSommePhare equ $#{somme.to_s(16)}\nTailleFuite equ #{sprites.size}\nBronze equ Motifs+#{cale.size}\nCloches equ Motifs+TailleFuite\n")
    data
  end
end
