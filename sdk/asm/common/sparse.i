; Banque NGTool sparse, même géométrie que Silhouette. D0.W = X signé,
; D1.W = groupes (marge comprise), D2.W = hauteur, A0 = début de ligne,
; A1 = banque paire. Détruit D0-D7/A0-A3. Cadrage vertical par l'appelant.
NgSparse
    cmp.w #320,d0
    bge .fin
    move.w d0,d3
    ifd NG_SPRITE_PAIRS
    and.w #14,d3
    else
    and.w #15,d3
    add.w d3,d3
    endc
    moveq #0,d4
    move.w (a1,d3.w),d4
    adda.l d4,a1
    movea.l a1,a2
    move.w d1,d3
    mulu d2,d3
    add.w #15,d3
    lsr.w #4,d3
    add.w d3,d3
    adda.w d3,a1
    asr.w #4,d0
    lsl.w #3,d0
    ; La sentinelle sort dans X au rechargement. MOVE préserve X.
    move.w #$8000,d5
    subq.w #1,d2
    move.w d1,d3
    lsl.w #3,d3
    move.w #160,d7
    sub.w d3,d7
    bmi .ligne
    cmp.w d7,d0
    bhi .ligne
    adda.w d0,a0
    subq.w #1,d1
.rapide
    move.w d1,d3
.bloc
    add.w d5,d5
    bne.s .present
    move.w (a2)+,d5
    addx.w d5,d5
.present
    bcc.s .vide
    move.w (a1)+,d4
    beq.s .opaque
    swap d4
    move.w -2(a1),d4
    rept 2
    move.l (a0),d6
    and.l d4,d6
    or.l (a1)+,d6
    move.l d6,(a0)+
    endr
    dbra d3,.bloc
    bra.s .avance
.opaque
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    dbra d3,.bloc
    bra.s .avance
.vide
    addq.l #8,a0
    dbra d3,.bloc
.avance
    adda.w d7,a0
    dbra d2,.rapide
    rts
.ligne
    move.w d0,d7
    move.w d1,d3
    subq.w #1,d3
.groupe
    ; Les bits de présence se suivent sans remplissage entre lignes.
    add.w d5,d5
    bne.s .bit
    move.w (a2)+,d5
    addx.w d5,d5
.bit
    bcc.s .suite
    cmp.w #160,d7
    bhs.s .hors
    lea (a0,d7.w),a3
    move.w (a1)+,d4
    beq.s .plein
    swap d4
    move.w -2(a1),d4
    rept 2
    move.l (a3),d6
    and.l d4,d6
    or.l (a1)+,d6
    move.l d6,(a3)+
    endr
    bra.s .suite
.plein
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)
    bra.s .suite
.hors
    lea 10(a1),a1
.suite
    addq.w #8,d7
    dbra d3,.groupe
    lea 160(a0),a0
    dbra d2,.ligne
.fin
    rts
