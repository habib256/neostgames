; Page 320 x 200 en A0. D0.W = X signé, D1.W = groupes avec marge,
; D2.W = hauteur complète, D3.W = Y signé. Les deux formats conservent
; la hauteur complète jusqu'à la sélection du décalage horizontal.
; Retour interne : A0 première ligne, D5.W lignes visibles (0 si rejet),
; D7.W groupes à passer dans la source. D3, D4 et CCR libres.
NgClipRows
    cmp.w #320,d0
    bge.s .out
    cmp.w #200,d3
    bge.s .out
    move.w d1,d4
    subq.w #1,d4
    beq.s .out
    cmp.w #20,d4
    bhi.s .out
    tst.w d0
    bpl.s .height
    lsl.w #4,d4
    neg.w d4
    ifd NG_SPRITE_PAIRS
    and.w #$fffe,d0
    endc
    cmp.w d4,d0
    ble.s .out
.height
    move.w d2,d5
    beq.s .out
    cmp.w #200,d5
    bhi.s .out
    moveq #0,d7
    tst.w d3
    bmi.s .top
    move.w #200,d4
    sub.w d3,d4
    cmp.w d4,d5
    bls.s .place
    move.w d4,d5
.place
    mulu #160,d3
    adda.w d3,a0
    rts
.top
    ; Tester avant de nier Y, qui peut valoir -32768.
    add.w d3,d5
    ble.s .out
    neg.w d3
    mulu d1,d3
    move.w d3,d7
    rts
.out
    moveq #0,d5
    rts
