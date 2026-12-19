; Segment inclusif sur un plan ST basse résolution, pixels ajoutés par OU.
; A0 = écran + 0, 2, 4 ou 6 (pair), D0.W,D1.W -> D2.W,D3.W dans [-1024,1023].
; Détruit D0-D6, A1, CCR. Préserve D7, A0, A2-A6. Ni tampon ni état global.
; 68000, estimation hors contention : ~300 cycles de préparation sans coupe,
; ~300 de plus par intersection, ~46 à 72 par pixel selon la pente.
NgLine:
    cmp.w   d0,d2
    bge.s   .xordre
    exg     d0,d2
    exg     d1,d3
.xordre:
    tst.w   d2
    bmi.s   .refus
    cmpi.w  #319,d0
    bgt.s   .refus
    ; Les intersections utilisent le segment initial sur chaque axe.
    ; Si une coupe est nécessaire, le dénominateur est strictement positif.
    tst.w   d0
    bmi.s   .xcalcul
    cmpi.w  #319,d2
    ble.s   .vertical
.xcalcul:
    move.w  d2,d4
    sub.w   d0,d4
    move.w  d3,d5
    sub.w   d1,d5
    tst.w   d0
    bpl.s   .droite
    muls.w  d5,d0
    divs.w  d4,d0
    sub.w   d0,d1
    moveq   #0,d0
.droite:
    cmpi.w  #319,d2
    ble.s   .vertical
    subi.w  #319,d2
    muls.w  d5,d2
    divs.w  d4,d2
    sub.w   d2,d3
    move.w  #319,d2
    bra.s   .vertical
.refus:
    rts
.vertical:
    cmp.w   d1,d3
    bge.s   .yordre
    exg     d0,d2
    exg     d1,d3
.yordre:
    tst.w   d3
    bmi.s   .refus
    cmpi.w  #199,d1
    bgt.s   .refus
    tst.w   d1
    bmi.s   .ycalcul
    cmpi.w  #199,d3
    ble.s   .rectangle
.ycalcul:
    move.w  d3,d4
    sub.w   d1,d4
    move.w  d2,d5
    sub.w   d0,d5
    tst.w   d1
    bpl.s   .bas
    muls.w  d5,d1
    divs.w  d4,d1
    sub.w   d1,d0
    moveq   #0,d1
.bas:
    cmpi.w  #199,d3
    ble.s   .rectangle
    subi.w  #199,d3
    muls.w  d5,d3
    divs.w  d4,d3
    sub.w   d3,d2
    move.w  #199,d3
.rectangle:
    ; Désormais Y croît. Réorienter vers la droite en inversant le pas si besoin.
    move.w  #160,d6
    cmp.w   d0,d2
    bge.s   .avance
    exg     d0,d2
    exg     d1,d3
    neg.w   d6
.avance:
    sub.w   d0,d2
    sub.w   d1,d3
    bpl.s   .pente
    neg.w   d3
.pente:
    mulu.w  #160,d1
    move.w  d0,d4
    andi.w  #$fff0,d4
    lsr.w   #1,d4
    add.w   d4,d1
    lea     (a0,d1.w),a1
    andi.w  #15,d0
    move.w  #$8000,d4
    lsr.w   d0,d4
    ; Erreur de Bresenham initialisée au demi-pas, boucles déroulées par axe.
    cmp.w   d2,d3
    bgt.s   .raide
    move.w  d2,d5
    move.w  d2,d1
    lsr.w   #1,d1
.large:
    or.w    d4,(a1)
    sub.w   d3,d1
    bpl.s   .col
    add.w   d2,d1
    adda.w  d6,a1
.col:
    ror.w   #1,d4
    bcc.s   .suite
    addq.l  #8,a1
.suite:
    dbra    d5,.large
    rts
.raide:
    move.w  d3,d5
    move.w  d3,d1
    lsr.w   #1,d1
.haut:
    or.w    d4,(a1)
    adda.w  d6,a1
    sub.w   d2,d1
    bpl.s   .suivant
    add.w   d3,d1
    ror.w   #1,d4
    bcc.s   .suivant
    addq.l  #8,a1
.suivant:
    dbra    d5,.haut
    rts
