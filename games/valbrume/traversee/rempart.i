; Chaque origine de groupe parcourt deux travées et demie.
Rempart
    move.l Dos,a0
    lea 183*160(a0),a0
    lea Muret,a1
    move.w d6,d0
    and.w #15,d0
    mulu #1088,d0
    adda.w d0,a1
    move.w d6,d0
    lsr.w #3,d0
    and.w #14,d0
    lea ChoixMur(pc),a2
    move.w (a2,d0.w),d0
    moveq #16,d7
    jmp (a2,d0.w)
ChoixMur dc.w M0-ChoixMur,M1-ChoixMur,M2-ChoixMur,M3-ChoixMur
    dc.w M4-ChoixMur,M5-ChoixMur,M6-ChoixMur,M7-ChoixMur
Dalles macro
M\1
n set \1*8
    rept 20
    move.l n(a1),(a0)+
    move.l n+4(a1),(a0)+
n set (n+8)&63
    endr
    lea 64(a1),a1
    dbra d7,M\1
    rts
    endm
    Dalles 0
    Dalles 1
    Dalles 2
    Dalles 3
    Dalles 4
    Dalles 5
    Dalles 6
    Dalles 7
