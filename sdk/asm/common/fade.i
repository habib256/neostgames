; A0 = table de palettes, D0.W = indice non signé. Saturer au dernier pas.
; A1 reçoit la palette sélectionnée, sans accès aux registres vidéo.
NgFade
    cmp.w (a0),d0
    bls.s .index
    move.w (a0),d0
.index
    and.l #$ffff,d0
    lsl.l #5,d0
    lea 2(a0,d0.l),a1
    rts
