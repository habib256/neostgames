; Essais isolés, hors API. Même masque étendu à quatre plans de chaque côté.
    lea CpuPage,a0
    lea MaskData,a1
    lea InkData,a2
CpuMask
    moveq #15,d7
.line
    move.l (a1)+,d0
    and.l d0,(a0)
    move.l (a2)+,d0
    or.l d0,(a0)+
    move.l (a1)+,d0
    and.l d0,(a0)
    move.l (a2)+,d0
    or.l d0,(a0)
    lea 156(a0),a0
    dbra d7,.line
EndCpuMask
    lea BlitPage,a0
    lea MaskData,a1
    lea InkData,a2
BlitMask
    bsr Setup
    move.w #2,2(a4)
    move.w #154,16(a4)
    move.w #$0201,26(a4)
    move.l a1,4(a4)
    move.l a0,18(a4)
    move.l #$00040010,22(a4)
    bsr Run
    move.w #$0207,26(a4)
    move.l a2,4(a4)
    move.l a0,18(a4)
    move.l #$00040010,22(a4)
    bsr Run
EndBlitMask
    bsr VerifyPages
    lea CpuPage+32000,a0
CpuClear
    moveq #0,d0
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    moveq #0,d5
    moveq #0,d6
    moveq #0,d7
    move.w #199,Remain
.line
    rept 5
    movem.l d0-d7,-(a0)
    endr
    subq.w #1,Remain
    bpl.s .line
EndCpuClear
    lea BlitPage,a0
BlitClear
    bsr Setup
    move.w #2,16(a4)
    clr.w 26(a4)
    move.l a0,18(a4)
    move.l #$005000c8,22(a4)
    bsr Run
EndBlitClear
    bsr VerifyPages
    bra OpsDone
Setup
    lea $ffff8a20.w,a4
    move.w #2,(a4)
    move.w #2,14(a4)
    move.l #-1,8(a4)
    move.w #-1,12(a4)
    clr.b 29(a4)
    rts
Run
    move.b #$80,28(a4)
    nop
    bra NgBlitWait
VerifyPages
    lea CpuPage,a0
    lea BlitPage,a1
    move.w #7999,d0
.loop
    cmpm.l (a0)+,(a1)+
    bne.s .bad
    dbra d0,.loop
    rts
.bad
    addq.l #4,sp
    bra Fail
OpsDone
