; Bram, quatre adversaires, orbe, gerbe et flèche. Huit zones par page.
Marque macro
    move.w Page,d2
    lsl.w #4,d2
    lea Zones+4*\1,a2
    move.w d0,(a2,d2.w)
    move.w #\2,2(a2,d2.w)
    endm

; Une ligne de sprite tient dans cinq groupes (X=0,8,16,24,32).
; (160*Y+X)>>5 donne 5*Y, plus un uniquement pour la cinquième
; colonne. Ajouter ce bit aux cinq bits bas du déplacement.
; D0.w en entrée et en sortie, registre temporaire puis table en arguments.
ColonnesBord
    rept 48
    dc.b 0,32,0,0,0
    endr
ColonneBord macro
    move.w d0,\1
    lsr.w #5,\1
    and.w #31,d0
    or.b (\2,\1.w),d0
    endm

; Quotient exact pour un décalage non signé sur 16 bits.
; 52429/2^23 = 1/160 + 1/41943040. L'erreur reste sous 1/160.
LigneEcran macro
    mulu #52429,\1
    swap \1
    lsr.w #7,\1
    endm
