; Prologue à une image toutes les quatre VBL (cinq pour la poursuite). Les décalages
; du village, des berges et du muret ne seront générés qu'après le film.
; Les pages vidéo 3 et 4 contiennent provisoirement les listes de dessin.
Prologue
    move.w #$2700,sr
    move.l #AubeVbl,$70.w
    move.w #$2300,sr
    move.l Dos,a0
    adda.l #64000,a0
    lea ListesMatin,a1
    move.w #36864/2-1,d0
    bsr CopieListe
    lea FinListesMatin,a1
    move.w #(FinMatin-FinListesMatin)/2-1,d0
    bmi.s .film
    bsr CopieListe
.film
    lea FondMatin+32000,a4
    move.w SignalVbl,d6
    move.l Dos,a5
.image
    move.w (a4)+,d0
    bmi .fin
    move.w d0,-(sp)
    move.l a4,-(sp)
    move.l a5,-(sp)
    move.l a5,a0
    lea FondMatin,a1
    suba.l a6,a6
    move.w #199,d7
    jsr CopieRoute
    move.l (sp)+,a5
    move.l (sp)+,a4
    ; Octet haut, nombre de listes moins un. Bit 7, gros plan des
    ; poignets. Bit 6, poursuite. Bits 0 à 5, effet sonore à lancer à la prochaine VBL.
    tst.b 1(sp)
    bpl.s .acteurs
    lea BraceletMatin,a1
    lea 93*160+96(a5),a0
    moveq #79,d7
.portrait
    movem.l (a1)+,d0-d5/a2
    movem.l d0-d5/a2,(a0)
    movem.l (a1)+,d0-d5/a2
    movem.l d0-d5/a2,28(a0)
    lea 160(a0),a0
    dbra d7,.portrait
.acteurs
    lea MasquesMatin,a6
    moveq #0,d7
    move.b (sp),d7
.acteur
    move.w (a4)+,d4
    move.l a5,a0
    adda.w (a4)+,a0
    move.l Dos,a1
    adda.l #64000,a1
    moveq #0,d0
    move.w (a4)+,d0
    adda.l d0,a1
    movem.l a4-a5,-(sp)
    move.l a0,a5
    move.w (a1)+,d5
.ligne
    ; A5 est la première adresse interdite. La dernière retenue
    ; de décalage ne doit jamais passer à la ligne vidéo suivante.
    lea 160(a5),a5
    moveq #0,d3
    move.b (a1)+,d3
    bpl.s .debut
    addq.l #1,a1
    bra .suite
.debut
    moveq #0,d2
    move.b (a1)+,d2
    add.w d4,d2
    move.w d2,d0
    and.w #$01f0,d0
    lsr.w #1,d0
    lea -160(a5),a0
    adda.w d0,a0
    and.w #15,d2
    move.l a6,a3
.groupe
    cmpa.l a5,a0
    bhs.s .coupe
    move.l a3,a2
    moveq #0,d0
    move.w (a1)+,d0
    add.l d0,d0                    ; décalage en mots puis en octets
    lea (a6,d0.l),a3
.decale
    ; Les deux groupes adjacents fournissent le masque et les quatre
    ; plans. A6 désigne un groupe entièrement transparent aux deux bords.
    move.w (a2)+,d1
    swap d1
    move.w (a3)+,d1
    lsr.l d2,d1
    rept 4
    move.w (a2)+,d0
    swap d0
    move.w (a3)+,d0
    lsr.l d2,d0
    and.w d1,(a0)
    or.w d0,(a0)+
    endr
    lea -10(a3),a3
    subq.w #1,d3
    bpl.s .groupe
    cmp.w #-1,d3
    bne.s .suite
    tst.w d2
    beq.s .suite
    cmpa.l a5,a0
    bhs.s .suite
    move.l a3,a2
    move.l a6,a3
    bra.s .decale
.coupe
    addq.w #1,d3
    add.w d3,d3
    adda.w d3,a1
.suite
    dbra d5,.ligne
    movem.l (sp)+,a4-a5
    dbra d7,.acteur
    ; Allonger la pose sans changer la distance parcourue par foulée.
    move.w (sp)+,d1
    btst #6,d1
    beq.s .attend
    addq.w #1,d6
.attend
    tst.b Touches+1
    bne.s .passe
    tst.b Touches+$1d
    bne.s .passe
    tst.b FrontFeu
    bne.s .passe
    move.w SignalVbl,d0
    sub.w d6,d0
    cmp.w #4,d0
    blo.s .attend
    addq.w #4,d6
    move.l a5,d0
    NgAfficheEcran
    ; Faire partir le son à la prise de la page, une seule fois.
    moveq #63,d0
    and.w d1,d0
    beq.s .affiche
    move.w d0,Bruit
.affiche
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
.passe
    ; Laisser sortir le joueur sans attendre la fin d'une pose.
    subq.w #4,d6
.fin
    ; Remplir une page noire avant de rendre les trois plages au décor.
    move.l Dos,a0
    adda.l #64000,a0
    move.l a0,d0
    move.w #7999,d1
.noir
    clr.l (a0)+
    dbra d1,.noir
.derniere
    ; Garder aussi la dernière pose à l'écran pendant quatre tops.
    move.w SignalVbl,d2
    sub.w d6,d2
    cmp.w #4,d2
    blo.s .derniere
    NgAfficheEcran
    move.l Dos,d0
    jsr Panorama
    move.w #$2700,sr
    move.l #Vertical,$70.w
    clr.b FrontFeu
    move.w SignalVbl,HorlogeJeu
    move.w #$2300,sr
    ; Les listes du moulin ne seront plus relues. Ranger le moulin
    ; à sa place définitive avant que les quais remplacent son aperçu.
    lea Intact,a1
    lea Village+40960,a0
    moveq #115,d7
    suba.l a6,a6
    jsr CopieRoute
    ifd LANCEUR
    lea Intact,a1
    lea NomChamps,a2
    bsr VueAttente
    endc
    rts
CopieListe
    move.w (a1)+,(a0)+
    dbra d0,CopieListe
    rts
AubeVbl
    addq.w #1,SignalVbl
    jsr Ballade
    movem.l d0-d7,-(sp)
    NgPalette PaletteMatin
    movem.l (sp)+,d0-d7
    rte
PaletteMatin incbin "out/matin.pal"
