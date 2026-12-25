; Trois couples (valeur, scène) après le nombre de places occupées.
; D0.W valeur, D1.B décroissant si non nul, A0 table, D5.W clé de scène.
; Les égalités suivent les entrées existantes. D0.L rang 1..3 ou zéro.
CoastRank
    move.w (a0),d2
    moveq #0,d3
.find
    cmp.w d2,d3
    bhs.s .insert
    move.w d3,d4
    lsl.w #2,d4
    tst.b d1
    beq.s .time
    cmp.w 2(a0,d4.w),d0
    bhi.s .insert
    bra.s .next
.time
    cmp.w 2(a0,d4.w),d0
    blo.s .insert
.next
    addq.w #1,d3
    bra.s .find
.insert
    cmp.w #3,d3
    bhs.s .reject
    cmp.w #3,d2
    bhs.s .full
    addq.w #1,(a0)
    addq.w #1,d2
.full
    subq.w #1,d2
    move.w d2,d4
    lsl.w #2,d4
    lea 2(a0,d4.w),a1
.shift
    cmp.w d3,d2
    beq.s .store
    move.l -4(a1),(a1)
    subq.l #4,a1
    subq.w #1,d2
    bra.s .shift
.store
    move.w d0,(a1)
    move.w d5,2(a1)
    moveq #1,d0
    add.w d3,d0
    rts
.reject
    moveq #0,d0
    rts
