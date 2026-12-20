; L'orage en trois temps. La VBL charge chaque palette d'un seul bloc.
; Les éclairs évasés réutilisent les ramifications de la riposte simple.
Crepuscule
    dc.w $001,$002,$113,$225,$346,$456,$777,$012
    dc.w $023,$146,$101,$312,$532,$753,$775,$612
NuitSort
    dc.w $000,$001,$012,$124,$247,$467,$777,$002
    dc.w $014,$047,$102,$213,$435,$763,$777,$526
EclairSort
    dc.w $112,$223,$345,$467,$577,$677,$777,$235
    dc.w $246,$477,$313,$524,$645,$764,$777,$735

DessineTempete
    ; Effacer les effets sur la seule page qui les a portés. Le cache
    ; du fond de combat reste intact, y compris au pied de la couronne.
    move.w Page,d0
    lea Ciels,a0
    clr.w (a0,d0.w)
    lea AnciensArcs,a0
    clr.w (a0,d0.w)
    add.w d0,d0
    lea Vues,a0
    move.l #-1,(a0,d0.w)
    move.w Tempete,d0
    cmp.w #24,d0
    bhs.s .tonnerre
    ; Convergence des étincelles, puis descente accélérée du marteau.
    move.w #96,d5
    sub.w d0,d5
    sub.w d0,d5
    moveq #94,d4
    bsr CercleSort
    move.w Tempete,d0
    cmp.w #5,d0
    blo .fin
    subq.w #5,d0
    muls d0,d0
    lsr.w #3,d0
    add.w #32,d0
    bra MarteauCeleste
.tonnerre
    move.w FinSort,d1
    sub.w d0,d1
    cmp.w #12,d1
    bls.s .onde
    ; Une colonne centrale et jusqu'à deux paires qui s'écartent.
    move.w d0,d5
    sub.w #24,d5
    lsr.w #2,d5
    addq.w #2,d5
    moveq #10,d6
    bsr EclairCeleste
    move.w ForceSort,d4
    subq.w #1,d4
    beq.s .onde
.paire
    cmp.w #9,d5
    bhi.s .onde
    moveq #10,d6
    sub.w d5,d6
    bsr EclairCeleste
    moveq #10,d6
    add.w d5,d6
    bsr EclairCeleste
    addq.w #3,d5
    subq.w #1,d4
    bne.s .paire
.onde
    move.w Tempete,d5
    sub.w #24,d5
    lsl.w #2,d5
    add.w #22,d5
    move.w #147,d4
    bsr CercleSort
    cmp.w #34,Tempete
    bhs.s .fin
    move.w Tempete,d0
    add.w #59,d0
    bra.s MarteauCeleste
.fin
    rts

MarteauCeleste
    mulu #160,d0
    move.l Dos,a0
    adda.l d0,a0
    lea 72(a0),a0
    lea MasseCeleste,a1
    moveq #27,d7
    moveq #1,d6
    bsr.s .peint
    lea -16(a0),a0
    moveq #47,d7
    moveq #5,d6
.peint
    move.l a0,a2
    move.w d6,d5
.groupe
    move.w (a1)+,d0
    swap d0
    move.w -2(a1),d0
    and.l d0,(a2)
    move.l (a1)+,d1
    or.l d1,(a2)+
    and.l d0,(a2)
    move.l (a1)+,d1
    or.l d1,(a2)+
    dbra d5,.groupe
    lea 160(a0),a0
    dbra d7,.peint
    rts

; D6 = axe de la foudre en groupes de 16. D4-D6 sont préservés.
; Une âme blanche et une gaine azur sur chaque plan du Shifter.
Fourche macro
    move.w (a1)+,d0
    beq.s .vide\@
    move.w d0,d1
    lsl.w #2,d1
    or.w d0,d1
    eor.w d0,d1
    or.w d1,(a0)
    or.w d1,6(a0)
    not.w d0
    and.w d0,(a0)
    and.w d0,6(a0)
    not.w d0
    or.w d0,2(a0)
    or.w d0,4(a0)
.vide\@
    addq.l #8,a0
    endm
EclairCeleste
    move.w d6,d0
    subq.w #1,d0
    lsl.w #3,d0
    move.l Dos,a0
    lea 28*160(a0),a0
    adda.w d0,a0
    lea Orage,a1
    move.w Tempete,d0
    lsr.w #2,d0
    add.w d6,d0
    btst #0,d0
    beq.s .plein
    lea 576(a1),a1
.plein
    moveq #71,d7
.ligne
    rept 2
    Fourche
    Fourche
    lea 144(a0),a0
    endr
    dbra d7,.ligne
    rts

; D5 = rayon, D4 = ordonnée du centre. Les rayons impairs alternent
; autour du sceau. Chaque étoile tient dans un mot, lignes 29 à 198.
CercleSort
    lea DirectionsSort,a1
    moveq #63,d7
.point
    move.w d5,d3
    btst #0,d7
    beq.s .rayon
    move.w Tempete,d2
    add.w d7,d2
    and.w #15,d2
    add.w d2,d3
.rayon
    move.b (a1)+,d0
    ext.w d0
    muls d3,d0
    asr.l #7,d0
    add.w #160,d0
    move.b (a1)+,d1
    ext.w d1
    muls d3,d1
    asr.l #7,d1
    cmp.w #24,Tempete
    blo.s .haut
    asr.w #1,d1
.haut
    add.w d4,d1
    cmp.w #319,d0
    bhi.s .suite
    cmp.w #29,d1
    blo.s .suite
    cmp.w #198,d1
    bhi.s .suite
    mulu #160,d1
    move.w d0,d2
    lsr.w #4,d0
    lsl.w #3,d0
    add.w d0,d1
    move.l Dos,a0
    adda.w d1,a0
    and.w #15,d2
    move.w #$8000,d0
    lsr.w d2,d0
    or.w d0,4-160(a0)
    or.w d0,4+160(a0)
    move.w d0,d1
    lsr.w #1,d1
    or.w d0,d1
    or.w d1,4(a0)
    or.w d1,2(a0)
    not.w d1
    and.w d1,(a0)
    and.w d1,6(a0)
.suite
    dbra d7,.point
    rts
