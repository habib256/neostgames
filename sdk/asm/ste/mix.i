; Deux NGP1 à 6258 Hz. Une seule session, lecture mono en boucle.
    ifnd NG_DMA
    fail "NG_DMA_MIX requires NG_DMA"
    endc
NG_MIX_CAP equ 1024
NG_MIX_LEAD equ 378
NgMixA equ EtatMix
NgMixB equ EtatMix+8
NgMixRead equ EtatMix+16
NgMixWrite equ EtatMix+20
NgMixMinimum equ EtatMix+24
NgMixLate equ EtatMix+26
NgMixUnderruns equ EtatMix+28
NgMixActive equ EtatMix+30
NgMixBuffer equ EtatMix+32
NG_MIX_BYTES equ 32+NG_MIX_CAP

; A0/D0.L et A2/D4.L = adresses et tailles totales. Valider les deux
; avant d'arrêter la lecture précédente et de réutiliser le tampon.
NgMixStart
    bsr NgDmaCheck
    tst.l d0
    bne .bad
    move.l d1,d5
    move.l d2,d6
    movea.l a2,a0
    move.l d4,d0
    bsr NgDmaCheck
    tst.l d0
    bne .bad
    tst.b NgDmaReady
    beq .off
    move.l #NgMixBuffer+NG_MIX_CAP,d0
    cmp.l #$400000,d0
    bhs.s .bad
    bsr NgDmaStop
    move.l d5,NgMixA
    move.l d6,NgMixA+4
    move.l d1,NgMixB
    move.l d2,NgMixB+4
    clr.l NgMixRead
    clr.l NgMixWrite
    move.w #NG_MIX_LEAD,NgMixMinimum
    clr.w NgMixLate
    clr.w NgMixUnderruns
    move.w #NG_MIX_LEAD,d7
    bsr NgMixFill
    move.l #NgMixBuffer,d1
    move.l #NgMixBuffer+NG_MIX_CAP,d2
    moveq #0,d0
    moveq #3,d3
    bsr NgDmaStart
    st NgMixActive
    rts
.off
    moveq #0,d0
    rts
.bad
    moveq #-1,d0
    rts

; D0.L = VBL écoulées depuis le dernier relevé. Après une interruption
; longue le curseur modulo peut cacher un tour complet. Arrêter en défaut.
NgMixUpdate
    tst.b NgMixActive
    beq .off
    cmp.l #1,d0
    bls.s .sample
    addq.w #1,NgMixLate
    cmp.l #3,d0
    bhi.s .lost
.sample
    lea $ffff8901.w,a0
    ; Deux lectures concordantes des 16 bits bas suffisent modulo 1024.
.retry
    movep.w 10(a0),d1
    movep.w 10(a0),d2
    cmp.w d1,d2
    bne.s .retry
    move.l #NgMixBuffer,d0
    sub.w d0,d1
    sub.w NgMixRead+2,d1
    and.l #NG_MIX_CAP-1,d1
    add.l d1,NgMixRead
    move.l NgMixWrite,d2
    sub.l NgMixRead,d2
    ble.s .lost
    cmp.w NgMixMinimum,d2
    bhs.s .fill
    move.w d2,NgMixMinimum
.fill
    move.w #NG_MIX_LEAD,d7
    sub.w d2,d7
    beq .off
    cmp.w #252,d7
    bls.s .go
    move.w #252,d7
.go
    move.w d7,-(sp)
    bsr NgMixFill
    moveq #0,d0
    move.w (sp)+,d0
    rts
.lost
    addq.w #1,NgMixUnderruns
    clr.w NgMixMinimum
    bsr NgDmaStop
    moveq #-1,d0
    rts
.off
    moveq #0,d0
    rts

; Découper chaque bloc au premier bord de tampon ou de source.
; Les voix terminées contribuent zéro. Gain constant de 1/2 par voix.
NgMixFill
    movea.l NgMixA,a0
    movea.l NgMixB,a1
.next
    move.w NgMixWrite+2,d0
    and.w #NG_MIX_CAP-1,d0
    lea NgMixBuffer,a2
    adda.w d0,a2
    moveq #0,d3
    move.w #NG_MIX_CAP,d3
    sub.w d0,d3
    cmp.w d7,d3
    bls.s .voices
    move.w d7,d3
.voices
    move.l NgMixA+4,d4
    sub.l a0,d4
    beq.s .second
    cmp.l d3,d4
    bhs.s .second
    move.w d4,d3
.second
    move.l NgMixB+4,d5
    sub.l a1,d5
    beq.s .run
    cmp.l d3,d5
    bhs.s .run
    move.w d5,d3
.run
    move.w d3,d2
    subq.w #1,d2
    tst.l d4
    beq.s .noA
    tst.l d5
    beq.s .onlyA
.pair
    move.b (a0)+,d0
    ext.w d0
    move.b (a1)+,d1
    ext.w d1
    add.w d1,d0
    asr.w #1,d0
    move.b d0,(a2)+
    dbra d2,.pair
    bra.s .done
.onlyA
    move.b (a0)+,d0
    asr.b #1,d0
    move.b d0,(a2)+
    dbra d2,.onlyA
    bra.s .done
.noA
    tst.l d5
    beq.s .silence
.onlyB
    move.b (a1)+,d0
    asr.b #1,d0
    move.b d0,(a2)+
    dbra d2,.onlyB
    bra.s .done
.silence
    clr.b (a2)+
    dbra d2,.silence
.done
    add.l d3,NgMixWrite
    sub.w d3,d7
    bne .next
    move.l a0,NgMixA
    move.l a1,NgMixB
    rts
