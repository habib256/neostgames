NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_YM equ 1
NG_YMFX equ 1
NG_DMA equ 1
NG_DMA_MIX equ 1
NG_MIX_QUEUE equ 1
    section text
    include "include/asm/neost.i"

Pair macro
    lea Short,a0
    move.l #912,d0
    lea Long,a2
    move.l #3012,d4
    bsr NgMixStart
    endm
Ask macro
    lea Impact,a0
    move.l #268,d0
    moveq #\1,d4
    moveq #\2,d5
    bsr NgMixRequest
    cmp.l #\3,d0
    bne Echec
    endm

Demarre
    NgEntreePAL Retour
    NgSauveMix Original,Ports
    move.l #Vertical,$70.w
    move.w #119,d7
.warm
    stop #$2300
    dbra d7,.warm
    move.w #$2700,sr
    Pair
    tst.l d0
    bmi Echec
    bne Burst
    Ask 2,0,0
    Ask 2,2,0
    bra Begin
Burst
    lea Short,a0
    move.l #910,d0
    moveq #1,d5
    bsr NgMixRequest
    cmp.l #-1,d0
    bne Echec
    tst.l NgMixHead
    bne Echec
    ; A est plus courte. Remplacer A puis B, protéger ensuite les deux.
    Ask 5,0,1
    cmp.w #5,NgMixPriorityA
    bne Echec
    Ask 4,0,1
    Ask 3,0,0
    cmp.w #4,NgMixPriorityB
    bne Echec
    ; La troisième ambiance chasse la moins prioritaire.
    Ask 3,1,2
    Ask 1,4,2
    Ask 2,3,2
    Ask 2,2,0
    cmp.w #3,NgMixDropped
    bne Echec
    moveq #1,d0
    bsr NgMixService
    cmp.w #1,NgMixExpired
    bne Echec
    cmp.w #2,NgMixHead+8
    bne Echec
    cmp.w #2,NgMixHead+10
    bne Echec
    ; Une demande trop vieille ne doit pas profiter d'une voix libérée.
    move.l NgMixA+4,NgMixA
    moveq #3,d0
    bsr NgMixService
    cmp.w #2,NgMixExpired
    bne Echec
    tst.l NgMixHead
    bne Echec
    Ask 0,0,1
    tst.w NgMixPriorityA
    bne Echec
    ; Deux priorités égales, préserver l'ordre et servir à échéance.
    Ask 6,1,2
    lea Short,a0
    move.l #912,d0
    moveq #6,d4
    moveq #1,d5
    bsr NgMixRequest
    move.l NgMixA+4,NgMixA
    move.l NgMixB+4,NgMixB
    moveq #1,d0
    bsr NgMixService
    cmp.l #Impact+12,NgMixA
    bne Echec
    cmp.l #Short+12,NgMixB
    bne Echec
    tst.l NgMixHead
    bne Echec
    Ask 5,3,2
    bsr NgDmaStop
    tst.l NgMixHead
    bne Echec
Begin
    clr.w Frame
Loop
    stop #$2300
    move.w Frame,d0
    cmp.w #21,d0
    beq.s Restart
    cmp.w #33,d0
    bne.s Update
Restart
    Pair
    tst.l NgMixHead
    bne Echec
    tst.l NgMixExpired
    bne Echec
    bra.s Score
Update
    moveq #1,d0
    bsr NgMixUpdate
    tst.l d0
    bmi Echec
Score
    lea Music,a0
    lea Row,a1
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0)+,(a1)+
    move.b (a0),(a1)
    move.w Frame,d0
    add.b d0,Row
    tst.w d0
    beq.s Sync
    cmp.w #52,d0
    beq.s Sync
    cmp.w #12,d0
    beq.s Ym
    tst.b NgDmaReady
    beq Render
    cmp.w #24,d0
    beq.s Direct
    cmp.w #36,d0
    beq.s Deferred
    bra Render
Sync
    move.b #15,Row+10
    bra Render
Ym
    lea Effect,a0
    lea Voice,a2
    moveq #14,d0
    moveq #5,d1
    bsr NgPlayFx
    bra.s Render
Direct
    Ask 5,0,1
    bra.s Render
Deferred
    Ask 5,5,2
Render
    lea Row,a0
    lea Voice,a2
    bsr NgYmFx
    lea Row,a0
Output
    NgYm11 Ports
    addq.w #1,Frame
    cmp.w #56,Frame
    blo Loop
    tst.l NgMixHead
    bne Echec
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
    section data
Music dc.b 90,2,43,3,0,0,11,60,4,0,0
    even
Effect dc.b "NGF1"
    dc.w 1,0,2,320
    dc.b 0,15
Short incbin "short.ngp"
Long incbin "long.ngp"
Impact incbin "impact.ngp"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatDma ds.b NG_DMA_BYTES
EtatMix ds.b NG_MIX_BYTES
EtatFile ds.b NG_MIX_QUEUE_BYTES
Voice ds.b NG_YMFX_BYTES
Frame ds.w 1
Ports ds.b 1
Original ds.b 1
Row ds.b 12
