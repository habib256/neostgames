require_relative '../../../assets/valbrume/nain'

# Pièces du souverain dans les coordonnées de l'écran. Chaque rangée de
# seize pixels vides disparaît à l'export, même au milieu d'une pièce.
class Roi < Toile
  def initialize
    super(320,200)
  end

  def pointe(x,y,u,v,a)
    n=[(x-u).abs,(y-v).abs].max
    n.times do |i|
      j=a*(n-i)/n
      b=x+(u-x)*i/n
      h=y+(v-y)*i/n
      disque(b,h,j+1,0)
      disque(b,h,j,3)
      fil(b-j,h,b,h,5)
      p(b-j,h,6)
    end
  end

  def relief(x,y,a,metal=false)
    gamme=metal ? [0,1,2,3,5,6] : [0,10,11,12,13,14]
    gamme.each_with_index{|c,i|disque(x-i/2,y-i/2,a-i*a/5,c)}
  end

  def bas
    # Cape festonnée, jambières et rivets.
    34.times do |j|
      x=235+j/2
      r(x,143+j,276+j/2-x,1,0)
      r(x,143+j,271+j/2-x,1,10)
      [0,9,17].each do |i|
        r(252+i+j/2,143+j,5,1,11)
        p(256+i+j/2,143+j,12)
      end
      p(274+j/2,143+j,13)
    end
    [217,261].each_with_index do |x,i|
      membre(x,171,x+(1-i*2)*10,149,10,0)
      membre(x,171,x+(1-i*2)*10,149,8,2)
      relief(x-2,163,9,true)
      relief(x-4,164,5)
      r(x-8,168,17,14,0)
      [13,12,10,3,2,1].each_with_index{|c,j|r(x-7,169+j,14,1,c)}
      membre(x-13,178,x+4,178,5,0)
      membre(x-13,178,x+3,178,4,2)
      fil(x-14,175,x-4,175,5)
      r(x-17,180,25,3,0)
      r(x-16,180,23,1,12)
      [-10,-6,4].each{|d|r(x+d,174,2,6,1);p(x+d,175,14)}
    end
  end

  def corps
    membre(227,135,259,135,17,0)
    membre(227,135,259,135,15,11)
    membre(261,130,264,151,11,0)
    membre(261,130,264,151,9,8)
    relief(263,152,10,true)
    4.times do |i|
      x=255+i*4
      r(x,152,5,9,0)
      r(x+1,153,3,6,2)
      r(x+1,153,2,2,5)
    end
    relief(237,139,23)
    5.times do |j|
      y=134+j*4
      w=21-j
      [0,10,12,13].each_with_index do |c,i|
        fil(236-w,y-i,232,y+4-i,c)
        fil(232,y+4-i,236+w,y-i,c)
      end
    end
    r(218,150,37,8,0)
    r(219,151,34,5,10)
    [221,243,250].each{|x|relief(x,153,2)}
    relief(232,154,8)
    disque(232,154,5,0)
    disque(232,154,3,15)
    p(231,153,6)
    # Épaulière hérissée.
    [[253,112],[268,109],[279,119],[283,132]].each{|x,y|pointe(260,131,x,y,5)}
    relief(259,131,15,true)
    relief(258,130,12)
    disque(257,128,6,10)
    relief(257,128,5,true)
    [0,11,13,12,10,0].each_with_index do |c,i|
      fil(245,133+i,273,130+i,c)
    end
    [248,255,262,269].each{|x|relief(x,135-(x-245)/8,2)}
  end

  def tete(nue=false)
    # Contour du profil, oreilles déchirées et menton massif.
    disque(228,117,16,0)
    disque(227,117,14,8)
    disque(223,115,10,9)
    17.times do |i|
      x=237+i
      y=113-i*7/10
      n=14-i*13/16
      r(x,y,1,n+2,0)
      r(x,y+1,1,n,8)
      r(x,y+1,1,2,9)
      r(x,y+4,1,[n-6,0].max,11)
    end
    disque(244,120,4,13)
    disque(244,120,2,0)
    p(242,118,6)
    membre(214,129,226,129,8,0)
    membre(214,129,225,129,6,8)
    membre(213,128,222,128,4,9)
    membre(211,125,226,124,3,0)
    fil(215,126,222,126,15)
    [213,218,222].each{|x|r(x,123,2,2,5)}
    [210,226].each do |x|
      fil(x,119,x+1,127,0)
      7.times{|i|r(x-i/3,120+i,1+i/3,1,14)}
    end
    # Arcade en surplomb, prunelle rouge et nez aquilin.
    membre(217,116,227,113,4,0)
    membre(218,116,223,115,2,14)
    r(218,115,3,4,15)
    p(218,115,6)
    fil(214,112,220,114,0)
    fil(219,114,228,110,8)
    fil(225,118,232,115,9)
    membre(214,115,202,122,4,0)
    membre(213,116,201,122,2,8)
    membre(212,115,201,121,1,9)
    fil(202,120,206,118,14)
    r(205,122,3,1,0)
    fil(230,122,233,126,7)
    fil(231,122,234,126,9)
    if nue
      fil(219,105,227,103,9)
      fil(218,115,223,115,0)
      r(218,116,3,3,8)
      fil(218,116,224,116,0)
      return
    end
    diademe
  end

  def diademe
    # Cinq fleurons d'or, pierres serties et doublure grenat.
    disque(227,104,13,0)
    disque(227,104,11,11)
    [211,218,226,235,243].each_with_index do |x,i|
      h=[95,92,89,93,96][i]
      (h..107).each do |y|
        a=(y-h)/4
        r(x-a-1,y,2*a+3,1,0)
        r(x-a,y,2*a+1,1,12)
        p(x-a,y,14)
      end
      relief(x,h,3)
    end
    [0,14,13,12,11,13,0].each_with_index{|c,j|r(210,104+j,35,1,c)}
    [213,220,228,235,242].each{|x|relief(x,107,2)}
    relief(220,105,5)
    disque(220,105,3,10)
    disque(220,105,2,15)
    p(219,104,6)
  end

  def masse
    8.times do |i|
      t=i*Math::PI/4
      pointe(168,167,168+(15*Math.cos(t)).round,167+(15*Math.sin(t)).round,5)
    end
    relief(168,167,11,true)
    disque(168,167,8,2)
    relief(168,167,7)
    relief(168,167,4,true)
    [162,174].each{|x|[161,173].each{|y|relief(x,y,2)}}
  end

  def bras(x,y,u,v)
    membre(219,137,x,y,8,0)
    membre(219,137,x,y,6,8)
    membre(216,135,x,y-2,2,9)
    membre(x+(x-u)/4,y+(y-v)/4,u,v,4,0)
    membre(x+(x-u)/4,y+(y-v)/4,u,v,2,11)
    fil(x,y-2,u,v-2,13)
    relief(x,y,9,true)
    4.times do |i|
      k=x+i*3-6
      r(k,y-4,4,9,0)
      r(k+1,y-3,2,7,12)
      r(k+1,y-3,2,2,14)
    end
  end
end

# Incliner la tête et la couronne séparément autour de leurs pivots.
def incline(source,cx,cy,angle)
  co=Math.cos(angle);si=Math.sin(angle)
  Roi.new.tap do |t|
    (75..156).each do |y|
      (186..271).each do |x|
        u=cx+((x-cx)*co+(y-cy)*si).round
        v=cy+((y-cy)*co-(x-cx)*si).round
        t.p(x,y,source.l[v][u])
      end
    end
  end
end

pieces={}
[:bas,:corps,:tete,:masse].each{|nom|pieces[nom]=Roi.new.tap{|t|t.send(nom)}}
# Pivots successifs du poignet et du fléau.
arcs=[[202,119,200,104],[197,130,184,111],[196,140,168,127],[195,147,168,148],[195,150,168,167]]
arcs.each_with_index{|a,i|pieces[i]=Roi.new.tap{|t|t.bras(*a)}}
pieces[:vide]=Roi.new
pieces[:vaincu]=incline(Roi.new.tap{|t|t.tete(true)},227,119,-0.41)
pieces[:or]=incline(Roi.new.tap(&:diademe),227,101,0.38)
# La main reste crispée sur le manche après l'impact. Partager le
# décalage entre masse et avant-bras libère une piste pour la couronne.
pieces[:choc]=Roi.new
[ [3,0], [:masse,-19] ].each do |nom,dy|
  pieces[nom].l.each_with_index do |ligne,y|
    ligne.each_with_index{|c,x|pieces[:choc].p(x,y+dy,c) if c>=0}
  end
end
# Compiler les groupes directement en instructions 68000. Un masque
# identique sert aux deux paires de plans. Aucun test de pixel à chaud.
File.open('out/couronne.i','w') do |f|
  f.puts 'PiecesRoi'
  pieces.each_key{|nom|f.puts "    dc.l Couronne#{nom}"}
  pieces.each do |nom,t|
    f.puts "Couronne#{nom}"
    if nom==:choc
      f.puts '    jsr Couronne3','    lea -3040(a0),a0','    jmp Couronnemasse'
      next
    end
    t.l.each_with_index do |ligne,y|
      ligne.each_slice(16).with_index do |bloc,x|
        next if bloc.all?(&:negative?)
        m=bloc.reduce(0){|v,c|v*2+(c<0 ? 1 : 0)}
        plans=4.times.map{|b|bloc.reduce(0){|v,c|v*2+(c<0 ? 0 : c[b])}}
        2.times do |j|
          dest="#{y*160+x*8+j*4}(a0)"
          v=(plans[j*2]<<16)+plans[j*2+1]
          if m==0
            f.puts "    move.l #$#{v.to_s(16)},#{dest}"
          else
            f.puts "    andi.l #$#{(m*65537).to_s(16)},#{dest}"
            f.puts "    ori.l #$#{v.to_s(16)},#{dest}" unless v==0
          end
        end
      end
    end
    f.puts '    rts'
  end
end
offsets=pieces.keys.each_with_index.to_h.transform_values{|n|n*4}

# Chaque posture indique la pièce et le décalage sur le fond.
poses=[]
5.times do |phase|
  16.times do |k|
    b=[0,0,1,1,2,2,2,2,1,1,0,0,-1,-1,-1,0][k]
    h=b+(k<8 ? 1 : 0)
    a=2
    m=b
    case phase
    when 1
      a=[2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0][k]
      b=m=-(k/4)
      h=-(k/5)
    when 2
      a=[0,0,1,2,3,3,4,4,4,4,4,4,3,3,2,2][k]
      b=[-3,-2,-1,1,3,5,6,6,5,5,4,3,2,2,1,0][k]
      h=b+1
      m=a==4 ? 0 : b
    when 3
      b=m=[-2,-3,-4,-4,-4,-3,-3,-2,-1,-1,0,0,0,0,0,0][k]
      h=b-1
      a=1
    when 4
      # Choc, dernier redressement puis effondrement sur les genoux.
      # Le fléau cogne le sol avant la cuirasse, la couronne poursuit
      # sa course par-dessus l'épaule et rebondit une dernière fois.
      b=[0,-3,-5,-4,-1,4,11,21,17,15,18,21,19,20,21,21][k]
      h=[0,-2,-2,-1,2,8,18,32,28,27,34,41,38,40,42,42][k]
      m=[0,-4,-3,0,8,19,13,16,19,17,19,19,19,19,19,19][k]
      a=[2,1,1,2,3][k]
      if k>=5
        dx=[0,16,32,48,48,48,48,48,48,48,48][k-5]
        dy=[1,3,10,21,36,55,69,60,62,69,69][k-5]
        poses << [[:bas,0,0],[:corps,0,b],[:choc,0,m],[k>=7 ? :vide : :vaincu,0,h],[:or,dx,dy]]
        next
      end
    end
    u,v=arcs[a].last(2)
    poses << [[:bas,0,0],[:corps,0,b],[a,0,m],[:masse,u-168,v-167+m],[:tete,0,[h,-2].max]]
  end
end
table=poses.flat_map{|pose|pose.drop(1).flat_map{|nom,x,y|[offsets[nom],x/2+y*160]}}.pack('n*')
# Pour chaque pose, calculer les seules bandes touchées par les pièces
# mobiles. Les intervalles contigus de même largeur partagent une boucle.
plans=[]
poses.each do |pose|
  lignes=Array.new(104){[]}
  pose.drop(1).each do |nom,dx,dy|
    pieces[nom].l.each_with_index do |ligne,y|
      ligne.each_slice(16).with_index do |bloc,x|
        next if bloc.all?(&:negative?)
        lignes.fetch(y+dy-84) << x+dx/16
      end
    end
  end
  bandes=lignes.each_slice(4).map do |lignes4|
    a=lignes4.flatten
    a.empty? ? nil : a.minmax
  end
  liste=[]
  y=84
  bandes.chunk_while{|a,b|a==b}.each do |suite|
    if suite.first
      x,z=suite.first
      taille=(z-x+1)*8
      liste.concat([y*160+x*8,suite.size*4-1,160-taille,-taille/2])
    end
    y+=suite.size*4
  end
  plans << [*liste,-1].pack('n*')
end
debut=table.size+2*plans.size
positions=plans.map{|v|pos=debut;debut+=v.size;pos}
table << positions.pack('n*') << plans.join
puts "King bank #{table.size} bytes"
raise if table.size>15360
File.binwrite('out/roi.dat',table)

# Validation de toutes les limites, y compris pendant la chute.
couleurs=File.binread('out/route.pal').unpack('n*')
couleurs[9]=0x362
poses.each_with_index do |pose,i|
  rendu=Toile.new(160,104,3)
  pose.each do |nom,dx,dy|
    pieces[nom].l.each_with_index do |ligne,y|
      ligne.each_with_index do |c,x|
        next if c<0
        raise "Overflow #{i} #{nom} #{x+dx} #{y+dy}" unless (x+dx).between?(144,303) && (y+dy).between?(84,187)
        rendu.p(x+dx-144,y+dy-84,c)
      end
    end
  end
  if ENV['ROI_APERCU']
    pixels=rendu.l.flatten.map{|c|[8,4,0].map{|s|((couleurs[c]>>s)&7)*34}.pack('C*')}.join
    File.binwrite("#{ENV['ROI_APERCU']}#{i}.ppm","P6\n160 104\n255\n"+pixels)
  end
end

# Quatre décalages de l'onde de choc, espacés de quatre pixels.
File.open('out/onde.dat','wb') do |f|
  [0,4,8,12].each do |dx|
    t=Toile.new(32,16)
    [11,5,8,2,6,9,1,0,3,7,5,10,8,7,11,12].each_with_index do |y,x|
      [0,15,13,14,6].each_with_index do |c,i|
        t.r(x+dx,y+i,1,15-y-i,c) if y+i<15
      end
      t.p(x+dx,y-2,14) if y>2 && x.odd?
    end
    t.export(f,true)
  end
end
