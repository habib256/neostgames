NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_YM equ 1
NG_DMA equ 1
NG_DMA_MIX equ 1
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
    move.l #$ab1234cd,Before
    move.l #$ef567890,After
    lea Cases,a6
    clr.w Trial
Next
    stop #$2300
    movea.l (a6)+,a0
    move.l (a6)+,d0
    movea.l (a6)+,a2
    move.l (a6)+,d4
    movea.l (a6)+,a5
    bsr NgMixStart
    tst.l d0
    bmi Fail
    beq Unavailable
    ; Renvoyer une deuxième source tronquée sans perdre la session.
    movea.l -20(a6),a0
    move.l -16(a6),d0
    movea.l -12(a6),a2
    move.l -8(a6),d4
    subq.l #2,d4
    bsr NgMixStart
    cmp.l #-1,d0
    bne Fail
    tst.b NgMixActive
    beq Fail
    clr.l Checked
    bsr Verify
    clr.w Frame
    move.l Vbl,Last
Loop
    stop #$2300
    addq.w #1,Frame
    lea Score,a0
    move.b Frame+1,(a0)
    add.b #100,(a0)
    clr.b Score+8
    cmp.w #4,Frame
    bhs.s .mute
    move.b #5,Score+8
.mute
    NgYm11 Ports
    cmp.w #6,Frame
    beq Loop
    move.l Vbl,d0
    move.l d0,d1
    sub.l Last,d0
    move.l d1,Last
Block
    bsr NgMixUpdate
    move.l NgMixRead,d1
    move.l NgMixWrite,d2
    move.w Frame,d3
    move.w Trial,d4
    move.w NgMixMinimum,d5
Done
    tst.l d0
    ble Fail
    bsr Verify
    cmp.w #40,Frame
    blo Loop
    cmp.w #1,NgMixLate
    bne Fail
    tst.w NgMixUnderruns
    bne Fail
    cmp.l #4800,NgMixRead
    blo Fail
    ; Quatre trames sans mise à jour : constater la rupture et l'arrêt.
    moveq #3,d7
.delay
    stop #$2300
    dbra d7,.delay
    move.l Vbl,d0
    sub.l Last,d0
    bsr NgMixUpdate
    cmp.l #-1,d0
    bne Fail
    cmp.w #1,NgMixUnderruns
    bne Fail
    btst #0,$ffff8901.w
    bne Fail
    addq.w #1,Trial
    cmp.w #3,Trial
    blo Next
    bra.s Succes
Unavailable
    tst.b EtatExtensions+NG_RESTORE_STE
    bne Fail
    moveq #1,d0
    bsr NgMixUpdate
    tst.l d0
    bne Fail
Succes
    nop
Fail
    move.w #$2700,sr
    NgRendMix Original
    NgSortiePAL
Retour
    rts
Verify
    move.l Checked,d0
    move.l NgMixWrite,d1
    cmp.l #6000,d1
    bhi.s Echec
    sub.l d0,d1
    subq.w #1,d1
    lea NgMixBuffer,a0
.byte
    and.w #NG_MIX_CAP-1,d0
    move.b (a5)+,d2
    cmp.b (a0,d0.w),d2
    bne.s Echec
    addq.w #1,d0
    dbra d1,.byte
    move.l NgMixWrite,Checked
    cmp.l #$ab1234cd,Before
    bne.s Echec
    cmp.l #$ef567890,After
    bne.s Echec
    rts
Echec
    addq.l #4,sp
    bra Fail
Vertical
    addq.l #1,Vbl
    rte
    section data
Score dc.b 100,2,43,3,0,0,11,60,0,0,0
    even
    include "cases.i"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatDma ds.b NG_DMA_BYTES
Before ds.l 1
EtatMix ds.b NG_MIX_BYTES
After ds.l 1
Frame ds.w 1
Trial ds.w 1
Vbl ds.l 1
Last ds.l 1
Checked ds.l 1
Ports ds.b 1
Original ds.b 1
