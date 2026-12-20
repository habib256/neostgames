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

; A0 = 250 octets, A1 = 500 mots alignés, zones disjointes.
; Tri stable des deux rangs par octet. Détruit D0-D6/A0/A2-A3, CCR.
; Compter les rangs réels préserve les bornes, même pour un rang unique.
NgWipeExpand
    lea -32(sp),sp
    move.l sp,a2
    move.l a2,a3
    rept 8
    clr.l (a3)+
    endr
    move.l a0,a3
    move.w #249,d6
    moveq #0,d0
.compte
    move.b (a3)+,d0
    move.w d0,d1
    lsr.w #4,d0
    and.w #15,d1
    add.w d0,d0
    add.w d1,d1
    addq.w #2,(a2,d0.w)
    addq.w #2,(a2,d1.w)
    dbra d6,.compte
    moveq #0,d2
    moveq #15,d6
    move.l a2,a3
.departs
    move.w (a3),d3
    move.w d2,(a3)+
    add.w d3,d2
    dbra d6,.departs
    moveq #0,d2
    moveq #24,d6
.ligne
    moveq #9,d5
.paire
    move.b (a0)+,d0
    move.w d0,d1
    lsr.w #4,d0
    and.w #15,d1
    add.w d0,d0
    add.w d1,d1
    move.w (a2,d0.w),d3
    move.w d2,(a1,d3.w)
    addq.w #2,(a2,d0.w)
    addq.w #8,d2
    move.w (a2,d1.w),d3
    move.w d2,(a1,d3.w)
    addq.w #2,(a2,d1.w)
    addq.w #8,d2
    dbra d5,.paire
    add.w #1120,d2
    dbra d6,.ligne
    lea 32(sp),sp
    rts
