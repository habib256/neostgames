; Effet monophonique sur C. Curseur = position, pas à lire, durée, priorité.
NG_YMFX_BYTES equ 10
; A0 = NGF1, D0.L = longueur, D1.W = priorité, A2 = curseur initialisé à zéro.
NgPlayFx
    cmp.l #8,d0
    blo.s .erreur
    cmp.l #$4e474631,(a0)
    bne.s .erreur
    move.w 4(a0),d2
    beq.s .erreur
    mulu #6,d2
    addq.l #8,d2
    cmp.l d0,d2
    bne.s .erreur
    lea 8(a0),a1
    move.w 4(a0),d2
    subq.w #1,d2
.verifie
    tst.w (a1)
    beq.s .erreur
    cmp.w #4095,2(a1)
    bhi.s .erreur
    cmp.b #31,4(a1)
    bhi.s .erreur
    cmp.b #15,5(a1)
    bhi.s .erreur
    addq.l #6,a1
    dbra d2,.verifie
    moveq #0,d0
    tst.w 4(a2)
    beq.s .accepte
    cmp.w 8(a2),d1
    blo.s .fin
.accepte
    move.w d1,8(a2)
    move.w 4(a0),4(a2)
    clr.w 6(a2)
    lea 8(a0),a1
    move.l a1,(a2)
    moveq #1,d0
.fin
    rts
.erreur
    moveq #-1,d0
    rts

; A0 = copie modifiable des registres 0..10 de la musique du pas courant.
; Aucun accès au matériel. Le programme transmet ensuite avec NgYm11.
NgYmFx
    tst.w 4(a2)
    beq.s .fin
    movea.l (a2),a1
    tst.w 6(a2)
    bne.s .mix
    move.w (a1),6(a2)
.mix
    move.b 7(a0),d0
    or.b #$24,d0
    move.w 2(a1),d1
    beq.s .bruit
    move.b d1,4(a0)
    lsr.w #8,d1
    move.b d1,5(a0)
    bclr #2,d0
.bruit
    tst.b 4(a1)
    beq.s .volume
    ; A ou B a déjà besoin du bruit : garder la période de la musique.
    move.b d0,d1
    and.b #$18,d1
    cmp.b #$18,d1
    bne.s .active
    move.b 4(a1),6(a0)
.active
    bclr #5,d0
.volume
    move.b d0,7(a0)
    move.b 5(a1),10(a0)
    move.b d0,d1
    and.b #$24,d1
    cmp.b #$24,d1
    bne.s .temps
    clr.b 10(a0)
.temps
    subq.w #1,6(a2)
    bne.s .fin
    addq.l #6,(a2)
    subq.w #1,4(a2)
.fin
    rts
