    ifd DISQUETTE
Village incbin "out/rue.dat",0,5120
MasquesMatin incbin "out/motifs.dat"
    dcb.b 15*5120-(*-MasquesMatin),0
    else
Village incbin "out/rue.dat"
    endc
    ifd DISQUETTE
Berges incbin "out/rive.dat",0,3328
FondMatin incbin "out/matin.dat"
    dcb.b 15*3328-9000-(*-FondMatin),0
ListeB incbin "out/scenes.dat",0,9000
    else
Berges incbin "out/rive.dat"
    endc
PontBrut incbin "out/pont.dat"
Horde incbin "out/horde.dat"
Motifs incbin "out/horde.blc"
BanqueRaid incbin "out/horde.idx"
    incbin "out/pleins.dat"
FinRaid
BanqueRoi incbin "out/roi.dat"
    even
FinRoi
Bandeau incbin "out/raid-hud.dat"
    include "out/couronne.i"
FinPieces
BraiseRoi incbin "out/onde.dat"
FerVolant incbin "out/hache.dat"
FuiteIndex incbin "out/fuite.idx"
Trajectoire incbin "out/envol.dat"
Chutes incbin "out/chute.dat"
BlocsChutes incbin "out/chute.blc"
Arcade incbin "out/arcade.dat"
Orage incbin "out/orage.dat"
    ifd EXTRA
    ; Le banc entre en combat directement. Réserver la place des figurants.
Blason equ Horizon
    else
Blason incbin "out/titre.dat"
    endc
Conseils incbin "out/conseils.dat"
    iflt FinPieces-PiecesRoi-24576
    fail "Kraken storage too small"
    endc
    iflt BanqueRaid-Horde-69120-2*12400
    fail "Mine sprite cache overflow"
    endc

; Le cache de combat est initialisé avec le paysage du titre.
Intact incbin "out/champs.dat"
    dcb.b 116*160-(*-Intact),0
