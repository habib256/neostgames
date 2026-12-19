; a0 cible, a1 source, a6.w écart source après chaque ligne, d7.w hauteur moins un.
; Avance a0/a1, détruit d0-d5/d7/a2-a5, préserve d6 et a6.
; Quatre transferts de 40 octets pour couvrir la largeur de l'écran.
NgCopie160
n set 0
    rept 4
    movem.l (a1)+,d0-d5/a2-a5
    movem.l d0-d5/a2-a5,n(a0)
n set n+40
    endr
    adda.w a6,a1
    lea 160(a0),a0
    dbra d7,NgCopie160
    rts

