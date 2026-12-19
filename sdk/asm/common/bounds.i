; A1 = NGD1, A2 = liste de page, D4.W = pose, D0.W/D1.W = origine.
; La table accompagne la même NGA1, validée à la génération.
NgTracePose
    cmp.w 4(a1),d4
    bhs.s .fin
    and.l #$ffff,d4
    lsl.l #3,d4
    lea 8(a1,d4.l),a3
    ifd NG_SPRITE_PAIRS
    and.w #$fffe,d0
    endc
    add.w (a3)+,d0
    add.w (a3)+,d1
    move.w (a3)+,d2
    beq.s .fin
    move.w (a3),d3
    bra NgTrace
.fin
    rts
