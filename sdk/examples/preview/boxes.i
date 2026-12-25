; Les zones sont indépendantes du masque. Restaurer la cellule entière
; quand une zone peut couvrir des pixels transparents.
ShowBoxes
    tst.b Hide
    bne .done
    lea Boxes,a4
    moveq #0,d0
    move.w Index,d0
    lsl.l #2,d0
    adda.l (a4,d0.l),a4
    move.w (a4)+,d7
    beq .done
    move.w X,d0
    ifd NG_SPRITE_PAIRS
    and.w #$fffe,d0
    endc
    move.w d0,d6
    move.w Y,d1
    move.w Banque+6,d2
    move.w Banque+8,d3
    movea.l Arriere,a2
    bsr NgTrace
    movea.l Page,a0
.next
    move.w (a4)+,d0
    add.w d6,d0
    move.w (a4)+,d1
    add.w Y,d1
    move.w (a4)+,d2
    move.w (a4)+,d3
    subq.w #1,d2
    add.w d0,d2
    subq.w #1,d3
    add.w d1,d3
    movea.w d0,a3
.row
    move.w a3,d0
    bsr .pixel
    cmp.w d0,d2
    beq.s .advance
    move.w d2,d0
    bsr .pixel
.advance
    addq.w #1,d1
    cmp.w d3,d1
    ble.s .row
    move.w -6(a4),d1
    add.w Y,d1
    move.w a3,d0
.edge
    addq.w #1,d0
    cmp.w d2,d0
    bge.s .end
    bsr .pixel
    cmp.w d1,d3
    beq.s .edge
    exg d1,d3
    bsr .pixel
    exg d1,d3
    bra.s .edge
.end
    subq.w #1,d7
    bne .next
.done
    rts
; Couper les traits au bord de l'écran sans fermer le rectangle tronqué.
.pixel
    cmp.w #320,d0
    bhs.s .return
    cmp.w #200,d1
    bhs.s .return
    move.w d1,d4
    mulu #160,d4
    move.w d0,d5
    and.w #$fff0,d5
    lsr.w #1,d5
    add.w d5,d4
    lea (a0,d4.w),a1
    move.w d0,d5
    and.w #15,d5
    move.w #$8000,d4
    lsr.w d5,d4
    eor.w d4,(a1)+
    eor.w d4,(a1)+
    eor.w d4,(a1)+
    eor.w d4,(a1)
.return
    rts
