    .text
    .globl copie,decale,calque,dilate,boule,matrice
copie:
    move.l 4(%sp),%a0
    move.l 8(%sp),%a1
    move.w 12(%sp),%d0
    subq.w #1,%d0
1:  .rept 40
    move.l (%a1)+,(%a0)+
    .endr
    dbra %d0,1b
    rts
| Décalage de lignes par mots, avec interpolation bit à bit entre voisins.
decale:
    movem.l %d2-%d7/%a2,-(%sp)
    move.l 32(%sp),%a0
    move.l 36(%sp),%a1
    move.w 40(%sp),%d0
    move.w %d0,%d1
    asr.w #4,%d1
    and.w #15,%d0
    moveq #19,%d7
    tst.w %d1
    bpl.s 1f
    add.w %d1,%d7
    lsl.w #3,%d1
    suba.w %d1,%a1
    bra.s 2f
1:  sub.w %d1,%d7
    lsl.w #3,%d1
    adda.w %d1,%a0
2:  tst.w %d0
    bne.s 4f
3:  move.l (%a1)+,(%a0)+
    move.l (%a1)+,(%a0)+
    dbra %d7,3b
    bra.s 8f
4:  moveq #0,%d2
    moveq #0,%d3
    moveq #0,%d4
    moveq #0,%d5
    tst.w 40(%sp)
    bpl.s 5f
    movem.w -8(%a1),%d2-%d5
5:  .irp reg,%d2,%d3,%d4,%d5
    swap \reg
    move.w (%a1)+,\reg
    move.l \reg,%d6
    lsr.l %d0,%d6
    move.w %d6,(%a0)+
    .endr
    dbra %d7,5b
8:  movem.l (%sp)+,%d2-%d7/%a2
    rts
calque:
    move.l 4(%sp),%a0
    move.l 8(%sp),%a1
    move.w 12(%sp),%d0
    moveq #19,%d1
    tst.w %d0
    bpl.s 1f
    add.w %d0,%d1
    lsl.w #3,%d0
    suba.w %d0,%a1
    bra.s 2f
1:  sub.w %d0,%d1
    lsl.w #3,%d0
    adda.w %d0,%a0
2:  move.w (%a1),(%a0)
    addq.l #8,%a1
    addq.l #8,%a0
    dbra %d1,2b
    rts
| Bloc 80 × 50 de couleurs, quatre pixels et quatre lignes par échantillon.
dilate:
    movem.l %d2-%d7/%a2-%a3,-(%sp)
    move.l 36(%sp),%a0
    move.l 40(%sp),%a1
    move.l 44(%sp),%a2
    lea 2048(%a2),%a3
    moveq #49,%d7
1:  moveq #19,%d6
2:  .irp reg,%d0,%d1
    moveq #0,\reg
    move.b (%a1)+,\reg
    lsl.w #4,\reg
    or.b (%a1)+,\reg
    lsl.w #3,\reg
    .endr
    movem.l (%a2,%d0.w),%d2-%d3
    or.l (%a3,%d1.w),%d2
    or.l 4(%a3,%d1.w),%d3
    .irp y,160,320,480
    movem.l %d2-%d3,\y(%a0)
    .endr
    move.l %d2,(%a0)+
    move.l %d3,(%a0)+
    dbra %d6,2b
    lea 480(%a0),%a0
    dbra %d7,1b
    movem.l (%sp)+,%d2-%d7/%a2-%a3
    rts
boule:
    movem.l %d2-%d4,-(%sp)
    move.l 16(%sp),%a0
    move.l 20(%sp),%a1
    moveq #15,%d4
1:  .rept 2
    move.l (%a1)+,%d0
    move.l (%a1)+,%d1
    move.w (%a1)+,%d2
    not.w %d2
    move.w %d2,%d3
    swap %d2
    move.w %d3,%d2
    and.l %d2,(%a0)
    or.l %d0,(%a0)+
    and.l %d2,(%a0)
    or.l %d1,(%a0)+
    .endr
    lea 10(%a1),%a1
    lea 144(%a0),%a0
    dbra %d4,1b
    movem.l (%sp)+,%d2-%d4
    rts
matrice:
    movem.l %d2-%d7/%a2-%a3,-(%sp)
    move.l 36(%sp),%a0
    move.l 40(%sp),%a1
    movem.w 44(%sp),%d2-%d5
    moveq #49,%d7
1:  move.w %d2,%a2
    move.w %d3,%a3
    moveq #79,%d6
2:  move.w %d2,%d0
    move.w %d3,%d1
    lsr.w #6,%d0
    and.w #63,%d0
    and.w #4032,%d1
    or.w %d1,%d0
    move.b (%a1,%d0.w),(%a0)+
    add.w %d4,%d2
    add.w %d5,%d3
    dbra %d6,2b
    move.w %a2,%d2
    move.w %a3,%d3
    sub.w %d5,%d2
    add.w %d4,%d3
    dbra %d7,1b
    movem.l (%sp)+,%d2-%d7/%a2-%a3
    rts
| Addition de deux hauteurs par mot long. Cinq noyaux plafonnent
| à 900, donc aucune retenue ne peut modifier le mot voisin.
    .globl depot
depot:
    move.l 4(%sp),%a0
    move.l 8(%sp),%a1
    moveq #31,%d1
1:  .rept 16
    move.l (%a1)+,%d0
    add.l %d0,(%a0)+
    .endr
    lea 160(%a0),%a0
    dbra %d1,1b
    rts
