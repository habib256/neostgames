; Prototype : la montée du puits. Bram reste au centre, le pilier tourne.
; Angle = position sur la couronne, 65 536 pour un tour. Cote = altitude
; des semelles en seizièmes de pixel, vers le haut. Deux pas de 20 ms par
; image de 40 ms. Le champ entier est recomposé à chaque image.
    include "../../../sdk/asm/common/ikbd.i"
    include "../../../sdk/asm/common/ym.i"
    include "../../../sdk/asm/common/pal.i"
    section text
    include "../../../sdk/asm/common/systeme.i"
    include "out/tour.i"
    include "../out/pleins.i"
Haut equ 16                  ; première ligne du champ
Lignes_ equ 170              ; seize lignes de titre, quatorze de consignes
Base equ 169                 ; ligne de l'altitude Camera
Marche equ 24
Epaisseur equ 10
Dessus equ 2                 ; les semelles posent sur le dessus de la dalle
CameraMax equ (Etages-5)*Marche
HautPuits equ 480

MONTEE equ 1
Demarre
    ; Le message du lanceur reste à l'écran pendant le calcul.
    movem.l d2-d7/a2-a6,-(sp)
    bsr CherchePartage
    bsr PreparePilier
    bsr PrepareDalles
    bsr PrepareEnvers
    movem.l (sp)+,d2-d7/a2-a6
    NgEntreePAL Sortie
    NgSauveMix Mix,Ports
    move.b #7,$ffff8800.w
    move.b Ports,d0
    or.b #$1c,d0            ; A et B chantent, C souffle
    move.b d0,$ffff8802.w
    NgAligneEcran Pixels,Dos
    add.l #32000,d0
    move.l d0,Face
    bsr Bandeau
    bsr Recommence
    bsr ReprendSeuil
    clr.w Trames
    NgPalette Palette
    move.l #Vertical,$70.w
NG_IKBD_ETAT equ 1
NG_IKBD_COMPACT equ 1
    NgBrancheIkbd Vecteur,Masque,Reception
Boucle
    tst.b Touches+$19
    beq.s .esc
    move.w Etat,d0
    or.w Porte,d0
    bne.s .esc
    bsr PauseJeu
    tst.w d0
    beq.s .esc
    bsr Rappelle
.esc
    tst.b Touches+1
    beq.s .joue
    tst.w Etat
    bne Menu
    tst.w Porte
    bne.s .joue
    bsr MenuLocal
    tst.w Retour
    bne Menu
.joue
    tst.w Retour
    bne Fin
    bsr Pas
    bsr Pas
    ifd BANC
    bsr Mesure
    endc
    tst.w Etat
    beq.s .monte
    tst.w FinPas
    bne.s .aube
    bsr OuvreAube
.aube
    bsr Aube
    bra.s .montre
.monte
    bsr Dessine
    bsr Gele
    bsr Souffler
.montre
    bsr Presente
    bsr Musique
    bra Boucle

    ifd BANC
; Deux cents appels de chaque routine, durée en trames PAL dans Couts.
Mesure
    tst.w BancPret
    beq .fin
    clr.w BancPret
    lea Routines(pc),a5
    lea Couts,a6
.une
    move.l (a5)+,d0
    beq.s .fin
    move.l d0,a4
    movem.l a4-a6,-(sp)
    clr.w Trames
    move.w #199,d7
.appel
    movem.l d7/a4,-(sp)
    jsr (a4)
    movem.l (sp)+,d7/a4
    dbra d7,.appel
    movem.l (sp)+,a4-a6
    move.w Trames,(a6)+
    bra.s .une
.fin
    clr.w Trames
    rts
Routines dc.l Dessine,Decor,Portes,Couronnes,Objets,Flocons,BancBram,BancPas,Musique,0
BancBram
    move.w #20,d0
    move.w #130,d2
    bra BramFixe
BancPas
    move.w Angle,-(sp)
    bsr Pas
    move.w (sp)+,Angle
    rts
    endc

; Échap ramène au menu du jeu, ou au bureau sans lanceur.
Menu
    move.l Partage,a0
    move.w Chutes,34(a0)
    move.l Chrono,36(a0)
    move.w #3,(a0)
Fin
    move.w #$2700,sr
    NgDebrancheIkbd Vecteur,Masque
    NgRendMix Mix
    NgSortiePAL
Sortie
    rts
Reception
    NgReceptionIkbd Touches,Paquet,Manche,Appui

Vertical
    addq.w #1,Trames
    rte

; La page est prête : l'afficher au deuxième retour vertical.
Presente
    lea Palette,a5
    tst.w Etat
    beq.s .deux
    lea PaletteAube,a5
.deux
    cmp.w #1,Trames
    bhs.s .arme
    stop #$2300
    bra.s .deux
.arme
    move.w #$2700,sr
    move.l Dos,d0
    NgAfficheEcran
    move.w Trames,d1
    move.w #$2300,sr
.attend
    cmp.w Trames,d1
    bne.s .passe
    stop #$2300
    bra.s .attend
.passe
    NgPalette (a5)
    move.w Trames,Duree
    clr.w Trames
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    rts

Recommence
    lea Tour,a0
    lea Plan,a1
    move.w #Etages*16-1,d0
.plan
    move.w (a0)+,(a1)+
    dbra d0,.plan
    bsr PrepareObjets
    lea DebutJeu,a0
    move.w #(FinJeu-DebutJeu)/2-1,d0
.raz
    clr.w (a0)+
    dbra d0,.raz
    move.w #$0c00,Angle
    move.w Angle,SauveAngle
    st Sol
    move.w #1,Niveau
    rts

; Un pas de 20 ms.
Pas
    addq.w #1,Temps
    bsr Son
    bsr Entrees
    bsr Eboulements
    bsr MonteCharges
    tst.w Etat
    beq.s .joue
    ; Réunis : après trois secondes, feu ramène au port. Sans lanceur, le
    ; programme rend le bureau : la tour enneigée ne peut resservir.
    cmp.w #150,FinPas
    blo.s .attend
    move.w Front,d0
    and.w #$c0,d0
    beq.s .attend
    move.l Partage,a0
    move.w #3,(a0)
    st Retour
.attend
    rts
.joue
    addq.l #1,Chrono
    tst.w Porte
    bne Traverse
    tst.w Rappel
    beq.s .libre
    ; Huit pas pour retrouver le seuil. Seul un nouvel appui permet
    ; d'écourter le rappel, jamais le manche tenu pendant la chute.
    cmp.w #42,Rappel
    bhi.s .attente
    move.w Front,d0
    and.w #$cd,d0
    beq.s .attente
    clr.w Rappel
    bsr CadreSeuil
    bra.s .libre
.attente
    subq.w #1,Rappel
    bra Suivi
.libre
    bsr ObjetsPas
    ; Vitesse visée en seizièmes de pixel, comme dans les salles.
    move.w Direction,d6
    ; Un choc ou un coup porté au sol immobilise les jambes.
    tst.w Choc
    beq.s .ferme
    subq.w #1,Choc
    and.w #$fff3,d6
.ferme
    tst.w Charge
    bne.s .plante
    tst.w Geste
    beq.s .mobile
    tst.w Sol
    beq.s .mobile
.plante
    and.w #$fff3,d6
.mobile
    tst.w DoublePas
    beq.s .pasDouble
    subq.w #1,DoublePas
.pasDouble
    move.w Front,d7
    move.w d6,d0
    and.w #12,d0
    bne.s .direction
    clr.w Course
    bra.s .vise
.direction
    move.w d7,d1
    and.w #12,d1
    beq.s .vise
    clr.w Course
    cmp.w DernierPas,d0
    bne.s .premier
    tst.w DoublePas
    beq.s .premier
    st Course
.premier
    move.w d0,DernierPas
    move.w #15,DoublePas
.vise
    moveq #0,d0
    moveq #0,d5
    btst #1,d6
    beq.s .normal
    tst.w Sol
    beq.s .normal
    move.w Garde,d1
    or.w Charge,d1
    or.w Geste,d1
    bne.s .normal
    ; Pas prudent au sol. Ne pas préparer une course en se plaçant.
    moveq #1,d5
    moveq #10,d1
    clr.w Course
    clr.w DoublePas
    bra.s .gauche
.normal
    moveq #24,d1
    tst.w Course
    beq.s .gauche
    moveq #40,d1
.gauche
    ; Derrière l'écu : petits pas, et seul un nouvel appui retourne Bram.
    move.w Regard,RegardAvant
    move.w d6,d3
    tst.w Garde
    beq.s .regarde
    ; Pendant la parade précise, il tient sa place.
    moveq #0,d1
    move.w d7,d3
    tst.w EcuPrecis
    bne.s .regarde
    moveq #10,d1
.regarde
    btst #2,d3
    beq.s .aDroite
    st Regard
.aDroite
    btst #3,d3
    beq.s .allure
    clr.w Regard
.allure
    btst #2,d6
    beq.s .droite
    move.w d1,d0
    neg.w d0
    bra.s .inertie
.droite
    btst #3,d6
    beq.s .inertie
    move.w d1,d0
.inertie
    moveq #6,d2
    tst.w d0
    beq.s .limite
    move.w Elan,d1
    beq.s .limite
    eor.w d0,d1
    bpl.s .limite
    moveq #16,d2
.limite
    sub.w Elan,d0
    cmp.w d2,d0
    ble.s .frein
    move.w d2,d0
.frein
    neg.w d2
    cmp.w d2,d0
    bge.s .appui
    move.w d2,d0
.appui
    add.w d0,Elan
    beq.s .pose
    tst.w Sol
    beq.s .pose
    addq.w #1,MarchePas
.pose
    ; Rayon de 100 pixels : 6,5 unités d'angle par seizième de pixel.
    move.w Elan,d0
    muls #13,d0
    asr.l #1,d0
    tst.w d5
    beq.s .avance
    bsr SondeBord
.avance
    add.w d0,Angle
    ; La rafale ne porte que ce qui vole.
    tst.w Sol
    bne.s .abri
    move.w Vent,d0
    add.w d0,Angle
.abri
    tst.w Amorti
    beq.s .bord
    subq.w #1,Amorti
.bord
    ; Haut seul traverse. Une diagonale saute même devant une porte.
    ; Huit pas de mémoire avant la réception, six de grâce au bord.
    tst.w Sol
    beq.s .enAir
    move.w #6,Grace
    ; Feu tenu : haut commande le marteau, l'écu ou la clé.
    move.w Garde,d0
    or.w Charge,d0
    bne.s .retenu
    btst #7,d6
    beq.s .pret
.retenu
    clr.w Demande
    bra .vol
.pret
    btst #0,d7
    beq.s .demande
    move.w Direction,d0
    and.w #$4e,d0
    bne.s .demande
    bsr CherchePorte
    tst.w d0
    beq.s .demande
    bsr OuvreSerrure
    tst.w d0
    bne EntrePorte
    bra.s .vol
.enAir
    ; Haut + feu lance la clé ou frappe, même juste avant la réception.
    btst #7,d6
    bne.s .retenu
    tst.w Grace
    beq.s .demande
    subq.w #1,Grace
.demande
    move.w d7,d0
    and.w #$41,d0
    beq.s .retient
    move.w #9,Demande
.retient
    tst.w Demande
    beq.s .vol
    subq.w #1,Demande
    tst.w Grace
    beq.s .vol
    clr.w Demande
    clr.w Grace
    move.w #54,Chute
    clr.w Sol
    move.w #430,d0
    bsr Note
.vol
    subq.w #3,Chute
    cmp.w #-120,Chute
    bge.s .pese
    move.w #-120,Chute
.pese
    move.w Cote,d5
    move.w Chute,d0
    add.w d0,Cote
    clr.w Sol
    clr.w SurLift
    tst.w d0
    bpl Suivi
    bsr PoseLift
    bne.s .touche
    ; Une seule dalle peut être franchie par pas. On la traverse en montant.
    moveq #0,d4
    move.w d5,d4
    divu #Marche*16,d4
    move.w d4,d3
    mulu #Marche*16,d3
    cmp.w Cote,d3
    blt .tombe
    move.w Angle,d0
    sub.w #417,d0
    bsr Dalle
    bne.s .touche
    move.w Angle,d0
    add.w #417,d0
    bsr Dalle
    beq .tombe
.touche
    move.l a0,Support
    cmp.w #-6,Chute
    bgt.s .doux
    move.w #8,Amorti
.doux
    clr.w Chute
    move.w d3,Cote
    move.w d3,Appui0
    st Sol
    cmp.w #25*384,d3
    bne.s .ordinaire
    cmp.w #25*384,SauveCote
    bne Balcon
.ordinaire
    tst.w SurLift
    bne Suivi
    cmp.w #2,4(a0)
    bne Suivi
    bsr Fragilise
    bra Suivi
.tombe
    ; Plus de trois étages sous le dernier appui : la corde ramène Bram
    ; à la dernière porte.
    move.w Appui0,d0
    sub.w Cote,d0
    cmp.w #3*Marche*16+8,d0
    ble Suivi
Rappelle
    addq.w #1,Chutes
    bsr RendCle
    clr.l Support
    clr.w ReposTour
    clr.w Choc
    clr.w Course
    clr.w DoublePas
    clr.w DelaiCombo
    clr.w ReversBref
    clr.w EcuPrecis
    clr.w Geste
    clr.w Charge
    clr.w Garde
    clr.w Demande
    clr.w SurLift
    clr.w FeuRetenu
    move.w SauveAngle,Angle
    move.w SauveCote,Cote
    move.w SauveCote,Appui0
    clr.w Chute
    clr.w Elan
    st Sol
    move.w #50,Rappel
    move.w #1400,d0
    bsr Note
; La caméra ne suit que les appuis, sauf si Bram sort du cadre.
Suivi
    move.w Appui0,d0
    cmp.w Cote,d0
    ble.s .cible
    move.w Cote,d0
.cible
    asr.w #4,d0
    sub.w #44,d0
    bpl.s .bas
    moveq #0,d0
.bas
    cmp.w #CameraMax,d0
    ble.s .haut
    move.w #CameraMax,d0
.haut
    lsl.w #4,d0
    sub.w CameraFine,d0
    move.w d0,d1
    bpl.s .part
    add.w #15,d0
.part
    asr.w #4,d0
    add.w d0,CameraFine
    ; Bram ne sort jamais du cadre par le haut, même après un rappel.
    move.w Cote,d0
    sub.w #104*16,d0
    cmp.w CameraFine,d0
    ble.s .cadre
    move.w d0,CameraFine
.cadre
    move.w CameraFine,d0
    lsr.w #4,d0
    cmp.w #CameraMax,d0
    ble.s .note
    move.w #CameraMax,d0
.note
    move.w d0,Camera
    rts

; Bas tenu. Le plateau et les tronçons commencent par les mêmes deux
; mots. Vérifier les deux pieds dans le repère circulaire du dernier
; appui, sans jamais forcer le contact si la dalle vient de céder.
SondeBord
    move.l Support,d1
    beq.s .fin
    move.l d1,a0
    move.w Angle,d1
    add.w d0,d1
    sub.w #417,d1
    move.w d1,d2
    lsr.w #7,d1
    sub.w (a0),d1
    and.w #511,d1
    cmp.w 2(a0),d1
    blo.s .fin
    add.w #834,d2
    lsr.w #7,d2
    sub.w (a0),d2
    and.w #511,d2
    cmp.w 2(a0),d2
    blo.s .fin
    clr.w Elan
    moveq #0,d0
.fin
    rts

; D0 = angle, D4 = étage. A0 = tronçon porteur, Z si vide. Détruit D0-D2.
Dalle
    lsr.w #7,d0
    move.w d4,d1
    lsl.w #5,d1
    lea Plan,a0
    adda.w d1,a0
    moveq #3,d2
.un
    move.w d0,d1
    sub.w (a0),d1
    and.w #511,d1
    cmp.w 2(a0),d1
    bhs.s .suite
    move.w 4(a0),d1
    beq.s .suite
    ; Braise et quartz ne portent que chacun leur tour.
    bsr Solide
    bne.s .fin
.suite
    addq.l #8,a0
    dbra d2,.un
    moveq #0,d1
.fin
    rts

; D1 = genre. Z si la dalle est effacée. Conserve D1.
Solide
    cmp.w #5,d1
    blt.s .oui
    cmp.w #6,d1
    bgt.s .oui
    sub.w #5,d1
    cmp.w Couleur,d1
    beq.s .rend
    moveq #0,d1
    rts
.rend
    addq.w #5,d1
.oui
    tst.w d1
    rts

; A0 = tronçon fragile intact. Il tremble 40 pas, manque 150 pas.
Fragilise
    move.w #3,4(a0)
    move.w #190,6(a0)
    move.w #900,d0
    bra Note
Eboulements
    ; Seules les dalles fragiles ont un délai : tour.rb en donne la liste.
    lea Fragiles(pc),a1
    moveq #NbFragiles-1,d0
.un
    move.w (a1)+,d1
    lea Plan,a0
    adda.w d1,a0
    tst.w 6(a0)
    beq.s .suite
    subq.w #1,6(a0)
    beq.s .revient
    cmp.w #150,6(a0)
    bne.s .suite
    clr.w 4(a0)
.suite
    dbra d0,.un
    rts
.revient
    move.w #2,4(a0)
    bra.s .suite
Fragiles incbin "out/fragiles.bin"

; D0 = genre du seuil sous les pieds ou 0. A0 = sa fiche.
; D2 = direction de la porte aller à cet étage, même si on l'a dépassée.
CherchePorte
    moveq #0,d2
    moveq #0,d4
    move.w Cote,d4
    divu #Marche*16,d4
    lea Portail,a0
.une
    move.w (a0),d0
    bmi.s .aucune
    cmp.w d0,d4
    bne.s .suite
    move.w Angle,d1
    lsr.w #7,d1
    sub.w 2(a0),d1
    tst.w d2
    bne.s .axe
    moveq #DitPassageD,d2
    btst #8,d1
    bne.s .axe
    moveq #DitPassageG,d2
.axe
    addq.w #8,d1
    and.w #511,d1
    cmp.w #16,d1
    bhi.s .suite
    move.w 4(a0),d0
    rts
.suite
    addq.l #6,a0
    bra.s .une
.aucune
    moveq #0,d0
    rts
EntrePorte
    cmp.w #4,d0
    beq.s .sommet
    clr.w Geste
    clr.w Garde
    clr.w Charge
    clr.w FeuRetenu
    clr.w Demande
    clr.w ReposTour
    clr.l Support
    ; Se placer dans l'axe, puis passer : douze pas pour entrer, 64 pour
    ; un demi-tour du pilier, douze pour ressortir.
    move.w 2(a0),d0
    lsl.w #7,d0
    move.w d0,Angle
    move.w #1,Porte
    clr.w Elan
    clr.w Course
    move.w #640,d0
    bra Note
.sommet
    st Etat
    move.w #142,d0
    bra Note
Traverse
    addq.w #1,Porte
    cmp.w #12,Porte
    bls.s .fin
    cmp.w #12+64,Porte
    bhi.s .sort
    add.w #512,Angle
    rts
.sort
    cmp.w #12+64+12,Porte
    blo.s .fin
    ; Attendre seulement le niveau des dalles, jamais la fin de la neige.
    move.w #12+64+12,Porte
    bsr PalierNeige
    bhs.s .fin
    clr.w Porte
    move.w Angle,SauveAngle
    move.w Cote,SauveCote
    bsr NoteSeuil
.fin
    rts

Entrees
    NgLisManche Manche,Appui
    and.w #$8f,d6
Lit macro
    tst.b Touches+\1
    beq.s .non\@
    bset #\2,d6
.non\@
    endm
    Lit $48,0
    Lit $50,1
    Lit $4b,2
    Lit $4d,3
    ; I J K L, le pavé de feu et la garde communs aux Valbrume.
    Lit $17,0
    Lit $25,1
    Lit $24,2
    Lit $26,3
    Lit $2a,4
    Lit $36,4
    Lit $39,6
    Lit $1d,7
    Lit $10,7
    Lit $11,7
    Lit $1e,7
    Lit $1f,7
    Lit $2c,7
    Lit $2d,7
    move.w Direction,d0
    not.w d0
    and.w d6,d0
    move.w d0,Front
    move.w d6,Direction
    rts

Note
    move.w d0,Periode
    move.w #12,TempsSon
    rts
Son
    lea $ffff8800.w,a0
    move.w TempsSon,d0
    beq.s .muet
    st BruitA
    subq.w #1,TempsSon
    move.w Periode,d1
    clr.b (a0)
    move.b d1,2(a0)
    lsr.w #8,d1
    move.b #1,(a0)
    move.b d1,2(a0)
    move.b #8,(a0)
    move.b d0,2(a0)
    rts
.muet
    tst.w Etat
    bne.s .fin
    clr.b BruitA
.fin
    rts

Dessine
    bsr Decor
    bsr Portes
    bsr Couronnes
    bsr Objets
    bsr Apparition
    bsr Flocons
    ; Une dalle devant Bram n'existe pas : il est toujours au premier plan.
    move.w Porte,d0
    beq.s .bram
    cmp.w #12,d0
    bls.s .dos
    cmp.w #12+64,d0
    bls.s .cache
.dos
    ; De dos, les deux mains à la même hauteur.
    move.w #228,d0
    bra.s .trace
.bram
    btst #1,Rappel+1
    bne.s .cache
    btst #2,Protection+1
    bne.s .cache
    bsr Anime
.trace
    move.w Cote,d2
    asr.w #4,d2
    sub.w Camera,d2
    neg.w d2
    add.w #Base+Dessus,d2
    cmp.w #Haut+Lignes_,d2
    bgt.s .cache
    ; BramFixe ne découpe pas : jamais au-dessus du champ.
    cmp.w #Haut+44,d2
    blt.s .cache
    bsr BramFixe
    bsr CleEnMain
.cache
    bsr JaugeTour
    bra Textes

; Mêmes poses que dans les salles : repos, marche, course, saut, réception.
Anime
    move.w Geste,d0
    beq.s .libre
    move.w TempsGeste,d1
    lsr.w #1,d1
    add.w d1,d0
    rts
.libre
    tst.w Garde
    bne .ecu
    tst.w Charge
    bne .charge
    tst.w Sol
    bne.s .sol
    move.w #54,d0
    sub.w Chute,d0
    bpl.s .monte
    moveq #0,d0
.monte
    lsr.w #3,d0
    cmp.w #11,d0
    bls.s .arc
    moveq #11,d0
.arc
    add.w #560,d0
    rts
.sol
    btst #1,Direction+1
    beq.s .reception
    tst.l CleTenue
    bne.s .reception
    moveq #88,d0
    tst.w Elan
    beq.s .finBas
    move.w MarchePas,d0
    lsr.w #2,d0
    and.w #7,d0
    add.w #280,d0
.finBas
    rts
.reception
    move.w Amorti,d0
    beq.s .foulee
    tst.w Elan
    bne.s .foulee
    neg.w d0
    addq.w #8,d0
    lsr.w #1,d0
    add.w #572,d0
    rts
.foulee
    move.w MarchePas,d0
    tst.w Elan
    beq.s .repos
    lsr.w #1,d0
    and.w #31,d0
    moveq #16,d1
    tst.w Course
    beq.s .marche
    moveq #32,d1
.marche
    lsr.w #1,d0
    bcc.s .pair
    add.w #224,d1
.pair
    add.w d1,d0
    rts
.repos
    move.w Temps,d0
    lsr.w #4,d0
    and.w #7,d0
    add.w #528,d0
    rts
; La masse se lève au-dessus de l'épaule, puis tremble une fois armée.
.charge
    move.w Charge,d1
    move.w #528,d0
    cmp.w #5,d1
    bls.s .arme
    move.w #338,d0
    cmp.w #9,d1
    blo.s .arme
    addq.w #1,d0
    cmp.w #13,d1
    blo.s .arme
    addq.w #1,d0
    cmp.w #17,d1
    blo.s .arme
    cmp.w #32,d1
    blo.s .leve
    cmp.w #48,d1
    blo.s .arme
.leve
    addq.w #1,d0
.arme
    rts
; L'écu : au pas, au repos, puis haut ou bas selon le manche.
.ecu
    tst.w Elan
    beq.s .fixe
    move.w MarchePas,d0
    lsr.w #2,d0
    and.w #7,d0
    move.w Elan,d1
    tst.w Regard
    beq.s .sens
    neg.w d1
.sens
    tst.w d1
    bpl.s .avance
    eor.w #7,d0
.avance
    add.w #352,d0
    rts
.fixe
    move.w #451,d0
    btst #1,Direction+1
    bne.s .arme
    moveq #108,d0
    btst #0,Direction+1
    bne.s .arme
    moveq #100,d0
    rts

; Les 48 pixels de chaque bord ne bougent qu'avec la paroi. Par page,
; retenir la source, la fin de la pile et au plus 24 groupes de flocons.
; Les dalles et les objets restent dans les 224 pixels du milieu.
TailleParoi equ 8+24*12
Decor
    move.w #CameraMax,d0
    sub.w Camera,d0
    mulu #HautPuits-Lignes_,d0
    divu #CameraMax,d0
    mulu #80,d0
    lea Puits,a1
    adda.l d0,a1
    move.l Dos,a0
    lea Parois,a6
    cmpa.l Face,a0
    blo.s .page
    lea TailleParoi(a6),a6
.page
    move.l a6,Paroi
    ; Dépiler en sens inverse si deux flocons se sont superposés.
    cmpa.l (a6),a1
    bne.s .neuve
    move.l 4(a6),a3
    lea 8(a6),a2
.efface
    cmpa.l a2,a3
    bls.s .suite
    move.l -(a3),d1
    move.l -(a3),d0
    move.l -(a3),a5
    move.l d0,(a5)+
    move.l d1,(a5)
    bra.s .efface
.neuve
    move.l a1,(a6)
    suba.l a6,a6
.suite
    lea Haut*160(a0),a0
    ; Ligne de pierre en haut du champ : l'altitude croît vers le haut.
    move.w #Base-Haut+1,d0
    add.w Camera,d0
    neg.w d0
    ext.l d0
    divs #2*Marche,d0
    swap d0
    tst.w d0
    bpl.s .phase
    add.w #2*Marche,d0
.phase
    move.w Angle,d1
    lsr.w #7,d1
    and.w #63,d1
    mulu #2*Marche*80,d1
    lea Pilier,a4
    adda.l d1,a4
    move.l a4,DebutPierre
    move.w #2*Marche,d7
    sub.w d0,d7
    mulu #80,d0
    adda.w d0,a4
    move.w #Lignes_,ResteLignes
.bande
    cmp.w ResteLignes,d7
    bls.s .tranche
    move.w ResteLignes,d7
.tranche
    sub.w d7,ResteLignes
    subq.w #1,d7
    move.l a6,d0
    beq.s .entiere
    ; Les deux bandes de 32 pixels se touchent dans la source.
.milieu
    movem.l 24(a1),d0-d6/a2
    movem.l d0-d3,24(a0)
    movem.l d4-d6/a2,120(a0)
    movem.l (a4)+,d0-d6/a2-a3/a5
    movem.l d0-d6/a2-a3/a5,40(a0)
    movem.l (a4)+,d0-d6/a2-a3/a5
    movem.l d0-d6/a2-a3/a5,80(a0)
    lea 80(a1),a1
    lea 160(a0),a0
    dbra d7,.milieu
    bra .finBande
.entiere
    ; Quarante-huit lignes déroulées : entrer au bon endroit.
    neg.w d7
    add.w #2*Marche-1,d7
    mulu #42,d7
    jmp .lignes(pc,d7.w)
.lignes
    rept 2*Marche
    movem.l (a1)+,d0-d6/a2-a3/a5
    movem.l d0-d6/a2-a3/a5,(a0)
    movem.l (a4)+,d0-d6/a2-a3/a5
    movem.l d0-d6/a2-a3/a5,40(a0)
    movem.l (a4)+,d0-d6/a2-a3/a5
    movem.l d0-d6/a2-a3/a5,80(a0)
    movem.l (a1)+,d0-d6/a2-a3/a5
    movem.l d0-d6/a2-a3/a5,120(a0)
    lea 160(a0),a0
    endr
.finBande
    move.l DebutPierre,a4
    move.w #2*Marche,d7
    tst.w ResteLignes
    bne .bande
    rts

; Rectangle entre X0 (compris) et X1 (exclu), relatifs à x = 48, Y0 à
; Y0+HautBloc. Source = première ligne sur 112 octets, PasSource = 112
; pour une couronne, 0 pour un aplat. Découpe verticale sur le champ.
; Conserve D6-D7/A5-A6.
Bloc
    movem.l d6-d7/a5-a6,-(sp)
    move.w X0,d0
    move.w X1,d1
    cmp.w d0,d1
    ble .fin
    move.w Y0,d2
    move.w HautBloc,d3
    move.l Source,a1
    move.w #Haut,d4
    sub.w d2,d4
    ble.s .bas
    sub.w d4,d3
    ble .fin
    mulu PasSource,d4
    adda.w d4,a1
    move.w #Haut,d2
.bas
    move.w #Haut+Lignes_,d4
    sub.w d2,d4
    ble .fin
    cmp.w d4,d3
    ble.s .place
    move.w d4,d3
.place
    subq.w #1,d3
    move.l Dos,a0
    mulu #160,d2
    adda.l d2,a0
    lea 24(a0),a0           ; x = 48
    ; Masques des deux bords.
    move.w d0,d2
    and.w #15,d2
    moveq #-1,d4
    lsr.w d2,d4
    subq.w #1,d1
    move.w d1,d2
    and.w #15,d2
    move.w #$8000,d5
    asr.w d2,d5
    lsr.w #4,d0
    lsr.w #4,d1
    sub.w d0,d1             ; groupes moins un
    lsl.w #3,d0
    adda.w d0,a0
    adda.w d0,a1
    move.w PasSource,d7
    move.w d4,d6
.groupe
    tst.w d1
    bne.s .masque
    and.w d5,d6
.masque
    move.w d3,d2
    tst.w d7
    beq .ombre
    cmp.w #-1,d6
    bne .bord
    ; Tous les groupes pleins d'un coup, ligne par ligne. Le dernier garde
    ; son masque, sauf s'il est seul.
    move.w d1,d0
    bne.s .pleins
    moveq #1,d0
.pleins
    sub.w d0,d1
    lsl.w #3,d0
    move.l a0,a2
    move.l a1,a3
    adda.w d0,a0
    adda.w d0,a1
    moveq #112,d4
    sub.w d0,d4
    move.w d4,a5            ; reste d'une ligne de la couronne
    add.w #48,d4
    move.w d4,a6            ; et d'une ligne d'écran
    moveq #56,d4
    lsr.w #1,d0
    sub.w d0,d4
.rang
    jmp .copie(pc,d4.w)
.copie
    rept 28
    move.l (a3)+,(a2)+
    endr
    adda.l a5,a3
    adda.l a6,a2
    dbra d2,.rang
    moveq #-1,d6
    tst.w d1
    bpl .groupe
    bra .fin
; Tranche ou dos d'une dalle : encre 8, puis une arête à l'encre 10 et le
; dessus à l'encre 3.
.ombre
    move.l a0,a2
    move.w d6,d4
    swap d4
    move.w d6,d4
    move.l d4,d0
    not.l d0
.noircit
    and.l d0,(a2)+
    and.w d0,(a2)+
    or.w d6,(a2)
    lea 154(a2),a2
    dbra d2,.noircit
    cmp.w #Haut,Y0
    blt.s .suite
    tst.w d3
    beq.s .suite
    or.w d6,2(a0)
    or.l d4,160(a0)
    and.l d0,164(a0)
    bra .suite
.bord
    move.l a0,a2
    move.l a1,a3
    move.w d6,d0
    swap d6
    move.w d0,d6            ; D6.L = masque des pixels à écrire
    move.w d7,a5
    subq.l #8,a5
.trait
    rept 2
    move.l (a3)+,d0
    move.l (a2),d4
    eor.l d4,d0
    and.l d6,d0
    eor.l d4,d0
    move.l d0,(a2)+
    endr
    adda.l a5,a3
    lea 152(a2),a2
    dbra d2,.trait
.suite
    moveq #-1,d6
    addq.l #8,a0
    addq.l #8,a1
    dbra d1,.groupe
.fin
    movem.l (sp)+,d6-d7/a5-a6
    rts

; D1 = crans relatifs, A0 = table. Rend X relatif à x = 48.
Abscisse
    and.w #511,d1
    add.w d1,d1
    move.w (a0,d1.w),d1
    add.w #112,d1
    rts

; Portes taillées dans le fût. Chaque angle a cinq lignes types prêtes :
; un groupe de départ puis trois groupes {masque, quatre plans}. Une ligne
; type se répète sur plusieurs lignes, donc aucun dessin complet en banque.
Portes
    lea Portail,a5
.une
    move.w (a5)+,d0
    bmi .fin
    mulu #Marche,d0
    sub.w Camera,d0
    neg.w d0
    add.w #Base-HautPorte,d0
    move.w d0,d6            ; première ligne
    move.w (a5)+,d4
    move.w (a5)+,d5
    cmp.w #Haut+Lignes_,d6
    bge.s .une
    cmp.w #Haut-HautPorte,d6
    ble.s .une
    move.w Angle,d0
    lsr.w #7,d0
    sub.w d0,d4
    add.w #ArcPorte,d4
    and.w #511,d4
    cmp.w #2*ArcPorte,d4
    bhi.s .une
    mulu #5*32,d4
    lea Embrasures,a3
    adda.l d4,a3
    btst #0,d5              ; 3 et 5 passages, 4 et 6 vers le jour
    bne.s .lignes
    add.l #(2*ArcPorte+1)*5*32,a3
.lignes
    lea Repetitions(pc),a4
.bande
    move.w (a4)+,d7
    beq.s .une
    ; Découper en haut puis en bas.
    move.w d6,d0
    add.w d7,d6
    move.w #Haut,d1
    sub.w d0,d1
    ble.s .bas
    sub.w d1,d7
    ble.s .autre
    move.w #Haut,d0
.bas
    move.w #Haut+Lignes_,d1
    sub.w d0,d1
    ble.s .autre
    cmp.w d1,d7
    ble.s .place
    move.w d1,d7
.place
    subq.w #1,d7
    mulu #160,d0
    move.l Dos,a0
    adda.l d0,a0
    move.l a3,a1
    adda.w (a1)+,a0
    moveq #2,d5
.groupe
    move.w (a1)+,d0
    move.l (a1)+,d1
    move.l (a1)+,d2
    cmp.w #-1,d0
    beq.s .vide
    move.l a0,a2
    move.w d7,d3
    tst.w d0
    bne.s .bord
.plein
    move.l d1,(a2)
    move.l d2,4(a2)
    lea 160(a2),a2
    dbra d3,.plein
    bra.s .vide
.bord
    move.w d0,d4
    swap d0
    move.w d4,d0
.trait
    move.l (a2),d4
    and.l d0,d4
    or.l d1,d4
    move.l d4,(a2)+
    move.l (a2),d4
    and.l d0,d4
    or.l d2,d4
    move.l d4,(a2)
    lea 156(a2),a2
    dbra d3,.trait
.vide
    addq.l #8,a0
    dbra d5,.groupe
.autre
    lea 32(a3),a3
    bra .bande
.fin
    rts
; Couronnement, cintre, linteau, montants, seuil.
Repetitions dc.w 2,3,2,33,2,0
HautPorte equ 42

; Chaque étage visible : ce qui dépasse derrière le fût, puis les faces
; avant. Un étage a quatre tronçons au plus : {début, longueur} en crans,
; genre (0 vide, 1 bronze, 2 fragile, 3 tremblante, 4 neige), délai.
Couronnes
    move.w Angle,d0
    lsr.w #7,d0
    move.w d0,Cran
    moveq #0,d7
    move.w Camera,d7
    divu #Marche,d7
    and.l #$ffff,d7
    lea Plan,a5
    move.w d7,d0
    lsl.w #5,d0
    adda.w d0,a5
    moveq #7,d6
.etage
    cmp.w #Etages,d7
    bhs .fin
    move.w d7,d2
    mulu #Marche,d2
    sub.w Camera,d2
    neg.w d2
    add.w #Base,d2
    cmp.w #Haut-Epaisseur,d2
    ble .fin
    bsr Rangee
    lea 32(a5),a5
    addq.w #1,d7
    dbra d6,.etage
.fin
    bra Plateaux

; Une rangée de quatre tronçons A5 à la ligne D2. Conserve D6-D7/A5.
Rangee
    move.w d2,LigneEtage
    move.w #Epaisseur,HautBloc
    cmp.w #512,2(a5)
    beq .anneau
    moveq #3,d5             ; faces arrière d'abord
    move.l a5,a4
.arriere
    ; Les tronçons vides ferment la rangée.
    tst.w 2(a4)
    beq.s .devant
    move.w 4(a4),d1
    bsr Solide
    beq.s .suite
    move.w (a4),d3
    sub.w Cran,d3
    and.w #511,d3           ; 0 à 511
    move.w d3,d4
    add.w 2(a4),d4
    ; Le dos occupe les crans 128 à 384. N'en dépassent que les 53 premiers
    ; et les 53 derniers.
    cmp.w #181,d3
    bge.s .gauche
    cmp.w #128,d4
    ble.s .gauche
    bsr DosDroit
.gauche
    cmp.w #384,d3
    bge.s .suite
    cmp.w #331,d4
    ble.s .suite
    bsr DosGauche
.suite
    addq.l #8,a4
    dbra d5,.arriere
.devant
    moveq #3,d5
    move.l a5,a4
.avant
    tst.w 2(a4)
    beq .autre
    move.w 4(a4),d0
    beq.s .rien
    move.w (a4),d3
    sub.w Cran,d3
    and.w #511,d3
    cmp.w #256,d3
    blt.s .signe
    sub.w #512,d3
.signe
    move.w d3,d4
    add.w 2(a4),d4
    cmp.w #128,d3
    bge.s .rien
    cmp.w #-128,d4
    ble.s .rien
    movem.w d5-d7,-(sp)
    bsr Face1
    movem.w (sp)+,d5-d7
.rien
    addq.l #8,a4
    dbra d5,.avant
.autre
    rts
; Anneau complet : une seule face, rien ne dépasse derrière.
.anneau
    movem.w d6-d7,-(sp)
    moveq #1,d0
    move.w #-128,d3
    move.w #128,d4
    bsr Face1
    movem.w (sp)+,d6-d7
    bra.s .autre

; Tronçon avant de genre D0 entre les crans relatifs D3 et D4.
Face1
    clr.w Fente
    move.w LigneEtage,Y0
    move.w d0,d1
    bsr Solide
    seq Efface
    cmp.w #3,d0
    bne.s .calme
    move.w Temps,d1
    lsr.w #1,d1
    and.w #1,d1
    add.w d1,Y0
    move.w 6(a4),Fente
    moveq #2,d0
.calme
    ; Banques : bronze, fragile, neige, braise, quartz, monte-charge.
    subq.w #1,d0
    cmp.w #2,d0
    blo.s .banque
    subq.w #1,d0
.banque
    mulu #16*Epaisseur*112,d0
    add.l #Dalles,d0
    move.w Cran,d1
    and.w #15,d1
    mulu #Epaisseur*112,d1
    add.l d1,d0
    move.l d0,Source
    move.w #112,PasSource
    cmp.w #-128,d3
    bge.s .gauche
    move.w #-128,d3
.gauche
    cmp.w #128,d4
    ble.s .droite
    move.w #128,d4
.droite
    lea SinusNez,a0
    move.w d3,d1
    bsr Abscisse
    move.w d1,X0
    move.w d4,d1
    bsr Abscisse
    move.w d1,X1
    tst.w Efface
    bne .contour
    movem.w d3-d4,-(sp)
    bsr Bloc
    tst.w Fente
    beq.s .intacte
    bsr Fissure
.intacte
    movem.w (sp)+,d3-d4
    ; Tranche tournée vers le centre : elle donne l'épaisseur. Un seul
    ; côté peut se voir, elle ne recouvre jamais la face.
    clr.w PasSource
    move.w #Epaisseur-2,HautBloc
    tst.w d3
    ble.s .versDroite
    move.w X0,X1
    lea SinusFut,a0
    move.w d3,d1
    bsr Abscisse
    move.w d1,X0
    bra.s .tranche
.versDroite
    tst.w d4
    bpl.s .pleine
    move.w X1,X0
    lea SinusFut,a0
    move.w d4,d1
    bsr Abscisse
    move.w d1,X1
.tranche
    bsr Bloc
.pleine
    move.w #Epaisseur,HautBloc
    rts
; Une dalle effacée ne garde que ses deux arêtes.
.contour
    move.w #1,HautBloc
    bsr Bloc
    addq.w #8,Y0
    bsr Bloc
    bra.s .pleine

; Morceaux du dos, de part et d'autre du fût. L'abscisse y décroît quand
; l'angle croît. Conservent D3-D7.
DosDroit
    lea SinusNez,a0
    move.w d4,d1
    cmp.w #181,d1
    ble.s .fin1
    move.w #181,d1
.fin1
    bsr Abscisse
    cmp.w #192,d1
    bge.s .bord
    move.w #192,d1
.bord
    move.w d1,X0
    move.w d3,d1
    cmp.w #128,d1
    bge.s .debut
    move.w #128,d1
.debut
    bsr Abscisse
    move.w d1,X1
    bra.s BlocDos
DosGauche
    lea SinusNez,a0
    move.w d4,d1
    cmp.w #384,d1
    ble.s .fin1
    move.w #384,d1
.fin1
    bsr Abscisse
    move.w d1,X0
    move.w d3,d1
    cmp.w #331,d1
    bge.s .debut
    move.w #331,d1
.debut
    bsr Abscisse
    cmp.w #32,d1
    ble.s .bord
    move.w #32,d1
.bord
    move.w d1,X1
BlocDos
    ; Dans l'ombre du puits, un aplat éclairé sur le dessus suffit. Une
    ; face gravée y coûterait deux fois plus, là où l'image est la plus chère.
    move.w LigneEtage,Y0
    clr.w PasSource
    movem.w d3-d7,-(sp)
    bsr Bloc
    movem.w (sp)+,d3-d7
    rts

; Bram au centre exact du champ, donc toujours sur les mêmes groupes et
; sans décalage. D0 = pose, D2 = ligne des semelles. Les motifs retournés
; sont préparés au départ. Un motif plein est écrit sans relire la page.
BramFixe
    move.w d0,Pose
    lea Images,a2
    add.w d0,d0
    moveq #0,d1
    move.w (a2,d0.w),d1
    lea 576*2(a2),a2
    adda.l d1,a2
    sub.w #44,d2
    add.w (a2)+,d2
    move.w (a2)+,d7
    mulu #160,d2
    move.l Dos,a6
    adda.l d2,a6
    lea 64(a6),a6           ; x = 128
    lea Lignes,a5
    lea Motifs,a1
    lea Masques-MotifsPleins,a4
    lea Avant(pc),a0
    tst.w Regard
    beq.s .sens
    lea MotifsG,a1
    lea MasquesG-MotifsPleins,a4
    lea Envers(pc),a0
.sens
    move.l a0,SensBram
.ligne
    moveq #0,d0
    move.w (a2)+,d0
    add.l d0,d0
    lea (a5,d0.l),a3
    ; Longueur moins un et marge, dans les bits hauts des trois premiers mots.
    move.w 4(a3),d0
    lsr.w #2,d0
    and.w #$3000,d0
    move.w 2(a3),d1
    and.w #$c000,d1
    lsr.w #4,d1
    or.w d1,d0
    move.w (a3),d1
    lsr.w #6,d1
    and.w #$300,d1
    or.w d1,d0
    lsr.w #8,d0
    moveq #7,d6
    and.w d0,d6
    lsr.w #3,d0
    lsl.w #2,d0
    move.l SensBram,a0
    move.w 2(a0,d0.w),d4    ; saut jusqu'au motif suivant
    move.w (a0,d0.w),d0
    lea (a6,d0.w),a0
    tst.w Regard
    bne.s .gauche
.bloc
    moveq #0,d0
    move.w (a3)+,d0
    and.w #$3fff,d0
    cmp.w #MotifsPleins,d0
    bhs.s .contour
    lsl.l #2,d0
    move.l (a1,d0.l),d3
    movep.l d3,0(a0)
    adda.w d4,a0
    eor.w #6,d4             ; un puis sept octets
    dbra d6,.bloc
    bra.s .suivante
.contour
    moveq #0,d1
    move.b (a4,d0.w),d1
    cmp.b #-1,d1
    beq.s .passe
    lsl.l #2,d0
    move.l (a1,d0.l),d3
    movep.l 0(a0),d2
    lsl.w #2,d1
    and.l Etendus(pc,d1.w),d2
    or.l d3,d2
    movep.l d2,0(a0)
.passe
    adda.w d4,a0
    eor.w #6,d4
    dbra d6,.bloc
.suivante
    lea 160(a6),a6
    dbra d7,.ligne
    rts
.gauche
    moveq #0,d0
    move.w (a3)+,d0
    and.w #$3fff,d0
    cmp.w #MotifsPleins,d0
    bhs.s .contourG
    lsl.l #2,d0
    move.l (a1,d0.l),d3
    movep.l d3,0(a0)
    suba.w d4,a0
    eor.w #6,d4
    dbra d6,.gauche
    bra.s .suivante
.contourG
    moveq #0,d1
    move.b (a4,d0.w),d1
    cmp.b #-1,d1
    beq.s .passeG
    lsl.l #2,d0
    move.l (a1,d0.l),d3
    movep.l 0(a0),d2
    lsl.w #2,d1
    and.l Etendus(pc,d1.w),d2
    or.l d3,d2
    movep.l d2,0(a0)
.passeG
    suba.w d4,a0
    eor.w #6,d4
    dbra d6,.gauche
    bra.s .suivante
; Un octet de masque sur les quatre plans.
Etendus
octet set 0
    rept 256
    dc.b octet,octet,octet,octet
octet set octet+1
    endr
; Adresse du premier motif selon la marge, puis premier saut.
Avant  dc.w 0,1,1,7,8,1,9,7,16,1,17,7,24,1,25,7
Envers dc.w 25,1,24,7,17,1,16,7,9,1,8,7,1,1,0,7

; Les motifs et les masques vus dans l’autre sens, après chaque projection.
PrepareEnvers
    lea Motifs,a0
    lea MotifsG,a1
    lea Miroir,a2
    move.l #FinMotifs-Motifs,d1
    bsr.s .retourne
    lea Masques,a0
    lea MasquesG,a1
    move.l #FinMasques-Masques,d1
.retourne
    moveq #0,d0
.octet
    move.b (a0)+,d0
    move.b (a2,d0.w),(a1)+
    subq.l #1,d1
    bne.s .octet
    rts

Averse dc.w 3,5,7,15,23        ; braises puis flocons, moins un
; Sauver seulement les groupes hors du milieu, avant de les modifier.
Flocons
    move.l Paroi,a2
    lea 8(a2),a3
    lea Graines(pc),a1
    move.w Temps,d6
    move.w Camera,d5
    move.w Niveau,d0
    add.w d0,d0
    move.w Averse-2(pc,d0.w),d7
.un
    move.w (a1)+,d0
    move.w (a1)+,d1
    add.w Souffle,d0
    and.w #511,d0
    cmp.w #304,d0
    bhs .suite
    move.w d6,d2
    cmp.w #2,Niveau
    bhi.s .place
    ; Une braise monte en oscillant.
    neg.w d2
    lsr.w #1,d2
    and.w #$7f,d2
.place
    add.w d2,d1
    add.w d5,d1
    and.w #$ff,d1
    cmp.w #Lignes_,d1
    bhs .suite
    move.w d6,d2
    lsr.w #2,d2
    add.w d1,d2
    and.w #15,d2
    add.w d2,d0
    add.w #Haut,d1
    mulu #160,d1
    move.l Dos,a0
    adda.l d1,a0
    move.w d0,d2
    lsr.w #4,d2
    lsl.w #3,d2
    adda.w d2,a0
    sub.w #24,d2
    cmp.w #112,d2
    blo.s .trace
    move.l a0,(a3)+
    move.l (a0),(a3)+
    move.l 4(a0),(a3)+
.trace
    and.w #15,d0
    move.w #$8000,d1
    lsr.w d0,d1
    cmp.w #2,Niveau
    bhi.s .blanc
    ; Encre 15, les quatre plans.
    or.w d1,(a0)+
    or.w d1,(a0)+
    or.w d1,(a0)+
    or.w d1,(a0)
    bra.s .suite
.blanc
    or.w d1,(a0)+
    or.w d1,(a0)+
    or.w d1,(a0)+
    not.w d1
    and.w d1,(a0)
.suite
    dbra d7,.un
    move.l a3,4(a2)
    rts
Graines
gx set 5
gy set 11
    rept 24
    dc.w gx,gy
gx set (gx+197)-((gx+197)/512)*512
gy set (gy+67)-((gy+67)/251)*251
    endr

; Titre et consigne, une fois sur chaque page.
Bandeau
    move.w #-1,Temoin
    move.w #-1,Annonce
    moveq #1,d7
.page
    move.l Dos,a0
    move.w #Haut*40-1,d0
.vide
    clr.l (a0)+
    dbra d0,.vide
    move.l Dos,a0
    lea 14*160(a0),a0
    moveq #19,d0
.filet
    move.w #-1,(a0)+        ; encre 13
    clr.w (a0)+
    move.l #$ffffffff,(a0)+
    dbra d0,.filet
    move.l Dos,a0
    lea (Haut+Lignes_)*160(a0),a0
    move.w #14*40-1,d0
.bas
    clr.l (a0)+
    dbra d0,.bas
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    dbra d7,.page
    rts
    even

; A1 = texte, A0 = groupe pair de l'écran. Or sur fond noir (encre 6).
Ecrit
    movem.l a0-a1,-(sp)
    moveq #0,d3
    moveq #63,d2
    bsr.s EcritLettres
    movem.l (sp)+,a0-a1
    moveq #4,d3
    moveq #63,d2
; Quatre lignes de D2+1 lettres au plus, à partir de la ligne D3 (0 ou 4).
; Le texte A1 finit par zéro. 250 cycles par lettre.
EcritLettres
    tst.w d3
    beq.s .haut
    lea 4*160(a0),a0
.haut
    moveq #0,d1
.lettre
    moveq #0,d0
    move.b (a1)+,d0
    beq.s .fin
    sub.w #32,d0
    lsl.w #3,d0
    lea Lettres,a2
    add.w d3,d0
    adda.w d0,a2
    lea (a0,d1.w),a3
ligne set 0
    rept 4
    move.b (a2)+,d0
    move.b d0,ligne+2(a3)
    move.b d0,ligne+4(a3)
ligne set ligne+160
    endr
    ; Les colonnes de huit pixels alternent un et sept octets.
    btst #0,d1
    beq.s .pair
    addq.w #6,d1
.pair
    addq.w #1,d1
    dbra d2,.lettre
.fin
    rts

    include "objets.i"
    include "aube.i"
    include "pilier.i"
    include "couronne.i"
    include "givre.i"
    include "reprise.i"
    include "../musique.i"
    include "../partage.i"
    include "../pause.i"

    section data
Palette incbin "out/palette.bin"
Tour    incbin "out/tour.bin"
Seuils  incbin "out/portes.bin"
Lifts0  incbin "out/lifts.bin"
Rondes0 incbin "out/rondes.bin"
Cles0   incbin "out/cles.bin"
Gemmes0 incbin "out/gemmes.bin"
Leviers incbin "out/leviers.bin"
Lutins  incbin "out/lutins.bin"
Embrasures incbin "out/embrasures.bin"
SinusNez incbin "out/sinus.bin"
SinusFut equ SinusNez+1024
Lettres incbin "out/lettres.bin"
Bandeaux incbin "out/bandeaux.bin"
Puits   incbin "out/puits.bin"
Miroir  incbin "../out/miroir.bin"
    even
; Toujours en dernier, comme dans mer.s. Voir ../colis.rb.
Images  incbin "../out/bram.bin"
Lignes  incbin "../out/lignes.bin"
Motifs  incbin "../out/motifs.bin"
FinMotifs
Masques incbin "../out/masques.bin"
FinMasques
    even

    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Vecteur ds.l 1
Masque ds.b 1
Mix ds.b 1
Ports ds.b 1
Paquet ds.b 1
Manche ds.b 1
Appui ds.b 1
Touches ds.b 128
    even
Dos ds.l 1
Face ds.l 1
Trames ds.w 1
Duree ds.w 1
    ifd BANC
BancPret ds.w 1
Couts ds.w 9
    endc
Temps ds.w 1
Direction ds.w 1
Front ds.w 1
Periode ds.w 1
TempsSon ds.w 1
; Dessin
Parois ds.b 2*TailleParoi
Paroi ds.l 1
DebutPierre ds.l 1
ResteLignes ds.w 1
Source ds.l 1
PasSource ds.w 1
X0 ds.w 1
X1 ds.w 1
Y0 ds.w 1
HautBloc ds.w 1
LigneEtage ds.w 1
Cran ds.w 1
SensBram ds.l 1
Pose ds.w 1
; Remis à zéro à chaque départ
DebutJeu
Etat ds.w 1
Angle ds.w 1
Cote ds.w 1
Chute ds.w 1
Elan ds.w 1
Sol ds.w 1
Appui0 ds.w 1
Support ds.l 1               ; dernier tronçon de Plan ou plateau de Lifts
ReposTour ds.w 1
Regard ds.w 1
Course ds.w 1
DernierPas ds.w 1
DoublePas ds.w 1
Demande ds.w 1
Grace ds.w 1
Amorti ds.w 1
MarchePas ds.w 1
Porte ds.w 1
Rappel ds.w 1
Chutes ds.w 1
Chrono ds.l 1
Geste ds.w 1
TempsGeste ds.w 1
CoupUtile ds.w 1
FeuRetenu ds.w 1
FinGeste ds.w 1
Charge ds.w 1                ; pas de marteau armé, 48 pour la pleine charge
Puissance ds.w 1
Combo ds.w 1                 ; rang du prochain coup, fois quatre
DelaiCombo ds.w 1
Garde ds.w 1
EcuPrecis ds.w 1
ReposEcu ds.w 1
ReversBref ds.w 1
RegardAvant ds.w 1           ; avant le déplacement de ce pas
VolAngle0 ds.w 1
VolAngle1 ds.w 1
VolCote0 ds.w 1
VolEtage ds.w 1
Choc ds.w 1
Protection ds.w 1
Couleur ds.w 1
SurLift ds.w 1
CleTenue ds.l 1
Butin ds.w 1
Avis ds.w 1                  ; consigne passagère et sa durée
DureeAvis ds.w 1
PhaseVent ds.w 1
SensVent ds.w 1
Vent ds.w 1
Souffle ds.w 1
Niveau ds.w 1                ; 1 à 5, enneigement de la tour
SauveAngle ds.w 1
SauveCote ds.w 1
Camera ds.w 1
CameraFine ds.w 1
FinJeu
Plan ds.b Etages*32
Portail ds.w NbSeuils*3+1
Lifts ds.w NbLifts*5
Rondes ds.w NbRondes*6
Cles ds.w NbCles*7
Gemmes ds.w NbGemmes*3
FinObjets
TailleSeuil equ 18+FinObjets-Portail
    ifgt TailleSeuil-320
    fail "Door snapshot overflow"
    endc

RangLift ds.w 16             ; un tronçon, trois places vides
Fente ds.w 1
Efface ds.w 1
Entete ds.b 40
Temoin ds.w 1
AEcrire ds.w 1
Annonce ds.w 1
AAnnoncer ds.w 1
EffaceJauge ds.w 1
AlerteTour ds.w 1
MotifsG ds.b FinMotifs-Motifs
    iflt FinMotifs-Motifs-(FinProjection-MotifsG)
    fail "Projection scratch overflow"
    endc
MasquesG ds.b FinMasques-Masques
    even
Retour ds.w 1
Pilier ds.b 64*2*Marche*80
Dalles ds.b 6*16*Epaisseur*112
Pixels ds.b 64000+255
    even
