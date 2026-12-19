; Quatre articulations sur une base fixe. La table pointe dans la banque
; active, indépendamment de son adresse de chargement.
PeintRoi
    cmp.w #2,Port
    beq Gardien
    tst.w Port
    bne Kraken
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
    lsl.w #4,d0
    add.w d1,d0
    move.w d0,d4
    add.w d0,d0
    lea RoiArt,a6
    lea 1280(a6),a2
    move.w (a2,d0.w),d0
    Marque 1,3
    move.w d4,d0
    lsl.w #4,d0
    lea (a6,d0.w),a5
    lea PiecesRoi,a6
    moveq #3,d6
.piece
    move.w (a5)+,d1
    move.l (a6,d1.w),a1
    move.l Dos,a0
    adda.w (a5)+,a0
    jsr (a1)
    dbra d6,.piece
    rts

    include "raid/gardien.i"
