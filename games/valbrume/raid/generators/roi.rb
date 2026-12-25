require_relative 'poses_roi'

pieces,poses=poses_roi
# Les incrustations n'empiètent jamais sur les zones transparentes
# de leur pièce de base, dont on réutilise la restauration.
fissure=Roi.new
[[243,136,239,142],[239,142,243,143],[243,143,237,149],[250,121,254,128],[254,128,251,131]].each do |x,y,u,v|
  fissure.fil(x+1,y,u+1,v,14)
  fissure.fil(x,y,u,v,0)
end
rage=Roi.new
rage.fil(214,111,221,114,0)
rage.fil(219,116,226,113,15)
rage.p(220,116,6)
rage.r(213,125,12,5,0)
rage.r(216,128,7,2,15)
[214,218,222].each{|x|rage.r(x,125,2,2,14)}
sommeil=Roi.new
sommeil.r(217,114,8,5,8)
sommeil.fil(217,115,223,117,0)

# Les calques de l'arme et de la botte occupent la troisième piste.
pieces[:botte]=Roi.new.tap do |t|
  t.membre(224,155,185,158,9,0)
  t.membre(224,155,185,158,7,2)
  t.membre(183,153,176,168,7,0)
  t.membre(183,153,176,168,5,1)
  [153,157,161,165].each{|y|t.fil(185-(y-153)/2,y,178-(y-153)/2,y-2,4)}
  t.fil(190,153,201,153,5)
  t.fil(180,151,172,168,6)
  t.relief(202,155,8,true)
  t.relief(200,153,4)
  [184,190].each{|x|t.fil(x,151,x+3,164,13)}
end
pieces[:hache]=Roi.new.tap do |t|
  18.times do |i|
    w=5+(i-8).abs/2
    t.r(168-w,118+i,2*w,1,0)
    t.r(169-w,118+i,2*w-2,1,2)
    t.r(169-w,118+i,2,1,6)
    t.r(166+w,118+i,2,1,5)
  end
  t.relief(168,127,5)
end

# Poses supplémentaires. La descente sur le genou se termine par un
# rebond du casque, le fléau reste au sol jusqu'à la reprise.
def ajout(poses,b,h,a,m,arme,dx,dy,deport=0)
  poses << [[:bas,0,0],[:corps,deport,b],[a,0,m],[arme,dx,dy],[:tete,deport,h]]
end
[4,10,17,21,19,18,19,20].each_with_index do |b,k|
  ajout(poses,b,[5,13,22,32,28,26,28,29][k],4,[1,3,6,9,8,7,8,8][k],:masse,0,0)
end
ajout(poses,4,5,3,1,:masse,0,-18)          # 88, balayage
ajout(poses,7,9,3,9,:masse,0,-10)
ajout(poses,6,8,4,0,:masse,0,0)
ajout(poses,1,1,1,0,:masse,16,-56)          # 91, recul du poignet
ajout(poses,4,6,2,4,:masse,0,-36,-16)    # 92, charge
ajout(poses,7,9,3,6,:masse,0,-13,-16)
ajout(poses,0,1,1,0,:botte,16,5)            # 94, genou
ajout(poses,-1,-1,1,-1,:botte,0,0)
ajout(poses,-2,-2,1,-2,:botte,-16,-7)
ajout(poses,-1,-1,1,0,:hache,16,-16)        # 97, lancer
ajout(poses,0,1,2,0,:hache,0,0)
ajout(poses,3,4,2,0,:vide,0,0)
ajout(poses,2,3,3,1,:vide,0,0)
ajout(poses,3,4,4,0,:masse,0,0)             # 101, onde
ajout(poses,0,1,0,0,:hache,32,-23)
ajout(poses,4,5,2,4,:masse,0,-36)
# Après le lâcher de hache, la paume reste ouverte sans manche.
pieces[:main]=Roi.new.tap do |t|
  t.membre(218,137,191,139,7,0)
  t.membre(218,137,191,139,6,8)
  t.fil(193,135,212,133,9)
  t.relief(193,138,7,true)
  4.times do |i|
    t.membre(189,134+i*3,181+i,132+i*4,2,0)
    t.membre(189,134+i*3,181+i,132+i*4,1,13)
  end
end
[99,100].each{|i|poses[i][2][0]=:main}
# Sur le coup de pied la deuxième main sert de contrepoids.
[94,95,96].each{|i|poses[i][2][0]=:main}
# Le filé sur le fléau ne vit que pendant la traversée. Même principe
# que le choc : réutiliser le code compilé de la pièce principale.
filet=Roi.new
[[151,144,157,129,5],[153,145,160,132,6],[162,143,166,135,13],
 [174,145,180,132,5],[179,148,183,140,13]].each do |x,y,u,v,c|
  filet.fil(x,y,u,v,c)
end
pieces[:trainee]=Roi.new.tap do |t|
  t.l.replace(pieces[:masse].l.map(&:dup))
  filet.l.each_with_index{|l,y|l.each_with_index{|c,x|t.p(x,y,c) if c>=0}}
end
[35,36,37,38].each{|i|poses[i][3][0]=:trainee}
raise unless poses.size==104

# Le lecteur compact traite les deux paires de plans indépendamment.
# Un motif nul ne demande que l'application du masque. Doubler le masque
# ici évite de le reconstituer dans chaque groupe à chaque image.
def calque_compact(masques,pleins)
  listes=Array.new(7){[]}
  masques.each do |adr,m,a,b,c,d|
    type=0
    mots=[adr,m,m]
    unless (a|b).zero?
      type|=1
      mots.push(a,b)
    end
    unless (c|d).zero?
      type|=2
      mots.push(c,d)
    end
    listes[type] << mots
  end
  # Une seule adresse pour une série de un à trois groupes opaques.
  pleins.chunk_while{|a,b|a.first+8==b.first}.each do |serie|
    serie.each_slice(3) do |suite|
      listes[3+suite.size] << [suite.first.first,*suite.flat_map{|g|g.drop(1)}]
    end
  end
  # Vérifier la restitution des quatre plans et de chaque adresse.
  relus=listes.first(4).each_with_index.flat_map do |liste,type|
    liste.map do |adr,m,copie,*plans|
      raise 'Invalid mask' unless m==copie
      [adr,m,*(type[0]==1 ? plans.shift(2) : [0,0]),*(type[1]==1 ? plans.shift(2) : [0,0])]
    end
  end
  opaques=listes.drop(4).flatten(1).flat_map do |adr,*plans|
    plans.each_slice(4).with_index.map{|p,i|[adr+8*i,*p]}
  end
  raise 'King layer mismatch' unless relus.sort==masques.sort && opaques.sort==pleins.sort
  listes
end

# Compiler les groupes directement en instructions 68000. Un masque
# identique sert aux deux paires de plans. Après la table, tout est
# relatif pour pouvoir relire ce code tel quel au retour des quais.
File.open('out/couronne.i','w') do |f|
  f.puts 'PiecesRoi'
  pieces.each_key{|nom|f.puts "    dc.l Couronne#{nom}"}
  pieces.merge(fissure:fissure,rage:rage,sommeil:sommeil,filet:filet).each do |nom,t|
    f.puts "Couronne#{nom}"
    if nom==:trainee
      f.puts '    bsr Couronnemasse','    bra Couronnefilet'
      next
    end
    if nom==:choc
      f.puts '    bsr Couronne3','    lea -3040(a0),a0','    bra Couronnemasse'
      next
    end
    masques=[]
    pleins=[]
    f.puts '    ifd RoiCompact',"    lea Pixels#{nom}(pc),a1",'    bsr PeintCalque','    else'
    t.l.each_with_index do |ligne,y|
      ligne.each_slice(16).with_index do |bloc,x|
        next if bloc.all?(&:negative?)
        m=bloc.reduce(0){|v,c|v*2+(c<0 ? 1 : 0)}
        plans=4.times.map{|b|bloc.reduce(0){|v,c|v*2+(c<0 ? 0 : c[b])}}
        adr=y*160+x*8
        m.zero? ? pleins << [adr,*plans] : masques << [adr,m,*plans]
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
    f.puts '    endc'
    case nom
    when :corps
      f.puts '    cmp.w #12,d3','    bls Couronnefissure'
    when :tete
      f.puts '    cmp.w #5,d4','    beq Couronnesommeil',
             '    cmp.w #5,d3','    bls Couronnerage',
             '    cmp.w #2,d4','    beq Couronnerage'
    end
    f.puts '    rts'
    f.puts '    ifd RoiCompact',"Pixels#{nom}"
    calque_compact(masques,pleins).each do |groupes|
      f.puts "    dc.w #{groupes.size-1}"
      groupes.each{|g|f.puts "    dc.w #{g.join(',')}"}
    end
    f.puts '    endc'
  end
end
offsets=pieces.keys.each_with_index.to_h.transform_values{|n|n*4}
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
# Les douze oscillations d'une même posture partagent souvent un plan.
index={}
plans.uniq.each{|plan|index[plan]=debut;debut+=plan.size}
table << plans.map{|plan|index.fetch(plan)}.pack('n*') << index.keys.join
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
waves=Array.new(4){Toile.new(32,16)}
Hybrid.render('boss',waves,actor: 'wave')
File.open('out/onde.dat','wb'){|f|waves.each{|t|t.export(f,true)}}
