; Après RaidPack, restituer les mots du Shifter en une seule passe
; par paire de colonnes. Le premier écran est encore libre. D0/A0-A2
; détruits. Les tailles paires tiennent dans les 128 000 octets.
Recompose macro
    lea \1,a0
    lea Ecran,a1
    move.w #(\2-\1)/2-1,d0
.copie\@
    move.w (a0)+,(a1)+
    dbra d0,.copie\@
    lea Ecran,a1
rang set 0
    rept \3/2
    lea \1+rang,a0
    move.l a1,a2
    adda.l #(\2-\1)/\3,a2
    move.w #(\2-\1)/\3-1,d0
    ; La boucle contient deux copies et, pour les blocs, un saut de huit octets.
    move.b (a1)+,(a0)+
    move.b (a2)+,(a0)+
    ifgt \3-2
    addq.l #\3-2,a0
    dbra d0,*-6
    else
    dbra d0,*-4
    endc
    move.l a2,a1
rang set rang+2
    endr
    endm
