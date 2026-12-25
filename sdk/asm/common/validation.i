; A0 = base paire, D0.L = longueur exacte. D0.L = 0 ou -1.
; Une validation par chargement. Vérifie les accès du lecteur de poses,
; sans supposer que le répertoire externe décrit un contenu correct.
NgValideAnim
    movem.l d1-d7/a1-a6,-(sp)
    cmp.l #20,d0
    blo.s .invalid
    cmp.l #67108864,d0
    bhi.s .invalid
    btst #0,d0
    bne.s .invalid
    cmp.l #$4e474131,(a0)
    bne.s .invalid
    moveq #0,d1
    move.w 4(a0),d1
    beq.s .invalid
    move.l d1,d2
    lsl.l #2,d2
    add.l #16,d2
    cmp.l d0,d2
    bhs.s .invalid
    cmp.l 16(a0),d2
    bne.s .invalid
    move.w 6(a0),d2
    cmp.w 10(a0),d2
    bls.s .invalid
    cmp.w #320,d2
    bhi.s .invalid
    moveq #15,d3
    and.w d2,d3
    bne.s .invalid
    move.w 8(a0),d3
    cmp.w 12(a0),d3
    bls.s .invalid
    cmp.w #200,d3
    bhi.s .invalid
    lsr.w #4,d2
    addq.w #1,d2
    mulu d3,d2
    moveq #0,d4
    move.b 14(a0),d4
    cmp.b #8,d4
    beq.s .format
    cmp.b #16,d4
    beq.s .format
.invalid
    bra .erreur
.format
    lea 16(a0),a1
    subq.w #1,d1
    tst.b 15(a0)
    bne.s .sparse
    ; Pas constant, calculé une seule fois. La longueur exacte borne
    ; chaque addition, même pour une table d'offsets corrompue.
    mulu #10,d2
    mulu d4,d2
    move.l (a1),d3
.masked
    cmp.l (a1)+,d3
    bne.s .invalid
    add.l d2,d3
    cmp.l d0,d3
    bhi.s .invalid
    dbra d1,.masked
    bne.s .invalid
    bra .ok
.sparse
    cmp.b #1,15(a0)
    bne.s .invalid
    movea.l d0,a6
    move.w d2,d3
    add.w #15,d3
    lsr.w #4,d3
    add.w d3,d3
    neg.w d2
    and.w #15,d2
.pose
    move.l a6,d0
    move.l (a1)+,d7
    move.l d0,d6
    tst.w d1
    beq.s .borne
    move.l (a1),d6
    btst #0,d6
    bne.s .invalid
    cmp.l d0,d6
    bhi.s .invalid
.borne
    sub.l d7,d6
    bls.s .invalid
    cmp.l #65536,d6
    bhi.s .erreur
    lea (a0,d7.l),a2
    movea.l a2,a3
    moveq #0,d7
    move.b 14(a0),d7
    move.w d7,d5
    add.w d7,d7
    subq.w #1,d5
.phase
    lea (a2,d7.l),a4
    add.l d3,d7
    cmp.l d6,d7
    bhi.s .erreur
    moveq #0,d0
    move.w (a3)+,d0
    add.l d3,d0
    cmp.l d7,d0
    bne.s .erreur
    ; Commencer par le dernier mot pour écarter les bits de remplissage.
    ; Chaque tour de .bit efface exactement un bit à 1. Les mots nuls
    ; sautent la boucle et ne consomment aucun groupe dans la source.
    lea (a4,d3.w),a5
    move.w -(a5),d0
    lsr.w d2,d0
    bra.s .count
.mot
    move.w -(a5),d0
.count
    beq.s .vide
.bit
    move.w d0,d4
    subq.w #1,d4
    add.l #10,d7
    and.w d4,d0
    bne.s .bit
.vide
    cmpa.l a4,a5
    bhi.s .mot
    dbra d5,.phase
    cmp.l d6,d7
    bne.s .erreur
    dbra d1,.pose
.ok
    moveq #0,d0
    bra.s .retour
.erreur
    moveq #-1,d0
.retour
    movem.l (sp)+,d1-d7/a1-a6
    rts
