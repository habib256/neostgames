; Une pose entre dans la liste au douzième pas. La tenir davantage
; augmente son prix sans créer une deuxième entrée. D0 = indice doublé
; dans FigureT. Détruit D0-D1, A0.
ValideFigure
    move.w NbPrises,d1
    add.w d1,d1
    lea Prises,a0
    lsr.w #1,d0
    move.w d0,(a0,d1.w)
    addq.w #1,NbPrises
    cmp.w #4,d0
    bhs.s .haute
    or.w #1,Familles
    rts
.haute
    or.w #2,Familles
    rts

; Les durées et l'ordre appartiennent au même saut. Conserve tout.
OublieFigures
    clr.w Figure
    clr.w FigureEnCours
    clr.w NbPrises
    clr.w Familles
    clr.l FigureT+2
    clr.l FigureT+6
    clr.l FigureT+10
    rts

; Chaque multiplicateur et malus dépend de la figure qui précède
; réellement la suivante. Détruit D0-D5 et A0-A2.
PaieFigures
    move.w NbPrises,d5
    beq.s .fin
    subq.w #1,d5
    lea Prises,a2
.pose
    move.w (a2)+,d3
    move.w d3,d4
    add.w d4,d4
    lea FigureT,a1
    move.w (a1,d4.w),d0
    lsl.w #2,d4
    lea Figures-8,a1
    adda.w d4,a1
    mulu (a1)+,d0
    move.w (a1)+,d2
    move.l (a1),a0
    moveq #C_SAISIES,d1
    cmp.w #4,d3
    blo.s .paye
    moveq #C_PLANES,d1
.paye
    bsr Exploit
    dbra d5,.pose
.fin
    rts

; D0.L = points réellement gagnés entre le contact et la fin du calcul,
; avec les multiplicateurs, la relance et les primes de réception.
; Préparer une seule fois les seize caractères. Détruit D0-D4 et A0-A1.
NoteGain
    move.l d0,GainSaut
    move.w #45,DureeGain
    lea GainFigure,a0
    tst.w Reprises
    beq.s .lien
    lea GainBis,a0
.lien
    cmp.w #3,Familles
    bne.s .nom
    lea GainLien,a0
.nom
    lea TexteGain+2,a1
    move.l (a0)+,(a1)+
    move.l (a0),(a1)+
    addq.l #8,a1
    moveq #6,d1
    bsr Chiffre
    ; Placer le signe plus juste avant le premier chiffre.
    lea TexteGain+10,a1
    moveq #5,d1
.zero
    move.b #' ',(a1)+
    cmp.b #' ',(a1)
    dbne d1,.zero
    move.b #'&',-(a1)
    rts

; Affichage à droite du multiplicateur, sous le ciel conservé. Le message
; principal (danger, réception, objectif) reste toujours disponible.
; Détruit D0-D5, D7 et A0-A3.
IndicationVol
    tst.w Chute
    bne .fin
    move.w Figure,d0
    bne.s .pose
    move.w NbPrises,d1
    beq.s .gain
    add.w d1,d1
    lea Prises-2,a0
    move.w (a0,d1.w),d0
.pose
    clr.w DureeGain
    add.w d0,d0
    lea FigureT,a0
    move.w (a0,d0.w),d1
    mulu #6,d0
    lea NomsPoses-12,a0
    adda.w d0,a0
    lea TexteGain+2,a1
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.l (a0),(a1)+
    moveq #0,d5
    cmp.w #TENUE,d1
    bhs.s .valide
    st d5
    ; Un point par palier de trois pas, puis une coche dorée.
    and.l #15,d1
    divu #3,d1
    lsl.w #2,d1
    lea AttentePose,a0
    move.l (a0,d1.w),(a1)
    bra.s .montre
.valide
    move.l #'  + ',(a1)
    cmp.w #3,Familles
    bne.s .montre
    move.l #'LINK',(a1)
    bra.s .montre
.gain
    tst.w DureeGain
    beq.s .fin
    moveq #0,d5
.montre
    lea TexteGain+2,a0
    move.l Dos,a1
    lea (HAUT+CIEL_VIDE+1)*160+88(a1),a1
    move.w #160,d3
    moveq #15,d7
    bra EcritTexte
.fin
    rts

NomsPoses
    dc.b 'SHIELD GRAB ','THRONE      ','HAMMER      '
    dc.b 'SUPERDWARF  ','HANDSTAND   ','EAGLE       '
AttentePose dc.b '    ','.   ','..  ','... '
GainFigure dc.b 'TRICK   '
GainBis dc.b 'REPEAT  '
GainLien dc.b 'LINK    '
    even
