; Deux coureurs désarmés. La phase dépend du déplacement du sol,
; avec cinq poses de décalage. Ne jamais activer les fiches de combat.
FuiteTitre
    lea Bande,a5
    move.w #208,d1
    move.w Camera+2,d0
    lsr.w #1,d0
    bsr.s .court
    lea Bande+TailleG,a5
    move.w #272,d1
    move.w Camera+2,d0
    lsr.w #1,d0
    addq.w #5,d0
.court
    and.w #15,d0
    lsl.w #2,d0
    lea FuiteIndex,a2
    bra DessinePoseG
DessineHorde
    cmp.w #3,Bilan
    beq FuiteTitre
    tst.w Couronne
    beq.s .bande
    bsr PeintRoi
    bra TraceOnde
.bande
    cmp.w #2,Port
    beq DessineMines
    ifd EXTRA
    bsr PeintFigurants
    endc
    lea Bande,a5
    bsr.s PeintG
    lea Bande+TailleG,a5
PeintG
    tst.w VieG(a5)
    bne.s .visible
    rts
.visible
    move.w PoseG(a5),d0
    move.w (a5),d1
    tst.w Port
    beq.s .ville
    cmp.w #2,d0
    bne.s .marin
    move.w d1,d0
    lsr.w #2,d0
    and.w #1,d0
.marin
    lea TableMarins(pc),a0
    lea Bande+TailleG,a2
    cmpa.l a2,a5
    bne.s .pose
    lea 15(a0),a0
.pose
    move.b (a0,d0.w),d0
    bra.s .fixe
.ville
    cmp.w #2,d0
    bne.s .fixe
    addq.w #1,d1
    and.w #-2,d1
    move.w d1,d0
    tst.w DirG(a5)
    bmi.s .phase
    neg.w d0
    addq.w #1,d0
.phase
    and.w #15,d0
    add.w #16,d0
    bra.s .index
.fixe
    lsl.w #3,d0
    addq.w #2,d1
    move.w d1,d2
    and.w #12,d2
    lsr.w #2,d2
    add.w d2,d0
    tst.w DirG(a5)
    bmi.s .index
    addq.w #4,d0
.index
    lsl.w #2,d0
    lea Adresses,a2
DessinePoseG
    lea Horde,a1
    adda.l (a2,d0.w),a1
    move.l Dos,a0
    lsr.w #4,d1
    lsl.w #3,d1
    adda.w d1,a0
    lea 140*160-16(a0),a3
    move.l a3,d0
    sub.l Dos,d0
    ifd EXTRA
    lea SilhouetteTest,a2
    cmpa.l a2,a5
    beq.s MasqueG
    endc
    lea Bande,a2
    cmpa.l a2,a5
    bne.s .second
    Marque 1,2
    bra.s MasqueG
.second
    Marque 2,2
MasqueG
    lea Motifs+32768,a2
    move.w (a1)+,d7
.bloc
    move.w (a1)+,d0
    lea (a3,d0.w),a4
    move.w (a1)+,d1
    lea (a2,d1.w),a0
    move.w (a0)+,d0
    swap d0
    move.w -2(a0),d0
    rept 2
    move.l (a4),d2
    and.l d0,d2
    or.l (a0)+,d2
    move.l d2,(a4)+
    endr
    dbra d7,.bloc
    move.w (a1)+,d7
    bmi.s .fin
    lea Pleins,a2
.opaque
    move.w (a1)+,d0
    lea (a3,d0.w),a4
    move.w (a1)+,d1
    lea (a2,d1.w),a0
    move.l (a0)+,(a4)+
    move.l (a0),(a4)
    dbra d7,.opaque
.fin
    rts

TableMarins
    dc.b 0,1,0,1,2,2,3,3,4,5,6,0,7,7,0
    dc.b 8,9,8,9,10,10,11,11,12,12,13,8,14,14,8

; Une signature par page évite de repeindre les gemmes à chaque VBL.
Statut
    move.w AvanceRaid,d0
    lsl.w #2,d0
    or.w Bilan,d0
    lsl.w #4,d0
    or.w Vague,d0
    lsl.w #4,d0
    or.w Coeurs,d0
    lsl.w #4,d0
    or.w VieCible,d0
    lea Scores,a0
    adda.w Page,a0
    cmp.w (a0),d0
    beq .fin
    move.w d0,(a0)
    move.l Dos,a0
    lea Bandeau,a1
    moveq #15,d7
    suba.l a6,a6
    bsr CopieRoute
    move.l Dos,a0
    addq.l #8,a0
    move.w Coeurs,d6
    beq.s .ennemi
.heros
    lea Bandeau+2560,a1
    bsr Gemme
    addq.l #8,a0
    subq.w #1,d6
    bne.s .heros
.ennemi
    move.l Dos,a0
    lea 144(a0),a0
    move.w VieCible,d6
    beq.s .chiffre
.vert
    lea Bandeau+2688,a1
    bsr Gemme
    subq.l #8,a0
    subq.w #1,d6
    bne.s .vert
.chiffre
    move.l Dos,a0
    lea 96(a0),a0
    tst.w Couronne
    beq.s .vague
    lea Bandeau+7936,a1
    moveq #15,d7
.roi
    movem.l (a1)+,d0-d5/a2-a3
    movem.l d0-d5/a2-a3,-16(a0)
    lea 160(a0),a0
    dbra d7,.roi
    bra.s .sort
.vague
    move.w Vague,d0
    lsl.w #7,d0
    lea Bandeau+2688,a1
    adda.w d0,a1
    bsr Gemme
    tst.w AvanceRaid
    beq.s .sort
    lea Bandeau+7296,a1
    move.l Dos,a0
    lea 112(a0),a0
    moveq #15,d7
.fleche
    rept 10
    move.l (a1)+,(a0)+
    endr
    lea 120(a0),a0
    dbra d7,.fleche
    rts
.sort
    tst.w Bilan
    beq.s .fin
    lea Bandeau+3456,a1
    cmp.w #1,Bilan
    beq.s .message
    lea 1280(a1),a1
    cmp.w #3,Bilan
    bne.s .message
    lea 1280(a1),a1
.message
    move.l Dos,a0
    lea 40(a0),a0
    moveq #15,d7
.ligne
    rept 20
    move.l (a1)+,(a0)+
    endr
    lea 80(a0),a0
    dbra d7,.ligne
.fin
    rts
Gemme
    move.l a0,a2
    moveq #15,d7
.ligne
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)
    lea 156(a2),a2
    dbra d7,.ligne
    rts

    include "raid/asm/figurants.i"
    include "raid/asm/silhouettes.i"
