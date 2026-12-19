; d0 = origine horizontale modulo 512, d1 = groupes de 16 pixels,
; d2 = hauteur, a0 = écran à la bonne ligne, a1 = seize variantes.
Silhouette
    and.w #511,d0
    cmp.w #320,d0
    blo.s .visible
    sub.w #512,d0
    cmp.w #-112,d0
    blt .retour
.visible
    move.w d0,d3
    and.w #15,d3
    mulu d1,d3
    mulu d2,d3
    mulu #10,d3
    adda.l d3,a1
    asr.w #4,d0
    move.w d1,d4
    tst.w d0
    bpl.s .droite
    add.w d0,d4
    ble .retour
    neg.w d0
    mulu #10,d0
    adda.w d0,a1
    bra.s .copie
.droite
    moveq #20,d3
    sub.w d0,d3
    cmp.w d3,d4
    ble.s .place
    move.w d3,d4
.place
    lsl.w #3,d0
    adda.w d0,a0
.copie
    sub.w d4,d1
    mulu #10,d1
    moveq #20,d3
    sub.w d4,d3
    lsl.w #3,d3
    subq.w #1,d4
    subq.w #1,d2
.ligne
    move.w d4,d5
.groupe
    move.w (a1)+,d0
    beq.s .plein
    cmp.w #-1,d0
    beq.s .vide
    swap d0

    move.w -2(a1),d0
    rept 2
    move.l (a0),d7
    and.l d0,d7
    or.l (a1)+,d7
    move.l d7,(a0)+
    endr
    bra.s .suite
.plein
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    bra.s .suite
.vide
    addq.l #8,a0
    addq.l #8,a1
.suite
    dbra d5,.groupe

    adda.w d1,a1
    adda.w d3,a0
    dbra d2,.ligne
.retour
    rts
