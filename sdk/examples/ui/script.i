; Chaque effet de cet exemple s'achève avant de rendre la main.
    lea CoastState,a2
    lea CoastScripts,a1
    move.w Number,d0
    lsl.w #3,d0
    movea.l (a1,d0.w),a0
    move.l 4(a1,d0.w),d0
    moveq #1,d1
    bsr NgCutStart
    tst.l d0
    bmi Finish
    bsr NgCutTick
Dispatch
    lea CoastState,a2
    bsr NgCutNext
    tst.w d0
    beq.s Standby
    cmp.w #NG_CUT_DONE,d0
    ifd COAST_MENU
    beq MenuResults
    endc
    bhs Finish
    move.w d1,Active
    lsl.w #2,d2
    lea Pointers,a0
    move.l (a0,d2.w),d2
    cmp.w #NG_CUT_BACKDROP,d0
    beq.s SetBackdrop
    cmp.w #NG_CUT_WIPE,d0
    beq.s SetOrder
    cmp.w #NG_CUT_DIALOGUE,d0
    beq.s SetText
    cmp.w #NG_CUT_FADE,d0
    bne Finish
    move.l d2,Gradient
    tst.w Phase
    bne FadeOut
    bra FadeIn
Standby
    bsr WaitFrame
    bra Dispatch
SetBackdrop
    move.l d2,Background
    bra Scene
SetOrder
    move.l d2,Order
    clr.w Progress
    bra Reveal
SetText
    move.l d2,Next
    bra ShowText
Completed
    lea CoastState,a2
    move.w Active,d1
    bsr NgCutComplete
    bra Dispatch
