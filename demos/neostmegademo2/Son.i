    ; Dictionnaires indexés sur l'horloge absolue, saut de scène compris.
    moveq #0,d0
    move.w Phase,d0
    divu #6,d0
    move.w d0,d1
    lsl.w #3,d1
    lea Partition,a0
    adda.w d1,a0
    tst.w d1
    bpl.s .debut
    adda.l #65536,a0
.debut
    swap d0
    add.w d0,d0
    lea Notes,a1
    adda.w d0,a1
    lea Paquet,a2
    rept 3
    move.w (a0)+,d1
    move.w 0(a1,d1.w),(a2)+
    endr
    move.w (a0),d1
    add.w d0,d1
    add.w d0,d1
    move.l 0(a1,d1.w),(a2)+
    move.b 4(a1,d1.w),(a2)
    lea Paquet,a0
