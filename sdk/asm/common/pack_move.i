; Repousser un flux interne en haut de son tampon avant le dépliage.
; A0 et A1 sont les fins exclusives paires de la source et de sa copie.
; La destination est au-dessus de la source ou confondue avec elle.
; L'argument est le nombre pair d'octets, bourrage compris. A0 et A1
; reviennent aux débuts des deux zones. Détruit D0-D1 et CCR.
NgPackMove macro
    move.l #(\1)/2,d0
    moveq #15,d1
    and.w d0,d1
    beq.s .blocks\@
    subq.w #1,d1
.tail\@
    move.w -(a0),-(a1)
    dbra d1,.tail\@
.blocks\@
    lsr.l #4,d0
    beq.s .end\@
.copy\@
    rept 8
    move.l -(a0),-(a1)
    endr
    subq.l #1,d0
    bne.s .copy\@
.end\@
    endm
