PatrouilleVallee
    move.w Secteur,d0
    subq.w #2,d0
    mulu #5,d0
    add.w Vague,d0
    subq.w #1,d0
    mulu #14,d0
    lea Escarmouches(pc),a0
    adda.w d0,a0
    ; Le type détermine aussi la pose du tireur pendant son entrée.
    move.l a0,-(sp)
    bsr ChoixTireur
    move.l (sp)+,a0
    lea Bande,a5
    moveq #3,d7
.place
    moveq #0,d0
    move.b (a0)+,d0
    ext.w d0
    moveq #1,d1
    tst.w d0
    bpl.s .gauche
    neg.w d0
    moveq #-1,d1
.gauche
    move.w d0,VieG(a5)
    move.w d1,DirG(a5)
    move.b (a0)+,TempsG+1(a5)
    move.b (a0)+,ChoixG+1(a5)
    bsr PlaceEntree
    lea TailleG(a5),a5
    dbra d7,.place
    move.b (a0)+,Assauts
    move.b (a0),Feintes
    bra Cible
