; H ou deux secondes de repos. Indiquer la position de l'objectif,
; pas la direction du saut. Une différence d'étage pèse double.
; Le plan vivant tient compte du treuil et des clés déplacées.
; Z = 0, A1 = seize lettres si un objectif est disponible.
CapBram
    tst.w RangMontre
    bne .non
    move.w BramX,d4
    asr.w #4,d4
    move.w BramY,d5
    asr.w #4,d5
    move.w Butin,d6
    cmp.w #7,d6
    bne.s .cherche
    tst.w Verrou
    bne .non
    bra .porte
.cherche
    move.l Tresors,a0
    moveq #2,d7
    ; Dans les deux énigmes, mener d'abord aux gemmes, puis à la clé.
    tst.l Enigme
    beq.s .recif
    cmp.w #3,d6
    bne.s .gemmes
    tst.w PorteCle
    bne .porte
    lea CapCle(pc),a2
    lea 8(a0),a1
    bra .objet
.gemmes
    moveq #1,d7
.recif
    ; À Bone Reef, le coquillage du haut déverrouille le coffre.
    cmp.w #4,Etape
    bne.s .choix
    btst #0,d6
    bne.s .choix
    moveq #0,d7
.choix
    move.w #32767,d3
    moveq #0,d2
.boucle
    btst d2,d6
    bne.s .suite
    move.w (a0),d0
    sub.w d4,d0
    bpl.s .vertical
    neg.w d0
.vertical
    move.w 2(a0),d1
    add.w #27,d1             ; ordonnée du sol, comme dans campagne.rb
    sub.w d5,d1
    bpl.s .distance
    neg.w d1
.distance
    add.w d1,d0
    add.w d1,d0
    cmp.w d3,d0
    bhs.s .suite
    move.w d0,d3
    move.l a0,a1
.suite
    addq.l #4,a0
    addq.w #1,d2
    dbra d7,.boucle
    lea CapCoquille(pc),a2
    cmp.w #10,Etape
    blo.s .coffre
    lea CapGemme(pc),a2
.coffre
    tst.w CoffreOuvert
    bne .objet
    move.l Tresors,a0
    addq.l #4,a0
    cmpa.l a0,a1
    bne .objet
    lea CapCoffre(pc),a2
    move.w Sol,d0
    cmp.w CoffreY,d0
    bne .objet
    move.w (a1),d0
    sub.w d4,d0
    add.w #34,d0
    cmp.w #68,d0
    bhi .objet
    lea CapFrappe(pc),a1
    tst.w PorteCle
    beq.s .face
    lea CapDepose(pc),a1
    bra .phrase
.face
    sub.w #34,d0
    tst.w Regard
    bne.s .gauche
    cmp.w #-9,d0
    bge .phrase
    lea CapTourneG(pc),a1
    bra .phrase
.gauche
    cmp.w #9,d0
    ble .phrase
    lea CapTourneD(pc),a1
    bra .phrase
.porte
    lea CapPorte(pc),a2
    move.w PorteX,d0
    asr.w #4,d0
    move.w PorteY,d1
    asr.w #4,d1
    bra.s .compare
.objet
    move.w (a1),d0
    move.w 2(a1),d1
    add.w #27,d1
.compare
    sub.w d4,d0
    sub.w d5,d1
    moveq #0,d2
    cmp.w #-10,d0
    blt.s .hauteur
    moveq #1,d2
    cmp.w #10,d0
    ble.s .hauteur
    moveq #2,d2
.hauteur
    cmp.w #-14,d1
    blt.s .direction
    addq.w #3,d2
    cmp.w #14,d1
    ble.s .direction
    addq.w #3,d2
.direction
    mulu #10,d2
    lea DirectionsCap(pc),a0
    adda.w d2,a0
    lea CapTexte,a1
    move.l (a2)+,(a1)+
    move.w (a2),(a1)+
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0),(a1)
    bra.s .oui
.phrase
    lea CapTexte,a0
    rept 4
    move.l (a1)+,(a0)+
    endr
.oui
    lea CapTexte,a1
    moveq #1,d0
    rts
.non
    moveq #0,d0
    rts

DirectionsCap
    dc.b "UP LEFT   ","ABOVE     ","UP RIGHT  "
    dc.b "LEFT      ","HERE      ","RIGHT     "
    dc.b "DOWN LEFT ","BELOW     ","DOWN RIGHT"
CapCoquille dc.b "SHELL "
CapGemme dc.b "GEM   "
CapCoffre dc.b "CHEST "
CapCle dc.b "KEY   "
CapPorte dc.b "GATE  "
CapFrappe dc.b  "FIRE TO OPEN    "
CapTourneG dc.b "FACE LEFT   FIRE"
CapTourneD dc.b "FACE RIGHT  FIRE"
CapDepose dc.b  "DROP KEY   FIRE "
    even
    section bss
CapTexte ds.b 16
    section text
