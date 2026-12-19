; Extraire les groupes non vides et conserver leur décalage. Lors de
; la deuxième exposition d'une pose, il ne reste que le masquage.
DecaleNain macro
    move.l \1(a1),d0
    lsr.l d6,d0
    tst.w d0
    beq.s .vide\@
    move.w d5,(a2)+
    not.w d0
    move.w d0,(a2)+
    move.w d0,(a2)+
plan set 0
    rept 4
    move.l 12+plan*12+\1(a1),d1
    lsr.l d6,d1
    move.w d1,(a2)+
plan set plan+1
    endr
.vide\@
    addq.w #8,d5
    endm

NainRapide
    move.w Pose,d0
    lsl.w #5,d0
    or.w d6,d0
    tst.w Sens
    bpl.s .cle
    ori.w #16,d0
.cle
    cmp.w DerniereCle,d0
    beq .pret
    move.w d0,DerniereCle
    bsr Prepare
    lea CachePose,a2
    moveq #0,d5
    moveq #47,d7
.ligne
    DecaleNain 0
    DecaleNain 2
    DecaleNain 4
    DecaleNain 6
    DecaleNain 8
    add.w #120,d5
    lea 60(a1),a1
    dbra d7,.ligne
    move.w #-1,(a2)
.pret
    move.l Dos,a3
    lea 32000(a3),a3
    lea CachePose,a1
.bloc
    move.w (a1)+,d1
    bmi.s .fin
    lea (a0,d1.w),a2
    cmpa.l a3,a2
    bhs.s .fin
    move.l (a1)+,d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    bra.s .bloc
.fin
    rts
