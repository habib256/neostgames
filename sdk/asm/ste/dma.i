    ifnd NG_RESTORE
    fail "NG_DMA requires NG_RESTORE"
    endc
NG_DMA_BYTES equ 10
NgDmaReady equ EtatDma
NgDmaSaved equ EtatDma+2

; Les références de la file cessent d'être valides dès l'arrêt.
NgDmaDetachMix macro
    ifd NG_DMA_MIX
    clr.b NgMixActive
    ifd NG_MIX_QUEUE
    clr.l NgMixHead
    clr.l NgMixTail
    endc
    endc
    endm

; SR=$2700. Laisser intact un lecteur déjà actif.
NgDmaOpen
    NgDmaDetachMix
    clr.b NgDmaReady
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s .done
    lea $ffff8901.w,a0
    btst #0,(a0)
    bne.s .done
    movep.l 0(a0),d0
    move.l d0,NgDmaSaved
    movep.w 14(a0),d0
    move.w d0,NgDmaSaved+4
    move.b 18(a0),NgDmaSaved+6
    move.b 32(a0),NgDmaSaved+7
    NgRestoreDma NgDmaClose
    st NgDmaReady
.done
    rts

NgDmaClose
    NgDmaDetachMix
    lea $ffff8901.w,a0
    clr.b (a0)
    move.l NgDmaSaved,d0
    movep.l d0,0(a0)
    move.w NgDmaSaved+4,d0
    movep.w d0,14(a0)
    move.b NgDmaSaved+6,18(a0)
    move.b NgDmaSaved+7,32(a0)
    clr.b NgDmaReady
    rts

NgDmaStop
    NgDmaDetachMix
    tst.b NgDmaReady
    beq.s .done
    clr.b $ffff8901.w
.done
    rts

; A0 = NGP1, D0.L = octets disponibles. Aucun changement sur erreur.
; Retour 1 = lancé, 0 = indisponible, -1 = invalide.
NgDmaPlay
    bsr NgDmaCheck
    tst.l d0
    bmi.s .done
    moveq #1,d3
    bra NgDmaStart
.done
    rts

; Résultat valide : D1 = début, D2 = fin exclusive, D0 = indice de fréquence.
NgDmaCheck
    move.l a0,d1
    btst #0,d1
    bne.s .bad
    cmp.l #14,d0
    blo.s .bad
    cmp.l #524300,d0
    bhi.s .bad
    btst #0,d0
    bne.s .bad
    move.l d1,d2
    add.l d0,d2
    bcs.s .bad
    cmp.l #$400000,d2
    bhs.s .bad
    cmp.l #$4e475031,(a0)
    bne.s .bad
    cmp.b #1,4(a0)
    bne.s .bad
    sub.l #12,d0
    cmp.l 8(a0),d0
    bne.s .bad
    moveq #0,d0
    move.b 5(a0),d0
    cmp.w #3,d0
    bhi.s .bad
    move.w d0,d3
    add.w d3,d3
    lea NgDmaRates(pc),a1
    move.w (a1,d3.w),d3
    cmp.w 6(a0),d3
    bne.s .bad
    add.l #12,d1
    rts
.bad
    moveq #-1,d0
    rts
NG_DMA_HZ0 equ 6258
NG_DMA_HZ1 equ 12517
NG_DMA_HZ2 equ 25033
NG_DMA_HZ3 equ 50066
NgDmaRates dc.w NG_DMA_HZ0,NG_DMA_HZ1,NG_DMA_HZ2,NG_DMA_HZ3

; D3.B = 1 (unique) ou 3 (boucle). Arrêt avant reprogrammation.
NgDmaStart
    or.b #$80,d0
NgDmaStartMode
    NgDmaDetachMix
    tst.b NgDmaReady
    beq.s .off
    lea $ffff8901.w,a1
    clr.b (a1)
    movep.w d1,4(a1)
    swap d1
    move.b d1,2(a1)
    movep.w d2,16(a1)
    swap d2
    move.b d2,14(a1)
    move.b d0,32(a1)
    move.b d3,(a1)
    moveq #1,d0
    rts
.off
    moveq #0,d0
    rts
