; L'ancien emplacement du projectile restaure les trois groupes de la
; jauge. Quarante-huit pixels, un par top de charge, juste au-dessus de Bram.
LueurCharge
    tst.w Capitaine
    beq.s .charge
    tst.w PasScene
    bne.s .charge
    jsr Pavillon
.charge
    cmp.w #10,Charge
    bhs.s .jauge
    jmp Rafale
.jauge
    move.w X,d0
    sub.w #16,d0
    lsr.w #4,d0
    lsl.w #3,d0
    add.w #120*160,d0
    Marque 5,1
    move.l Dos,a0
    adda.w d0,a0
    move.w Charge,d3
    moveq #2,d7
.bloc
    moveq #-1,d1
    sub.w #16,d3
    bpl.s .plein
    move.w d3,d2
    neg.w d2
    lsl.w d2,d1
.plein
    moveq #6,d6
    move.l a0,a1
.fond
    clr.l (a1)
    clr.l 4(a1)
    lea 160(a1),a1
    dbra d6,.fond
    move.w #-1,160+4(a0)
    move.w #-1,800+2(a0)
    move.w d1,320+4(a0)
    move.w d1,320+6(a0)
    move.w d1,480+4(a0)
    move.w d1,480+6(a0)
    move.w d1,640+6(a0)
    move.w d1,640+2(a0)
    cmp.w #48,Charge
    blo.s .suite
    move.w d1,320+2(a0)
    move.w d1,480+2(a0)
    move.w d1,640+4(a0)
    btst #2,HorlogeJeu+1
    beq.s .suite
    clr.w 320+6(a0)
    clr.w 480+6(a0)
.suite
    addq.l #8,a0
    dbra d7,.bloc
    rts
