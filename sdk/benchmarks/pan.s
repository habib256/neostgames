; Banc hors API. Deux sources signées indépendantes de 512 octets.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_DMA equ 1
NG_DMA_MIX equ 1
NG_YM equ 1
    section text
    include "include/asm/neost.i"
Demarre
    NgEntreePAL Retour
    NgSauveMix Original,Ports
    move.l #Vertical,$70.w
    move.w #119,d7
.warm
    stop #$2300
    dbra d7,.warm
    tst.b NgDmaReady
    beq Succes
    lea Reference,a6
    lea Pans,a5
    move.l #$abcdef12,Guard
Case
    move.l #VoiceA,NgMixA
    move.l #VoiceB,NgMixB
    move.l #VoiceA+512,NgMixA+4
    move.l #VoiceB+512,NgMixB+4
    clr.l NgMixWrite
    move.w #512,d7
Mono
    bsr NgMixFill
MonoEnd
    lea NgMixBuffer,a2
    move.w #127,d7
.check
    cmpm.l (a2)+,(a6)+
    bne Echec
    dbra d7,.check
    lea VoiceA,a0
    lea VoiceB,a1
    lea NgMixBuffer,a2
    move.w (a5)+,d4
    move.w (a5)+,d5
    move.w #511,d7
Stereo
    bsr Pan
StereoEnd
    lea NgMixBuffer,a2
    move.w #255,d7
.check
    cmpm.l (a2)+,(a6)+
    bne Echec
    dbra d7,.check
    cmp.l #$abcdef12,Guard
    bne Echec
    stop #$2300
    lea Marker,a0
    NgYm11 Ports
    moveq #0,d0
    move.l #NgMixBuffer,d1
    move.l #NgMixBuffer+1024,d2
    moveq #3,d3
    bsr NgDmaStartMode
    moveq #6,d7
.play
    stop #$2300
    dbra d7,.play
    bsr NgDmaStop
    moveq #3,d7
.gap
    stop #$2300
    dbra d7,.gap
    addq.b #1,Marker
    cmp.b #186,Marker
    blo Case
Succes
    nop
Echec
    move.w #$2700,sr
    NgRendMix Original
    NgSortiePAL
Retour
    rts
Vertical
    rte

; D4 et D5 : gain droit de 0 à 4. La somme des gains vaut 4 par voix.
; Calculer la voie gauche par différence avant d'arrondir.
Pan
    move.b (a0)+,d0
    ext.w d0
    move.b (a1)+,d1
    ext.w d1
    move.w d0,d2
    add.w d1,d2
    lsl.w #2,d2
    muls d4,d0
    muls d5,d1
    add.w d1,d0
    sub.w d0,d2
    asr.w #3,d2
    asr.w #3,d0
    move.b d2,(a2)+
    move.b d0,(a2)+
    dbra d7,Pan
    rts
    section data
Marker dc.b 180,3,7,2,0,0,11,63,0,0,0
    even
Pans incbin "pans.bin"
VoiceA incbin "a.bin"
VoiceB incbin "b.bin"
Reference incbin "ref.bin"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatDma ds.b NG_DMA_BYTES
EtatMix ds.b NG_MIX_BYTES
Guard ds.l 1
Ports ds.b 1
Original ds.b 1
