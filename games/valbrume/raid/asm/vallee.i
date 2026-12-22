; Campagne uniquement. Trois sabres et un tireur par ligne au maximum.
; Chaque triplet donne la vie signée (+ depuis la gauche), le retard
; en tops et l'index dans EnchaineG. Les deux derniers octets sont les
; masques de charge et de feinte. Zéro vie laisse le poste vacant.
Escarmouches
    ; Bois. Une flèche seule, puis l'arc couvert. Après la première
    ; bombe, les deux embusqués tentent une feinte sans tireur.
    dc.b  0,0,0,   0,0,0,   0,0,0,  -1, 0,0, 0,0
    dc.b  0,0,0,  -3,152,4,  0,0,0,   1, 0,0, 0,0
    dc.b -3,0,3,  -3,40,1,  0,0,0,  -1,62,0, 2,0
    dc.b  3,0,1,  -3,52,2,  0,0,0,   0, 0,0, 1,1
    dc.b -4,0,3,   3,85,1,  0,0,0,  -1,32,0, 1,0
    ; Ponts. Deux charges séparées, une mèche roulante, une tenaille
    ; à trois sans projectile, puis les deux menaces ensemble.
    dc.b -2,0,0,   2,132,1,  0,0,0,   0, 0,0, 3,0
    dc.b  3,0,3,  -2,64,5,  0,0,0,  -1,86,0, 0,0
    dc.b -3,0,2,   2,28,1, -2,76,0,  0, 0,0, 5,2
    dc.b  3,12,5, -4,0,3,   2,84,4, -1,46,0, 1,2
    dc.b -4,0,4,   3,42,2, -2,98,5,  1,68,0, 3,1
    ; Ville. Duel contre le garde de la porte, deux assauts de poudre
    ; de sens opposés, archer sous escorte, puis garde royale.
    dc.b -6,0,2,   0,0,0,   0,0,0,   0, 0,0, 0,0
    dc.b  3,0,4,  -2,64,6,  0,0,0,   1,22,0, 0,0
    dc.b -3,0,5,  -3,40,3,  2,22,3, -1,62,0, 2,0
    dc.b  4,56,1,  0,0,0,   0,0,0,  -1, 0,0, 1,1
    dc.b -5,0,5,   4,18,3,  2,40,5, -1,22,0, 3,1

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
