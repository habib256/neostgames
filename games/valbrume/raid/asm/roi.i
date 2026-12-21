; Quatre articulations sur une base fixe. La table pointe dans la banque
; active, indépendamment de son adresse de chargement.
PeintRoi
    ifnd CONTINENT
    cmp.w #2,Port
    beq Gardien
    tst.w Port
    bne Kraken
    endc
    move.w RoiPhase,d0
    move.w RoiPas,d1
    tst.w d0
    bne.s .pose
    move.w RoiTemps,d1
    tst.w RoiFurie
    bne.s .vite
    lsr.w #1,d1
.vite
    lsr.w #1,d1
.pose
    and.w #15,d1
    cmp.w #5,d0
    beq.s .genou
    cmp.w #1,d0
    blo.s .origine
    cmp.w #2,d0
    bhi.s .origine
    move.w RoiStyle,d4
    lsl.w #5,d4
    subq.w #1,d0
    lsl.w #4,d0
    add.w d0,d4
    add.w d1,d4
    lea AttitudesRoi(pc),a0
    moveq #0,d0
    move.b (a0,d4.w),d0
    bra.s .index
.genou
    lsr.w #1,d1
    moveq #80,d0
    bra.s .ajoute
.origine
    lsl.w #4,d0
.ajoute
    add.w d1,d0
.index
    move.w d0,d4
    add.w d0,d0
    lea RoiArt,a6
    lea 1664(a6),a2
    move.w (a2,d0.w),d0
    Marque 1,3
    move.w d4,d0
    lsl.w #4,d0
    lea (a6,d0.w),a5
    lea PiecesRoi,a6
    move.w RoiVie,d3
    move.w RoiPhase,d4
    moveq #3,d6
.piece
    move.w (a5)+,d1
    move.l (a6,d1.w),a1
    move.l Dos,a0
    adda.w (a5)+,a0
    jsr (a1)
    dbra d6,.piece
    rts

; Une trajectoire par geste. Les seize tops de préparation sont
; suivis de seize tops de frappe, avec le contact au septième.
AttitudesRoi
    dc.b 16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
    dc.b 32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47
    dc.b 0,1,2,3,4,103,103,88,88,89,89,90,90,90,90,90
    dc.b 90,90,90,89,89,89,88,88,88,103,103,103,2,2,1,0
    dc.b 0,1,2,3,4,103,103,103,103,88,88,88,88,88,88,88
    dc.b 88,88,88,103,103,92,92,93,93,93,93,92,92,103,103,0
    dc.b 0,0,1,2,19,20,91,91,91,20,21,22,22,23,24,24
    dc.b 32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47
    dc.b 0,1,2,3,4,3,2,1,19,20,21,94,94,94,94,94
    dc.b 94,94,94,94,95,95,96,96,96,96,95,95,94,94,20,0
    dc.b 0,1,2,103,103,88,88,89,89,90,90,89,88,35,34,32
    dc.b 32,33,34,35,36,37,38,101,101,101,101,90,89,88,103,0
    dc.b 98,98,98,98,97,97,97,97,102,102,102,102,102,102,102,102
    dc.b 102,102,102,97,97,98,98,99,99,99,100,100,100,99,99,0
    dc.b 0,19,20,22,24,25,26,34,35,35,35,35,34,34,33,32
    dc.b 32,32,32,32,33,34,35,36,37,38,39,40,43,44,45,46

    ifnd CONTINENT
    include "raid/asm/gardien.i"
    endc
