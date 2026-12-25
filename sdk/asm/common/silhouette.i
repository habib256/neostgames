; d0 = origine horizontale modulo 512, d1 = groupes de 16 pixels,
; d2 = hauteur, a0 = écran à la bonne ligne, a1 = 16 variantes (8 si NG_SPRITE_PAIRS).
; Détruit D0-D5/D7/A0-A1. La hauteur est déjà cadrée par l’appelant.
    ifnd NG_SPRITE_GAUCHE
NG_SPRITE_GAUCHE equ 112
    endc
; Le module NG_SPRITE active la boucle rapide. Conserver le code
; historique pour les inclusions directes sans sélection de module.
    ifd NG_SPRITE
NgSpriteFast equ 1
    else
    ifd NG_CLIP
NgSpriteFast equ 1
    endc
    endc
Silhouette
    and.w #511,d0
    cmp.w #320,d0
    blo.s .visible
    sub.w #512,d0
    cmp.w #-NG_SPRITE_GAUCHE,d0
    blt .retour
.visible
    ifd NG_CLIP
    move.w d2,d5
.phase
    endc
    ifd NgSpriteFast
    ifd NG_SPRITE_PAIRS
    moveq #14,d3
    else
    moveq #15,d3
    endc
    and.w d0,d3
    mulu d1,d3
    ; Phase × groupes × 10 tient sur un mot avant la hauteur.
    move.w d3,d4
    lsl.w #2,d3
    add.w d4,d3
    ifnd NG_SPRITE_PAIRS
    add.w d3,d3
    endc
    mulu d2,d3
    else
    move.w d0,d3
    ifd NG_SPRITE_PAIRS
    and.w #14,d3
    else
    and.w #15,d3
    endc
    mulu d1,d3
    mulu d2,d3
    ifd NG_SPRITE_PAIRS
    mulu #5,d3
    else
    mulu #10,d3
    endc
    endc
    adda.l d3,a1
    ifd NG_CLIP
    move.w d5,d2
    endc
    ifd NgSpriteFast
    move.w d1,d4
    asr.w #4,d0
    else
    asr.w #4,d0
    move.w d1,d4
    tst.w d0
    endc
    bpl.s .droite
    add.w d0,d4
    ifd NgSpriteFast
    ble.s .retour
    muls #-10,d0
    else
    ble .retour
    neg.w d0
    mulu #10,d0
    endc
    adda.w d0,a1
    bra.s .copie
.droite
    moveq #20,d3
    sub.w d0,d3
    cmp.w d3,d4
    ble.s .place
    move.w d3,d4
.place
    lsl.w #3,d0
    adda.w d0,a0
.copie
    sub.w d4,d1
    ifd NgSpriteFast
    beq.s .contigu
    endc
    mulu #10,d1
.contigu
    moveq #20,d3
    sub.w d4,d3
    lsl.w #3,d3
    subq.w #1,d4
    subq.w #1,d2
.ligne
    move.w d4,d5
.groupe
    move.w (a1)+,d0
    beq.s .plein
    cmp.w #-1,d0
    ifd NG_SPRITE_SAUT_VIDE
    bne.s .partiel
    addq.l #8,a0
    addq.l #8,a1
    dbra d5,.groupe
    bra.s .finLigne
.partiel
    else
    beq.s .vide
    endc
    ifd NgSpriteFast
    ; Dupliquer en registres, sans relire le masque sur le bus ST.
    move.w d0,d7
    swap d0
    move.w d7,d0
    else
    swap d0
    move.w -2(a1),d0
    endc
    rept 2
    move.l (a0),d7
    and.l d0,d7
    or.l (a1)+,d7
    move.l d7,(a0)+
    endr
    ifd NG_SPRITE_SAUT_VIDE
    dbra d5,.groupe
    bra.s .finLigne
    else
    ifd NgSpriteFast
    dbra d5,.groupe
    bra.s .finLigne
    else
    bra.s .suite
    endc
    endc
.plein
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    ifnd NG_SPRITE_SAUT_VIDE
    bra.s .suite
.vide
    addq.l #8,a0
    addq.l #8,a1
.suite
    endc
    dbra d5,.groupe
.finLigne

    adda.w d1,a1
    adda.w d3,a0
    dbra d2,.ligne
.retour
    rts

    ifd NG_CLIP
; Comme Silhouette, avec A0 = page entière, X signé et Y dans D3.W.
; Le pas de ligne inclut le groupe de débordement à droite.
.clip
    bsr NgClipRows
    tst.w d5
    beq.s .retour
    tst.w d7
    beq .phase
    mulu #10,d7
    adda.l d7,a1
    bra .phase
NgSpriteClip equ .clip
    endc
