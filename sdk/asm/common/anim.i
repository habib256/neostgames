; A1 = banque NGA1 alignée, D0.W = numéro de pose non signé.
; Retour D0.L = 0 ou -1. Banque produite par NGTool et déjà validée.
NgPose
    cmp.w 4(a1),d0
    bhs.s .invalide
    move.w 6(a1),d1
    lsr.w #4,d1
    addq.w #1,d1
    move.w 8(a1),d2
    move.w 10(a1),d3
    move.w 12(a1),d4
    moveq #0,d5
    move.b 15(a1),d5
    moveq #0,d6
    move.b 14(a1),d6
    and.l #$ffff,d0
    lsl.l #2,d0
    move.l 16(a1,d0.l),d0
    adda.l d0,a1
    moveq #0,d0
    rts
.invalide
    moveq #-1,d0
    rts
