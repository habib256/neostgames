; Un mot signé indexe une ligne de quatre blocs. Les indices sont
; multipliés par cinq à la construction. En salle chaque orientation
; occupe dix octets consécutifs, sur la route elles sont séparées.
Deplie macro
    moveq #47,d7
.ligne\@
    move.w (a2)+,d1
    lea (a6,d1.w),a4
col set \1
    rept 4
    moveq #0,d1
    move.w (a4)+,d1
    ifd ROUTE
    add.l d1,d1
    else
    lsl.l #2,d1
    endc
    lea (a3,d1.l),a0
mot set col
    rept 5
    move.w (a0)+,mot(a5)
mot set mot+12
    endr
col set col+\2
    endr
    lea 60(a5),a5
    dbra d7,.ligne\@
    endm

    ifd ROUTE
MiroirBloc macro
    moveq #0,d1
    move.w (a4)+,d1
    add.l d1,d1
    lea (a3,d1.l),a0
    ifd DISQUETTE
    cmp.l #TailleReflets,d1
    else
    cmp.l #BlocsActifs-Reflets,d1
    endc
    bhs.s .rareG\@
mot set col
    rept 5
    move.w (a0)+,mot(a5)
mot set mot+12
    endr
    bra .suiteG\@
.rareG\@
    ifd DISQUETTE
    lea BlocsActifs,a0
    adda.l d1,a0
    else
    adda.l #BlocsActifs-Reflets,a0
    endc
    moveq #0,d2
mot set col
    rept 5
    move.b (a0)+,d2
    move.b (a1,d2.w),mot+1(a5)
    move.b (a0)+,d2
    move.b (a1,d2.w),mot(a5)
mot set mot+12
    endr
.suiteG\@
    endm
    endc

Prepare
    move.w Pose,d0
    cmp.w #112,d0
    blo.s .actif
    cmp.w #208,d0
    ifnd ROUTE
    blo.s .rare
    endc
    cmp.w #512,d0
    blo.s .catalogue
    sub.w #176,d0
    bra.s .actif
.catalogue
    ifnd ROUTE
    cmp.w #432,d0
    bhs.s .exercice
    endc
    sub.w #96,d0
.actif
    lea Actifs,a2
    lea LignesActives+32768,a6
    lea BlocsActifs,a3
    lea Courante,a1
    ifnd ROUTE
    bra .decode
.exercice
    sub.w #336,d0
    move.w d0,d4
    lsr.w #3,d4
    moveq #7,d1
    bra.s .cle
.rare
    sub.w #112,d0
    move.w d0,d4
    lsr.w #4,d4
    moveq #15,d1
.cle
    addq.w #1,d4
    tst.w Sens
    bpl.s .droite
    add.w #32,d4
.droite
    lea Cles,a4
    moveq #0,d5
    cmp.w (a4),d4
    beq.s .trouve
    moveq #2,d5
    cmp.w 2(a4),d4
    beq.s .trouve
    move.w Victime,d5
    move.w d4,0(a4,d5.w)
    clr.w 4(a4,d5.w)
.trouve
    move.w d5,Victime
    eori.w #2,Victime
    lea Cases,a1
    tst.w d5
    beq.s .case
    adda.l #46080,a1
.case
    and.w d0,d1
    move.w d1,d4
    mulu #2880,d1
    adda.l d1,a1
    move.w 4(a4,d5.w),d1
    bset d4,d1
    bne .pret
    move.w d1,4(a4,d5.w)
    lea Reserve,a2
    lea LignesReserve+32768,a6
    lea BlocsReserve,a3
    endc
.decode
    mulu #96,d0
    adda.l d0,a2
    move.l a1,a5
    move.l a0,-(sp)
    tst.w Sens
    bmi .gauche
    Deplie 2,2
    bra .retour
.gauche
    ifd ROUTE
    ; A1 retrouve la pose à la sortie. D6 reste le décalage écran.
    ; Hors banque miroir, lire les octets à rebours dans chaque mot.
    move.l a1,-(sp)
    lea Inverse,a1
    lea Reflets,a3
    moveq #47,d7
.ligneG
    move.w (a2)+,d1
    lea (a6,d1.w),a4
col set 8
    rept 4
    MiroirBloc
col set col-2
    endr
    lea 60(a5),a5
    dbra d7,.ligneG
    move.l (sp)+,a1
    else
    lea 10(a3),a3
    Deplie 8,-2
    endc
.retour
    move.l (sp)+,a0
.pret
    rts
