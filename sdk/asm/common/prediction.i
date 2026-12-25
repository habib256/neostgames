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
    ifd NG_DELTA_ONLY
    ; Tables du sélecteur. Tous les voisins sont nuls.
    addq.l #2,a0
    move.w (a0)+,d3
    else
    move.w (a0)+,d1
    move.w (a0)+,d3
    lea (a3,d1.w),a4
    tst.w d1
    bmi.s .droite
    bne.s .gauche
    endc
.delta
    move.w (a3)+,d0
    add.w d0,(a2)+
    dbra d3,.delta
    bra.s .bloc
    ifnd NG_DELTA_ONLY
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
    endc
.fin
    rts
