    ifd BENCH
    ifeq BENCH-1
    move.w #3,Vague
    bsr Renforts
    move.w #204,Bande
    move.w #116,Bande+TailleG
    clr.w Bande+TailleG+TempsG
    endc
    ifeq BENCH-2
    bsr EntreeRoi
    endc
    ifeq BENCH-3
    clr.w Bande+VieG
    st Touches+$4d
    move.w #189,X
    move.w #1,MancheAvant
    move.w #1,Elan
    endc
    else
    move.w #3,Bilan
    clr.w Bande+VieG
    move.w #192,Pose
    endc
