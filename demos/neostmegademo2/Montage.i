    ; La palette et le numéro sont attachés à la page jusqu’à sa publication.
    move.l Dos,a0
    adda.l #PalettePage,a0
    move.w Alternance,-(sp)
    pea TransfertBilles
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
    lea 24(sp),sp
    cmp.w #15,d0
    beq.s .niveaux
    cmp.w #5,d0
    beq.s .plans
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
.plans
    lea Travail+32004,a2
    moveq #99,d7
    bra TransfertPlans

.niveaux
    ; Les trois derniers octets du paquet YM sont les registres 8 à 10.
    lea Paquet+8,a1
    lea Niveaux,a2
    move.l Dos,a0
    lea 160(a0),a0
    moveq #2,d7
.voix
    moveq #0,d6
    move.b (a1)+,d6
    and.w #15,d6
    mulu #12,d6
    movem.w (a2,d6.w),d0-d5
    rept 5
    move.w d0,(a0)
    move.w d1,8(a0)
    move.w d2,16(a0)
    move.w d3,24(a0)
    move.w d4,32(a0)
    move.w d5,40(a0)
    lea 160(a0),a0
    endr
    lea 56-800(a0),a0
    dbra d7,.voix
    rts
