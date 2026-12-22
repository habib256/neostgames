    ifd DISQUETTE
Village incbin "out/maisons.pair",0,4608
    incbin "out/maisons.pair",36864,3840
MasquesMatin incbin "out/motifs.dat"
FinMasquesMatin
    ; Le reliquat des motifs 16 bits peut accueillir la fin des listes.
FinListesMatin incbin "out/scenes.dat",36864
FinMatin
    dcb.b 81920-(*-Village),0
    else
Village incbin "out/maisons.pair"
    incbin "out/val.vue",0,40960
    endc
    ifd DISQUETTE
Berges incbin "out/rive.dat",0,3328
FondMatin incbin "out/matin.dat"
    dcb.b 15*3328-4480-(*-FondMatin),0
BraceletMatin incbin "out/bracelet.dat"
    else
Berges incbin "out/rive.pair"
    ifd MiroirsRaid
    ; La visite brute saute les deux escales. Leur marge reste libre
    ; jusqu’au chargement des îles, qui remplace aussi les chutes.
    incbin "out/val.vue",40960,20480
    dc.l 0
RefletsVol incbin "out/chute.reflets"
    else
    incbin "out/val.vue",40960,26624
    endc
    endc
PontBrut incbin "out/arches.dat"
    ifd DISQUETTE
Horde incbin "out/horde.col"
Motifs incbin "out/motifs.col"
    else
Horde incbin "out/horde.dat"
Motifs incbin "out/horde.blc"
    endc
BanqueRaid incbin "out/horde.idx"
    incbin "out/pleins.dat"
FinRaid
BanqueRoi incbin "out/roi.dat"
    even
FinRoi
    ifd CONTINENT
; Le premier épisode utilise le menu interactif à la place du panneau
; FIRE TO START. La banque des quais reprend exactement ces décalages.
Bandeau incbin "out/raid-hud.dat",0,6016
InviteDroite incbin "out/droite.dat"
InviteRepos incbin "out/repos.dat"
CoeursDoubles incbin "out/coeurs.dat"
    dcb.b 7296-(*-Bandeau),0
    incbin "out/raid-hud.dat",7296
    else
Bandeau incbin "out/raid-hud.dat"
    endc
    ifd CONTINENT
RoiCompact equ 1
    endc
    include "out/couronne.i"
    ifd RoiCompact
    include "raid/asm/calque.i"
    ; Effets du roi et, en GEMDOS, consignes dans le bourrage des calques.
    ; RetourVal recharge ce bloc avant toute leçon au retour des quais.
    ifnd LANCEUR
    include "raid/asm/lecons.i"
    endc
BraiseRoi incbin "out/onde.dat"
FerVolant incbin "out/hache.dat"
    ; Les rideaux de la visite ne servent plus après le roi.
    ; RetourVal restaure ce bloc avant de réafficher le titre.
TablesRideau incbin "out/val.rideaux"
FinRideaux
    ifgt *-Couronnebas-StockRoi
    fail "Effects exceed king bank"
    endc
    ; Le même emplacement sert aux décors après le duel.
    ifgt Couronnebas+StockRoi-*
    dcb.b Couronnebas+StockRoi-*,0
    endc
    endc
FinPieces
    ifd CONTINENT
    ifgt ReserveMarche+StockMarche-Berges
    fail "Market overlaps shore"
    endc
    ifgt ReserveCale+StockCale-PontBrut
    fail "Shipyard overlaps sea"
    endc
    ifgt Couronnebas+StockRoi-FinPieces
    fail "Harbor overlaps king effects"
    endc
    else
BraiseRoi incbin "out/onde.dat"
FerVolant incbin "out/hache.dat"
    endc
FuiteIndex incbin "out/fuite.idx"
    ifd CONTINENT
GardeIndex incbin "out/rondache.idx"
    endc
Trajectoire incbin "out/envol.dat"
CadresChutes incbin "out/chute.cadres"
Chutes incbin "out/chute.dat"
    ifd DISQUETTE
BlocsChutes incbin "out/chute.col"
    else
BlocsChutes incbin "out/chute.simple"
    endc
Arcade incbin "out/arcade.dat"
    ifd CONTINENT
    incbin "out/riposte.dat"
    endc
    ifd ILES
IndexArcher equ Chutes
IndexTrait equ Chutes
BoisArcher equ BlocsChutes
    else
IndexTrait incbin "out/traits.idx"
    ifd CONTINENT
IndexArcher incbin "out/tireurs.idx"
    ifd DISQUETTE
BoisArcher incbin "out/tireurs.col"
FinBoisArcher
    else
BoisArcher incbin "out/tireurs.simple"
    endc
DessinsPoudre incbin "out/poudre.dat"
    else
IndexArcher incbin "out/archer.idx"
    ifd DISQUETTE
BoisArcher incbin "out/archer.col"
FinBoisArcher
    else
BoisArcher incbin "out/archer.simple"
    ifd MiroirsRaid
RefletsArc incbin "out/archer.reflets"
    endc
    endc
    endc
    endc
Orage incbin "out/orage.dat"
AlphabetRaid incbin "out/runes.fnt"
    ifd CONTINENT
PauseJeu incbin "out/serments.dat",1600,320
TitresMenu incbin "out/menu.dat"
Objets incbin "out/potions.dat"
MasseCeleste incbin "out/marteau.dat"
VisageOdin equ MasseCeleste+1140
CuirOdin equ VisageOdin+80*30
RotationFer equ CuirOdin+18*20
    else
ChoixJeu incbin "out/serments.dat"
PauseJeu equ ChoixJeu+1600
Conseils incbin "out/conseils.dat"
    endc
    ifnd CONTINENT
    iflt FinPieces-PiecesRoi-24576
    fail "Kraken storage too small"
    endc
    iflt BanqueRaid-TirsMines-3840
    fail "Mine sprite cache overflow"
    endc
    endc

; Avant le premier combat, la prochaine vue occupe le cache de fond.
Intact
    ifd ILES
    incbin "out/au-large.dat"
    else
    ifd DISQUETTE
    incbin "out/val.vue",0,116*160
    else
    incbin "out/quais.dat"
    endc
    endc
    dcb.b 116*160-(*-Intact),0
Portraits incbin "out/portraits.dat"
    ifnd CONTINENT
TablesRideau
    ifd ILES
    incbin "out/ile.rideaux"
    else
    incbin "out/val.rideaux"
    endc
FinRideaux
    endc
SentierChamps incbin "out/champs.dat",16640,640
Paysages incbin "out/val.plans"
    ifnd ILES
    incbin "out/quai.plans"
    endc
NomsEtapes
    ifnd ILES
    ifgt 4*CoqueLoin-(Portraits-Intact)
    fail "Small ship cache overflow"
    endc
    ifgt 2*CoquePres-(Portraits-Intact)
    fail "Large ship cache overflow"
    endc
    ifgt 15760+2*CoquePres-(NomsEtapes-Paysages)
    fail "Ship cache overlaps destinations"
    endc
    ifgt 15760+3*CoqueLoin-(NomsEtapes-Paysages)
    fail "Ship cache overlaps destinations"
    endc
    ifgt 3328+3*CoquePres-26624
    fail "Ship cache overlaps skyline"
    endc
    endc
    ifd CONTINENT
    ; Onze lieux et trois cartouches. Omettre les dix entrées
    ; inutilisées du catalogue commun pour loger le portrait d’Odin.
    incbin "out/voyage.dat",0,4*160
    incbin "out/voyage.dat",12*160,160
    incbin "out/voyage.dat",20*160,6*160
ConsignesVisite
    incbin "out/voyage.dat",9*160,160
    incbin "out/voyage.dat",18*160,2*160
    else
    incbin "out/voyage.dat",0,18*160
    endc

    ; Laisser contigus les blocs lus par Destinations et RetourVal.
    ifd CONTINENT
Gerbe incbin "out/impacts.dat"
NuagesSol incbin "out/nuages.dat"
    endc
