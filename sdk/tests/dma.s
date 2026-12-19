NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_YM equ 1
NG_YMFX equ 1
NG_DMA equ 1
    section text
    include "include/asm/neost.i"
Demarre
    NgEntreePAL Retour,Mask
    NgSauveMix Original,Ports
    move.l #Vertical,$70.w
    move.w #119,d7
Attend
    stop #$2300
    dbra d7,Attend
    move.w #$2700,sr
    lea Sample,a0
    move.l #SampleEnd-Sample,d0
    move.b #4,5(a0)
    bsr NgDmaPlay
    cmp.l #-1,d0
    bne Fail
    clr.b Sample+5
    lea Sample+1,a0
    move.l #SampleEnd-Sample,d0
    bsr NgDmaPlay
    cmp.l #-1,d0
    bne Fail
    moveq #0,d7
Tick
    stop #$2300
    move.w #$2700,sr
    cmp.w #4,d7
    beq.s Trigger
    cmp.w #15,d7
    beq.s Trigger
    cmp.w #10,d7
    bne.s Music
    bsr NgDmaStop
    clr.w Voice+4
    tst.b NgDmaReady
    beq.s Music
    btst #0,$ffff8901.w
    bne Fail
    bra.s Music
Trigger
    lea Sample,a0
    move.l #SampleEnd-Sample,d0
    bsr NgDmaPlay
    tst.l d0
    bmi Fail
    bne.s Playing
Fallback
    lea Effect,a0
    lea Voice,a2
    moveq #14,d0
    moveq #1,d1
    bsr NgPlayFx
    cmp.l #1,d0
    bne Fail
    bra.s Music
Playing
    ; Rejeter une longueur incohérente sans interrompre le son en cours.
    move.l #SampleEnd-Sample-2,d0
    bsr NgDmaPlay
    cmp.l #-1,d0
    bne Fail
    btst #0,$ffff8901.w
    beq Fail
Music
    lea Score,a0
    lea Row,a1
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0)+,(a1)+
    move.b (a0),(a1)
    add.b d7,Row
    cmp.w #8,d7
    bhs.s .mute
    move.b #6,Row+8
.mute
    lea Row,a0
    lea Voice,a2
    bsr NgYmFx
    lea Row,a0
    NgYm11 Ports
    addq.w #1,d7
    cmp.w #52,d7
    blo Tick
    tst.b NgDmaReady
    beq.s Close
    btst #0,$ffff8901.w
    bne Fail
    ; Quitter juste après un redémarrage, sans arrêt explicite.
    lea Sample,a0
    move.l #SampleEnd-Sample,d0
    bsr NgDmaPlay
    cmp.l #1,d0
    bne Fail
Close
    NgRendMix Original
    NgSortiePAL
    tst.b NgDmaReady
    bne Echec
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s Succes
    lea $ffff8901.w,a0
    movep.l 0(a0),d0
    cmp.l NgDmaSaved,d0
    bne.s Echec
    movep.w 14(a0),d0
    cmp.w NgDmaSaved+4,d0
    bne.s Echec
    move.b 18(a0),d0
    cmp.b NgDmaSaved+6,d0
    bne.s Echec
    move.b 32(a0),d0
    cmp.b NgDmaSaved+7,d0
    bne.s Echec
Succes
    move.w OldSr,sr
    rts
Fail
    NgRendMix Original
    NgSortiePAL
Echec
    move.w OldSr,sr
Retour
    rts
Mask
    move.w sr,OldSr
    move.w #$2700,sr
    rts
Vertical
    rte
    section data
Score dc.b 120,2,43,3,0,0,11,60,0,0,0
    even
Effect dc.b "NGF1"
    dc.w 1,0,16,320
    dc.b 0,13
Sample incbin "sound.ngp"
SampleEnd
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatDma ds.b NG_DMA_BYTES
Voice ds.b NG_YMFX_BYTES
OldSr ds.w 1
Ports ds.b 1
Original ds.b 1
Row ds.b 12
