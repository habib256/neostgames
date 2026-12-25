; Banque NGTool sparse, même géométrie que Silhouette. D0.W = X signé,
; D1.W = groupes (marge comprise), D2.W = hauteur, A0 = début de ligne,
; A1 = banque paire. Détruit D0-D7/A0-A3. Cadrage vertical par l'appelant.
NgSparse
    cmp.w #320,d0
    bge .fin
    ifd NG_CLIP
    move.w d2,d5
    moveq #0,d7
.phase
    endc
    ifd NG_SPRITE_PAIRS
    moveq #14,d3
    and.w d0,d3
    else
    moveq #15,d3
    and.w d0,d3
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
    and.w #$fff0,d0
    asr.w #1,d0
    ; La sentinelle sort dans X au rechargement. MOVE préserve X.
    ifd NG_CLIP
    move.w d5,d2
    endc
    move.w #$8000,d5
    ifd NG_CLIP
    tst.w d7
    bne .skip
.draw
    endc
    subq.w #1,d2
    moveq #20,d7
    sub.w d1,d7
    bmi.s .ligne
    lsl.w #3,d7
    cmp.w d7,d0
    bhi.s .ligne
    adda.w d0,a0
    subq.w #1,d1
.rapide
    move.w d1,d3
.bloc
    ; Une sentinelle seule donne zéro ET une retenue. Un groupe vide
    ; ordinaire n'a donc besoin que du premier branchement.
    add.w d5,d5
    bcc.s .vide
    beq.s .reload
.present
    move.w (a1)+,d4
    beq.s .opaque
    move.w d4,d6
    swap d4
    move.w d6,d4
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
.reload
    move.w (a2)+,d5
    addx.w d5,d5
    bcs.s .present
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
    bcc.s .suite
    beq.s .reloadEdge
.bit
    cmp.w #160,d7
    bhs.s .hors
    lea (a0,d7.w),a3
    move.w (a1)+,d4
    beq.s .plein
    move.w d4,d6
    swap d4
    move.w d6,d4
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
.reloadEdge
    move.w (a2)+,d5
    addx.w d5,d5
    bcs.s .bit
    bra.s .suite

    ifd NG_CLIP
; Comme NgSparse, avec A0 = page entière et Y signé dans D3.W.
.clip
    bsr NgClipRows
    tst.w d5
    bne .phase
    rts

; D7.W groupes avant la première ligne visible. Pour chaque mot complet
; de la carte, effacer un bit par groupe stocké et sauter ses dix octets.
.skip
    cmp.w #16,d7
    blo.s .partial
    move.w (a2)+,d4
    beq.s .empty
.stored
    lea 10(a1),a1
    move.w d4,d3
    subq.w #1,d3
    and.w d3,d4
    bne.s .stored
.empty
    sub.w #16,d7
    bne.s .skip
    bra .draw
.partial
    ; Consommer 1 à 15 bits en gardant la sentinelle du lecteur normal.
    subq.w #1,d7
.shift
    add.w d5,d5
    bne.s .consume
    move.w (a2)+,d5
    addx.w d5,d5
.consume
    bcc.s .absent
    lea 10(a1),a1
.absent
    dbra d7,.shift
    bra .draw
NgSparseClip equ .clip
    endc
