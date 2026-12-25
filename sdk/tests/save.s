; Second usage de NG_SAVE, une valeur bornée à un mot et plusieurs
; écritures dans la même session, sans prise de contrôle du matériel.
NG_SAVE equ 1
NG_SAVE_PAYLOAD equ 2
    section text
    bra Start
    include "include/asm/neost.i"
Start
    move.w #$55aa,Guard
    lea State,a2
    move.w #7,NG_SAVE_DATA(a2)
    lea Spec(pc),a0
    bsr NgSaveLoad
    tst.l d0
    bne Failed
    bsr NgSaveCommit
    tst.l d0
    bne Failed
    move.w #100,NG_SAVE_DATA(a2)
    bsr NgSaveCommit
    cmp.l #-1,d0
    bne Failed
    moveq #1,d7
.change
    move.w d7,d0
    addq.w #7,d0
    move.w d0,NG_SAVE_DATA(a2)
    bsr NgSaveCommit
    cmp.l #1,d0
    bne Failed
    cmp.l NG_SAVE_GENERATION(a2),d7
    bne Failed
    bsr NgSaveCommit
    tst.l d0
    bne Failed
    addq.w #1,d7
    cmp.w #4,d7
    blo.s .change
    clr.w NG_SAVE_DATA(a2)
    lea Spec(pc),a0
    bsr NgSaveLoad
    cmp.l #1,d0
    bne.s Failed
    cmp.w #10,NG_SAVE_DATA(a2)
    bne.s Failed
    cmp.w #$55aa,Guard
    bne.s Failed
    pea Success(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
Failed
    clr.w -(sp)
    trap #1
Check
    moveq #-1,d0
    cmp.w #99,(a0)
    bhi.s .end
    moveq #0,d0
.end
    rts
Spec dc.l SlotA,SlotB,Check,'TEST'
    dc.w 3
SlotA dc.b 'A.SAV',0
SlotB dc.b 'B.SAV',0
Success dc.b 'SAVE OK',13,10,0
    section bss
State ds.b NG_SAVE_BYTES
Guard ds.w 1
