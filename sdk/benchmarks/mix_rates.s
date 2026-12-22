NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_DMA equ 1
NG_DMA_MIX equ 1
NG_MIX_QUEUE equ 1
    section text
    include "include/asm/neost.i"
Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    move.w #119,d7
.warm
    stop #$2300
    dbra d7,.warm
    lea Sound,a0
    move.l #32780,d0
    movea.l a0,a2
    move.l d0,d4
Prime
    bsr NgMixStart
Ready
    tst.l d0
    bmi Echec
    beq Succes
    move.l Vbl,Last
    ; La demande est valide en lecture directe, mais à une autre fréquence.
    lea Other,a0
    moveq #14,d0
    moveq #0,d4
    moveq #1,d5
    bsr NgMixRequest
    cmp.l #-1,d0
    bne Echec
    moveq #0,d6
Loop
    stop #$2300
    addq.w #1,d6
    cmp.w #10,d6
    beq.s Loop
    move.l Vbl,d0
    move.l d0,d1
    sub.l Last,d0
    move.l d1,Last
Block
    bsr NgMixUpdate
Done
    tst.l d0
    bmi Echec
    cmp.w #24,d6
    blo.s Loop
    bsr NgDmaStop
    cmp.w #1,NgMixLate
    bne Echec
    tst.w NgMixUnderruns
    bne Echec
    cmp.l #NG_MIX_BLOCK*22,NgMixRead
    blo Echec
    cmp.l #NG_MIX_BLOCK*25,NgMixRead
    bhi Echec
    ; Deux voix identiques rendent le signal original, même aux crêtes.
    move.l NgMixWrite,d0
    sub.l #NG_MIX_CAP,d0
    lea Sound+12,a0
    adda.l d0,a0
    lea NgMixBuffer,a1
    move.w #NG_MIX_CAP-1,d1
.check
    and.w #NG_MIX_CAP-1,d0
    move.b (a0)+,d2
    cmp.b (a1,d0.w),d2
    bne.s Echec
    addq.w #1,d0
    dbra d1,.check
Succes
    nop
Echec
    move.w #$2700,sr
    NgSortiePAL
Retour
    rts
Vertical
    addq.l #1,Vbl
    rte
    section data
Other dc.b "NGP1",1
    ifeq NG_MIX_MODE
    dc.b 1
    dc.w NG_DMA_HZ1
    else
    dc.b 0
    dc.w NG_DMA_HZ0
    endc
    dc.l 2
    dc.w 0
Sound incbin "sound.ngp"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatDma ds.b NG_DMA_BYTES
EtatMix ds.b NG_MIX_BYTES
EtatFile ds.b NG_MIX_QUEUE_BYTES
Vbl ds.l 1
Last ds.l 1
