| y, bas, gauche, droite, gauche basse, droite basse, couleur.
| Interpolation en 16.16. L'entier se lit par SWAP, sans décalage variable.
    .text
    .globl remplit
remplit:
    movem.l %d2-%d7/%a2-%a5,-(%sp)
    move.l 44(%sp),%a0
    move.w 48(%sp),%d6
    move.w 50(%sp),%d7
    move.w 52(%sp),%d4
    move.w 54(%sp),%d5
    move.w 56(%sp),%d0
    move.w 58(%sp),%d1
    | Si les deux bords sont hors champ, pas de division pour ces côtés.
    tst.w %d4
    bgt.s 1f
    tst.w %d0
    bgt.s 1f
    moveq #0,%d0
    moveq #0,%d4
1:  cmp.w #320,%d5
    blt.s 2f
    cmp.w #320,%d1
    blt.s 2f
    move.w #320,%d1
    move.w %d1,%d5
2:  sub.w %d4,%d0
    sub.w %d5,%d1
    swap %d4
    swap %d5
    move.w #0x8000,%d4
    move.w #0x8000,%d5
    move.w %d7,%d2
    sub.w %d6,%d2
    .macro increment d,a,x
    moveq #0,%d3
    tst.w \d
    beq.s 2f
    cmp.w #1,%d2
    beq.s 2f
    ext.l \d
    lsl.l #8,\d
    divs.w %d2,\d
    bvs.s 3f
    tst.w %d6
    bpl.s 1f
    move.w %d6,%d3
    muls.w \d,%d3
    lsl.l #8,%d3
    sub.l %d3,\x
1:  move.w \d,%d3
    ext.l %d3
    lsl.l #8,%d3
    bra.s 2f
3:  asr.l #4,\d
    divs.w %d2,\d
    tst.w %d6
    bpl.s 4f
    move.w %d6,%d3
    muls.w \d,%d3
    lsl.l #8,%d3
    lsl.l #4,%d3
    sub.l %d3,\x
4:  move.w \d,%d3
    ext.l %d3
    lsl.l #8,%d3
    lsl.l #4,%d3
2:  move.l %d3,\a
    .endm
    increment %d0,%a4,%d4
    increment %d1,%a5,%d5
    cmp.w #200,%d7
    ble.s 1f
    move.w #200,%d7
1:  tst.w %d6
    ble.s 2f
    sub.w %d6,%d7
    mulu.w #160,%d6
    adda.w %d6,%a0
2:  subq.w #1,%d7
    move.w 60(%sp),%d0
    lsl.w #3,%d0
    lea encres(%pc),%a1
    movem.l (%a1,%d0.w),%d2-%d3
    lea bords(%pc),%a1
    cmp.w #2,60(%sp)
    beq vernis
    cmp.l #0x8000,%d4
    bne.s ligne
    cmp.l #0x1408000,%d5
    bne.s ligne
    move.l %d2,%d0
    move.l %d3,%d1
    move.l %d2,%d4
    move.l %d3,%d5
    move.l %d2,%a1
    move.l %d3,%a2
    move.l %d2,%a3
    move.l %d3,%a4
large:
    movem.l %d0-%d5/%a1-%a4,(%a0)
    movem.l %d0-%d5/%a1-%a4,40(%a0)
    movem.l %d0-%d5/%a1-%a4,80(%a0)
    movem.l %d0-%d5/%a1-%a4,120(%a0)
    lea 160(%a0),%a0
    dbra %d7,large
    bra retour
ligne:
    move.l %d4,%d0
    swap %d0
    move.l %d5,%d1
    swap %d1
    tst.w %d0
    bpl.s 1f
    moveq #0,%d0
1:  cmp.w #320,%d1
    ble.s 2f
    move.w #320,%d1
2:  cmp.w %d0,%d1
    ble suite
    lsl.w #3,%d0
    lsl.w #3,%d1
    move.l 2(%a1,%d0.w),%a3
    move.l 2(%a1,%d1.w),%d6
    not.l %d6
    move.w (%a1,%d0.w),%d0
    move.w (%a1,%d1.w),%d1
    lea (%a0,%d0.w),%a2
    sub.w %d0,%d1
    move.l %a3,%d0
    tst.w %d1
    beq unique
    move.l %d6,%a3
    move.l (%a2),%d6
    eor.l %d2,%d6
    and.l %d0,%d6
    eor.l %d6,(%a2)+
    move.l (%a2),%d6
    eor.l %d3,%d6
    and.l %d0,%d6
    eor.l %d6,(%a2)+
    subq.w #8,%d1
    beq.s fin
    lsr.w #1,%d1
    neg.w %d1
    jmp fin(%pc,%d1.w)
    .rept 19
    move.l %d2,(%a2)+
    move.l %d3,(%a2)+
    .endr
fin:
    move.l %a3,%d0
    beq.s suite
    bra.s dernier
unique:
    and.l %d6,%d0
dernier:
    move.l (%a2),%d6
    eor.l %d2,%d6
    and.l %d0,%d6
    eor.l %d6,(%a2)+
    move.l (%a2),%d6
    eor.l %d3,%d6
    and.l %d0,%d6
    eor.l %d6,(%a2)
suite:
    add.l %a4,%d4
    add.l %a5,%d5
    lea 160(%a0),%a0
    dbra %d7,ligne
retour:
    movem.l (%sp)+,%d2-%d7/%a2-%a5
    rts
| Fond sur écran effacé. Un seul plan suffit pour le vernis.
vernis:
    addq.l #2,%a0
mono:
    move.l %d4,%d0
    swap %d0
    move.l %d5,%d1
    swap %d1
    tst.w %d0
    bpl.s 1f
    moveq #0,%d0
1:  cmp.w #320,%d1
    ble.s 2f
    move.w #320,%d1
2:  cmp.w %d0,%d1
    ble suivant
    lsl.w #3,%d0
    lsl.w #3,%d1
    move.w 2(%a1,%d0.w),%d2
    move.w 2(%a1,%d1.w),%d3
    not.w %d3
    move.w (%a1,%d0.w),%d0
    move.w (%a1,%d1.w),%d1
    lea (%a0,%d0.w),%a2
    sub.w %d0,%d1
    bne.s 3f
    and.w %d2,%d3
    bra.s 5f
3:  or.w %d2,(%a2)
    subq.w #8,%d1
    beq.s bordCourt
    moveq #-1,%d6
    adda.w %d1,%a2
    addq.l #8,%a2
    neg.w %d1
    asr.w #1,%d1
    jmp 4f(%pc,%d1.w)
    .set i,19
    .rept 19
    move.w %d6,(-8*i,%a2)
    .set i,i-1
    .endr
4:  tst.w %d3
    beq.s suivant
    bra.s 5f
bordCourt:
    tst.w %d3
    beq.s suivant
    addq.l #8,%a2
5:  or.w %d3,(%a2)
suivant:
    add.l %a4,%d4
    add.l %a5,%d5
    lea 160(%a0),%a0
    dbra %d7,mono
    bra retour
bords:
    .set k,0
    .rept 321
    .word (k>>4)*8,65535>>(k&15),65535>>(k&15),32768>>(k&15)
    .set k,k+1
    .endr
encres:
    .set k,0
    .rept 16
    .word -(k&1),-((k>>1)&1),-((k>>2)&1),-((k>>3)&1)
    .set k,k+1
    .endr
| Faisceau du circuit. Dans le vernis, un bit du premier plan suffit.
    .globl piste
piste:
    movem.l %d2-%d4/%a2,-(%sp)
    move.l 20(%sp),%a0
    move.w 24(%sp),%d2
    move.l 26(%sp),%d3
    move.l 30(%sp),%d4
    lea bords(%pc),%a1
    | L'index de table est huit fois l'abscisse. Conserver cette échelle
    | dans l'accumulateur pour éviter le décalage sur chaque ligne.
    lsl.l #3,%d3
    lsl.l #3,%d4
1:  move.l %d3,%d0
    swap %d0
    and.w #-8,%d0
    cmp.w #2560,%d0
    bhs.s 2f
    move.w 6(%a1,%d0.w),%d1
    move.w (%a1,%d0.w),%d0
    or.w %d1,(%a0,%d0.w)
2:  add.l %d4,%d3
    lea 160(%a0),%a0
    dbra %d2,1b
    movem.l (%sp)+,%d2-%d4/%a2
    rts
| Rectangles étroits des composants lointains et des contacts proches.
| Les deux masques sont constants sur toute la hauteur. Pas de division.
    .globl bande
bande:
    movem.l %d2-%d7/%a2,-(%sp)
    move.l 32(%sp),%a0
    move.w 36(%sp),%d0
    move.w 38(%sp),%d1
    move.w 40(%sp),%d7
    move.w 42(%sp),%d6
    tst.w %d0
    bpl.s 1f
    moveq #0,%d0
1:  cmp.w #320,%d1
    ble.s 2f
    move.w #320,%d1
2:  cmp.w %d0,%d1
    ble quitte
    tst.w %d7
    bpl.s 3f
    moveq #0,%d7
3:  cmp.w #200,%d6
    ble.s 4f
    move.w #200,%d6
4:  sub.w %d7,%d6
    ble quitte
    mulu.w #160,%d7
    adda.w %d7,%a0
    move.w %d6,%d7
    subq.w #1,%d7
    lea encres(%pc),%a1
    move.w 44(%sp),%d6
    lsl.w #3,%d6
    movem.l (%a1,%d6.w),%d2-%d3
    lea bords(%pc),%a1
    lsl.w #3,%d0
    lsl.w #3,%d1
    move.l 2(%a1,%d0.w),%d4
    move.l 2(%a1,%d1.w),%d5
    not.l %d5
    move.w (%a1,%d0.w),%d0
    move.w (%a1,%d1.w),%d1
    adda.w %d0,%a0
    sub.w %d0,%d1
    bne.s 5f
    and.l %d5,%d4
    | Un seul groupe de seize pixels, préparer les bits avant la boucle.
    and.l %d4,%d2
    and.l %d4,%d3
    not.l %d4
1:  and.l %d4,(%a0)
    or.l %d2,(%a0)+
    and.l %d4,(%a0)
    or.l %d3,(%a0)
    lea 156(%a0),%a0
    dbra %d7,1b
    bra quitte
5:  move.w %d1,%d0
    subq.w #8,%d0
    neg.w %d0
    asr.w #1,%d0
    lea bordDroit(%pc,%d0.w),%a1
6:  move.l (%a0),%d6
    eor.l %d2,%d6
    and.l %d4,%d6
    eor.l %d6,(%a0)+
    move.l (%a0),%d6
    eor.l %d3,%d6
    and.l %d4,%d6
    eor.l %d6,(%a0)
    lea 4(%a0),%a2
    jmp (%a1)
    .rept 19
    move.l %d2,(%a2)+
    move.l %d3,(%a2)+
    .endr
bordDroit:
    tst.l %d5
    beq.s 8f
    move.l (%a2),%d6
    eor.l %d2,%d6
    and.l %d5,%d6
    eor.l %d6,(%a2)+
    move.l (%a2),%d6
    eor.l %d3,%d6
    and.l %d5,%d6
    eor.l %d6,(%a2)
8:  lea 156(%a0),%a0
    dbra %d7,6b
quitte:
    movem.l (%sp)+,%d2-%d7/%a2
    rts
| Effacement à la couleur du fond. Les couleurs 0 et 2 ne diffèrent
| que par un bit dans le second plan.
    .globl initialise
initialise:
    movem.l %d2-%d7/%a2-%a3,-(%sp)
    move.l 36(%sp),%a0
    lea 32000(%a0),%a0
    move.l 40(%sp),%d0
    moveq #0,%d1
    move.l %d0,%d2
    moveq #0,%d3
    move.l %d0,%d4
    moveq #0,%d5
    move.l %d0,%d6
    move.l %d1,%a1
    move.l %d0,%a2
    move.l %d1,%a3
    move.w #199,%d7
1:  .rept 4
    movem.l %d0-%d6/%a1-%a3,-(%a0)
    .endr
    dbra %d7,1b
    movem.l (%sp)+,%d2-%d7/%a2-%a3
    rts
| Le marquage ajoute uniquement le quatrième plan au plastique.
    .globl grave
grave:
    movem.l %d2-%d7/%a2-%a4,-(%sp)
    move.l 40(%sp),%a2
    move.w 44(%sp),%d7
    move.w 46(%sp),%d0
    lsl.w #5,%d0
    lea traits(%pc),%a3
    adda.w %d0,%a3
    move.l 48(%sp),%d5
    move.w 52(%sp),%d6
    lea bords(%pc),%a1
trait:
    moveq #0,%d0
    move.b (%a3)+,%d0
    bmi.s finTexte
    mulu.w %d6,%d0
    add.l %d5,%d0
    asr.l #8,%d0
    asr.w #2,%d0
    cmp.w #320,%d0
    bge.s finTexte
    tst.w %d0
    bpl.s 1f
    moveq #0,%d0
1:  moveq #0,%d1
    move.b (%a3)+,%d1
    mulu.w %d6,%d1
    add.l %d5,%d1
    asr.l #8,%d1
    asr.w #2,%d1
    cmp.w #320,%d1
    ble.s 2f
    move.w #320,%d1
2:  cmp.w %d0,%d1
    ble.s trait
    move.w %d7,%d4
    lsl.w #3,%d0
    lsl.w #3,%d1
    move.w 2(%a1,%d0.w),%d2
    move.w 2(%a1,%d1.w),%d3
    not.w %d3
    move.w (%a1,%d0.w),%d0
    move.w (%a1,%d1.w),%d1
    lea 6(%a2,%d0.w),%a0
    sub.w %d0,%d1
    bne.s 6f
    and.w %d3,%d2
5:  or.w %d2,(%a0)
    lea 160(%a0),%a0
    dbra %d4,5b
    bra.s trait
finTexte:
    movem.l (%sp)+,%d2-%d7/%a2-%a4
    rts
6:  or.w %d2,(%a0)
    move.w %d1,%d0
    subq.w #8,%d0
    beq.s 7f
0:  move.w #-1,(%a0,%d0.w)
    subq.w #8,%d0
    bne.s 0b
7:  tst.w %d3
    beq.s 0f
    or.w %d3,(%a0,%d1.w)
0:  lea 160(%a0),%a0
    dbra %d4,6b
    bra trait
| MC68000 en 5 × 7. Couples début et fin exclusif, pas de 32 octets.
traits:
    .byte 0,1,4,5,7,11,13,16,19,22,25,28,31,34,37,40,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1
    .byte 0,2,3,5,6,7,12,13,18,19,22,23,24,25,28,29,30,31,34,35,36,37,40,41,-1,-1,-1,-1,-1,-1,-1,-1
    .byte 0,1,2,3,4,5,6,7,12,13,18,19,22,23,24,25,28,29,30,31,34,35,36,37,40,41,-1,-1,-1,-1,-1,-1
    .byte 0,1,2,3,4,5,6,7,12,16,19,22,24,25,28,29,30,31,34,35,36,37,40,41,-1,-1,-1,-1,-1,-1,-1,-1
    .byte 0,1,4,5,6,7,12,13,16,17,18,19,22,23,24,25,28,29,30,31,34,35,36,37,40,41,-1,-1,-1,-1,-1,-1
    .byte 0,1,4,5,6,7,12,13,16,17,18,19,22,23,24,25,28,29,30,31,34,35,36,37,40,41,-1,-1,-1,-1,-1,-1
    .byte 0,1,4,5,7,11,13,16,19,22,25,28,31,34,37,40,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1

| Une broche étroite. Abscisse en 10.6, largeur constante projetée à
| mi-hauteur. Les plans sont écrits directement pour la couleur 12.
    .globl patte
patte:
    movem.l %d2-%d6/%a2,-(%sp)
    move.l 28(%sp),%a0
    move.w 32(%sp),%d2
    move.w 34(%sp),%d3
    move.w 36(%sp),%d4
    move.w 38(%sp),%d6
    sub.w %d2,%d4
    ext.l %d4
    lsl.l #6,%d4
    divs.w %d6,%d4
    subq.w #1,%d6
    lsl.w #6,%d2
    add.w #32,%d2
    lea bords(%pc),%a1
1:  move.w %d2,%d0
    asr.w #6,%d0
    move.w %d0,%d1
    add.w %d3,%d1
    tst.w %d0
    bpl.s 2f
    moveq #0,%d0
2:  cmp.w #320,%d1
    ble.s 3f
    move.w #320,%d1
3:  cmp.w %d0,%d1
    ble.s 6f
    lsl.w #3,%d0
    lsl.w #3,%d1
    move.l 2(%a1,%d0.w),%d5
    move.l 2(%a1,%d1.w),%a2
    move.w (%a1,%d0.w),%d0
    cmp.w (%a1,%d1.w),%d0
    beq.s 4f
    or.l %d5,4(%a0,%d0.w)
    not.l %d5
    and.l %d5,(%a0,%d0.w)
    addq.w #8,%d0
    move.l %a2,%d5
    cmp.l #-1,%d5
    beq.s 6f
    not.l %d5
    bra.s 5f
4:  move.l %a2,%d1
    not.l %d1
    and.l %d1,%d5
5:  or.l %d5,4(%a0,%d0.w)
    not.l %d5
    and.l %d5,(%a0,%d0.w)
6:  add.w %d4,%d2
    lea 160(%a0),%a0
    dbra %d6,1b
    movem.l (%sp)+,%d2-%d6/%a2
    rts
| Points de contact d'une rangée. Avancer de la distance projetée en 22.10.
    .globl picots
picots:
    movem.l %d2-%d4/%a2,-(%sp)
    move.l 20(%sp),%a0
    move.l 24(%sp),%d2
    move.w 28(%sp),%d3
    ext.l %d3
    move.w 30(%sp),%d4
    lea bords(%pc),%a1
1:  move.l %d2,%d0
    asr.l #7,%d0
    and.w #-8,%d0
    cmp.w #2560,%d0
    bhs.s 2f
    move.w 6(%a1,%d0.w),%d1
    move.w (%a1,%d0.w),%d0
    lea (%a0,%d0.w),%a2
    or.w %d1,4(%a2)
    or.w %d1,6(%a2)
2:  add.l %d3,%d2
    dbra %d4,1b
    movem.l (%sp)+,%d2-%d4/%a2
    rts
| La RAM est posée sur le vert (2). En ajoutant le plan 2, on obtient
| la couleur 6. Les contacts sur le bord inférieur ajoutent le plan 3.
| Entrée : pointeur de la ligne des contacts, hauteur-1, position, pas, largeur.
    .globl memoires
memoires:
    movem.l %d2-%d7/%a2-%a3,-(%sp)
    move.l 36(%sp),%a0
    move.w 40(%sp),%d2
    move.l 42(%sp),%d3
    move.l 46(%sp),%d4
    move.w 50(%sp),%d5
    lea bords(%pc),%a1
    moveq #3,%d7
puce:
    move.l %d3,%d0
    asr.l #8,%d0
    asr.w #2,%d0
    move.w %d0,%d1
    add.w %d5,%d1
    tst.w %d0
    bpl.s 1f
    moveq #0,%d0
1:  cmp.w #320,%d1
    ble.s 2f
    move.w #320,%d1
2:  cmp.w %d0,%d1
    ble autre
    lsl.w #3,%d0
    lsl.w #3,%d1
    move.w 2(%a1,%d0.w),%d6
    move.w 2(%a1,%d1.w),%a3
    move.w (%a1,%d0.w),%d0
    lea 4(%a0,%d0.w),%a2
    cmp.w (%a1,%d1.w),%d0
    beq.s 5f
    move.w %a3,%d1
    not.w %d1
    beq.s 6f
    move.w %d2,%d0
3:  or.w %d1,-152(%a2)
    or.w %d6,-160(%a2)
    lea -160(%a2),%a2
    dbra %d0,3b
    bra.s 7f
5:  move.w %a3,%d1
    not.w %d1
    and.w %d1,%d6
6:  move.w %d2,%d0
4:  or.w %d6,-160(%a2)
    lea -160(%a2),%a2
    dbra %d0,4b
7:  move.l %d3,%d0
    move.l %d4,%d1
    lsr.l #3,%d1
    move.l %d1,%a3
    .rept 3
    move.l %d0,%d1
    asr.l #7,%d1
    and.w #-8,%d1
    cmp.w #2560,%d1
    bhs.s 0f
    move.w 6(%a1,%d1.w),%d6
    move.w (%a1,%d1.w),%d1
    or.w %d6,6(%a0,%d1.w)
0:  add.l %a3,%d0
    .endr
autre:
    add.l %d4,%d3
    dbra %d7,puce
    movem.l (%sp)+,%d2-%d7/%a2-%a3
    rts
