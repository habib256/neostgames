    .text
    .globl decale,dilate,boule,matrice,ondes,agrandit
| Restaure un rectangle aligné sur 16 pixels dans un écran de 160 octets par ligne.
    .macro rectangle nom,largeur
    .globl \nom
\nom:
    move.l 4(%sp),%a0
    move.l 8(%sp),%a1
    move.w 12(%sp),%d0
    subq.w #1,%d0
1:  .rept (\largeur/8)
    move.l (%a1)+,(%a0)+
    .endr
    .if \largeur < 320
    lea 160-\largeur/2(%a0),%a0
    lea 160-\largeur/2(%a1),%a1
    .endif
    dbra %d0,1b
    rts
    .endm
    rectangle copie,320
    rectangle acteur,112
    rectangle disque,160
    rectangle tete,128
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
    lea 144(%a0),%a0
    dbra %d4,1b
    movem.l (%sp)+,%d2-%d4
    rts
| Un couple de couleurs par octet. Coordonnées et pas en Q8.8.
| X passe en Q16.16 pour extraire son entier par SWAP. Le masque garde
| six bits de Y et huit bits de X dans les quatre copies de la tuile.
matrice:
    movem.l %d2-%d7/%a2-%a5,-(%sp)
    move.l 44(%sp),%a0
    move.l 48(%sp),%a1
    lea 16384(%a1),%a2
    move.l 52(%sp),%a3
    movem.w (%a3),%d2-%d5
    lsl.l #8,%d2
    lsl.l #8,%d4
    move.l %d5,%d0
    lsl.l #8,%d0
    move.l %d0,%a5
    move.w #16383,%d6
    moveq #49,%d7
1:  move.l %d2,%a3
    move.w %d3,%a4
    .rept 40
    .irp texture,%a1,%a2
    move.w %d3,%d0
    swap %d2
    move.b %d2,%d0
    swap %d2
    and.w %d6,%d0
    .ifc \texture,%a1
    move.b (%a1,%d0.w),%d1
    .else
    or.b (%a2,%d0.w),%d1
    .endif
    add.l %d4,%d2
    add.w %d5,%d3
    .endr
    move.b %d1,(%a0)+
    .endr
    suba.l %a5,%a3
    move.l %a3,%d2
    move.w %a4,%d3
    move.l %d4,%d0
    asr.l #8,%d0
    add.w %d0,%d3
    dbra %d7,1b
    movem.l (%sp)+,%d2-%d7/%a2-%a5
    rts

| Deux échantillons par tour déroulé, addition modulo 256.
ondes:
    movem.l %d2-%d4/%a2-%a4,-(%sp)
    move.l 28(%sp),%a0
    move.l 32(%sp),%a1
    move.l 36(%sp),%a2
    move.l 40(%sp),%a3
    moveq #49,%d4
    moveq #-16,%d3
1:  move.w (%a3)+,%d0
    lea (%a2,%d0.w),%a4
    move.w (%a3)+,%d0
    .rept 40
    move.b (%a1)+,%d1
    add.b (%a4)+,%d1
    add.b %d0,%d1
    and.b %d3,%d1
    move.b (%a1)+,%d2
    add.b (%a4)+,%d2
    add.b %d0,%d2
    lsr.b #4,%d2
    or.b %d2,%d1
    move.b %d1,(%a0)+
    .endr
    lea -80(%a1),%a1
    dbra %d4,1b
    movem.l (%sp)+,%d2-%d4/%a2-%a4
    rts

agrandit:
    movem.l %d2-%d7/%a2-%a3,-(%sp)
    move.l 36(%sp),%a0
    move.l 40(%sp),%a1
    move.l 44(%sp),%a2
    lea 2048(%a2),%a3
    moveq #49,%d7
1:  .rept 20
    moveq #0,%d0
    moveq #0,%d1
    move.b (%a1)+,%d0
    move.b (%a1)+,%d1
    lsl.w #3,%d0
    lsl.w #3,%d1
    movem.l (%a2,%d0.w),%d2-%d3
    or.l (%a3,%d1.w),%d2
    or.l 4(%a3,%d1.w),%d3
    .irp y,160,320,480
    movem.l %d2-%d3,\y(%a0)
    .endr
    move.l %d2,(%a0)+
    move.l %d3,(%a0)+
    .endr
    lea 480(%a0),%a0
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

| Un bloc de 16 pixels par tour. Le premier mot place la fenêtre
| mobile de 33 lignes, avec une marge qui efface la trace précédente.
    .globl torsion,pivot
torsion:
    movem.l %d2/%a2-%a3,-(%sp)
    move.l 16(%sp),%a0
    move.l 20(%sp),%a2
    move.w 24(%sp),%d0
    moveq #19,%d2
1:  and.w #127,%d0
    move.w %d0,%d1
    mulu #266,%d1
    move.l %a2,%a1
    adda.l %d1,%a1
    move.w (%a1)+,%d1
    lea (%a0,%d1.w),%a3
    .set pasvis,0
    .rept 33
    move.l (%a1)+,pasvis(%a3)
    move.l (%a1)+,pasvis+4(%a3)
    .set pasvis,pasvis+160
    .endr
    addq.w #8,%d0
    addq.l #8,%a0
    dbra %d2,1b
    movem.l (%sp)+,%d2/%a2-%a3
    rts
| Les deux plans de poids fort du centre restent vides. Un seul long
| par groupe de 16 pixels suffit pour la gravure et ses reflets.
    .globl envers,houle
    .irp mode,pivot,envers,houle
\mode:
    movem.l %a2-%a3,-(%sp)
    move.l 12(%sp),%a0
    move.l 16(%sp),%a2
    move.l 20(%sp),%a3
    moveq #111,%d0
1:
    .ifc \mode,envers
    move.w -(%a3),%d1
    .else
    move.w (%a3)+,%d1
    .endif
    lea (%a2,%d1.w),%a1
    .ifc \mode,houle
    lea 72(%a2),%a2
    .endif
    .set postitre,8
    .rept 18
    move.l (%a1)+,postitre(%a0)
    .set postitre,postitre+8
    .endr
    lea 160(%a0),%a0
    dbra %d0,1b
    movem.l (%sp)+,%a2-%a3
    rts
    .endr

| Un bit par pixel. Les vingt groupes de sept lignes sont contigus
| dans la source, y compris au raccord des 768 pixels de texte.
    .globl bandeau
bandeau:
    move.l 4(%sp),%a0
    move.l 8(%sp),%a1
    .set colonne,0
    .rept 20
    .set ligne,colonne
    .rept 7
    move.w (%a1)+,ligne(%a0)
    .set ligne,ligne+160
    .endr
    .set colonne,colonne+8
    .endr
    rts

| Décompression des décors. Longueur positive pour les littéraux,
| négative pour une copie à distance en mots, avec recouvrement.
    .globl decor,panoramique
decor:
    movem.l %a2-%a3,-(%sp)
    move.l 12(%sp),%a0
    move.l 16(%sp),%a1
    lea 32000(%a0),%a3
1:  move.w (%a1)+,%d0
    bmi.s 2f
    subq.w #1,%d0
3:  move.w (%a1)+,(%a0)+
    dbra %d0,3b
    bra.s 4f
2:  move.w (%a1)+,%d1
    add.w %d1,%d1
    move.l %a0,%a2
    suba.w %d1,%a2
    not.w %d0
5:  move.w (%a2)+,(%a0)+
    dbra %d0,5b
4:  cmpa.l %a3,%a0
    blo.s 1b
    movem.l (%sp)+,%a2-%a3
    rts

| Copie circulaire de lignes avec un raccord par groupe de 16 pixels.
panoramique:
    movem.l %d2-%d3,-(%sp)
    move.l 12(%sp),%a0
    move.l 16(%sp),%a1
    move.w 20(%sp),%d0
    move.w 22(%sp),%d1
    subq.w #1,%d0
    moveq #19,%d2
    sub.w %d1,%d2
    move.w %d1,%d3
    lsl.w #3,%d3
    adda.w %d3,%a1
    subq.w #1,%d1
1:  move.w %d2,%d3
2:  move.l (%a1)+,(%a0)+
    move.l (%a1)+,(%a0)+
    dbra %d3,2b
    move.w %d1,%d3
    bmi.s 4f
    lea -160(%a1),%a1
3:  move.l (%a1)+,(%a0)+
    move.l (%a1)+,(%a0)+
    dbra %d3,3b
    lea 160(%a1),%a1
4:  dbra %d0,1b
    movem.l (%sp)+,%d2-%d3
    rts

| Colonne de seize pixels. Les six lignes de garde absorbent le
| déplacement vertical depuis la dernière utilisation de cette page.
    .globl vaguelette
vaguelette:
    move.l 4(%sp),%a0
    move.l 8(%sp),%a1
    moveq #0,%d0
    .set vagueY,-960
    .rept 6
    move.l %d0,vagueY(%a0)
    .set vagueY,vagueY+160
    .endr
    .rept 7
    moveq #0,%d1
    move.w (%a1)+,%d1
    move.w %d1,vagueY(%a0)
    move.w %d1,vagueY+2(%a0)
    .set vagueY,vagueY+160
    swap %d1
    .rept 9
    move.l %d1,vagueY(%a0)
    .set vagueY,vagueY+160
    .endr
    swap %d1
    move.l %d1,vagueY(%a0)
    .set vagueY,vagueY+160
    .endr
    .rept 6
    move.l %d0,vagueY(%a0)
    .set vagueY,vagueY+160
    .endr
    rts

| La pente de la surface choisit le reflet. Deux teintes par octet,
| directement dans le format du même agrandisseur que le plasma.
    .globl reflets
reflets:
    movem.l %d2-%d4/%a2,-(%sp)
    move.l 20(%sp),%a0
    move.l 24(%sp),%a1
    move.l 28(%sp),%a2
    moveq #49,%d4
1:  .rept 40
    .irp reg,%d0,%d1
    moveq #1,\reg
    move.w (%a1)+,%d2
    cmp.w #12,%d2
    blo.s 2f
    moveq #13,\reg
    cmp.w #16,%d2
    blo.s 2f
    sub.w -226(%a1),%d2
    move.b (%a2,%d2.w),\reg
2:
    .endr
    lsl.b #4,%d0
    or.b %d1,%d0
    move.b %d0,(%a0)+
    .endr
    lea 64(%a1),%a1
    dbra %d4,1b
    movem.l (%sp)+,%d2-%d4/%a2
    rts

| Lentille de 80 pixels. Un point du décor alimente un carré de 2 × 2.
| Les quatre plans sont traités sans multiplication dans la boucle.
    .globl verre
verre:
    movem.l %d2-%d7/%a2-%a4,-(%sp)
    move.l 40(%sp),%a0
    move.l 44(%sp),%a1
    move.l 48(%sp),%a2
    move.w 52(%sp),%d7
    moveq #39,%d6
1:  move.w %d7,%d5
    sub.w #40,%d5
    moveq #39,%d4
2:  move.w (%a2)+,%d0
    move.w (%a2)+,%d1
    cmp.w #0x4000,%d0
    beq 4f
    add.w %d7,%d0
    move.w %d0,%d2
    and.w #-16,%d2
    lsr.w #1,%d2
    add.w %d2,%d1
    lea (%a1,%d1.w),%a3
    not.w %d0
    and.w #15,%d0
    move.w %d5,%d2
    and.w #-16,%d2
    lsr.w #1,%d2
    lea (%a0,%d2.w),%a4
    move.w #0xc000,%d1
    ror.w %d5,%d1
    move.w %d1,%d2
    not.w %d2
    .rept 4
    move.w (%a3)+,%d3
    btst %d0,%d3
    beq.s 5f
    move.w (%a4),%d3
    or.w %d1,%d3
    bra.s 6f
5:  move.w (%a4),%d3
    and.w %d2,%d3
6:  move.w %d3,160(%a4)
    move.w %d3,(%a4)+
    .endr
4:  addq.w #2,%d5
    dbra %d4,2b
    lea 320(%a0),%a0
    dbra %d6,1b
    movem.l (%sp)+,%d2-%d7/%a2-%a4
    rts
