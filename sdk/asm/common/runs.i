; Suites de couleur de tools/runs.rb. Données internes vérifiées à la
; construction. A0 = source, A1 = destination planaire, paires et disjointes.
; A0 et A1 avancent après les données. Détruit D0-D7/A2-A5 et CCR.
NgRuns
    moveq #0,d0
    move.w (a0)+,d0
    lsl.l #3,d0
    lea (a1,d0.l),a4
    lea .colours(pc),a2
    lea .masks(pc),a3
    moveq #16,d2
    moveq #-1,d3
    moveq #0,d6
    moveq #0,d7
.token
    moveq #0,d0
    move.b (a0)+,d0
    moveq #15,d1
    and.w d0,d1
    lsr.w #1,d0
    and.w #120,d0
    movem.l (a2,d0.w),d4-d5
    addq.w #1,d1
    cmp.w #16,d1
    bne.s .fill
    moveq #0,d0
    move.b (a0)+,d0
    cmp.b #255,d0
    beq.s .pair
    add.w d0,d1
.fill
    ; D2 bits encore libres, D3 masque correspondant répété sur deux mots.
    sub.w d2,d1
    bcs.s .part
    move.l d4,d0
    and.l d3,d0
    or.l d0,d6
    move.l d6,(a1)+
    move.l d5,d0
    and.l d3,d0
    or.l d0,d7
    move.l d7,(a1)+
    cmpa.l a4,a1
    beq.s .end
    moveq #16,d2
    moveq #-1,d3
    moveq #0,d6
    moveq #0,d7
    tst.w d1
    bne.s .fill
    bra.s .token
.part
    neg.w d1
    move.w d1,d2
    lsl.w #2,d1
    move.l (a3,d1.w),d0
    eor.l d0,d3
    and.l d3,d4
    or.l d4,d6
    and.l d3,d5
    or.l d5,d7
    move.l d0,d3
    bra.s .token
.end
    rts
.pair
    ; Longueur sur douze bits, seconde couleur sur quatre bits.
    ; Les octets de l'extension peuvent être à une adresse impaire.
    move.b (a0)+,d0
    moveq #15,d1
    and.w d0,d1
    lsl.w #8,d1
    move.b (a0)+,d1
    lsr.w #1,d0
    and.w #120,d0
    lea (a2,d0.w),a5
    move.l (a5)+,d0
    eor.l d4,d0
    and.l #$55555555,d0
    eor.l d0,d4
    move.l (a5),d0
    eor.l d5,d0
    and.l #$55555555,d0
    eor.l d0,d5
    bra .fill
.colours
NgRunsIndex set 0
    rept 16
    dc.w -(NgRunsIndex&1),-((NgRunsIndex>>1)&1)
    dc.w -((NgRunsIndex>>2)&1),-((NgRunsIndex>>3)&1)
NgRunsIndex set NgRunsIndex+1
    endr
.masks
NgRunsIndex set 0
    rept 16
    dc.w (1<<NgRunsIndex)-1,(1<<NgRunsIndex)-1
NgRunsIndex set NgRunsIndex+1
    endr
