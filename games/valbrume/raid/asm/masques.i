; A0 destination, A1 bande avec raccord, A4 fiche (source, phase),
; A5 cache, D0 abscisse, D7 hauteur moins un. Les quatre pointeurs
; avancent jusqu'à la bande suivante. Une seule phase par bande.
; Paramètres : groupes par ligne, mots par groupe (masque compris).
BandePhase macro
    move.w d0,d4
    and.w #16*(\1-1),d4
    lsr.w #1,d4
    ifeq \2-5
    move.w d4,d1
    lsr.w #2,d1
    add.w d1,d4
    endc
    and.w #15,d0
    move.l a5,a2
    move.w d7,d5
    cmpa.l (a4),a1
    bne .refait\@
    move.w d0,d1
    sub.w 4(a4),d1
    beq .pret\@
    cmp.w #1,d1
    beq .tour\@
    cmp.w #-1,d1
    bne .refait\@
    ; Même coût lors d'une marche arrière. Injecter le bit de
    ; droite dans le premier groupe, puis propager X vers la droite.
.retour\@
p set 0
    rept \2
    move.w (\1-1)*\2*2+p(a2),d3
    lsr.w #1,d3
q set 0
    rept \1
    roxr.w q+p(a2)
q set q+\2*2
    endr
p set p+2
    endr
    lea \1*\2*2(a2),a2
    dbra d5,.retour\@
    bra .pret\@
    ; Un pixel vers la gauche. Le premier bit revient à droite.
.tour\@
p set 0
    rept \2
    move.w p(a2),d3
    add.w d3,d3
q set (\1-1)*\2*2
    rept \1
    roxl.w q+p(a2)
q set q-\2*2
    endr
p set p+2
    endr
    lea \1*\2*2(a2),a2
    dbra d5,.tour\@
    bra .pret\@
.refait\@
    move.l a1,(a4)
    move.l a1,a3
    ; Après la phase 15, la phase zéro existe déjà dans la banque.
    tst.w d0
    bne .decale\@
.zero\@
    rept \1*\2/2
    move.l (a3)+,(a2)+
    endr
    lea \2*2(a3),a3
    dbra d5,.zero\@
    bra .pret\@
    ; Première vue, demi-tour ou saut de plusieurs pixels.
.decale\@
    ifeq \2-4
    ; Même raccord à quatre plans que les arches et le sentier.
    movem.l d0/d7/a0-a1,-(sp)
    move.w d0,d2
    moveq #\1-1,d3
    move.l a5,a0
    bsr DecaleAvecRaccord
    movem.l (sp)+,d0/d7/a0-a1
    else
    cmp.w #8,d0
    bhi.s .inverse\@
.ligne\@
    moveq #\1-1,d6
.mot\@
    rept \2
    GlissePlan 0,d0,(a3)+,10(a3),d3
    move.w d3,(a2)+
    endr
    dbra d6,.mot\@
    lea \2*2(a3),a3
    dbra d5,.ligne\@
    bra.s .pret\@
.inverse\@
    moveq #16,d1
    sub.w d0,d1
.rang\@
    moveq #\1-1,d6
.plan\@
    rept \2
    GlissePlan 1,d1,(a3)+,8(a3),d3
    move.w d3,(a2)+
    endr
    dbra d6,.plan\@
    lea 10(a3),a3
    dbra d5,.rang\@
    endc
.pret\@
    move.w d0,4(a4)
    lea 6(a4),a4
    move.w d7,d0
    addq.w #1,d0
    mulu #(\1+1)*\2*2,d0
    adda.w d0,a1
    move.w #\1*\2*2,d1
    endm

MasqueLong
    bsr.s PrepareMasque
    bra AfficheMasque
PrepareMasque
    BandePhase 16,5
    rts
AfficheMasque
    ; D4 vaut 10 fois la première colonne (0..15). Sur cet intervalle,
    ; le mot haut du produit donne le quotient exact. Pour 20 groupes
    ; affichés, il reste 4 + colonne après le premier bout de ligne.
    move.w d4,d5
    mulu #6554,d5
    swap d5
    addq.w #3,d5
    ; Les deux octets de fin du décor donnent les lignes sans trou,
    ; dans l'ordre des bits de D7. A1 est déjà après la frise masquée.
    cmp.w #5,d7
    bne.s .proche
    move.b 7820-1020(a1),d1
    bra.s .ligne
.proche
    move.b 7821-5644(a1),d1
.ligne
    lea (a5,d4.w),a2
    lea 160(a5),a3
    moveq #18,d6
    sub.w d5,d6
    move.w d5,d2
    btst d7,d1
    bne.s .opaque
.groupe
    move.w (a2)+,d3
    beq.s .plein
    cmp.w #-1,d3
    beq.s .vide
    swap d3
    move.w -2(a2),d3
    rept 2
    move.l (a0),d0
    and.l d3,d0
    or.l (a2)+,d0
    move.l d0,(a0)+
    endr
    dbra d6,.groupe
    bra.s .reste
.plein
    move.l (a2)+,(a0)+
    move.l (a2)+,(a0)+
    dbra d6,.groupe
    bra.s .reste
.vide
    addq.l #8,a0
    addq.l #8,a2
    dbra d6,.groupe
.reste
    move.w d2,d6
    bmi.s .fin
    move.l a5,a2
    moveq #-1,d2
    cmp.w #15,d6
    bls.s .groupe
    ; Pour les trois dernières colonnes, un deuxième raccord est requis.
    move.w d6,d2
    sub.w #16,d2
    moveq #15,d6
    bra.s .groupe
.opaque
    ; Une rotation circulaire ne peut pas créer de transparence.
    addq.l #2,a2
    move.l (a2)+,(a0)+
    move.l (a2)+,(a0)+
    dbra d6,.opaque
    move.w d2,d6
    bmi.s .fin
    move.l a5,a2
    moveq #-1,d2
    cmp.w #15,d6
    bls.s .opaque
    move.w d6,d2
    sub.w #16,d2
    moveq #15,d6
    bra.s .opaque
.fin
    move.l a3,a5
    dbra d7,.ligne
    rts

BandeLongue
    bsr PrepareLongue
    bra AfficheBande
PrepareLongue
    BandePhase 16,4
    rts
AfficheBande
    ; Réutiliser les boucles déroulées du talus (256 pixels).
    move.l a1,-(sp)
    lea (a5,d4.w),a1
    move.w d4,d0
    bsr CopieTalus
    suba.w d4,a1
    move.l a1,a5
    move.l (sp)+,a1
    rts
; Les phases 0 à 3 du pont contiennent le blason au titre. En démo,
; décaler la travée brute dans le cache des frises, puis la répéter
; avec le même adressage que les seize phases de jeu.
PontDemo
    and.w #112,d0
    lea CacheFrises,a1
    bra PontCompact
PrepareCourte
    BandePhase 8,4
    rts
