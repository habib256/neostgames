; Le corps est incorporé au fond. Le fouet suit l'attaque, la queue
; respire indépendamment et l'œil cligne sous le choc.
SocleKraken
    moveq #0,d0
    bra Calque
Kraken
    moveq #2,d4
    move.w RoiPhase,d0
    beq.s .queue
    cmp.w #1,d0
    bne.s .fouet
    moveq #1,d4
    cmp.w #5,RoiPas
    blo.s .queue
    moveq #0,d4
    bra.s .queue
.fouet
    cmp.w #2,d0
    bne.s .repli
    lea CoupFouet(pc),a0
    move.w RoiPas,d1
    move.b (a0,d1.w),d4
    bra.s .queue
.repli
    moveq #1,d4
    tst.w RoiVie
    bne.s .queue
    moveq #4,d4
.queue
    move.w RoiTemps,d5
    lsr.w #3,d5
    and.w #3,d5
    cmp.w #3,d5
    bne.s .plan
    moveq #1,d5
.plan
    move.w d4,d0
    mulu #3,d0
    add.w d5,d0
    add.w d0,d0
    lea RoiArt,a0
    move.w (a0,d0.w),d0
    Marque 1,3
    move.l Dos,a0
    move.w d5,d0
    addq.w #6,d0
    bsr.s Calque
    move.w d4,d0
    addq.w #1,d0
    bsr.s Calque
    moveq #11,d0
    tst.w RoiVie
    beq.s Calque
    tst.w RoiChoc
    bne.s Calque
    moveq #10,d0
    move.w RoiTemps,d1
    and.w #63,d1
    cmp.w #5,d1
    blo.s Calque
    moveq #9,d0
    bra.s Calque
CoupFouet dc.b 0,0,1,1,2,3,4,4,4,4,4,4,3,3,2,2
Calque
    lea PiecesRoi,a1
    add.w d0,d0
    adda.w (a1,d0.w),a1
    move.w (a1)+,d7
    bmi.s .pleins
.masque
    move.w (a1)+,d0
    lea (a0,d0.w),a2
    move.w (a1)+,d0
    swap d0
    move.w -2(a1),d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    dbra d7,.masque
.pleins
    move.w (a1)+,d7
    bmi.s .fin
.opaque
    move.w (a1)+,d0
    lea (a0,d0.w),a2
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)
    dbra d7,.opaque
.fin
    rts
