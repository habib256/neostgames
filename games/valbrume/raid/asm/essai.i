    ifd BENCH
    ifeq BENCH-1
    move.w #3,Vague
    bsr Renforts
    move.w #204,Bande
    move.w #116,Bande+TailleG
    clr.w Bande+ModeG
    clr.w Bande+TailleG+ModeG
    clr.w Bande+TailleG+TempsG
    endc
    ifeq BENCH-2
    jsr EntreeRoi
    endc
    ifge BENCH-4
    move.w #4,Secteur
    move.w #4,Vague
    ifeq BENCH-6
    move.w #3,Vague
    endc
    bsr Renforts
    ifgt BENCH-4
    ; Rejouer le même tir sans l'invulnérabilité d'un coup de sabre.
    clr.w Bande+VieG
    clr.w Bande+TailleG+VieG
    clr.w Eclaireur+VieG
    endc
    endc
    ifeq BENCH-3
    clr.w Bande+VieG
    st Touches+$4d
    move.w #189,X
    move.w #1,MancheAvant
    move.w #1,Elan
    endc
    else
    ifd CONTINENT
    ; Un chapitre débloqué présélectionne le menu. Son dialogue ne
    ; doit pas couvrir le titre avant que le joueur ne l'ait choisi.
    clr.w PauseRecit
    move.w #1,Secteur
    bsr ChoisitEtape
    endc
    move.w #3,Bilan
    clr.w Bande+VieG
    move.w #192,Pose
    endc
