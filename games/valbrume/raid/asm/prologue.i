; Prologue à 12,5 images/s, temporisé par la VBL PAL. Les décalages
; du village, des berges et du muret ne seront générés qu'après le film.
; Les pages vidéo 3 et 4 contiennent provisoirement les listes de dessin.
PasMatin dc.w 8,160,152,144,168,136,176
Prologue
    move.w #$2700,sr
    move.l #AubeVbl,$70.w
    move.w #$2300,sr
    move.l Dos,a0
    adda.l #64000,a0
    lea ListeB,a1
    move.w #4499,d0
    bsr CopieListe
    lea ListeC,a1
    move.w #12239,d0
    bsr CopieListe
    lea FondMatin+32000,a4
    move.w SignalVbl,d6
    move.l Dos,a5
.image
    move.w (a4)+,d0
    bmi .fin
    beq.s .fond
    move.w d0,Bruit
.fond
    move.l a4,-(sp)
    move.l a5,-(sp)
    move.l a5,a0
    lea FondMatin,a1
    suba.l a6,a6
    move.w #199,d7
    bsr CopieRoute
    move.l (sp)+,a5
    move.l (sp)+,a4
    lea MasquesMatin,a6
    move.w (a4)+,d7
.acteur
    move.l a5,a3
    adda.w (a4)+,a3
    move.l Dos,a1
    adda.l #64000,a1
    moveq #0,d0
    move.w (a4)+,d0
    adda.l d0,a1
    move.w (a1)+,d5
.bloc
    ; Treize bits de motif et trois de pas. Le code 7 introduit
    ; un déplacement libre, notamment pour le premier groupe.
    move.w (a1)+,d0
    move.w d0,d1
    and.w #7,d1
    cmp.w #7,d1
    beq.s .libre
    add.w d1,d1
    lea PasMatin(pc),a2
    adda.w (a2,d1.w),a3
    bra.s .motif
.libre
    adda.w (a1)+,a3
.motif
    move.l a3,a0
    lsr.w #3,d0
    mulu #10,d0
    lea (a6,d0.l),a2
    move.w (a2)+,d1
    swap d1
    move.w -2(a2),d1
    rept 2
    move.l (a0),d2
    and.l d1,d2
    or.l (a2)+,d2
    move.l d2,(a0)+
    endr
    dbra d5,.bloc
    dbra d7,.acteur
.attend
    tst.b Touches+1
    bne.s .fin
    tst.b Touches+$1d
    bne.s .fin
    tst.b FrontFeu
    bne.s .fin
    move.w SignalVbl,d0
    sub.w d6,d0
    cmp.w #4,d0
    blo.s .attend
    addq.w #4,d6
    move.l a5,d0
    NgAfficheEcran
    ; Le Shifter prend la nouvelle base à la trame suivante. Attendre
    ; cette VBL avant de réécrire la page encore en cours de balayage.
    move.w SignalVbl,d0
.libere
    cmp.w SignalVbl,d0
    beq.s .libere
    cmpa.l Dos,a5
    bne.s .premiere
    lea 32000(a5),a5
    bra .image
.premiere
    move.l Dos,a5
    bra .image
.fin
    ; Remplir une page noire avant de rendre les trois plages au décor.
    move.l Dos,a0
    adda.l #64000,a0
    move.l a0,d0
    move.w #7999,d1
.noir
    clr.l (a0)+
    dbra d1,.noir
    NgAfficheEcran
    bsr DecaleDecor
    move.l Dos,d0
    bsr Panorama
    move.w #$2700,sr
    move.l #Vertical,$70.w
    clr.b FrontFeu
    move.w SignalVbl,HorlogeJeu
    move.w #$2300,sr
    rts
CopieListe
    move.w (a1)+,(a0)+
    dbra d0,CopieListe
    rts
AubeVbl
    addq.w #1,SignalVbl
    bsr Ballade
    move.w #$354,$ffff8252.w
    move.w #$712,$ffff825e.w
    rte
