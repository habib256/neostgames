; Deux indices par octet, pixel gauche dans les quatre bits de poids fort.
; Construire la table une fois dans une réserve paire de NG_PAIRS_BYTES.
; A2 préservé. Détruit D0-D3/A3 et CCR.
    ifd NG_PAIRS_WIDE
NG_PAIRS_BYTES equ 4096
    else
NG_PAIRS_BYTES equ 1024
    endc
NgPairsInit
    movea.l a2,a3
    moveq #0,d0
    ; Déployer seulement les seize encres de droite.
.pair
    move.w d0,d1
    moveq #3,d3
.plane
    lsr.w #1,d1
    scs d2
    neg.b d2
    move.b d2,(a3)+
    dbra d3,.plane
    addq.b #1,d0
    cmp.b #16,d0
    blo.s .pair
    ; Réutiliser ces mêmes longs pour les deux encres du couple.
    moveq #4,d0
.left
    move.l (a2,d0.w),d1
    add.l d1,d1
    moveq #0,d2
.right
    move.l (a2,d2.w),d3
    or.l d1,d3
    move.l d3,(a3)+
    addq.w #4,d2
    cmp.w #64,d2
    blo.s .right
    addq.w #4,d0
    cmp.w #64,d0
    blo.s .left
    ifd NG_PAIRS_WIDE
    ; Les trois autres tables suppriment les décalages au fil de l'image.
    move.w #767,d0
.shift
    move.l -1024(a3),d1
    lsl.l #2,d1
    move.l d1,(a3)+
    dbra d0,.shift
    endc
    rts

NgPairsIndex macro
    moveq #0,d0
    move.b (a0)+,d0
    ifd NG_PAIRS_WIDE
    add.w d0,d0
    add.w d0,d0
    else
    lsl.w #2,d0
    endc
    endm

NgPairsByte macro
    NgPairsIndex
    ifd NG_PAIRS_WIDE
    move.l (a5,d0.w),\1
    NgPairsIndex
    or.l (a4,d0.w),\1
    NgPairsIndex
    or.l (a3,d0.w),\1
    NgPairsIndex
    or.l (a2,d0.w),\1
    else
    move.l (a2,d0.w),\1
    rept 3
    NgPairsIndex
    lsl.l #2,\1
    or.l (a2,d0.w),\1
    endr
    endc
    endm

; A0 source, A1 destination identique ou distincte, A2 table paire.
; D7.W = nombre de groupes de 16 pixels moins un. Détruit D0-D2/D7 et CCR.
NgPairs
    ifd NG_PAIRS_WIDE
    movem.l a3-a5,-(sp)
    lea 1024(a2),a3
    lea 2048(a2),a4
    lea 3072(a2),a5
    endc
.group
    ; Les huit octets de la source sont consommés avant le premier MOVEP.
    NgPairsByte d1
    NgPairsByte d2
    movep.l d1,0(a1)
    movep.l d2,1(a1)
    addq.l #8,a1
    dbra d7,.group
    ifd NG_PAIRS_WIDE
    movem.l (sp)+,a3-a5
    endc
    rts
