; Un pas logique = un octet maintenu et un octet d'impulsions.
; A0 = enregistrement pair, D0.L = capacité, D1.L = graine, D2.W = Hz.
NgReplayInit
    cmp.l #12,d0
    blo.s .erreur
    tst.w d2
    beq.s .erreur
    move.l #$4e475231,(a0)
    move.l d1,4(a0)
    move.w d2,8(a0)
    clr.w 10(a0)
    moveq #12,d0
    rts
.erreur
    moveq #-1,d0
    rts

; A0 et D0 comme ci-dessus. D1.B = actions maintenues, D2.B = impulsions.
; D0.L reçoit la taille utilisée ou -1 si plein. Un échec préserve le préfixe.
NgReplayNote
    cmp.l #12,d0
    blo.s .erreur
    cmp.l #$4e475231,(a0)
    bne.s .erreur
    moveq #0,d3
    move.w 10(a0),d3
    lsl.l #2,d3
    add.l #12,d3
    cmp.l d0,d3
    bhi.s .erreur
    lea (a0,d3.l),a1
    cmp.l #12,d3
    beq.s .nouveau
    cmp.b -2(a1),d1
    bne.s .nouveau
    cmp.b -1(a1),d2
    bne.s .nouveau
    cmp.w #-1,-4(a1)
    beq.s .nouveau
    addq.w #1,-4(a1)
    bra.s .fin
.nouveau
    addq.l #4,d3
    cmp.l d0,d3
    bhi.s .erreur
    cmp.w #-1,10(a0)
    beq.s .erreur
    addq.w #1,10(a0)
    move.w #1,(a1)+
    move.b d1,(a1)+
    move.b d2,(a1)
.fin
    move.l d3,d0
    rts
.erreur
    moveq #-1,d0
    rts

NG_REPLAY_BYTES equ 12
; A0 = source, D0.L = longueur exacte, A2 = curseur indépendant.
NgReplayOuvre
    cmp.l #12,d0
    blo.s .erreur
    cmp.l #$4e475231,(a0)
    bne.s .erreur
    tst.w 8(a0)
    beq.s .erreur
    moveq #0,d3
    move.w 10(a0),d3
    lsl.l #2,d3
    add.l #12,d3
    cmp.l d3,d0
    bne.s .erreur
    lea 12(a0),a1
    move.w 10(a0),d3
    beq.s .pret
    subq.w #1,d3
.verifie
    tst.w (a1)
    beq.s .erreur
    addq.l #4,a1
    dbra d3,.verifie
.pret
    lea 12(a0),a1
    move.l a1,(a2)
    add.l a0,d0
    move.l d0,4(a2)
    clr.l 8(a2)
    move.l -8(a1),d1
    move.w -4(a1),d2
    moveq #0,d0
    rts
.erreur
    moveq #-1,d0
    rts

; D0.L = 1 si un pas est disponible, 0 en fin de flux.
; D1.B = maintenu, D2.B = appui, D3.B = relâchement.
NgReplayLit
    moveq #0,d0
    movea.l (a2),a1
    cmpa.l 4(a2),a1
    bhs.s .fin
    tst.w 8(a2)
    bne.s .lit
    move.w (a1),8(a2)
.lit
    move.b 2(a1),d1
    move.b 3(a1),d2
    move.b 10(a2),d3
    move.b d1,10(a2)
    subq.w #1,8(a2)
    bne.s .suite
    addq.l #4,(a2)
.suite
    moveq #1,d0
    bra.s NgActions
.fin
    rts

; Calcul commun en direct et en rejeu. D3.B reçoit l'état précédent.
; Une impulsion déjà terminée produit appui et relâchement au même pas.
NgActions
    move.b d3,d4
    not.b d4
    and.b d1,d4
    or.b d4,d2
    or.b d2,d3
    move.b d1,d4
    not.b d4
    and.b d4,d3
    rts
