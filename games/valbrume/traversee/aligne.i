BlocNain macro
    moveq #0,d1
    move.w indice(a4),d1
    ifd RAID
    beq.s .vide\@
    endc
    add.l d1,d1
    lea (a3,d1.l),a1
    iflt sensbloc
    ifd DISQUETTE
    cmp.l #TailleReflets,d1
    else
    cmp.l #BlocsActifs-Reflets,d1
    endc
    blo.s .pret\@
    lea RefletsRares,a1
    bsr RetourneBloc
.pret\@
    endc
    move.w (a1)+,d0
    ifnd RAID
    beq.s .vide\@
    endc
    not.w d0
    ifd RAID
    beq.s .opaque\@
    endc
    move.w d0,d2
    swap d0
    move.w d2,d0
    rept 2
    move.l (a0),d2
    and.l d0,d2
    or.l (a1)+,d2
    move.l d2,(a0)+
    endr
    ifd RAID
    bra.s .suite\@
.opaque\@
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    endc
    bra.s .suite\@
.vide\@
    addq.l #8,a0
.suite\@
indice set indice+sensbloc
    endm
; Sur le bord de la zone de suivi, le sprite commence au bit 15.
; Lire directement les quatre blocs par ligne sans copie ni décalage.
Peint macro
    ifnd RAID
    moveq #47,d7
    endc
.ligne\@
    move.w (a2)+,d1
    lea (a6,d1.w),a4
indice set \1
sensbloc set \2
    BlocNain
    BlocNain
    BlocNain
    BlocNain
    lea 128(a0),a0
    dbra d7,.ligne\@
    rts
    endm
Aligne
    ; Sur les deux bords du suivi de caméra, l'ancre tombe sur un mot.
    ; Lire le dictionnaire à rebours dispense de décaler le retour.
    ifd RAID
    adda.w d5,a0
    move.l a5,a2
    else
    move.w Pose,d0
    cmp.w #512,d0
    blo.s .normal
    sub.w #80,d0
.normal
    cmp.w #208,d0
    blo.s .actif
    sub.w #96,d0
.actif
    lea Actifs,a2
    mulu #96,d0
    adda.l d0,a2
    endc
    lea LignesActives+32768,a6
    tst.w Sens
    bpl .droite
    lea Reflets,a3
    Peint 6,-2
.droite
    lea BlocsActifs,a3
    Peint 0,2

    ifnd RAID
    include "traversee/miroir.i"
    endc
