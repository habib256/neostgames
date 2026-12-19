; Ruban ST quatre plans. Largeur multiple de 16. Les 336 premiers pixels
; sont répétés à droite sur chaque ligne (fenêtre et retenue du décalage).
; A0 = phase initiale puis sept phases contiguës, D0.W = mots par phase
; (5..32767). Détruit A0-A1, D0-D3 et CCR. Hors boucle vidéo.
NgRibbonInit
    movea.l a0,a1
    adda.w d0,a1
    adda.w d0,a1
    moveq #6,d3
.phase
    move.w d0,d2
    subq.w #5,d2
.mot
    move.w (a0)+,d1
    swap d1
    move.w 6(a0),d1
    rol.l #2,d1
    swap d1
    move.w d1,(a1)+
    dbra d2,.mot
    ; Ultime groupe de garde, jamais visible. Ne pas dépasser la source.
    addq.l #8,a0
    clr.l (a1)+
    clr.l (a1)+
    dbra d3,.phase
    rts

; A0 = première colonne de la phase, A1 = écran à la ligne cible.
; D0.W = pas source moins 160, D1.W = hauteur moins un.
; A0,A1,D1-D7,A2-A5 et CCR détruits. 4 x 10 longs par ligne.
; Environ 780 cycles/ligne sur 68000, hors contention, appels et interruptions.
NgRibbon
.ligne
    movem.l (a0)+,d2-d7/a2-a5
    movem.l d2-d7/a2-a5,(a1)
    movem.l (a0)+,d2-d7/a2-a5
    movem.l d2-d7/a2-a5,40(a1)
    movem.l (a0)+,d2-d7/a2-a5
    movem.l d2-d7/a2-a5,80(a1)
    movem.l (a0)+,d2-d7/a2-a5
    movem.l d2-d7/a2-a5,120(a1)
    adda.w d0,a0
    lea 160(a1),a1
    dbra d1,.ligne
    rts

; A1 = début d'une zone 320 x 48. A2 = liste de couples X signé, source/2
; (mots, terminée par X=32767). A3 = alphabet, glyphes 48 x 27 prédécalés
; par pas de 2 px. A4 = 128 mots de décalage Y en octets, D6.W = phase
; de la vague en pixels pairs. Écrase D0-D7/A0-A1/A2/A5-A6 et CCR.
; Chaque glyphe est ajouté par OU. Les bords sont coupés au groupe de 16.
NgWaveLetters
    lea 7680(a1),a0
    moveq #0,d0
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    moveq #0,d5
    moveq #0,d7
    movea.l d0,a5
    movea.l d0,a6
    ; 20 x 12 x 32 octets.
    moveq #19,d7
.vide
    rept 12
    movem.l d0-d5/a5-a6,-(a0)
    endr
    dbra d7,.vide
.lettre
    move.w (a2)+,d0
    cmp.w #32767,d0
    beq .fin
    moveq #0,d1
    move.w (a2)+,d1
    add.l d1,d1
    movea.l a3,a0
    adda.l d1,a0
    move.w d0,d1
    sub.w d6,d1
    and.w #254,d1
    movea.l a1,a5
    adda.w (a4,d1.w),a5
    asr.w #4,d0
    moveq #3,d2
    tst.w d0
    bpl.s .droite
    add.w d0,d2
    lsl.w #3,d0
    suba.w d0,a0
    bra.s .copie
.droite
    moveq #20,d1
    sub.w d0,d1
    cmp.w d2,d1
    bge.s .place
    move.w d1,d2
.place
    lsl.w #3,d0
    adda.w d0,a5
.copie
    moveq #26,d7
    cmp.w #3,d2
    beq.s .trois
    cmp.w #2,d2
    beq.s .deux
.un
    move.l (a0)+,d0
    move.l (a0)+,d1
    or.l d0,(a5)
    or.l d1,4(a5)
    lea 16(a0),a0
    lea 160(a5),a5
    dbra d7,.un
    bra .lettre
.deux
    movem.l (a0)+,d0-d3
    or.l d0,(a5)
    or.l d1,4(a5)
    or.l d2,8(a5)
    or.l d3,12(a5)
    addq.l #8,a0
    lea 160(a5),a5
    dbra d7,.deux
    bra .lettre
.trois
    movem.l (a0)+,d0-d5
    or.l d0,(a5)
    or.l d1,4(a5)
    or.l d2,8(a5)
    or.l d3,12(a5)
    or.l d4,16(a5)
    or.l d5,20(a5)
    lea 160(a5),a5
    dbra d7,.trois
    bra .lettre
.fin
    rts
