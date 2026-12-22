; NGC1. A2 désigne toujours le contexte, le script reste immuable.
NG_CUT_BACKDROP equ 1
NG_CUT_DIALOGUE equ 2
NG_CUT_ANIMATE  equ 3
NG_CUT_MOVE     equ 4
NG_CUT_SOUND    equ 5
NG_CUT_FADE     equ 6
NG_CUT_WIPE     equ 7
NG_CUT_DONE     equ 8
NG_CUT_SKIPPED  equ 9
NG_CUT_PAUSED   equ 10

NgCutLeft    equ 4
NgCutDelay   equ 6
NgCutPending equ 8
NgCutIssued  equ 10
NgCutBudget  equ 12
NgCutStatus  equ 14
NgCutFlags   equ 16
NG_CUT_BYTES equ NgCutFlags+256

; A0 script pair, D0.L taille, D1.L bit de scène. Vérifier avant publication.
NgCutStart
    cmp.l #16,d0
    blo .bad
    move.l a0,d2
    btst #0,d2
    bne .bad
    cmp.l #'NGC1',(a0)
    bne .bad
    cmp.l #NG_ASSET_TAG,4(a0)
    bne .bad
    cmp.l 8(a0),d1
    bne .bad
    tst.l d1
    beq .bad
    move.l d1,d2
    subq.l #1,d2
    and.l d1,d2
    bne .bad
    move.w 12(a0),d1
    beq .bad
    cmp.w #4096,d1
    bhi .bad
    move.w d1,d2
    mulu #10,d2
    add.l #16,d2
    cmp.l d2,d0
    bne .bad
    lea 16(a0),a1
    moveq #0,d2
    subq.w #1,d1
.check
    move.w (a1),d0
    beq .bad
    cmp.w #8,d0
    bhs.s .control
    addq.w #1,d2
    cmp.w 2(a1),d2
    bne .bad
    cmp.w #NG_ASSET_COUNT,4(a1)
    bhs .bad
    cmp.w #NG_CUT_MOVE,d0
    beq.s .advance
    bra.s .reserved
.control
    cmp.w #9,d0
    bhi .bad
    beq.s .delay
    cmp.w 2(a1),d2
    blo .bad
.delay
    tst.w 2(a1)
    beq .bad
    tst.w 4(a1)
    bne .bad
.reserved
    tst.l 6(a1)
    bne.s .bad
.advance
    lea 10(a1),a1
    dbra d1,.check
    cmp.w 14(a0),d2
    bne.s .bad
    subq.w #1,d2
    cmp.w #255,d2
    bhi.s .bad
    lea 16(a0),a1
    move.l a1,(a2)
    move.w 12(a0),NgCutLeft(a2)
    clr.w NgCutDelay(a2)
    clr.l NgCutPending(a2)
    clr.l NgCutBudget(a2)
    lea NgCutFlags(a2),a1
    moveq #63,d0
.zero
    clr.l (a1)+
    dbra d0,.zero
    moveq #0,d0
    rts
.bad
    moveq #-1,d0
    rts

NgCutTick
    tst.w NgCutStatus(a2)
    bne.s .end
    move.w #8,NgCutBudget(a2)
    tst.w NgCutDelay(a2)
    beq.s .end
    subq.w #1,NgCutDelay(a2)
.end
    rts

; D0.L événement ou état, D1..D4.W ID, ressource, X, Y.
NgCutNext
    moveq #0,d0
    move.w NgCutStatus(a2),d0
    bne.s .end
    tst.w NgCutDelay(a2)
    bne.s .end
.next
    tst.w NgCutLeft(a2)
    beq.s .drain
    tst.w NgCutBudget(a2)
    beq.s .blocked
    movea.l (a2),a0
    move.w (a0)+,d0
    move.w (a0)+,d1
    cmp.w #8,d0
    bne.s .consume
    tst.b NgCutFlags-1(a2,d1.w)
    bne.s .blocked
.consume
    add.l #10,(a2)
    subq.w #1,NgCutLeft(a2)
    subq.w #1,NgCutBudget(a2)
    cmp.w #8,d0
    beq.s .next
    bhi.s .delay
    move.w (a0)+,d2
    move.w (a0)+,d3
    move.w (a0),d4
    st NgCutFlags-1(a2,d1.w)
    addq.w #1,NgCutPending(a2)
    move.w d1,NgCutIssued(a2)
.end
    rts
.delay
    move.w d1,NgCutDelay(a2)
.blocked
    moveq #0,d0
    rts
.drain
    tst.w NgCutPending(a2)
    bne.s .blocked
    moveq #NG_CUT_DONE,d0
    move.w d0,NgCutStatus(a2)
    rts

NgCutComplete
    moveq #-1,d0
    tst.w d1
    beq.s .end
    cmp.w NgCutIssued(a2),d1
    bhi.s .end
    tst.b NgCutFlags-1(a2,d1.w)
    beq.s .end
    clr.b NgCutFlags-1(a2,d1.w)
    subq.w #1,NgCutPending(a2)
    moveq #0,d0
.end
    rts

NgCutPause
    tst.w NgCutStatus(a2)
    bne.s .end
    move.w #NG_CUT_PAUSED,NgCutStatus(a2)
.end
    rts
NgCutResume
    cmp.w #NG_CUT_PAUSED,NgCutStatus(a2)
    bne.s .end
    clr.w NgCutStatus(a2)
.end
    rts
NgCutSkip
    tst.w NgCutStatus(a2)
    beq.s .skip
    cmp.w #NG_CUT_PAUSED,NgCutStatus(a2)
    bne.s .end
.skip
    clr.l NgCutLeft(a2)
    clr.l NgCutPending(a2)
    clr.w NgCutBudget(a2)
    move.w #NG_CUT_SKIPPED,NgCutStatus(a2)
.end
    rts
