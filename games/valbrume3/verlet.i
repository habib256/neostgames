; Points : X, Y, ancien X, ancien Y en 24.8. La vitesse est la différence
; des deux positions. N talon avant, T talon arrière, H tête, puis l'écharpe.
PN equ 0
PT equ 16
PH equ 32
PE equ 48
NbEcharpe equ 6
; A0, A1 = points de la tige. D4 = décalage. La longueur est fixe :
; intégrer les constantes au code plutôt que relire une fiche par tige.
; Même arrondi entier pour le facteur N/(d²+L²), 16384 à l'équilibre.
Ajuste macro
    move.l (a1),d0
    sub.l (a0),d0
    move.l 4(a1),d1
    sub.l 4(a0),d1
    move.w d0,d2
    muls d2,d2
    move.w d1,d3
    muls d3,d3
    add.l d3,d2
    lsr.l d4,d2
    add.l #(\1*\1)>>\2,d2
    cmp.l #65535,d2
    bls.s .borne\@
    move.l #65535,d2
.borne\@
    move.l #(\1*\1)<<(15-\2),d3
    divu d2,d3
    sub.w #16384,d3
    beq.s .juste\@
    muls d3,d0
    add.l d0,d0
    swap d0
    ext.l d0
    muls d3,d1
    add.l d1,d1
    swap d1
    ext.l d1
    sub.l d0,(a0)
    sub.l d1,4(a0)
    add.l d0,(a1)
    add.l d1,4(a1)
.juste\@
    endm

; Triangle planche-tête, dans l'ordre talons, avant-tête, arrière-tête.
; Détruit D0-D4, A0-A1. La première tige peut être déjà à sa longueur.
Contraintes
    lea Points+PT,a0
    lea PN-PT(a0),a1
    moveq #12,d4
    Ajuste 7168,12
    exg a0,a1
    lea PH-PN(a0),a1
    Ajuste 8014,12
    lea PT-PN(a0),a0
    Ajuste 8014,12
    rts

; D0.L = X en 24.8. Rend D1.L = Y du sol et D2.W = pente. Les cassures sont
; arrondies par une parabole de nœud à nœud : hauteur et pente continues.
; Conserve D0 et D4-D7. Détruit D3 et A1.
Sol
    movem.l d4-d5,-(sp)
    move.l d0,d4
    moveq #12,d1
    lsr.l d1,d4
    and.w #127,d4
    add.w d4,d4
    move.w d4,d3
    lea Pentes,a1
    move.w (a1,d4.w),d2
    move.w d0,d1
    lsr.w #4,d1
    and.w #255,d1
    sub.w #128,d1
    bmi.s .gauche
    ; Seconde moitié : la pente rejoint celle du nœud suivant.
    addq.w #2,d4
    and.w #254,d4
    move.w (a1,d4.w),d4
    sub.w d2,d4
    beq.s .droite
    muls d1,d4
    asr.l #8,d4
    move.w d4,d5
    muls d1,d5
    bra.s .courbe
.gauche
    subq.w #2,d4
    and.w #254,d4
    move.w (a1,d4.w),d4
    sub.w d2,d4
    beq.s .droite
    neg.w d1
    muls d1,d4
    asr.l #8,d4
    move.w d4,d5
    muls d1,d5
    neg.l d5
    neg.w d1
.courbe
    asr.l #8,d5
    asr.l #1,d5
    bra.s .fin
.droite
    moveq #0,d5
.fin
    add.w #128,d1
    muls d2,d1
    asr.l #8,d1
    add.l d5,d1
    add.w d4,d2
    add.w d3,d3
    lea Hauts,a1
    add.l (a1,d3.w),d1
    movem.l (sp)+,d4-d5
    rts

; Corde tendue : un point par nœud, qui ne bouge qu'en hauteur. Rappel vers
; la moyenne des voisins, poids propre, amortissement. Les bouts sont fixes.
CY equ 0
CV equ 4
Corde
    move.w CordeN,d7
    beq.s .fin
    ; Posée à l'équilibre, elle ne bouge pas avant l'arrivée de Bram.
    move.l PivotX,d0
    moveq #12,d1
    lsr.l d1,d0
    addq.l #8,d0
    cmp.l CordeX,d0
    blt.s .fin
    subq.w #2,d7
    lea CordeP+8,a0
    move.l CordeP+CY,d4
    moveq #16,d5              ; poids d'une planche
.point
    move.l (a0),d0
    move.l d4,d2
    add.l 8(a0),d2
    sub.l d0,d2
    sub.l d0,d2
    asr.l #2,d2
    move.l d0,d3
    sub.l CV(a0),d3
    move.l d0,d4
    move.l d0,CV(a0)
    add.l d3,d0
    asr.l #6,d3
    sub.l d3,d0
    add.l d2,d0
    add.l d5,d0
    move.l d0,(a0)
    addq.l #8,a0
    dbra d7,.point
.fin
    rts

; A0 = point. D6 reçoit 1 au contact. La correction suit la normale : la
; pesanteur devient ainsi une accélération dans la pente. Une corde cède
; sous le point et lui rend ensuite son élan. On n'y monte que d'en haut.
Contact
    move.l (a0),d0
    tst.w CordeN
    beq .neige
    move.l d0,d3
    moveq #12,d1
    lsr.l d1,d3
    sub.l CordeX,d3
    bmi .neige
    cmp.w CordeN,d3
    bge .neige
    move.w d3,d4
    lsl.w #3,d3
    lea CordeP,a1
    adda.w d3,a1
    move.w d0,d5
    lsr.w #4,d5
    and.w #255,d5
    move.l 8(a1),d2
    sub.l (a1),d2
    move.w d2,d1
    muls d5,d1
    asr.l #8,d1
    add.l (a1),d1
    move.l 4(a0),d3
    sub.l d1,d3               ; enfoncement
    ble .neige
    move.l #20*256,d1
    tst.w SurCorde
    bne.s .porte
    move.l 4(a0),d1
    sub.l 12(a0),d1
    bmi .neige                ; il monte : il passe au travers
    move.l #11*256,d1
.porte
    cmp.l d1,d3
    bgt .neige
    moveq #1,d6
    move.w #6,SurCorde
    ; La corde prend la moitié, partagée entre les deux nœuds voisins.
    asr.w #1,d3
    move.w d5,d1
    muls d3,d1
    asr.l #8,d1
    move.w d4,d0
    addq.w #1,d0
    cmp.w CordeN,d0
    beq.s .bout
    add.l d1,8(a1)
.bout
    tst.w d4
    beq.s .debut
    move.w d3,d0
    ext.l d0
    sub.l d1,d0
    add.l d0,(a1)
.debut
    move.w d3,d0
    bra.s .petit
.neige
    move.l (a0),d0
    bsr Sol
    move.l 4(a0),d0
    sub.l d1,d0
    ble.s .libre
    moveq #1,d6
    cmp.l #32767,d0
    ble.s .petit
    move.w #32767,d0
.petit
    asr.w #6,d2
    cmp.w #-255,d2
    bge.s .bas
    move.w #-255,d2
.bas
    cmp.w #255,d2
    ble.s .haut
    move.w #255,d2
.haut
    lsl.w #2,d2
    lea Normales+1024,a1
    adda.w d2,a1
    move.w d0,d1
    muls (a1)+,d1
    add.l d1,d1
    swap d1
    ext.l d1
    add.l d1,(a0)
    muls (a1),d0
    add.l d0,d0
    swap d0
    ext.l d0
    sub.l d0,4(a0)
.libre
    rts

; Un pas de 20 ms : intégrer, orienter, contraindre, poser au sol.
Forces dc.w 14,21,8,19,25,24,10,19  ; seul, bélier, corbeau, yéti, loup, ours, dragon, lièvre
Physique
    tst.w Plante
    beq.s .libre
    ; Fiché dans la neige : plus rien ne bouge jusqu'au redressement.
    lea Points,a0
    moveq #2,d7
.fige
    move.l (a0),8(a0)
    move.l 4(a0),12(a0)
    lea 16(a0),a0
    dbra d7,.fige
    move.w #1,Touche
    clr.w TeteSol
    clr.w Rot
    clr.w Tour
    bra Echarpe
.libre
    moveq #40,d2              ; pesanteur
    tst.w Vol
    beq.s .plombe
    ; Vitesse verticale du milieu de la planche, positive vers le bas.
    move.l Points+PN+4,d0
    sub.l Points+PN+12,d0
    add.l Points+PT+4,d0
    sub.l Points+PT+12,d0
    asr.l #1,d0
    ; Décoller d'une petite bosse : la planche colle encore à la neige.
    cmp.w #4,Vol
    bge.s .vole
    tst.w Bondit
    bne.s .vole
    tst.w SurCorde
    bne.s .vole
    moveq #85,d2
    bra.s .plombe
.vole
    ; Suspendu au sommet, plus lourd en retombant.
    moveq #26,d2
    cmp.l #-330,d0
    blt.s .monteFort
    cmp.l #330,d0
    ble.s .figure
    moveq #50,d2
    bra.s .figure
.monteFort
    moveq #42,d2
.figure
    ; Très haut, retomber plus vite : la piste doit rester à l'écran.
    cmp.l #170*256,Altitude
    ble.s .bas
    add.w #26,d2
    cmp.l #280*256,Altitude
    ble.s .bas
    add.w #30,d2
.bas
    cmp.w #4,Figure
    bne.s .plombe
    subq.w #8,d2              ; à plat ventre, l'air porte un peu
.plombe
    ; Garder le feu pendant la montée allonge le saut ; un appui bref le coupe.
    tst.w Bondit
    beq.s .court
    tst.b Tenu
    beq.s .lache
    cmp.w #18,Vol
    blt.s .porte
.lache
    clr.w Bondit
    bra.s .court
.porte
    moveq #12,d2
.court
    cmp.w #M_DRAGON,Monture
    bne.s .oiseau
    bsr PortanceDragon
    bra.s .poids
.oiseau
    cmp.w #2,Monture
    bne.s .poids
    ; Il plane, et redescend plus franchement de haut.
    moveq #14,d2
    cmp.l #100*256,Altitude
    blt.s .plane
    moveq #40,d2
.plane
    tst.b Tenu
    beq.s .poids
    ; Le corbeau monte tant que le feu est tenu, jusqu'à 90 pixels du sol.
    cmp.l #90*256,Altitude
    bgt.s .poids
    move.l Points+PN+4,d0
    sub.l Points+PN+12,d0
    cmp.l #-560,d0
    blt.s .poids
    moveq #-46,d2
.poids
    ext.l d2
    ; Frottement en 1/65536 par pas : un peu de neige, puis l'air, qui
    ; croît avec la vitesse. Ramassé ou sur un câble, il prend moins.
    move.l Points+PN,d0
    sub.l Points+PN+8,d0
    asr.l #8,d0
    bpl.s .avance
    moveq #0,d0
.avance
    cmp.w #30,d0
    ble.s .mesure
    moveq #30,d0
.mesure
    move.w d0,Allure
    moveq #12,d1
    tst.w Appui
    beq.s .traine
    tst.w Chute
    bne.s .roule
    moveq #20,d1
    cmp.w #3,Etat
    beq.s .posture
    moveq #46,d1
.posture
    tst.w Schuss
    bne.s .traine
    tst.w SurCorde
    bne.s .traine
    moveq #32,d1
    cmp.w #3,Etat
    beq.s .traine
    ; Debout, la traînée croît comme le carré de la vitesse.
    moveq #66,d1
.traine
    mulu d0,d1
    add.w #128,d1
    move.w d1,d3
    ; Au-delà de 20 pixels par pas, 25 en super vitesse, un mur de vent.
    tst.w Super
    beq.s .mur
    subq.w #5,d0
.mur
    move.w Combo,d4           ; la série repousse le mur de vent
    lsr.w #2,d4
    sub.w d4,d0
    sub.w #20,d0
    ble.s .frein
    mulu #200,d0
    add.w d0,d3
    bra.s .frein
.roule
    move.w #2048,d3
.frein
    ; La relance des saltos et le galop poussent dans la pente.
    moveq #0,d4
    tst.w Appui
    beq .pousse
    tst.w Chute
    bne .pousse
    ; Fart du bouclier, puis force propre à chaque monture.
    move.w Monture,d0
    add.w d0,d0
    lea Forces,a0
    move.w (a0,d0.w),d4
    cmp.w #3,Etat
    beq.s .elan
    tst.w d0
    bne.s .elan
    ; Au bouclier, aucune poussée de croisière. Les deux contacts
    ; projettent le poids sur la tangente locale à chaque passe.
    moveq #0,d4
.elan
    tst.w Elan
    beq.s .lent
    subq.w #1,Elan
    add.w #10,d4
.lent
    move.w Combo,d0           ; et pousse Bram, tant qu'il ne tombe pas
    lsr.w #1,d0
    add.w d0,d4
    move.l Points+PN,d0
    sub.l Points+PN+8,d0
    cmp.l #600,d0
    bgt.s .pousse
    cmp.w #3,Etat
    beq.s .demo
    ; Aider à franchir un replat ou une contre-pente sans marche arrière.
    ; Pas de poussée de secours tant que la neige descend.
    move.l Points+PN,d1
    moveq #12,d0
    lsr.l d0,d1
    and.w #127,d1
    add.w d1,d1
    lea Pentes,a0
    tst.w (a0,d1.w)
    bgt.s .pousse
    add.w #28,d4
    bra.s .pousse
.demo
    add.w #14,d4
.pousse
    ; La super vitesse pousse aussi en vol, moins fort.
    tst.w Super
    beq.s .sansSuper
    subq.w #1,Super
    tst.w Chute
    bne.s .sansSuper
    add.w #14,d4
    tst.w Appui
    beq.s .sansSuper
    add.w #26,d4
.sansSuper
    ; Au sol, droite pousse sur la neige et gauche freine.
    tst.w Appui
    beq.s .sansDir
    tst.w Chute
    bne.s .sansDir
    ; Se baisser lance la planche, de plus en plus fort.
    tst.w Schuss
    beq.s .leve
    ; Fort dans le raide, à peine sur le plat, rien en montée.
    move.l Points+PN,d1
    moveq #12,d0
    lsr.l d0,d1
    and.w #127,d1
    add.w d1,d1
    lea Pentes,a0
    move.w (a0,d1.w),d0
    bpl.s .plonge
    moveq #0,d0
.plonge
    mulu Lance,d0
    moveq #11,d1
    lsr.l d1,d0
    addq.w #4,d0
    cmp.w #3,Etat
    beq.s .ajoute
    lsr.w #1,d0
.ajoute
    add.w d0,d4
.leve
    btst #3,Dir+1
    beq.s .pasPousse
    addq.w #8,d4
.pasPousse
    btst #2,Dir+1
    beq.s .sansDir
    ; Freinage proportionnel à l'élan. Même au pas, la prise de carre
    ; ralentit la glisse sans projeter Bram en arrière.
    add.w #3200,d3
.sansDir
    cmp.w #M_DRAGON,Monture
    bne.s .corbeau
    moveq #14,d4
    bra.s .vent
.corbeau
    cmp.w #2,Monture
    bne.s .vent
    moveq #9,d4
.vent
    lea Points,a0
    moveq #2,d7
.point
    movem.l (a0),d0-d1
    move.l d0,d5
    sub.l 8(a0),d5
    move.l d1,d6
    sub.l 12(a0),d6
    ; Une corde ne doit pas lancer Bram hors de vue.
    cmp.l #-1500,d6
    bge.s .monte
    move.l #-1500,d6
.monte
    movem.l d0-d1,8(a0)
    add.l d5,d0
    add.l d6,d1
    muls d3,d5
    swap d5
    ext.l d5
    sub.l d5,d0
    muls d3,d6
    swap d6
    ext.l d6
    sub.l d6,d1
    ext.l d4
    add.l d4,d0
    add.l d2,d1
    movem.l d0-d1,(a0)
    lea 16(a0),a0
    dbra d7,.point
    bsr Corde
    tst.w SurCorde
    beq.s .quitte
    subq.w #1,SurCorde
.quitte
    tst.w Chute
    bne.s .raide
    tst.w Appui
    beq.s .assiette
    ; Au sol et sur une corde, ramener la planche dès qu'elle s'écarte.
    bsr PenteVisee
    move.b Cap,d1
    sub.b d0,d1
    ext.w d1
    bpl.s .ecart
    neg.w d1
.ecart
    cmp.w #5,d1
    blt.s .raide
.assiette
    bsr Vrille
    bra.s .tenue
.raide
    clr.w Rot
.tenue
    clr.w Touche
    moveq #1,d7
.passe
    move.w d7,-(sp)
    moveq #0,d6
    ; Plus de 64 pixels de vide et pas de corde : aucun contact possible.
    tst.w CordeN
    bne.s .proche
    cmp.l #64*256,Altitude
    bgt.s .haut
.proche
    lea Points+PN,a0
    bsr Contact
    lea Points+PT,a0
    bsr Contact
    or.w d6,Touche
.haut
    ; Les tiges ont le dernier mot : un choc ne déforme pas la planche.
    bsr Contraintes
    move.w (sp)+,d7
    dbra d7,.passe
    ; Réception, corde ou chute sur la tête frappent fort : resserrer encore.
    tst.w Touche
    beq.s .enAir
    tst.w Vol
    bne.s .serre
.enAir
    tst.w Chute
    bne.s .serre
    tst.w SurCorde
    beq.s .rigide
.serre
    bsr Contraintes
    bsr Contraintes
.rigide
    ; Un choc très rapide écrase encore la planche : reprendre les tiges tant
    ; qu'elle s'écarte de plus de 8 % de sa longueur, dix fois au plus.
    moveq #9,d6
.longueur
    move.l Points+PN,d0
    sub.l Points+PT,d0
    move.l Points+PN+4,d1
    sub.l Points+PT+4,d1
    muls d0,d0
    muls d1,d1
    add.l d1,d0
    cmp.l #43490000,d0
    blt.s .encore
    cmp.l #59930000,d0
    ble.s .juste
.encore
    bsr Contraintes
    dbra d6,.longueur
.juste
    ; La tête ne risque rien quand Bram glisse droit.
    moveq #0,d6
    move.b Cap,d0
    add.b #32,d0
    cmp.b #96,d0
    bls.s .droit
    cmp.l #64*256,Altitude
    bgt.s .droit
    lea Points+PH,a0
    bsr Contact
.droit
    move.w d6,TeteSol
    ; Milieu de la planche, axe, pivot du dessin et altitude.
    move.l Points+PN,d0
    move.l Points+PT,d1
    move.l d0,d2
    sub.l d1,d2
    move.w d2,AxeX
    add.l d1,d0
    asr.l #1,d0
    move.l d0,MilieuX
    move.l Points+PN+4,d1
    move.l Points+PT+4,d3
    move.l d1,d2
    sub.l d3,d2
    move.w d2,AxeY
    add.l d3,d1
    asr.l #1,d1
    move.l d1,MilieuY
    move.l Points+PH,d2
    sub.l d0,d2
    move.l d2,d3
    asr.l #1,d2
    asr.l #3,d3
    add.l d3,d2
    add.l d0,d2
    move.l d2,PivotX
    move.l Points+PH+4,d2
    sub.l d1,d2
    move.l d2,d3
    asr.l #1,d2
    asr.l #3,d3
    add.l d3,d2
    add.l d1,d2
    move.l d2,PivotY
    move.l d1,d5
    bsr Sol
    sub.l d5,d1
    ; Un tablier sous la planche compte comme le sol.
    move.w CordeN,d2
    beq.s .altitude
    move.l d0,d3
    moveq #12,d4
    lsr.l d4,d3
    sub.l CordeX,d3
    bmi.s .altitude
    cmp.w d2,d3
    bge.s .altitude
    lsl.w #3,d3
    lea CordeP,a1
    move.l (a1,d3.w),d3
    sub.l d5,d3
    cmp.l #-20*256,d3
    blt.s .altitude
    cmp.l d1,d3
    bge.s .altitude
    move.l d3,d1
.altitude
    move.l Altitude,AltitudeAvant
    move.l d1,Altitude
    bsr Angle
    bra Echarpe

; Assiette de la planche. Rot est sa vitesse angulaire, en 1/256 radian par
; pas : elle monte et redescend par paliers, jamais d'un coup. Gauche et
; droite la commandent. Sans commande, la planche suit la trajectoire, puis
; la pente à l'approche du sol, et s'y tient. Au sol, seul le redressement
; après une réception de travers passe ici.
ROT_MAX equ 70                ; un tour en 23 pas, une demi-seconde
ROT_PAS equ 14
Vrille
    lea Points,a0
    moveq #0,d2
    moveq #0,d3
    moveq #2,d7
.somme
    add.l (a0),d2
    sub.l 8(a0),d2
    add.l 4(a0),d3
    sub.l 12(a0),d3
    lea 16(a0),a0
    dbra d7,.somme
    muls #21845,d2
    swap d2
    muls #21845,d3
    swap d3
    ; D2,D3 = vitesse du centre. D1 = rotation voulue.
    tst.w SurCorde
    bne.s .pente
    tst.w Appui
    bne.s .pente
    move.w Sens,d1
    beq.s .redresse
    move.w Monture,d0
    beq.s .tourne
    cmp.w #3,d0               ; le yéti aussi fait le salto
    bne.s .redresse
.tourne
    move.w #1,Tourne
    muls #ROT_MAX,d1
    bra.s .limite
.redresse
    tst.w d3
    bmi.s .trajectoire
    cmp.l #48*256,Altitude
    ble.s .pente
.trajectoire
    ; Nez haut en montant, nez bas en retombant, sans à-coup.
    move.w d2,d4
    cmp.w #256,d4
    bge.s .avance
    move.w #256,d4
.avance
    move.w d3,d0
    muls #24,d0
    divs d4,d0
    bra.s .borne
.pente
    bsr PenteVisee
.borne
    cmp.w #-20,d0
    bge.s .pasTrop
    moveq #-20,d0
.pasTrop
    cmp.w #36,d0
    ble.s .pasPlus
    moveq #36,d0
.pasPlus
    ; Écart le plus court : même à l'envers, elle revient seule sur ses pieds.
    move.b Cap,d1
    sub.b d0,d1
    ext.w d1
    move.w d1,d0
    asr.w #2,d0
    sub.w d0,d1
    cmp.w #30,d1
    ble.s .r1
    moveq #30,d1
.r1
    cmp.w #-30,d1
    bge.s .limite
    moveq #-30,d1
.limite
    move.w Rot,d0
    sub.w d0,d1
    cmp.w #ROT_PAS,d1
    ble.s .l1
    moveq #ROT_PAS,d1
.l1
    cmp.w #-ROT_PAS,d1
    bge.s .l2
    moveq #-ROT_PAS,d1
.l2
    add.w d1,d0
    move.w d0,Rot
    move.w AxeX,d4
    muls d0,d4
    asr.l #8,d4
    move.w AxeY,d5
    muls d0,d5
    asr.l #8,d5
    ; D4,D5 = axe multiplié par la rotation. La tête porte un tiers de la
    ; masse : passer du centre au milieu de la planche, sinon tourner freine.
    move.w d4,d0
    muls #21845,d0
    swap d0
    add.w d0,d2
    move.w d5,d0
    muls #21845,d0
    swap d0
    add.w d0,d3
    ; Avant, arrière, puis tête.
    move.w d5,d0
    asr.w #1,d0
    move.w d4,d1
    asr.w #1,d1
    lea Points+PN,a0
    add.w d0,d2
    sub.w d1,d3
    bsr.s .rappel
    lea Points+PT,a0
    sub.w d5,d2
    add.w d4,d3
    bsr.s .rappel
    lea Points+PH,a0
    add.w d0,d2
    sub.w d1,d3
    sub.w d4,d2
    sub.w d5,d3
.rappel
    move.w d2,d6
    ext.l d6
    sub.l (a0),d6
    add.l 8(a0),d6
    asr.l #1,d6
    sub.l d6,8(a0)
    move.w d3,d6
    ext.l d6
    sub.l 4(a0),d6
    add.l 12(a0),d6
    asr.l #1,d6
    sub.l d6,12(a0)
    rts
; D0.W = pente en 1/256 de tour : sous la planche au sol, trois nœuds devant
; en l'air. Conserve D1-D7.
PenteVisee
    ; Sur une corde, garder la planche presque à plat.
    moveq #8,d0
    tst.w SurCorde
    bne.s .corde
    move.l MilieuX,d0
    lsr.l #8,d0
    lsr.l #4,d0
    tst.w Appui
    bne.s .sous
    addq.w #3,d0
.sous
    and.w #127,d0
    add.w d0,d0
    lea Pentes,a0
    move.w (a0,d0.w),d0
    bra.s AnglePente
.corde
    rts

; D0.W = pente en 1/256 pixel par nœud de seize. Rend D0.W = angle en 1/256 de
; tour. Détruit A0.
AnglePente
    move.l d1,-(sp)
    move.w d0,-(sp)
    bpl.s .positive
    neg.w d0
.positive
    lea Arcs,a0
    moveq #0,d1
    cmp.w #4096,d0
    bhi.s .raide
    lsr.w #6,d0
    move.b (a0,d0.w),d1
    bra.s .signe
.raide
    move.l #4096*64,d1
    divu d0,d1
    move.b (a0,d1.w),d0
    and.w #255,d0
    moveq #64,d1
    sub.w d0,d1
.signe
    move.w d1,d0
    tst.w (sp)+
    bpl.s .rendu
    neg.w d0
.rendu
    move.l (sp)+,d1
    rts

; Cap de la planche en 1/256 de tour, positif quand le nez pique.
Angle
    move.w AxeX,d0
    move.w AxeY,d1
    moveq #0,d3
    tst.w d1
    bpl.s .bas
    neg.w d1
    addq.w #1,d3
.bas
    tst.w d0
    bpl.s .avant
    neg.w d0
    addq.w #2,d3
.avant
    moveq #0,d4
    cmp.w d0,d1
    bls.s .octant
    exg d0,d1
    moveq #1,d4
.octant
    tst.w d0
    bne.s .divise
    rts
.divise
    moveq #0,d2
    move.w d1,d2
    lsl.l #6,d2
    divu d0,d2
    lea Arcs,a0
    moveq #0,d0
    move.b (a0,d2.w),d0
    tst.w d4
    beq.s .plat
    moveq #64,d1
    sub.w d0,d1
    move.w d1,d0
.plat
    btst #1,d3
    beq.s .droite
    move.w #128,d1
    sub.w d0,d1
    move.w d1,d0
.droite
    btst #0,d3
    beq.s .signe
    neg.w d0
.signe
    move.b Cap,d1
    move.b d0,Cap
    sub.b d1,d0
    ext.w d0
    sub.w d0,Tour
    rts

; Chaîne libre, accrochée à la nuque. Le frottement de l'air la fait traîner.
Echarpe
    ; Un pas sur deux suffit à la chaîne.
    btst #0,Temps+1
    beq.s .avance
    rts
.avance
    ; Nuque : à l'écran le nain est plus grand que son triangle.
    move.l Points+PH,d0
    move.l d0,d2
    sub.l MilieuX,d2
    asr.l #2,d2
    add.l d2,d0
    move.l Points+PH+4,d1
    move.l d1,d2
    sub.l MilieuY,d2
    asr.l #2,d2
    add.l d2,d1
    lea Points+PE,a0
    cmp.w #M_OURS,Monture
    blo.s .libre
    ; En selle, l'écharpe est déjà animée dans la pose du cavalier.
    ; Garder la chaîne au repos près du cou pour le retour au bouclier.
    moveq #NbEcharpe-1,d7
.repos
    movem.l d0-d1,(a0)
    movem.l d0-d1,8(a0)
    sub.l #9*256,d0
    lea 16(a0),a0
    dbra d7,.repos
    rts
.libre
    movem.l d0-d1,(a0)
    moveq #NbEcharpe-2,d7
.maille
    lea 16(a0),a0
    movem.l (a0),d0-d1
    move.l d0,d2
    sub.l 8(a0),d2
    move.l d1,d3
    sub.l 12(a0),d3
    movem.l d0-d1,8(a0)
    add.l d2,d0
    add.l d3,d1
    asr.l #3,d2
    asr.l #3,d3
    sub.l d2,d0
    sub.l d3,d1
    ; Un remous fait onduler les mailles.
    move.w Temps,d4
    lsl.w #3,d4
    move.w d7,d5
    lsl.w #5,d5
    add.w d5,d4
    and.w #255,d4
    sub.w #128,d4
    bpl.s .onde
    neg.w d4
.onde
    sub.w #48,d4
    ext.l d4
    add.l d4,d1
    movem.l d0-d1,(a0)
    dbra d7,.maille
    lea Points+PE,a0
    moveq #9,d4
    moveq #NbEcharpe-2,d7
.tige
    lea 16(a0),a1
    Ajuste 2304,9
    movea.l a1,a0
    dbra d7,.tige
    rts
