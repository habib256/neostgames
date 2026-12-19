; A0 = page, A1 = police, A2 = prochain caractère préparé.
; D0.W = nombre restant, D1.W = budget, D2.W = encre.
NgText
    cmp.w d0,d1
    bls.s .borne
    move.w d0,d1
.borne
    tst.w d1
    beq.s .fin
    sub.w d1,d0
    movem.l d0-d1,-(sp)
    move.w d1,d7
    subq.w #1,d7
.suite
    move.w (a2)+,d0
    moveq #0,d1
    move.b (a2)+,d1
    moveq #0,d3
    move.b (a2)+,d3
    bsr NgGlyph
    dbra d7,.suite
    movem.l (sp)+,d0-d1
.fin
    rts

; D0.W/D1.W = coin supérieur gauche, D2.W = couleur, D3.W = indice.
; Les lignes sont alignées à gauche dans un octet. Un décalage sur 32 bits
; produit les masques de deux groupes voisins, sans toucher les pixels vides.
NgFontBit macro
    btst #\1,d2
    beq.s .clear\@
    or.w d5,(a5)+
    bra.s .done\@
.clear\@
    and.w d6,(a5)+
.done\@
    endm
NgGlyph
    cmp.w #320,d0
    bhs .fin
    cmp.w #192,d1
    bhi .fin
    movem.l d0-d7/a3-a5,-(sp)
    mulu #160,d1
    move.w d0,d4
    and.w #$fff0,d4
    lsr.w #1,d4
    add.w d4,d1
    lea (a0,d1.w),a3
    and.w #15,d0
    lsl.w #3,d3
    lea (a1,d3.w),a4
    moveq #7,d7
.ligne
    moveq #0,d5
    move.b (a4)+,d5
    beq.s .avance
    lsl.w #8,d5
    swap d5
    lsr.l d0,d5
    swap d5
    movea.l a3,a5
    bsr.s .plan
    cmp.w #152,d4
    beq.s .avance
    swap d5
    tst.w d5
    beq.s .avance
    lea 8(a3),a5
    bsr.s .plan
.avance
    lea 160(a3),a3
    dbra d7,.ligne
    movem.l (sp)+,d0-d7/a3-a5
.fin
    rts
.plan
    move.w d5,d6
    not.w d6
    ; Dérouler les quatre plans pour éviter un compteur par demi-glyphe.
    NgFontBit 0
    NgFontBit 1
    NgFontBit 2
    NgFontBit 3
    rts

; D3.L = score non signé, D4.W = nombre de chiffres, D5.W = pas.
; D0.W = abscisse du chiffre des unités. Deux divisions de 16 bits
; évitent le débordement de quotient pour les grands scores.
NgScore
    cmp.w #10,d4
    bhi.s .fin
    tst.w d4
    beq.s .fin
    subq.w #1,d4
.chiffre
    move.l d3,d6
    clr.w d6
    swap d6
    divu #10,d6
    move.w d6,d7
    move.w d3,d6
    divu #10,d6
    swap d7
    move.w d6,d7
    swap d6
    move.w d6,d3
    bsr NgGlyph
    move.l d7,d3
    sub.w d5,d0
    dbra d4,.chiffre
.fin
    rts
