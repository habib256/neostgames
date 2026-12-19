; A0 = destination, A1 = image finale, A2 = ordre de 500 pavés.
; D0.W = progression, D1.W = budget par appel en pavés de 16 x 8.
NgWipe
    cmp.w #500,d0
    blo.s .reste
    move.w #500,d0
    rts
.reste
    move.w #500,d2
    sub.w d0,d2
    cmp.w d2,d1
    bls.s .borne
    move.w d2,d1
.borne
    tst.w d1
    beq.s .fin
    move.w d0,d2
    add.w d2,d2
    lea (a2,d2.w),a3
    add.w d1,d0
    subq.w #1,d1
.pave
    move.w (a3)+,d2
    lea (a0,d2.w),a4
    lea (a1,d2.w),a5
ngWipeY set 0
    rept 8
    move.l ngWipeY(a5),ngWipeY(a4)
    move.l ngWipeY+4(a5),ngWipeY+4(a4)
ngWipeY set ngWipeY+160
    endr
    dbra d1,.pave
.fin
    rts
