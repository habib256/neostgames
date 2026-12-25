; Inverse de Prediction.split_words. A0 = début des blocs, A1 = réserve
; distincte d'un demi-bloc. Adresses paires. D6.W = octets par bloc / 32
; moins un, D7.W = nombre de blocs moins un. Détruit D0-D1/D5/D7/A2-A3
; et CCR. A0 avance, A1 et D6 restent disponibles pour la région suivante.
NgInterleave
    ; Conserver la première moitié. À chaque MOVEP le dernier octet
    ; écrasé dans la seconde moitié a déjà été lu.
    movea.l a0,a2
    movea.l a1,a3
    move.w d6,d5
.keep
    rept 4
    move.l (a0)+,(a3)+
    endr
    dbra d5,.keep
    movea.l a1,a3
    move.w d6,d5
.merge
NgMergeOffset set 0
    rept 4
    move.l (a3)+,d0
    move.l (a0)+,d1
    movep.l d0,NgMergeOffset(a2)
    movep.l d1,NgMergeOffset+1(a2)
NgMergeOffset set NgMergeOffset+8
    endr
    lea 32(a2),a2
    dbra d5,.merge
    dbra d7,NgInterleave
    rts
