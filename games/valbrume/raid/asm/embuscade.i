; Annonce de quartier affichée à la place du nom du lieu : 3 à 8 pour
; un ouvrage forcé, 9 à 13 pour un exploit du décor, 14 pour une
; patrouille distancée.
AlertePort dc.w 0

; Dix caractères entre les deux séries de gemmes. La ligne est
; restaurée sur les quatre pages par la clé du bandeau.
ConsignePort
    move.w AlertePort,d0
    subq.w #3,d0
    mulu #10,d0
    lea .titres(pc),a2
    adda.w d0,a2
    move.l Dos,a0
    lea 17*160+72(a0),a0
    moveq #9,d7
    bra TexteVoyage
.titres dc.b ' THUNDER  ',' CREW LATE',' NO BOMBS ',' ROCKFALL ',' GATE SHUT',' THUNDER  '
    dc.b ' NO FUSES ',' HOT STEEL',' ICE STORM',' GATE SHUT',' FIRE OUT ','CLEAR RUN '

; Trait du chronomètre des quais, sous la ligne de texte. Les derniers
; seize pixels changent de couleur.
DelaiEscorte
    move.w ChronoQuai,d0
    lsr.w #2,d0
    move.w d0,d3
    addq.w #1,d0
    lsr.w #1,d0
    move.l Dos,a0
    lea 29*160+72(a0),a0
    moveq #4,d7
.groupe
    moveq #0,d1
    tst.w d0
    ble.s .trace
    moveq #-1,d1
    moveq #16,d2
    sub.w d0,d2
    ble.s .trace
    lsl.w d2,d1
.trace
    move.w d1,-156(a0)
    move.w d1,-154(a0)
    move.w d1,4(a0)
    move.w d1,6(a0)
    sub.w #16,d0
    addq.l #8,a0
    dbra d7,.groupe
    cmp.w #32,d3
    bhi.s .fin
    clr.w -196(a0)
    clr.w -36(a0)
.fin
    rts
