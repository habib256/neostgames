; 8 phases de 4096 octets de dessin et 512 de masque. Le bas de la
; citadelle suit la huitième phase dans les 40 Kio du premier plan.
; Le combat dans les champs emprunte les phases 1 à 7. La phase
; initiale et le fond fixe restent toujours en place.
RefaitPignons
    lea Village+4608,a0
    moveq #2,d2
.phase
    bsr.s DecalePignons
    addq.w #2,d2
    cmp.w #16,d2
    blo.s .phase
    rts
DecalePignons
    lea Village,a1
DecaleMaisons
    moveq #31,d7
    bsr.s RangeesPignons
    bra.s MasquesPignons
RangeesPignons
.ligne
    move.l a1,a2
    moveq #14,d6
.mot
    rept 4
    move.w (a1)+,d0
    swap d0
    move.w 6(a1),d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a0)+
    endr
    dbra d6,.mot
    rept 4
    move.w (a1)+,d0
    swap d0
    move.w (a2)+,d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a0)+
    endr
    dbra d7,.ligne
    rts
MasquesPignons
    moveq #15,d7
.masque
    move.l a1,a2
    moveq #14,d6
.bits
    move.l (a1),d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a0)+
    addq.l #2,a1
    dbra d6,.bits
    move.w (a1)+,d0
    swap d0
    move.w (a2),d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a0)+
    dbra d7,.masque
    rts

; D0 abscisse, A0 ligne 84, D6 caméra conservée. Composer les seize
; lignes de tuiles directement avec le fond fixe, même après un saut.
AffichePignons
    move.w d0,d4
    and.w #254,d4
    lea PositionToits,a2
    adda.w Page,a2
    tst.w PlanDemo
    bne.s .verifie
    ; En combat le plan peut être recouvert par une pose aérienne.
    ; Après copie depuis Intact, la clé de page est invalidée aussi.
    tst.b HautIntact
    beq.s .refait
.verifie
    cmp.w (a2),d4
    bne.s .refait
    lea 40*160(a0),a0
    rts
.refait
    move.w d4,(a2)
    tst.w PlanDemo
    beq.s PeintPignons
    cmp.w CleMilieu,d4
    beq.s .copie
    move.l a0,-(sp)
    bsr.s PreparePignons
    move.l (sp)+,a0
.copie
    lea CacheMilieu,a1
    moveq #39,d7
    suba.l a6,a6
    bra CopieRoute
PreparePignons
    move.w d4,CleMilieu
    lea CacheMilieu,a0
PeintPignons
    lea Village+36864,a1
    moveq #7,d7
    suba.l a6,a6
    move.w d4,-(sp)
    bsr CopieRoute
    move.w (sp)+,d4
    move.w d4,d0
    and.w #14,d0
    mulu #2304,d0
    lea Village,a2
    adda.l d0,a2
PosePignons
    lea 4096(a2),a3
    and.w #240,d4
    lsr.w #1,d4
    adda.w d4,a2
    move.w d4,d0
    lsr.w #2,d0
    adda.w d0,a3
    move.l a3,a5
    lea 128(a2),a4
    suba.w d4,a4
    moveq #15,d7
.ligne
    moveq #19,d3
.groupe
    move.w (a3)+,d1
    cmp.w #-1,d1
    bne.s .masque
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    addq.l #8,a2
    bra.s .avance
.masque
    swap d1
    move.w -2(a3),d1
    rept 2
    move.l (a1)+,d2
    and.l d1,d2
    or.l (a2)+,d2
    move.l d2,(a0)+
    endr
.avance
    cmpa.l a4,a2
    bne.s .suite
    lea -128(a2),a2
    lea -32(a3),a3
.suite
    dbra d3,.groupe
    move.l a4,a2
    adda.w d4,a2
    lea 128(a4),a4
    lea 32(a5),a5
    move.l a5,a3
    dbra d7,.ligne
    move.l a2,a1
    move.w d4,d0
    moveq #15,d7
    bra CopieTalus
