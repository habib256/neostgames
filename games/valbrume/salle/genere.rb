require_relative 'pierre'
fond=Toile.new(320,200,0).salle
File.open('out/salle.dat','wb'){|f|fond.export(f)}
File.binwrite('out/salle.pal',PALETTE.map(&:hex).pack('n*'))
require_relative '../../../assets/valbrume/lettres'
require_relative 'banques'
require_relative 'miroirs'
# Les deux tables précèdent chacune leurs blocs du même nombre d'octets,
# pour que le décodeur de la salle puisse partager celui de la route.
limite=[3000,File.size('out/actifs.blc')/20,File.size('out/reserve.blc')/20].min
separe_miroirs('actifs','salle-actifs','salle-reflets',limite)
separe_miroirs('reserve','salle-reserve','reserve-reflets',limite)
File.binwrite('out/inverse.dat',256.times.map{|i|i.to_s(2).rjust(8,'0').reverse.to_i(2)}.pack('C*'))
File.open('out/gestes.dat','wb') do |f|
  (%w[SWING BLOCK MINE LIFT DRINK TORCH WIN FORGE HURT OVERHEAD BASH SIDESTEP KICK]+NOMS_EXERCICES+['CANCEL']).each do |nom|
    t=Toile.new(128,16,1)
    t.bande(0,0,128,8,6);t.bande(0,14,128,6,8)
    texte(t.l,64-(nom.size*6-1)/2,5,nom,1,10)
    [1,-1].each{|s|4.times{|i|t.r(64+s*(55-i),8-i,1,1+2*i,9)}}
    t.export(f)
  end
end
NAIN[12][0].l.each_with_index{|l,y|l.each_with_index{|c,x|fond.p(131+x,122+y,c) if c>=0}}
ppm('out/salle.ppm',fond.l)
require_relative 'rondache'
export_garde
# Dix segments de puissance. La dernière marche reçoit un reflet clair.
File.open('out/gestes.dat','ab') do |f|
  11.times do |niveau|
    t=Toile.new(128,16,1)
    t.bande(0,0,128,8,6);t.bande(0,14,128,6,8)
    texte(t.l,2,5,niveau==10 ? 'MAX' : 'POWER',1,10)
    10.times do |i|
      t.bande(39+i*8,5,7,*(i<niveau ? [10,9,9,8,8,7] : [3,2,2,2,2,2]))
    end
    t.export(f)
  end
end
trajectoires=[Forgeron::BALAYAGE.map{|p|p[6,2]},*FERS,*PORTEES,[[47,22]]*8]
# Le centre du fer vient du même squelette que le sprite en vol.
if ENV['VALBRUME_FORGE']!='0' && ENV['ATLAS_ORIGINAL']!='1'
  clips=ValbrumeEdits.forge_project.fetch('clips').to_h{|c|[c.fetch('action'),c]}
  {2=>'Uppercut',7=>'Diving hammer'}.each do |i,nom|
    trajectoires[i]=clips.fetch(nom).fetch('rigs').map{|r|r.fetch('hammer').values_at('x','y').map(&:round)}
  end
end
File.binwrite('out/fers.dat',trajectoires.flatten.pack('C*'))

# Remplacer uniquement le premier quart de la jauge quand le sort est prêt.
File.open('out/orbe-nom.dat','wb') do |f|
  t=Toile.new(32,16,1)
  t.bande(0,0,32,8,6);t.bande(0,14,32,6,8)
  texte(t.l,6,5,'ORB',1,15)
  t.export(f)
end

# La frappe chargée possède son propre arc. Conserver les fenêtres
# de contact du jeu, même quand le joueur prolonge la préparation.
lourd=FERS[2]
if ENV['VALBRUME_FORGE']!='0'
  clip=ValbrumeEdits.forge_project.fetch('clips').find{|c|c['action']=='Charged smash'}
  lourd=clip.fetch('track').map{|row|row.fetch('anchors').fetch(5).map(&:round)}
end
File.binwrite('out/lourd.dat',lourd.flatten.pack('C*'))
