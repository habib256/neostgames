; 1 changement de quartier, 2 retour au centre, 3 après le roi,
; 4 sortie vers le phare, 5 attente de la fin du film des quais.
PasScene dc.w 0
PasBram dc.w 0
SortDuVal
    moveq #3,d0
    bra.s QuitteScene
VersLaTour
    moveq #4,d0
    bra.s QuitteScene
SortDuLieu
    moveq #1,d0
QuitteScene
    move.w d0,PasScene
    bsr ClasseLieu
    clr.w AvanceRaid
    clr.w PasDroite
    clr.w PieceLibre
    clr.w Charge
    clr.w Gel
    clr.w Hauteur
    clr.w Protection
    clr.w Action
    clr.w Etat
    clr.w Elan
    clr.w PasBram
    clr.l Scores
    clr.l Scores+4
    move.w #1,Sens
    move.w #16,Pose
    rts

PasDeScene
    ; À la sortie du duel, un dernier regard vers la mer avant le phare.
    cmp.w #4,PasScene
    bne.s .marche
    move.w PasBram,d0
    cmp.w #64,d0
    bhs.s .marche
    addq.w #1,PasBram
    jsr GesteVisiere
    move.w d0,Pose
    rts
.marche
    addq.w #2,X
    addq.w #1,PasBram
    move.w PasBram,d0
    and.w #31,d0
    lsr.w #1,d0
    bcc.s .pair
    add.w #224,d0
.pair
    add.w #16,d0
    move.w d0,Pose
    cmp.w #2,PasScene
    beq.s .entre
    cmp.w #356,X
    blt .fin
    cmp.w #3,PasScene
    bne.s .tour
    move.w #5,PasScene
    move.w #1,Transition
    rts
.tour
    cmp.w #4,PasScene
    bne.s .suivant
    clr.w PasScene
    bra LargueAmarres
.suivant
    ; La patrouille se place par rapport au point d'arrivée de Bram.
    move.w #160,X
    tst.w Port
    beq.s .route
    bsr PasseQuartier
    bra.s .page
.route
    addq.w #1,Secteur
    clr.w Vague
    jsr Renforts
.page
    tst.w Panneau
    bne.s .fin
    bra.s EntreScene
.entre
    cmp.w #160,X
    blt .fin
    clr.w PasScene
    clr.w Pose
    clr.w Etat
    clr.b FrontFeu
    st Feu
    clr.l Scores
    clr.l Scores+4
.fin
    rts

EntreScene
    move.w #2,PasScene
    move.w #-32,X
    move.w #1,Sens
    clr.w PasBram
    move.w #16,Pose
    rts

; Aux deux bords, fabriquer la liste décalée sans écrire dans l'écran.
; Le même lecteur que pour l'archer ignore les mots hors de la ligne.
BramAuBord
    move.w X,d6
    sub.w #29,d6
    move.w d6,d4
    asr.w #4,d4
    lsl.w #3,d4
    and.w #15,d6
    move.w #140*160,d0
    add.w d4,d0
    move.l Dos,a0
    adda.w d0,a0
    move.l a0,-(sp)
    move.w d4,-(sp)
    jsr CadreNain
    move.w (sp),d4
    cmp.w #120,d4
    bhi.s .bord
    addq.l #6,sp
    jmp NainRapide
.bord
    move.w #140*160,(a2,d1.w)
    tst.w d4
    bmi.s .gauche
    add.w #120,(a2,d1.w)
.gauche
    move.w #2,2(a2,d1.w)
    move.w #-1,DerniereCle
    lea CachePose,a2
    lea BlocsActifs,a3
.ligne
    move.w (a5)+,d1
    lea LignesActives+32768,a4
    adda.w d1,a4
    move.l a3,a0
    moveq #3,d4
.colonne
    moveq #0,d1
    move.w (a4)+,d1
    add.l d1,d1
    lea (a3,d1.l),a1
    DecaleNain 0,1
    dbra d4,.colonne
    move.l a3,a1
    DecaleNain 0,1
    add.w #120,d5
    dbra d7,.ligne
    move.w #-1,(a2)
    move.w (sp)+,d5
    move.l (sp)+,a0
    lea CachePose,a1
    jmp RogneCache
