; d0 = décalage écran. Deux mots par acteur, quatre acteurs par page.
Marque macro
    move.w Page,d2
    lsl.w #3,d2
    lea Zones+4*\1,a2
    move.w d0,(a2,d2.w)
    move.w #\2,2(a2,d2.w)
    endm
