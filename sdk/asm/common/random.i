; Deux compteurs de Weyl indépendants. D1.L = graine NGR1, A0 pair.
NG_RANDOM_BYTES equ 8
NgRandomInit
    move.l d1,(a0)
    move.l d1,d0
    eor.l #$a5a5a5a5,d0
    move.l d0,4(a0)
    rts

; Résultat D0.L, D1 et CCR libres. Le mélange est réversible sur 32 bits.
NgRandomLogic
    add.l #$9e3779b9,(a0)
    move.l (a0),d0
    bra.s NgRandomMix
NgRandomVisual
    add.l #$6d2b79f5,4(a0)
    move.l 4(a0),d0
NgRandomMix
    move.l d0,d1
    lsl.l #7,d1
    eor.l d1,d0
    move.l d0,d1
    swap d1
    and.l #$ffff,d1
    eor.l d1,d0
    move.l d0,d1
    lsl.l #5,d1
    eor.l d1,d0
    rts
