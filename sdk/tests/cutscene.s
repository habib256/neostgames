NG_SYSTEME equ 1
NG_PAL equ 1
NG_CUTSCENE equ 1
    include "ids.i"
    section text
    include "include/asm/neost.i"

Event macro
    bsr NgCutNext
    cmp.w #\1,d0
    bne Echec
    cmp.w #\2,d1
    bne Echec
    cmp.w #\3,d2
    bne Echec
    cmp.w #\2,d7
    beq Interrupt
    endm
Expect macro
    bsr NgCutNext
    cmp.w #\1,d0
    bne Echec
    endm
Complete macro
    moveq #\1,d1
    bsr NgCutComplete
    tst.l d0
    bne Echec
    endm

Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    moveq #119,d7
.wait
    stop #$2300
    dbra d7,.wait
    move.w #$2700,sr
    lea State,a2
    moveq #1,d7
Restart
    lea Script,a0
    move.l #EndScript-Script,d0
    moveq #1,d1
    bsr NgCutStart
    tst.l d0
    bne Echec
    bsr NgCutTick
    Event NG_CUT_DIALOGUE,1,NG_ID_RARE
    Event NG_CUT_MOVE,2,NG_ID_RARE
    cmp.w #3,d3
    bne Echec
    cmp.w #-3,d4
    bne Echec
    ; Trois pas communs. Le texte comporte cinq signes.
    moveq #0,d5
    moveq #0,d6
Overlap
    nop
OverlapStep
    Expect 0
    bsr NgCutTick
    addq.w #1,d5
    addq.w #1,d6
    cmp.w #3,d6
    blo OverlapStep
Arrived
    Complete 2
    Event NG_CUT_SOUND,3,NG_ID_HALL
    bsr NgCutPause
    bsr NgCutTick
    Expect NG_CUT_PAUSED
    bsr NgCutResume
.text
    Expect 0
    bsr NgCutTick
    addq.w #1,d5
    cmp.w #5,d5
    blo .text
    Complete 1
    bsr NgCutComplete
    tst.l d0
    bpl Echec
    Event NG_CUT_ANIMATE,4,NG_ID_WALK
    Expect 0
    Complete 3
    Event NG_CUT_FADE,5,NG_ID_RARE
    Expect 0
    Complete 4
    Expect 0
    Complete 5
    bsr NgCutTick
    Event NG_CUT_WIPE,6,NG_ID_RARE
    Complete 6
    Expect 0
    bsr NgCutPause
    bsr NgCutTick
    bsr NgCutResume
    bsr NgCutTick
    Expect 0
    bsr NgCutTick
    Event NG_CUT_BACKDROP,7,NG_ID_RARE
    Expect 0
    Complete 7
    Expect NG_CUT_DONE
    bsr NgCutSkip
    Expect NG_CUT_DONE
Finished
    addq.w #1,d7
    cmp.w #10,d7
    blo Restart
    bra Burst
Interrupt
    bsr NgCutPause
    bsr NgCutSkip
    bsr NgCutResume
    bsr NgCutTick
    Expect NG_CUT_SKIPPED
    move.w d7,d1
    bsr NgCutComplete
    tst.l d0
    bpl Echec
    tst.l NgCutPending(a2)
    bne Echec
    tst.l NgCutLeft(a2)
    bne Echec
Interrupted
    addq.w #1,d7
    bra Restart
Burst
    lea Batch,a0
    move.l #EndBatch-Batch,d0
    moveq #1,d1
    bsr NgCutStart
    tst.l d0
    bne Echec
    ; Une attente sans producteur en tête ne doit pas remplacer le lot.
    move.w #8,Script+16
    lea Script,a0
    move.l #EndScript-Script,d0
    moveq #1,d1
    bsr NgCutStart
    tst.l d0
    bpl Echec
    moveq #0,d7
.tick
    Expect 0
    bsr NgCutTick
    moveq #7,d6
.issue
    Expect NG_CUT_FADE
    addq.w #1,d7
    cmp.w d1,d7
    bne Echec
    bsr NgCutComplete
    tst.l d0
    bne Echec
    dbra d6,.issue
    cmp.w #256,d7
    blo .tick
    Expect NG_CUT_DONE
Succes
    nop
Echec
    NgSortiePAL
Retour
    rts
Vertical
    rte
    section data
Script incbin "scene.ngc"
EndScript
Batch incbin "burst.ngc"
EndBatch
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
State ds.b NG_CUT_BYTES
