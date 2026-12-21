# Les codes IKBD désignent des positions, quel que soit le TOS.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

%w[st ste].each do |machine|
  SondeValbrume.essai(machine) do |s|
    # Ouvrir le menu, descendre et remonter, puis jouer sans joystick.
    # Deux coups, course à droite vers la fiole, départ à droite et orage.
    touches={75=>0x10,81=>0x90,93=>0x25,99=>0xa5,112=>0x17,118=>0x97,
             133=>0x10,139=>0x90,191=>0x10,197=>0x90,222=>0x10,228=>0x90,
             244=>0x26,248=>0xa6,252=>0x26,267=>0xa6,270=>0x25,291=>0xa5,341=>0x26,378=>0xa6,
             420=>0x11,430=>0x91}
    classique={0x10=>0x1d,0x11=>0x32,0x17=>0x48,0x24=>0x4b,0x25=>0x50,0x26=>0x4d}
    ancien=touches.transform_values{|v|classique.fetch(v&127)|(v&128)}
    champs=%i[Panneau LigneMenu Vague X Action Mana Tempete ForceSort]
    a=s.parcours(490,{},champs,clavier:touches,maintien:500)
    b=s.parcours(490,{},champs,clavier:ancien,maintien:500)
    raise 'Keyboard mismatch' unless a==b
    raise 'Menu navigation failed' unless a[106][:LigneMenu]==1 && a[125][:LigneMenu]==0
    raise 'No pickup' unless a.any?{|f|f[:Mana]==1}
    raise 'Missing storm' unless a.any?{|f|f[:Vague]==2 && f[:Tempete]>0 && f[:Mana]==0}
    # J + Feu lève la garde. Maintenir Ctrl et relâcher l'autre touche
    # de feu ne doit ni abaisser l'écu ni déclencher un second appui.
    garde={29=>0x10,39=>0x90,89=>0x10,96=>0x90,142=>0x24,144=>0x10,
           150=>0x1d,156=>0x90,162=>0xa4,186=>0x9d}
    c=s.parcours(200,{},%i[Action Coeurs],clavier:garde,maintien:500)
    raise 'Mixed controls lost shield' unless c[158..182].all?{|f|f[:Action]==6 && f[:Coeurs]==8}
    raise 'Shield stuck' if c.last[:Action]==6
    puts "#{machine}: IJKL and AZ/QW match arrows, Ctrl and M through menu, pickup and storm OK"
  end
end
