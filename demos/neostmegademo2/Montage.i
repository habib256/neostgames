    ; La palette et le numéro sont attachés à la page jusqu’à sa publication.
    move.l Dos,a0
    adda.l #64000,a0
    move.l a0,-(sp)
    pea Travail
    pea Art
    move.w Phase,d0
    move.w d0,-(sp)
    move.l Dos,-(sp)
    jsr Tableaux
    move.l 14(sp),a0
    move.w d0,32(a0)
    move.w 4(sp),d1
    lea 18(sp),sp
    cmp.w #1,d0
    bne.s .fini
    sub.w #1536,d1
    move.w Decale,-(sp)
    move.w d1,-(sp)
    move.l Dos,-(sp)
    jsr Moteur
    addq.l #8,sp
.fini
    rts
