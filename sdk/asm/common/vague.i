; Bande de 160 colonnes de 2 pixels. Chaque bit allumé couvre deux lignes.
; A0 = base du plan, A1 = 160 octets de glyphes (bit 0 en haut).
; A2 = 160 décalages verticaux en octets, multiples de 160, de 0 à 29440.
; Détruit A0-A3, D0,D2, D7, CCR. Coût variable selon le nombre de bits allumés.
NgWave
    moveq #19,d7
.groupe
    move.w #$c000,d2
.colonne
    movea.w (a2)+,a3
    adda.l a0,a3
    move.b (a1)+,d0
    beq.s .suivante
.pixel
    lsr.b #1,d0
    bcc.s .suite
    or.w d2,(a3)
    or.w d2,160(a3)
.suite
    lea 320(a3),a3
    tst.b d0
    bne.s .pixel
.suivante
    lsr.w #2,d2
    bne.s .colonne
    addq.l #8,a0
    dbra d7,.groupe
    rts
