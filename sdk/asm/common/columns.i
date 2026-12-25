; A0 = début de la ligne écran, A1 = banque produite par tools/columns.rb.
; D0.W = X signé, D1.W = pose. L'appelant assure le cadrage vertical.
; Détruit D0-D4/A1-A4 et CCR. A0 reste disponible pour la pose suivante.
NgColumns
    cmp.w (a1),d1
    bhs.s .end
    cmp.w #320,d0
    bge.s .end
    moveq #0,d2
    move.w d1,d2
    ifd NG_SPRITE_PAIRS
    lsl.l #5,d2
    moveq #14,d3
    and.w d0,d3
    add.w d3,d3
    else
    lsl.l #6,d2
    moveq #15,d3
    and.w d0,d3
    lsl.w #2,d3
    endc
    add.w d3,d2
    movea.l a1,a2
    adda.l 12(a1,d2.l),a2
    move.w 2(a1),d1
    adda.l 4(a1),a1
    and.w #$fff0,d0
    asr.w #1,d0
.column
    move.w (a2)+,d2
    bmi.s .next
    cmp.w #160,d0
    bhs.s .skip
    lea (a0,d0.w),a3
    adda.w (a2)+,a3
.row
    move.w (a2)+,d3
    lea (a1,d3.w),a4
    move.l (a4)+,d3
    rept 2
    move.l (a3),d4
    and.l d3,d4
    or.l (a4)+,d4
    move.l d4,(a3)+
    endr
    lea 152(a3),a3
    dbra d2,.row
.next
    addq.w #8,d0
    dbra d1,.column
.end
    rts
.skip
    ; Passer le décalage vertical et les D2+1 indices de la colonne.
    addq.w #2,d2
    add.w d2,d2
    adda.w d2,a2
    bra.s .next

    ifd NG_COLUMNS_PACKED
NgColumnsWord macro
    move.w (a3)+,d2
    lsr.w #1,d0
    roxr.w #1,d2
    ifd NG_SPRITE_PAIRS
    lsr.w #1,d0
    roxr.w #1,d2
    endc
    move.w d2,(a0)+
    endm

; A1 = banque compacte en RAM, A0 = dictionnaire réservé par le jeu.
; Réinstaller le décalage relatif à chaque chargement. Le bit de poids
; fort du jeton indique les cinq mots littéraux, sans doublon du masque.
NgColumnsInit
    movea.l a1,a2
    adda.l 8(a1),a2
    move.l a0,d0
    sub.l a1,d0
    add.l #32760,d0
    move.l d0,4(a1)
    move.w (a2)+,d3
    beq.s .done
    subq.w #1,d3
.entry
    move.w (a2)+,d0
    bmi.s .literal
    move.w d0,d1
    ifd NG_SPRITE_PAIRS
    move.w (a2)+,d0
    else
    lsr.w #3,d1
    and.w #$fffc,d1
    endc
    movea.l a0,a3
    suba.w d1,a3
    ; Sauter la première copie du masque puis injecter un ou deux bits.
    addq.l #2,a3
    NgColumnsWord
    move.w d2,(a0)+
    rept 4
    NgColumnsWord
    endr
    bra.s .more
.literal
    move.w (a2),(a0)+
    move.w (a2)+,(a0)+
    move.l (a2)+,(a0)+
    move.l (a2)+,(a0)+
.more
    dbra d3,.entry
.done
    rts
    endc
