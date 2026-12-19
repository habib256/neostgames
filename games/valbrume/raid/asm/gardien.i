; Seize lignes de cimier dépassent du tampon Intact. Remettre le
; ciel sur les quatre pages si le joueur relance après une défaite.
NettoieGardien
    cmp.w #2,Port
    bne.s .fin
    tst.w Couronne
    beq.s .fin
    move.l #Ecran+255,d0
    clr.b d0
    move.l d0,a0
    moveq #3,d6
.page
    bsr.s CielGardien
    adda.l #32000,a0
    dbra d6,.page
.fin
    rts

CielGardien
    lea Horizon+68*160+96,a1
    lea 68*160+96(a0),a2
    moveq #15,d7
.ligne
    movem.l (a1),d0-d5/a3-a6
    movem.l d0-d5/a3-a6,(a2)
    move.l 40(a1),40(a2)
    move.l 44(a1),44(a2)
    lea 160(a1),a1
    lea 160(a2),a2
    dbra d7,.ligne
    rts

Tranches
    move.w d4,d0
    bsr Calque
    addq.w #1,d4
    cmp.w d5,d4
    blo.s Tranches
    rts

Gardien
    move.l Dos,a0
    tst.w RoiVie
    beq Effondrement
    moveq #0,d0
    Marque 1,3
    moveq #0,d4
    moveq #2,d5
    bsr.s Tranches
    ; Une lézarde par palier de cinq points de vie perdus.
    moveq #20,d4
    move.w RoiVie,d5
.faille
    subq.w #5,d4
    cmp.w d4,d5
    bhi.s .piston
    moveq #21,d0
    moveq #0,d1
    move.w d4,d1
    divu #5,d1
    sub.w d1,d0
    bsr Calque
    bra.s .faille
.piston
    move.w RoiTemps,d4
    lsr.w #2,d4
    and.w #15,d4
    cmp.w #8,d4
    blo.s .monte
    eori.w #15,d4
.monte
    moveq #7,d5
    sub.w d4,d5
    add.w #14,d4
    add.w #14,d5
    move.w RoiPhase,d0
    beq.s .coeur
    cmp.w #3,d0
    beq.s .coeur
    move.w RoiPas,d1
    cmp.w #2,d0
    beq.s .choc
    moveq #15,d4
    sub.w d1,d4
    move.w d4,d5
    addq.w #5,d5
    bra.s .bras
.choc
    lea Pistons(pc),a1
    moveq #0,d4
    moveq #0,d5
    move.b 2(a1,d1.w),d4
    move.b (a1,d1.w),d5
    cmp.w #7,d1
    blo.s .bras
    cmp.w #15,d1
    bhs.s .bras
    subq.w #7,d1
    lsr.w #1,d1
    moveq #21,d0
    add.w d1,d0
    bsr Calque
    bra.s .bras
.coeur
    move.w RoiTemps,d0
    lsr.w #2,d0
    and.w #1,d0
    add.w #16,d0
    bsr Calque
.bras
    mulu #160,d4
    adda.w d4,a0
    moveq #15,d0
    bsr Calque
    move.l Dos,a0
    mulu #160,d5
    adda.w d5,a0
    lea 16(a0),a0
    moveq #15,d0
    bra Calque
Pistons dc.b 5,2,0,1,3,7,13,21,31,41,41,41,39,35,30,26,22,19

; Les anneaux explosent avant que le métal ne s'enfonce dans la lave.
Effondrement
    moveq #0,d0
    Marque 1,3
    bsr CielGardien
    move.w RoiPas,d6
    cmp.w #16,d6
    blo.s .explose
    sub.w #16,d6
    lsr.w #2,d6
    moveq #15,d5
    sub.w d6,d5
    ble.s .fin
    mulu #1280,d6
    adda.w d6,a0
    moveq #0,d4
    bra Tranches
.explose
    moveq #0,d4
    moveq #15,d5
    bsr Tranches
    lsr.w #2,d6
    cmp.w #3,d6
    beq.s .fin
    moveq #25,d0
    add.w d6,d0
    bra Calque
.fin
    rts
