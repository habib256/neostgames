; A0 = base paire, D0.L = longueur exacte. D0.L = 0 ou -1.
; Une validation par chargement. Vérifie les accès du lecteur de poses,
; sans supposer que le répertoire externe décrit un contenu correct.
NgValideAnim
    movem.l d1-d7/a1-a6,-(sp)
    cmp.l #20,d0
    blo .erreur
    cmp.l #67108864,d0
    bhi .erreur
    btst #0,d0
    bne .erreur
    cmp.l #$4e474131,(a0)
    bne .erreur
    moveq #0,d1
    move.w 4(a0),d1
    beq .erreur
    move.l d1,d2
    lsl.l #2,d2
    add.l #16,d2
    cmp.l d0,d2
    bhs .erreur
    cmp.l 16(a0),d2
    bne .erreur
    move.w 6(a0),d2
    cmp.w 10(a0),d2
    bls .erreur
    cmp.w #320,d2
    bhi .erreur
    moveq #15,d3
    and.w d2,d3
    bne .erreur
    move.w 8(a0),d3
    cmp.w 12(a0),d3
    bls .erreur
    cmp.w #200,d3
    bhi .erreur
    lsr.w #4,d2
    addq.w #1,d2
    mulu d3,d2
    move.w d2,d3
    add.w #15,d3
    lsr.w #4,d3
    add.w d3,d3
    moveq #0,d4
    move.b 14(a0),d4
    cmp.b #8,d4
    beq.s .format
    cmp.b #16,d4
    bne .erreur
.format
    cmp.b #1,15(a0)
    bhi .erreur
    movea.l d0,a6
    lea 16(a0),a1
    subq.w #1,d1
.pose
    move.l a6,d0
    move.l (a1)+,d7
    move.l d0,d6
    tst.w d1
    beq.s .borne
    move.l (a1),d6
    btst #0,d6
    bne .erreur
    cmp.l d0,d6
    bhi .erreur
.borne
    sub.l d7,d6
    bls .erreur
    tst.b 15(a0)
    bne.s .sparse
    move.w d2,d5
    mulu #10,d5
    mulu d4,d5
    cmp.l d6,d5
    bne .erreur
    bra .suite
.sparse
    cmp.l #65536,d6
    bhi .erreur
    lea (a0,d7.l),a2
    movea.l a2,a3
    move.l d4,d7
    add.w d7,d7
    move.w d4,d5
    subq.w #1,d5
.phase
    lea (a2,d7.l),a4
    add.l d3,d7
    cmp.l d6,d7
    bhi .erreur
    moveq #0,d0
    move.w (a3)+,d0
    add.l d3,d0
    cmp.l d7,d0
    bne .erreur
    ; Compter exactement les bits utiles, sans le remplissage de fin.
    movea.l d6,a5
    move.w d2,d0
.mot
    move.w (a4)+,d6
    ; La sentinelle évite un compteur supplémentaire.
    swap d6
    move.w #$8000,d6
.bit
    add.l d6,d6
    bcc.s .vide
    add.l #10,d7
.vide
    subq.w #1,d0
    beq.s .fin
    cmp.l #$80000000,d6
    bne.s .bit
    bra.s .mot
.fin
    move.l a5,d6
    dbra d5,.phase
    cmp.l d6,d7
    bne .erreur
.suite
    dbra d1,.pose
    moveq #0,d0
    bra.s .retour
.erreur
    moveq #-1,d0
.retour
    movem.l (sp)+,d1-d7/a1-a6
    rts
