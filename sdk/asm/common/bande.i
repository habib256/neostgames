; D0.W = X dans la période, D7.W = hauteur - 1, A0 = écran, A1 = 16 phases.
; Inclure aussi cylindre.i avec la même largeur. Détruit D0-D5/D7/A0/A2-A6.
; NgBloc lit une image linéaire en A2, sans défilement.
NgBande
    move.w d0,d2
    and.w #15,d2
    move.w d7,d1
    addq.w #1,d1
    ifd NG_PANO_320
    mulu #192,d1
    else
    mulu #288,d1
    endc
    mulu d1,d2
    bsr NgFenetre
    bra NgCopie

; Copies sans bouclage pour la publication du fond.
NgBloc
ngBlocI set 0
    rept 4
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,ngBlocI(a0)
ngBlocI set ngBlocI+40
    endr
    lea 160(a0),a0
    dbra d7,NgBloc
    rts
