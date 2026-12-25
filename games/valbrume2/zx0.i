; Lecture des flux ZX0 internes produits par Pack68. A0 avance dans le
; colis, A1 dans la sortie. D1 contient les bits de contrôle, marqués
; à droite par un 1. Les champs alternent un bit de suite et un bit
; de valeur. Longueurs sur seize bits, fin signalée par le déplacement.
; Entrée et sortie par octets sans contrainte de parité. Réserver la
; sortie et l'écart de garde avant l'appel. Modifie D0-D3 et A0-A2.
Elias macro
.suite\@
    add.b d1,d1
    bcs.s .un\@
    add.b d1,d1
    addx.w d0,d0
    add.b d1,d1
    bcs.s .un\@
.bit\@
    add.b d1,d1
    addx.w d0,d0
    bra.s .suite\@
.un\@
    bne.s .fin\@
    ; Le 1 sorti était la sentinelle. En réinjecter une par X.
    move.b (a0)+,d1
    addx.b d1,d1
    bcc.s .bit\@
.fin\@
    endm

Zx0
    moveq #-128,d1
    moveq #-1,d2
.brut
    moveq #1,d0
    Elias
    subq.w #1,d0
    beq.s .lit
    cmp.w #16,d0
    bhs .long
.lit
    move.b (a0)+,(a1)+
    dbra d0,.lit
.choix
    add.b d1,d1
    bcs.s .nouveau
    moveq #1,d0
    Elias
    subq.w #1,d0
.copie
    move.l a1,a2
    adda.l d2,a2
.octet
    move.b (a2)+,(a1)+
    dbra d0,.octet
    add.b d1,d1
    bcc.s .brut
.nouveau
    ; Quotient négatif sur huit bits puis sept bits de reste.
    ; Le dernier bit de l'octet amorce la longueur diminuée de un.
    moveq #-2,d0
    Elias
    addq.b #1,d0
    beq.s .fin
    move.w d0,d2
    lsl.w #8,d2
    moveq #1,d0
    move.b (a0)+,d2
    asr.l #1,d2
    bcs.s .copie
    add.b d1,d1
    addx.w d0,d0
    Elias
    bra.s .copie
.fin
    rts
.long
    ; D0 = taille - 1. Entrer dans le groupe à la première copie utile
    ; (15 - reste), puis avancer par seize sans exiger d'alignement.
    move.w d0,d3
    lsr.w #4,d0
    not.w d3
    and.w #15,d3
    add.w d3,d3
    jmp .groupe(pc,d3.w)
.groupe
    rept 16
    move.b (a0)+,(a1)+
    endr
    dbra d0,.groupe
    bra .choix
