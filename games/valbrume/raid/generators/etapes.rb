require_relative 'panorama'
require_relative '../../../../assets/valbrume/lettres'
panoramas

File.open('out/voyage.dat','wb') do |f|
  ['FIELDS','FOREST','BRIDGES','OLD TOWN','SHIP','ISLAND PORT','MEADOW','PASS','DWARF MINES',
   '- DEMO -','FIRE TO PLAY','MOVE TO MENU','IRON HARBOR','D FOR DEMO','ISLANDS','GUARDIAN',
   'LOST ABBEY','IRON FORGE','FIRE TO MENU','MOVE TO TITLE'].each do |nom|
    t=Toile.new(80,16,0)
    texte(t.l,40-nom.size*3,4,nom,1,1)
    t.l.each{|l|f.write(l.each_slice(16).map{|g|g.reduce(0){|m,b|m*2+b}}.pack('n*'))}
  end
end

File.open('out/recits.dat','wb') do |f|
  [[1,'THE WHISPERING WOOD','WE TOOK HER INTO','THE WOODS AT DAWN','I KNOW A SHORTCUT'],
   [2,'VALBRUME BRIDGES','EIRA LEFT A RIBBON','ON THE BRIDGE','SHE CAME THIS WAY'],
   [3,'THE OLD QUARTER','MY GATES ARE SEALED','LITTLE SMITH','I BROUGHT A HAMMER'],
   [1,'THE HIGH MEADOW','WE FOUND HER HAMMER','UP IN THE MEADOW','SHE LEFT ME A TRAIL'],
   [2,'THE FROZEN PASS','THREE TAPS ECHO','ACROSS THE PASS','I HEAR YOU EIRA'],
   [1,'THE ANCIENT MINES','THE FORGE BELONGS','TO THE GOBLINS NOW','THEN LET IT ROAR']].each do |face,titre,*lignes|
    raise 'Caption overflow' if titre.size>20 || lignes.any?{|l|l.size>24}
    f.write([face*1920].pack('n')+titre.center(20)+lignes.map{|l|l.center(24)}.join)
  end
end

# Une transition par décor de la démo, seule la sélection du disque est liée.
require_relative '../../../../sdk/tools/ui'
{val: %i[spiral diamond iris pinwheel waves sunburst dissolve],
 ile: %i[vortex cross diagonal blinds]}.each do |disc,modes|
  next if disc==:ile && ENV['VALBRUME_I']=='1'
  File.binwrite("out/#{disc}.rideaux",modes.map{|mode|NgUI.wipe_compact(mode)}.join)
end

# Deux vues du premier épisode dans la quatrième page, inutilisée au titre.
File.open('out/val.vue','r+b') do |fonds|
  fonds.seek(3*320*128/2)
  File.open('out/escales.dat','wb') do |f|
    2.times do |i|
      t=morceau('escales',0,512*i+3,1536,506,320,115)
      plan=Toile.new(320,96)
      plan.l.replace(t.l.take(96))
      plan.export(f)
      bas=Toile.new(320,19)
      bas.l.replace(t.l.last(19))
      bas.export(fonds)
    end
    raise 'Invalid panorama size' unless f.pos==30720 && fonds.pos==67520
  end
end
