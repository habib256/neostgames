; La banque des dalles, calculée au chargement : six genres, seize crans,
; dix lignes de 224 pixels, soit 107 520 octets et moins de trois secondes. La
; disquette ne porte que les dessins de dalles.rb. Une colonne d'écran garde
; partout sa lumière : préparer pour elle les plans des seize encres sur les
; lignes paires et impaires.
; Dalles doit être vide, après PreparePilier. Détruit tous les registres.
PrepareDalles
    lea Colonnes_,a6
    moveq #0,d7             ; colonne
.colonne
    move.b (a6)+,d4         ; quart de colonne du motif, de 0 à 79
    move.b (a6)+,d2         ; tons des lignes paires et impaires, fois seize
    move.b (a6)+,d3
    bmi .suivante           ; hors du nez
    move.w d7,d0
    and.w #15,d0
    moveq #0,d6
    move.w #$8000,d6
    lsr.w d0,d6
    lea Nuancier,a0
    ext.w d2
    bsr .tons
    move.w d3,d2
    ext.w d2
    bsr .tons
    move.w d7,d0
    lsr.w #4,d0
    lsl.w #3,d0
    lea Dalles,a2
    adda.w d0,a2
    lea Motifs_,a4
    and.w #255,d4
    moveq #0,d0
    moveq #5,d5             ; genre
.genre
    lea Nuancier,a3
    lea 128(a3),a5
    moveq #15,d3
.cran
    move.w d4,d1
    lsr.w #2,d1
    mulu #10,d1
    lea (a4,d1.w),a1
    rept 5
    move.b (a1)+,d0
    move.l (a3,d0.w),d1
    or.l d1,(a2)+
    move.l 4(a3,d0.w),d1
    or.l d1,(a2)
    lea 108(a2),a2
    move.b (a1)+,d0
    move.l (a5,d0.w),d1
    or.l d1,(a2)+
    move.l 4(a5,d0.w),d1
    or.l d1,(a2)
    lea 108(a2),a2
    endr
    addq.w #5,d4            ; un cran vaut une colonne et quart
    cmp.w #80,d4
    blo.s .tour
    sub.w #80,d4
.tour
    dbra d3,.cran
    lea 200(a4),a4
    dbra d5,.genre
.suivante
    addq.w #1,d7
    cmp.w #224,d7
    blo .colonne
    rts
; Seize encres au ton D2, pour le bit D6. A0 avance. Détruit D0-D1/D5/A1/A3.
.tons
    lea Tons_,a1
    adda.w d2,a1
    moveq #15,d5
.encre
    move.b (a1)+,d0
    moveq #0,d1
    btst #0,d0
    beq.s .un
    move.w d6,d1
.un
    swap d1
    btst #1,d0
    beq.s .deux
    move.w d6,d1
.deux
    move.l d1,(a0)+
    moveq #0,d1
    btst #2,d0
    beq.s .trois
    move.w d6,d1
.trois
    swap d1
    btst #3,d0
    beq.s .quatre
    move.w d6,d1
.quatre
    move.l d1,(a0)+
    dbra d5,.encre
    rts

    section data
Motifs_   incbin "out/motifs_dalles.bin"
Colonnes_ incbin "out/colonnes.bin"
Tons_     incbin "out/tons_dalles.bin"
    even
    section text
