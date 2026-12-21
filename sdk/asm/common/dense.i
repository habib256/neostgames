; Flux interne auto-extractible de dense.c, vérifié à la construction.
; A0 = entrée par mots, A1 = sortie. A6 est la base et reste intacte.
; Le chargeur réserve au-dessus du décodeur les 5 120 octets des deux
; tables (10 et 8 bits), puis 288 octets pour déplier les longueurs.
; Comme pour Decompacte, ne jamais employer sur une banque externe.
ConsommeDense macro
    lsl.l d1,d7
    sub.b d1,d6
    bpl.s .pret\@
    neg.b d6
    moveq #0,d0
    move.w (a0)+,d0
    lsl.l d6,d0
    or.l d0,d7
    neg.b d6
    add.b #16,d6
.pret\@
    endm

Decompacte
    move.l a6,a2
    adda.l #Memoire-1024-ReserveDense,a2
    lea 4096(a2),a3
.tranche
    move.w (a0)+,d0
    beq .fin
    bmi .brut
    lea (a1,d0.w),a4
    move.w #288,d2
    move.w #512,d3
    bsr .table
    moveq #32,d2
    move.w #128,d3
    bsr .table
    ; D7 commence par le prochain bit de poids fort. D6 compte les
    ; bits valides après les seize premiers. Un dernier mot nul absorbe
    ; la lecture anticipée, quelle que soit la longueur du dernier code.
    moveq #16,d6
    move.l (a0)+,d7
    lea .bases(pc),a5
.jeton
    move.l d7,d0
    swap d0
    lsr.w #4,d0
    and.w #$ffc,d0
    move.l (a2,d0.w),d1
    ConsommeDense
    swap d1
    cmp.w #256,d1
    bhs.s .copie
    move.b d1,(a1)+
    cmpa.l a4,a1
    blo.s .jeton
    bra.s .tranche
.copie
    bsr.s .valeur
    move.w d4,d5
    addq.w #1,d5              ; longueur - 2, puis le dernier DBRA
    move.l d7,d0
    swap d0
    lsr.w #6,d0
    and.w #$3fc,d0
    move.l (a3,d0.w),d1
    ConsommeDense
    swap d1
    bsr.s .valeur
    ifd RASTERS
    ; Une bande froide à chaque copie, sans attente ni interruption.
    move.w d7,d0
    and.w #$235,d0
    move.w d0,$ffff8240.w
    endc
    move.l a1,a5
    suba.l d4,a5
.reprend
    move.b (a5)+,(a1)+
    dbra d5,.reprend
    lea .bases(pc),a5
    cmpa.l a4,a1
    blo .jeton
    bra .tranche
.valeur
    and.w #31,d1
    lsl.w #2,d1
    moveq #0,d4
    move.w 2(a5,d1.w),d4
    move.w (a5,d1.w),d1
    beq.s .fin
    move.l d7,d2
    swap d2
    moveq #16,d0
    sub.w d1,d0
    lsr.w d0,d2
    add.w d2,d4
    ConsommeDense
.fin
    rts
.brut
    and.w #$7fff,d0
    subq.w #1,d0
.sansCode
    move.b (a0)+,(a1)+
    dbra d0,.sansCode
    move.l a0,d0
    btst #0,d0
    beq .tranche
    addq.l #1,a0
    bra .tranche
; Déplier les deux codes canoniques dans l'ordre des longueurs puis
; des symboles. D2 = alphabet, D3 = nombre de suffixes d'un code 1 bit.
.table
    move.l a4,-(sp)
    lea 5120(a2),a4
    move.l a4,a5
    move.w d2,d4
    lsr.w #1,d4
    subq.w #1,d4
.nibbles
    move.b (a0)+,d0
    move.b d0,d1
    lsr.b #4,d0
    move.b d0,(a5)+
    and.b #15,d1
    move.b d1,(a5)+
    dbra d4,.nibbles
    move.l a2,a5
    cmp.w #32,d2
    bne.s .debut
    move.l a3,a5
.debut
    moveq #1,d1
.longueur
    move.w d2,d4
    subq.w #1,d4
    moveq #0,d0
.symbole
    cmp.b (a4,d0.w),d1
    bne.s .suite
    swap d1
    move.w d0,d1
    swap d1
    move.w d3,d5
    subq.w #1,d5
.entree
    move.l d1,(a5)+
    dbra d5,.entree
.suite
    addq.w #1,d0
    dbra d4,.symbole
    addq.w #1,d1
    lsr.w #1,d3
    bne.s .longueur
    move.l (sp)+,a4
    rts
.bases
    dc.w 0,1,0,2,0,3,0,4
largeurDense set 1
borneDense set 5
    rept 14
    dc.w largeurDense,borneDense,largeurDense,borneDense+(1<<largeurDense)
borneDense set borneDense+(2<<largeurDense)
largeurDense set largeurDense+1
    endr
