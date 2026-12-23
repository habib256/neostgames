; Le ciel fixe précède le fond mobile qui commence à la ligne 84.
; Garder une empreinte par page, indépendante de la jauge de charge.
TraceVol dc.w 0,0,0,0
EffaceVol
    lea TraceVol,a2
    adda.w Page,a2
    move.w (a2),d1
    beq.s .fin
    clr.w (a2)
    move.w Paysage,d0
    jsr SourceCiel
    move.l Dos,a0
    adda.w d1,a0
    adda.w d1,a1
    lea -16*160(a1),a1
    moveq #12,d7
.ligne
    movem.l (a1),d0-d5
    movem.l d0-d5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts
Rafale
    tst.w Bilan
    bne .fin
    tst.w Couronne
    bne .fin
    bra SignalLocal
.fin
    rts
VentRaid
    ; Les galeries de la fonderie et de la grotte ont leur propre air.
    move.w Quartier,d0
    subq.w #3,d0
    cmp.w #1,d0
    bls Poussieres
    move.w HorlogeJeu,d3
    and.w #511,d3
    cmp.w #272,d3
    bhs .fin
    move.w d3,d0
    and.w #$fff0,d0
    lsr.w #1,d0
    ; Le vol décrit une vague de sept pixels. Déplacer également
    ; la zone de restauration pour ne laisser aucune trace.
    move.w d3,d2
    lsr.w #3,d2
    btst #3,d2
    beq.s .monte
    not.w d2
.monte
    and.w #7,d2
    mulu #160,d2
    add.w d2,d0
    add.w #42*160,d0
    lea TraceVol,a2
    move.w Page,d2
    move.w d0,(a2,d2.w)
    move.l Dos,a0
    adda.w d0,a0
    moveq #15,d1
    and.w d3,d1
    lsr.w #3,d3
    moveq #2,d7
.oiseau
    move.l #$44000000,d4
    move.l #$28000000,d5
    move.l #$10000000,d6
    btst #0,d3
    beq.s .aile
    exg d4,d6
.aile
    move.w d1,d2
    cmp.w #2,d7
    beq.s .decale
    subq.w #4,d2
    tst.w d7
    bne.s .decale
    subq.w #4,d2
.decale
    move.l a0,a1
    tst.w d2
    bpl.s .droite
    subq.l #8,a1
    add.w #16,d2
.droite
    lsr.l d2,d4
    lsr.l d2,d5
    lsr.l d2,d6
    ; Les oiseaux sont espacés de douze pixels. Le dernier ne
    ; déborde jamais de la troisième colonne.
    tst.w d7
    bne.s .deux
    cmpa.l a0,a1
    beq.s .centre
.deux
    eor.w d4,12(a1)
    eor.w d4,10(a1)
    eor.w d5,172(a1)
    eor.w d5,170(a1)
    eor.w d6,332(a1)
    eor.w d6,330(a1)
.centre
    swap d4
    swap d5
    swap d6
    eor.w d4,4(a1)
    eor.w d4,2(a1)
    eor.w d5,164(a1)
    eor.w d5,162(a1)
    eor.w d6,324(a1)
    eor.w d6,322(a1)
    addq.w #1,d3
    lea 5*160+8(a0),a0
    dbra d7,.oiseau
.fin
    rts

; Une même zone de restauration. Les étincelles remontent vers le
; conduit du four, les gouttes de fonte tombent du plafond.
Poussieres
    move.w HorlogeJeu,d3
    lsr.w #5,d3
    moveq #15,d0
    and.w d3,d0
    lsl.w #3,d0
    add.w #92*160+8,d0
    Marque 5,1
    move.l Dos,a0
    adda.w d0,a0
    move.w HorlogeJeu,d3
    lsr.w #1,d3
    moveq #2,d7
.grain
    moveq #15,d4
    and.w d3,d4
    cmp.w #3,Quartier
    bne.s .eau
    eor.w #15,d4
.eau
    mulu #160,d4
    lea (a0,d4.w),a1
    moveq #7,d0
    and.w d3,d0
    moveq #24,d1
    lsl.w d0,d1
    or.w d1,4(a1)
    cmp.w #3,Quartier
    bne.s .givre
    or.w d1,6(a1)
    or.w d1,(a1)
    bra.s .suivant
.givre
    or.w d1,2(a1)
.suivant
    addq.w #5,d3
    addq.l #8,a0
    dbra d7,.grain
    rts
