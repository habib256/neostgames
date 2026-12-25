; Les banques du port et des mines ne transportent que la phase zéro.
; Boucler à la fin de chaque rangée sans garder de raccord en mémoire.
DecaleDecor
    ; Les remparts et la flottille disposent de la même découpe.
    cmp.w #2,Port
    beq.s .phases
    tst.w EnMer
    bne.s .phases
    ; Mettre le fond hors des sept phases à reconstruire.
    lea Village+4608,a1
    lea Village+36864,a0
    move.w #959,d7
.fond
    move.l (a1)+,(a0)+
    dbra d7,.fond
.phases
    bsr ReprendRive
    lea Muret,a0
    ; La phase comprimée conserve son format de transport. Éliminer
    ; sur place les 32 octets redondants avant de faire les 15 suivantes.
    move.l a0,a1
PrepareDalles
    move.l a0,a2
    moveq #16,d7
.sol
    rept 16
    move.l (a1)+,(a2)+
    endr
    lea 32(a1),a1
    dbra d7,.sol
PhasesDalles
    move.w #1088,d3
    moveq #16,d4
    moveq #27,d5
    bra.s DecaleRangs

; Restaurer uniquement les plans écrasés par les phases de course.
; Les seize phases du sol restent intactes pendant toute la partie.
ReprendRive
    cmp.w #2,Port
    beq.s .talus
    tst.w EnMer
    bne.s .talus
    bsr RefaitPignons
    bra.s .eau
.talus
    lea Village,a0
    move.w #5120,d3
    moveq #39,d4
    moveq #59,d5
    bsr.s DecaleRangs
.eau
RefaitBerges
    lea Berges,a0
    move.w #3328,d3
    moveq #12,d4
    moveq #123,d5
DecaleRangs
    lea (a0,d3.w),a1
    moveq #2,d2
    cmp.w #1088,d3
    bne.s .phase
    moveq #1,d2
.phase
    bsr.s DecalePlan
    addq.w #1,d2
    cmp.w #1088,d3
    beq.s .phaseSol
    addq.w #1,d2
.phaseSol
    cmp.w #16,d2
    blo.s .phase
    rts
; Phase 0..8 : (suivant,courant) tourné à gauche. Pour 9..15,
; (courant,suivant) décalé à droite de 16-phase donne le même mot
; bas. Les deux lectures sont indépendantes et avancent une seule fois.
; Sens, registre de décalage, mot courant, suivant, registre de travail.
GlissePlan macro
    ifeq \1
    move.w \4,\5
    swap \5
    move.w \3,\5
    rol.l \2,\5
    else
    move.w \3,\5
    swap \5
    move.w \4,\5
    lsr.l \2,\5
    endc
    endm

; D2 phase, D5 nombre de mots avant le dernier groupe moins un.
; A2 source et A1 sortie avancent ensemble, D7 lignes moins un.
BouclePlan macro
.ligne\@
    move.l a2,a3
    move.w d5,d6
    lsr.w #2,d6
.mot\@
    rept 4
    ifeq \1
    GlissePlan 0,d2,(a2)+,8(a2),d0
    else
    GlissePlan 1,d2,(a2)+,6(a2),d0
    endc
    move.w d0,(a1)+
    endr
    dbra d6,.mot\@
    rept 4
    GlissePlan \1,d2,(a2)+,(a3)+,d0
    move.w d0,(a1)+
    endr
    dbra d7,.ligne\@
    endm

DecalePlan
    move.l a0,a2
    move.w d4,d7
DecaleSansRaccord
    cmp.w #8,d2
    bhi .droite
    BouclePlan 0
    rts
.droite
    move.w d2,-(sp)
    neg.w d2
    add.w #16,d2
    BouclePlan 1
    move.w (sp)+,d2
    rts

; Trois encres espacées d'un tiers de cycle font couler la lave.
Fusion
    move.w HorlogeRoute+2,d0
    lsr.w #1,d0
    and.w #14,d0
    lea Incandescence(pc),a0
    move.w (a0,d0.w),$ffff824e.w
    move.w 6(a0,d0.w),$ffff8250.w
    move.w 12(a0,d0.w),$ffff825e.w
    rts
Incandescence dc.w $710,$720,$741,$762,$774,$753,$731,$720,$710,$720,$741,$762,$774,$753

; Chaque particule se déplace dans un groupe de seize pixels à elle.
; Restaurer uniquement ces groupes dans la partie fixe du panorama.
Cendres
    lea AnciennesCendres(pc),a2
    move.w Page,d0
    lsl.w #3,d0
    adda.w d0,a2
    lea Horizon,a0
    move.l Dos,a1
    lea Sources(pc),a3
    move.w HorlogeRoute+2,d3
    lsr.w #1,d3
    moveq #7,d7
.suite
    move.w (a2),d0
    beq.s .neuve
    move.l (a0,d0.w),(a1,d0.w)
    move.l 4(a0,d0.w),4(a1,d0.w)
.neuve
    addq.w #5,d3
    move.w d3,d0
    and.w #31,d0
    mulu #160,d0
    neg.w d0
    add.w (a3)+,d0
    move.w d0,(a2)+
    move.w d3,d1
    and.w #14,d1
    lea Derive(pc),a4
    move.w (a4,d1.w),d1
    or.w d1,(a1,d0.w)
    or.w d1,2(a1,d0.w)
    or.w d1,4(a1,d0.w)
    or.w d1,6(a1,d0.w)
    dbra d7,.suite
    rts
Sources dc.w 62*160+8,59*160+24,63*160+48,61*160+72
    dc.w 57*160+80,63*160+96,58*160+128,61*160+144
Derive dc.w $80,$40,$20,$10,$20,$40,$80,$100
AnciennesCendres dcb.w 32,0
