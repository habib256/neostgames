NG_SYSTEME equ 1
NG_PAL equ 1
NG_FONT equ 1
NG_MENU equ 1
NG_REPLAY equ 1
    section text
    include "include/asm/neost.i"
    include "examples/ui/rank.i"

Step macro
    moveq #\1,d2
    bsr NgMenuStep
    cmp.l #\2,d0
    bne Echec
    endm
Rank macro
    move.w #\1,d0
    move.w #\2,Number
    bsr CoastRank
    cmp.l #\3,d0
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
    lea Home,a2
    lea Empty,a0
    bsr NgMenuInit
    Step 2,0
    Step -128,0
    Step 64,-1
    lea Blocked,a0
    bsr NgMenuInit
    Step 1,0
    Step -128,0
    Step 64,-1
    lea Settings,a0
    moveq #0,d0
    bsr NgMenuInit
    Step 1,-2
    Step 1,-2
    cmp.w #3,NgMenuIndex(a2)
    bne Echec
    Step 4,-2
    Step 4,-2
    Step 4,0
    Step 8,-2
    Step 8,-2
    Step 8,-2
    Step 8,-2
    Step 8,-2
    Step 8,0
    cmp.w #5,NgMenuValues+6(a2)
    bne Echec
    Step 1,-2
    Step 8,-2
    Step 8,0
    Step 4,-2
    lea Settings,a0
    moveq #1,d0
    bsr NgMenuInit
    Step 1,-2
    Step 1,-2
    cmp.w #4,NgMenuIndex(a2)
    bne Echec
    Step 8,-2
    cmp.w #1,NgMenuValues+8(a2)
    bne Echec
    ; Enregistrement des entrées brutes, puis relecture du même parcours.
    lea Log,a0
    moveq #80,d0
    moveq #0,d1
    moveq #50,d2
    bsr NgReplayInit
    moveq #0,d7
Direct
    bsr RunMenu
    lea Log,a0
    move.l Length,d0
    lea Cursor,a2
    bsr NgReplayOuvre
    tst.l d0
    bmi Echec
    moveq #1,d7
Replayed
    bsr RunMenu
    lea Cursor,a2
    bsr NgReplayLit
    tst.l d0
    bne Echec

    lea Scores,a0
    moveq #1,d1
    Rank 10,1,1
    Rank 20,2,1
    Rank 20,3,2
    Rank 10,4,0
    Rank 30,5,1
    cmp.w #2,8(a0)
    bne Echec
    cmp.w #3,12(a0)
    bne Echec
    lea Times,a0
    moveq #0,d1
    Rank 30,1,1
    Rank 20,2,1
    Rank 20,3,2
    Rank 40,4,0
    Rank 10,5,1
    cmp.w #2,8(a0)
    bne Echec
    cmp.w #3,12(a0)
    bne Echec
Succes
    nop
Echec
    NgSortiePAL
Retour
    rts
Vertical
    rte

RunMenu
    lea Home,a2
    lea Settings,a0
    moveq #0,d0
    bsr NgMenuInit
    lea SubPage,a2
    lea Scenes,a0
    moveq #0,d0
    bsr NgMenuInit
    lea Home,a3
    lea Inputs,a4
    clr.b Previous
.loop
    tst.w d7
    bne.s .read
    move.b (a4),d1
    move.b 1(a4),d2
    lea Log,a0
    moveq #80,d0
    bsr NgReplayNote
    tst.l d0
    bmi FailRun
    move.l d0,Length
    move.b Previous,d3
    move.b d1,Previous
    bsr NgActions
    bra.s .step
.read
    lea Cursor,a2
    bsr NgReplayLit
    cmp.l #1,d0
    bne FailRun
.step
    movea.l a3,a2
    bsr NgMenuStep
    cmp.b 2(a4),d0
    bne FailRun
    cmp.w #2,d0
    bne.s .back
    lea SubPage,a3
.back
    cmp.w #-1,d0
    bne.s .check
    lea Home,a3
.check
    move.w NgMenuIndex(a3),d0
    cmp.b 3(a4),d0
    bne FailRun
    addq.l #4,a4
    cmpa.l #EndInputs,a4
    blo .loop
    rts
FailRun
    addq.l #4,sp
    bra Echec

    section data
; Maintien, impulsion, résultat, sélection après éventuel changement de page.
Inputs dc.b 2,0,-2,1, 2,0,0,1, 2,0,0,1, 0,128,2,0
    dc.b 0,64,-1,1, 0,128,2,0, 0,2,-2,1, 0,128,11,1
EndInputs
Settings incbin "settings"
Scenes incbin "scenes"
Empty incbin "empty"
Blocked incbin "blocked"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Home ds.b NG_MENU_BYTES
SubPage ds.b NG_MENU_BYTES
Cursor ds.b NG_REPLAY_BYTES
Log ds.b 80
Length ds.l 1
Scores ds.w 7
Times ds.w 7
Number ds.w 1
Previous ds.b 1
