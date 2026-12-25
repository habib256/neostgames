; Les blocs absents de la banque miroir sont retournés dans un espace
; de dix octets par colonne. La paire suivante peut encore les lire.
RetourneBloc
    move.l a0,d3
    lea BlocsActifs,a0
    adda.l d1,a0
ReflechitBloc
    move.l a2,d4
    lea Inverse,a2
    moveq #0,d2
    rept 5
    move.b (a0)+,d2
    move.b (a2,d2.w),1(a1)
    move.b (a0)+,d2
    move.b (a2,d2.w),(a1)
    addq.l #2,a1
    endr
    lea -10(a1),a1
    move.l d3,a0
    move.l d4,a2
    rts
