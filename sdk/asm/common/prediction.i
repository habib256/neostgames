    ifd NG_DELTA4_ONLY
; Lecteurs externes à pas constant. A0 = source, A2 = A0 + pas pair.
; D3.W = nombre de tours moins un. Entrer à +0/+4/+8/+12 pour
; restituer 4/3/2/1 mots au premier tour. Modifie A0/A2/D0/D3 et CCR.
NgDelta4
    rept 4
    move.w (a0)+,d0
    add.w d0,(a2)+
    endr
    ifne *-NgDelta4-16
    fail "Delta loop must be 16 bytes"
    endc
    dbra d3,NgDelta4
    rts
    else
; Inverse de Prediction#encoder. A0 table générée par l'hôte, A1 base
; de la zone paire, flux déjà déplié, avant relogement. Pas de tampon.
; Détruit A0/A2-A4 et D0-D3. Les références précèdent le mot produit.
NgRestaurePredictions
.bloc
    move.l (a0)+,d0
    beq.s .fin
    move.l a1,a2
    adda.l d0,a2
    moveq #0,d0
    move.w (a0)+,d0
    move.l a2,a3
    suba.l d0,a3
    move.w (a0)+,d1
    move.w (a0)+,d3
    lea (a3,d1.w),a4
    tst.w d1
    bmi.s .droite
    bne.s .gauche
.delta
    move.w (a3)+,d0
    add.w d0,(a2)+
    dbra d3,.delta
    bra.s .bloc
.gauche
    move.w (a4)+,d0
    move.w (a3)+,d1
    add.w d0,d0
    addx.w d1,d1
    eor.w d1,(a2)+
    dbra d3,.gauche
    bra.s .bloc
.droite
    move.w (a4)+,d0
    move.w (a3)+,d1
    lsr.w #1,d0
    roxr.w #1,d1
    eor.w d1,(a2)+
    dbra d3,.droite
    bra.s .bloc
.fin
    rts
    endc
