; Curseur indépendant : base, position, fin, durée restante.
NG_SEQUENCE_BYTES equ 14
; A0 = NGS1, D0.L = taille, D1.W = nombre de poses, A2 = curseur.
NgSequenceStart
    cmp.l #8,d0
    blo.s .erreur
    cmp.l #$4e475331,(a0)
    bne.s .erreur
    cmp.w #1,6(a0)
    bhi.s .erreur
    move.w 4(a0),d2
    beq.s .erreur
    mulu #10,d2
    addq.l #8,d2
    cmp.l d0,d2
    bne.s .erreur
    lea 8(a0),a1
    move.w 4(a0),d2
    subq.w #1,d2
.verifie
    cmp.w (a1),d1
    bls.s .erreur
    tst.w 2(a1)
    beq.s .erreur
    lea 10(a1),a1
    dbra d2,.verifie
    move.l a0,(a2)
    move.l a1,8(a2)
    lea 8(a0),a1
    move.l a1,4(a2)
    clr.w 12(a2)
    moveq #0,d0
    rts
.erreur
    moveq #-1,d0
    rts

; Un appel par pas. Événement et déplacement une seule fois à l'entrée.
NgSequenceUpdate
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    movea.l 4(a2),a1
    tst.w 12(a2)
    bne.s .pose
    cmpa.l 8(a2),a1
    blo.s .entree
    movea.l (a2),a1
    moveq #-1,d0
    tst.w 6(a1)
    beq.s .fin
    addq.l #8,a1
    move.l a1,4(a2)
.entree
    move.w 2(a1),12(a2)
    move.w 4(a1),d1
    move.w 6(a1),d2
    move.w 8(a1),d3
.pose
    moveq #0,d0
    move.w (a1),d0
    subq.w #1,12(a2)
    bne.s .fin
    add.l #10,4(a2)
.fin
    rts
