; Flux produit par RaidPack.compresse. a0 source, a1 cible, d0.l taille
; comprimée en octets. Renvoie a0 et a1 en fin, modifie a2-a3 et d0-d3.
; Le dernier jeton contient uniquement des octets littéraux.
Decompacte
    move.l a0,a3
    adda.l d0,a3
.jeton
    moveq #0,d1
    move.b (a0)+,d1
    move.l d1,d0
    lsr.w #4,d0
    beq.s .distance
    bsr.s .taille
.brut
    move.b (a0)+,(a1)+
    subq.l #1,d0
    bne.s .brut
.distance
    cmpa.l a3,a0
    beq.s .fin
    moveq #0,d2
    move.b (a0)+,d2
    lsl.w #8,d2
    move.b (a0)+,d2
    move.l a1,a2
    suba.l d2,a2
    moveq #15,d0
    and.w d1,d0
    bsr.s .taille
    addq.w #3,d0
.copie
    move.b (a2)+,(a1)+
    dbra d0,.copie
    bra.s .jeton
.taille
    cmp.w #15,d0
    bne.s .fin
    moveq #0,d3
.suite
    move.b (a0)+,d3
    add.l d3,d0
    cmp.b #255,d3
    beq.s .suite
.fin
    rts

    ifnd STUB
; Une banque externe peut être tronquée ou appartenir à une autre version.
; a0 source, d0.l longueur, a1 cible, a4 fin exclusive de la zone à remplir.
; Le dictionnaire commence à l'adresse initiale de a1. Le recouvrement lors
; d'une copie est volontaire. Succès d0=0 et a1=a4, échec d0=-1.
DecompacteSur
    move.l a1,-(sp)
    move.l a0,a3
    adda.l d0,a3
    cmpa.l a0,a3
    bls .erreur
    cmpa.l a1,a4
    blo .erreur
.jeton
    cmpa.l a3,a0
    bhs .erreur
    moveq #0,d1
    move.b (a0)+,d1
    move.l d1,d0
    lsr.w #4,d0
    beq.s .distance
    bsr .taille
    move.l a3,d3
    sub.l a0,d3
    cmp.l d3,d0
    bhi .erreur
    move.l a4,d3
    sub.l a1,d3
    cmp.l d3,d0
    bhi .erreur
.brut
    move.b (a0)+,(a1)+
    subq.l #1,d0
    bne.s .brut
.distance
    move.l a3,d3
    sub.l a0,d3
    beq.s .dernier
    cmp.l #2,d3
    blo.s .erreur
    moveq #0,d2
    move.b (a0)+,d2
    lsl.w #8,d2
    move.b (a0)+,d2
    tst.w d2
    beq.s .erreur
    move.l a1,d3
    sub.l (sp),d3
    cmp.l d3,d2
    bhi.s .erreur
    move.l a1,a2
    suba.l d2,a2
    moveq #15,d0
    and.w d1,d0
    bsr.s .taille
    addq.l #4,d0
    move.l a4,d3
    sub.l a1,d3
    cmp.l d3,d0
    bhi.s .erreur
.copie
    move.b (a2)+,(a1)+
    subq.l #1,d0
    bne.s .copie
    bra .jeton
.dernier
    and.w #15,d1
    bne.s .erreur
    cmpa.l a4,a1
    bne.s .erreur
    moveq #0,d0
    bra.s .retour
.taille
    cmp.w #15,d0
    bne.s .fin
    moveq #0,d3
.suite
    cmpa.l a3,a0
    bhs.s .tronque
    move.b (a0)+,d3
    add.l d3,d0
    bcs.s .tronque
    cmp.b #255,d3
    beq.s .suite
.fin
    rts
.tronque
    addq.l #4,sp              ; abandonner le retour de .taille
.erreur
    moveq #-1,d0
.retour
    addq.l #4,sp
    rts
    endc
