; Index de pose D0, centre X en D1, semelles Y en D2. Un seul rendu
; pour le pont, la crique et le col. Les pages sont toujours hors champ.
DessineBram
    move.w d0,Pose
    movem.l a5-a6,-(sp)
    move.l Dos,a6
    sub.w #32,d1
    move.w d1,d4
    and.w #7,d4
    moveq #0,d5
    move.w d4,d5
    lsl.w #2,d5
    lea Fenetres(pc),a0
    move.l (a0,d5.w),d5
    lsr.w #3,d1
    lsl.w #2,d1
    lea Endroit,a5
    move.w #4,PasBloc
    tst.w Regard
    beq.s .sens
    ; À l'échelle, il est de dos : le miroir coûterait 30 000 cycles pour rien.
    moveq #-16,d7
    and.w Pose,d7
    cmp.w #224,d7
    beq.s .sens
    lea Miroir,a5
    move.w #-4,PasBloc
    add.w #28,d1
.sens
    move.w d1,DepartBram
    lea Images,a0
    add.w d0,d0
    moveq #0,d1
    move.w (a0,d0.w),d1
    lea 576*2(a0),a0
    adda.l d1,a0
    sub.w #44,d2
    add.w (a0)+,d2
    move.w (a0)+,LignesBram
    move.l a0,LectureBram
    mulu #160,d2
    adda.l d2,a6
    ; A2 associe chaque groupe de huit pixels à deux adresses du
    ; Shifter. Les deux octets d'un même plan ne sont pas toujours voisins.
    lea Colonnes(pc),a2
.ligne
    move.l LectureBram,a0
    moveq #0,d0
    move.w (a0)+,d0
    move.l a0,LectureBram
    add.l d0,d0
    lea Lignes,a3
    adda.l d0,a3
    ; Les trois paires de bits hauts donnent le nombre de motifs
    ; moins un, puis la marge gauche dans la pose non retournée.
    move.w 4(a3),d0
    lsr.w #2,d0
    and.w #$3000,d0
    move.w 2(a3),d1
    and.w #$c000,d1
    lsr.w #4,d1
    or.w d1,d0
    move.w (a3),d1
    lsr.w #6,d1
    and.w #$300,d1
    ; Décodage final : première paire en 9..8, autres en 13..10.
    or.w d1,d0
    lsr.w #8,d0
    move.w d0,d7
    and.w #7,d7
    lsr.w #3,d0
    muls PasBloc,d0
    add.w DepartBram,d0
    move.w d0,d6
.bloc
    move.w (a2,d6.w),d0
    lea (a6,d0.w),a0
    move.w 2(a2,d6.w),d0
    lea (a6,d0.w),a1
    add.w PasBloc,d6
    moveq #0,d0
    move.w (a3)+,d0
    and.w #$3fff,d0
    lea Masques,a4
    moveq #0,d1
    move.b (a4,d0.w),d1
    ; Les blocs pleins du corps ont le même masque aux huit décalages.
    bne.s .contour
    moveq #-1,d1
    bra.s .plans
.contour
    moveq #0,d2
    move.b (a5,d1.w),d2
    not.b d2
    ror.b d4,d2
    move.w d2,d1
    lsl.w #8,d2
    or.w d2,d1
    move.w d1,d2
    swap d1
    move.w d2,d1
.plans
    ; Quatre plans d'un seul mouvement. Après rotation, D5 sépare
    ; les bits restés dans leur octet de ceux passés au bloc suivant.
    lsl.l #2,d0
    lea Motifs,a4
    adda.l d0,a4
    move.l (a4),d3
    tst.w PasBloc
    bpl.s .decale
    moveq #0,d0
    rept 3
    move.b (a4)+,d0
    move.b (a5,d0.w),d3
    rol.l #8,d3
    endr
    move.b (a4),d0
    move.b (a5,d0.w),d3
.decale
    ror.l d4,d3
    move.l d1,d0
    and.l d5,d0
    eor.l d0,d1
    not.l d0
    movep.l 0(a0),d2
    and.l d0,d2
    move.l d3,d0
    and.l d5,d0
    or.l d0,d2
    movep.l d2,0(a0)
    tst.l d1
    beq.s .suite
    eor.l d0,d3
    rol.l #8,d3
    not.l d1
    movep.l 0(a1),d2
    and.l d1,d2
    or.l d3,d2
    movep.l d2,0(a1)
.suite
    dbra d7,.bloc
    lea 160(a6),a6
    subq.w #1,LignesBram
    bpl .ligne
    movem.l (sp)+,a5-a6
    rts
Fenetres
    dc.l $ffffffff,$7f7f7f7f,$3f3f3f3f,$1f1f1f1f
    dc.l $0f0f0f0f,$07070707,$03030303,$01010101
Colonnes
col set 0
    rept 20
    dc.w col,col+1,col+1,col+8
col set col+8
    endr
