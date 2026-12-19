; Le GEMDOS n'est rappelé qu'après restauration du bureau par Supexec.
PreviewStart
    pea Demarre
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    tst.b Save
    beq .exit
    clr.w -(sp)
    clr.w -(sp)
    pea FileName
    move.w #$43,-(sp)
    trap #1
    lea 10(sp),sp
    cmp.l #-33,d0
    bne .error
    clr.w -(sp)
    pea FileName
    move.w #$3c,-(sp)
    trap #1
    addq.l #8,sp
    tst.l d0
    bmi .error
    move.w d0,Handle
    pea Steps
    move.l #StepsEnd-Steps,-(sp)
    move.w Handle,-(sp)
    move.w #$40,-(sp)
    trap #1
    lea 12(sp),sp
    move.l d0,Written
    move.w Handle,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    tst.l d0
    bmi.s .error
    cmp.l #StepsEnd-Steps,Written
    beq.s .exit
.error
    pea Message
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    move.w #7,-(sp)
    trap #1
    addq.l #2,sp
.exit
    clr.w -(sp)
    trap #1
FileName dc.b "EDIT.NGS",0
Message dc.b "Cannot save EDIT.NGS. Check file and drive. Press a key.",13,10,0
    even
Handle dc.w 0
Written dc.l 0
