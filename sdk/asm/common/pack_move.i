; Repousser un flux interne en haut de son tampon avant le dépliage.
; A0 et A1 sont les fins exclusives paires de la source et de sa copie.
; La destination est au-dessus de la source ou confondue avec elle.
; L'argument est le nombre pair d'octets, bourrage compris. A0 et A1
; reviennent aux débuts des deux zones. Détruit D0-D1 et CCR.
NgPackMove macro
    ; Le reliquat et le nombre de blocs sont connus à l'assemblage.
    ; DBRA teste avant la première copie, y compris pour zéro mot.
    move.w #(((\1)/2)&15),d1
    bra.s .test\@
.tail\@
    move.w -(a0),-(a1)
.test\@
    dbra d1,.tail\@
    move.l #(\1)/32,d0
    beq.s .end\@
.copy\@
    rept 8
    move.l -(a0),-(a1)
    endr
    subq.l #1,d0
    bne.s .copy\@
.end\@
    endm
