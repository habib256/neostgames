; Flux produit par RaidPack.compresse. a0 source, a1 cible, d0.l taille
; comprimée en octets. Renvoie a0 et a1 en fin, modifie a2-a3 et d0-d3.
; Le dernier jeton contient uniquement des octets littéraux.
    ifd NG_PACK_FAST
; D0.L est strictement positif. Garder les accès par octet pour les
; adresses impaires et pour les copies qui se recouvrent dès le 2e octet.
; Après contrôle des bornes, sauter les (-longueur) modulo 16 premiers
; MOVE.B. SUB.L/BHI traite les tours restants même au-delà de 64 Kio.
NgRaidBytes macro
    ifd NG_PACK
    move.w d0,d3
    neg.w d3
    and.w #15,d3
    add.w d3,d3
    jmp .bulk\@(pc,d3.w)
    else
    ; Conserver le binaire des inclusions directes sans NG_PACK.
    cmp.l #16,d0
    blo.s .short\@
    endc
.bulk\@
    rept 16
    move.b (\1)+,(a1)+
    endr
    sub.l #16,d0
    ifd NG_PACK
    bhi.s .bulk\@
    else
    beq.s .done\@
    cmp.l #16,d0
    bhs.s .bulk\@
.short\@
    subq.w #1,d0
.run\@
    move.b (\1)+,(a1)+
    dbra d0,.run\@
.done\@
    endc
    endm

; Flux interne. D0.L contient la longueur du jeton hors les quatre
; octets obligatoires d'une copie. Pour les longueurs de 0 à 14,
; entrer directement dans la suite de MOVE.B. D3 compte les tours
; complets des suites étendues, y compris au-delà de 64 Kio.
NgRaidRun macro
    moveq #0,d3
    cmp.w #15,d0
    blo.s .short\@
    bsr .taille
.short\@
    neg.w d0
    add.w d0,d0
    jmp .end\@(pc,d0.w)
.bulk\@
    rept 16
    move.b (\1)+,(a1)+
    endr
.end\@
    subq.l #1,d3
    bpl.s .bulk\@
    endm
    endc

    ifnd NG_PACK_SAFE_ONLY
Decompacte
    move.l a0,a3
    adda.l d0,a3
.jeton
    moveq #0,d1
    move.b (a0)+,d1
    move.l d1,d0
    lsr.w #4,d0
    beq.s .distance
    ifd NG_PACK_FAST
    NgRaidRun a0
    else
    bsr.s .taille
.brut
    move.b (a0)+,(a1)+
    subq.l #1,d0
    bne.s .brut
    endc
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
    ifd NG_PACK_FAST
    beq.s .four
    NgRaidRun a2
.four
    rept 4
    move.b (a2)+,(a1)+
    endr
    bra .jeton
.taille
    else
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
    endc
.suite
    move.b (a0)+,d3
    add.l d3,d0
    cmp.b #255,d3
    beq.s .suite
    ifd NG_PACK_FAST
    move.l d0,d3
    lsr.l #4,d3
    and.w #15,d0
    endc
.fin
    rts
    endc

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
    ifd NG_PACK_FAST
    cmp.w #15,d0
    blo.s .controle
    endc
    bsr .taille
.controle
    move.l a3,d3
    sub.l a0,d3
    cmp.l d3,d0
    bhi .erreur
    move.l a4,d3
    sub.l a1,d3
    cmp.l d3,d0
    bhi .erreur
.brut
    ifd NG_PACK_FAST
    NgRaidBytes a0
    else
    move.b (a0)+,(a1)+
    subq.l #1,d0
    bne.s .brut
    endc
.distance
    move.l a3,d3
    sub.l a0,d3
    ifd NG_PACK_FAST
    beq .dernier
    ifd NG_PACK
    subq.l #2,d3
    bcs .erreur
    else
    cmp.l #2,d3
    blo .erreur
    endc
    else
    beq.s .dernier
    cmp.l #2,d3
    blo.s .erreur
    endc
    moveq #0,d2
    move.b (a0)+,d2
    lsl.w #8,d2
    move.b (a0)+,d2
    tst.w d2
    ifd NG_PACK_FAST
    beq .erreur
    else
    beq.s .erreur
    endc
    move.l a1,d3
    sub.l (sp),d3
    cmp.l d3,d2
    ifd NG_PACK_FAST
    bhi .erreur
    else
    bhi.s .erreur
    endc
    move.l a1,a2
    suba.l d2,a2
    moveq #15,d0
    and.w d1,d0
    ifd NG_PACK_FAST
    cmp.w #15,d0
    blo.s .longueur
    endc
    bsr.s .taille
.longueur
    addq.l #4,d0
    ifd NG_PACK_FAST
    bcs.s .erreur
    endc
    move.l a4,d3
    sub.l a1,d3
    cmp.l d3,d0
    bhi.s .erreur
.copie
    ifd NG_PACK_FAST
    ifd NG_PACK
    subq.l #4,d0
    beq.s .quatre
    NgRaidBytes a2
.quatre
    rept 4
    move.b (a2)+,(a1)+
    endr
    else
    rept 3
    move.b (a2)+,(a1)+
    endr
    subq.l #3,d0
    NgRaidBytes a2
    endc
    else
    move.b (a2)+,(a1)+
    subq.l #1,d0
    bne.s .copie
    endc
    bra .jeton
.dernier
    and.w #15,d1
    bne.s .erreur
    cmpa.l a4,a1
    bne.s .erreur
    moveq #0,d0
    bra.s .retour
.taille
    ifnd NG_PACK_FAST
    cmp.w #15,d0
    bne.s .fin
    endc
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
