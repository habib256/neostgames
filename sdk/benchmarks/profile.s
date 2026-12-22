NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_YM equ 1
NG_DMA equ 1
NG_DMA_MIX equ 1
NG_MIX_VBL equ 1
NG_BLITTER equ 1
NG_TRACE_MAX equ 1
NG_REPLAY equ 1
NG_RANDOM equ 1
    section text
    include "include/asm/neost.i"
    include "asm/st/scroll.i"
    include "asm/ste/scroll.i"
Demarre
    NgEntreePAL Retour
    NgSauveMix OldMix,Ports
    NgAligneEcran Pixels,Page
    NgAfficheEcran
    move.l #Vertical,$70.w
    move.w #119,d7
.warm
    stop #$2300
    dbra d7,.warm
    move.w #$2700,sr
    NgInstalleRaster Raster,Vertical
    ; Référence sans traitement en VBL.
    move.l Frames,d0
    addq.l #6,d0
.idle
    stop #$2300
    cmp.l Frames,d0
    bhi.s .idle
    lea Sound,a0
    movea.l a0,a2
    move.l #8204,d0
    move.l d0,d4
    bsr NgMixStart
    tst.l d0
    bmi Echec
    st Active
    move.l Frames,Last
Restart
    lea Stream,a0
    lea Cursor,a2
    move.l #StreamEnd-Stream,d0
    bsr NgReplayOuvre
    tst.l d0
    bne Echec
    lea Random,a0
    bsr NgRandomInit
    clr.l Score
    clr.w Step
Next
    stop #$2300
    move.l Frames,d0
    cmp.l Last,d0
    beq.s Next
    move.l d0,d1
    sub.l Last,d0
    move.l d1,Last
Tick
    bsr NgMixUpdate
    tst.l d0
    bmi Echec
    lea Cursor,a2
    bsr NgReplayLit
    cmp.l #1,d0
    bne Echec
    and.l #255,d2
    add.l d2,Score
    bsr Game
    bsr Render
    move.l Stream+4,d6
    move.l Score,d5
    move.l Random,d4
    move.l Random+4,d3
    move.w NgBlitterLast,d2
Checkpoint
    addq.w #1,Step
    cmp.w #12,Step
    blo Next
    not.b Effects
    bne Restart
    tst.w NgMixUnderruns
    bne Echec
Succes
    nop
Echec
    move.w #$2700,sr
    NgStopRaster
    NgRendMix OldMix
    NgSortiePAL
Retour
    rts

Game
    lea Random,a0
    moveq #7,d7
.loop
    bsr NgRandomLogic
    add.l d0,Score
    dbra d7,.loop
    cmp.w #7,Step
    bne.s .end
    bsr Rare
.end
    rts
; Pic volontaire, une fois par passage. La VBL interrompt cet appel.
Rare
    move.w #16500,d0
.spin
    dbra d0,.spin
    rts
Render
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s .software
    ; Aligner la colonne sur le timer B pour exercer le partage du bus.
    move.w #1400,d0
.align
    dbra d0,.align
    bra.s .column
.software
    lea Landscape,a0
    movea.l Page,a1
    move.w Step,d0
    move.w #168,d1
    moveq #4,d2
    bsr NgScrollST
.column
    lea List,a2
    move.l #$00010000,(a2)
    move.l #$000100c8,4(a2)
    lea Background,a1
    movea.l Page,a0
    bsr NgBlitBegin
WaitColumn
    bsr NgBlitWait
ColumnDone
    tst.b Effects
    beq.s .wait
    bsr Particles
.wait
    rts
Particles
    lea Random,a0
    movea.l Page,a1
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s .draw
    lea Landscape,a1
.draw
    lea 8000(a1),a1
    moveq #23,d7
.loop
    bsr NgRandomVisual
    and.w #$0ffe,d0
    bchg d7,(a1,d0.w)
    dbra d7,.loop
    rts

Vertical
    NgArmeRaster 12
    tst.b Active
    beq CountVbl
    movem.l d0-d2/a0-a1,-(sp)
Video
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s Capture
    lea Landscape,a0
    move.w Step,d0
    move.w #168,d1
    bsr NgScrollSTE
Capture
    bsr NgMixCapture
Music
    lea Song,a0
    move.w Step,d0
    and.w #1,d0
    beq.s .play
    lea 11(a0),a0
.play
    NgYm11 Ports
    movem.l (sp)+,d0-d2/a0-a1
CountVbl
    addq.l #1,Frames
    rte
Raster
    NgSignaleRaster Seen
    section data
Stream dc.b "NGR1"
    dc.l $feedbeef
    dc.w 50,3,4,$0200,1,$0080,7,$0100
StreamEnd
Song dc.b 91,1,14,2,63,3,7,56,8,7,6,121,1,14,2,63,3,7,56,8,7,6
Sound dc.b "NGP1",1,0
    dc.w 6258
    dc.l 8192
    dcb.w 4096,$20e0
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatBlitter ds.b NG_BLITTER_BYTES
EtatDma ds.b NG_DMA_BYTES
EtatMix ds.b NG_MIX_BYTES
List ds.b NG_TRACE_BYTES
Cursor ds.b NG_REPLAY_BYTES
Random ds.b NG_RANDOM_BYTES
Score ds.l 1
Step ds.w 1
Frames ds.l 1
Last ds.l 1
Page ds.l 1
Effects ds.b 1
Active ds.b 1
Ports ds.b 1
OldMix ds.b 1
Seen ds.b 1
    even
Pixels ds.b 32256
Background ds.b 32000
Landscape ds.b 33600
