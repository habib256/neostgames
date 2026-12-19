; Sauvegarder le curseur complet, y compris au milieu d'une pose.
CopyState
    moveq #(StateEnd-State)/2-1,d0
.copy
    move.w (a0)+,(a1)+
    dbra d0,.copy
    rts

Tick
    btst #0,d2
    bne.s .previous
    btst #1,d2
    bne .next
    tst.b Pause
    bne .done
    lea Player,a2
    movea.l 4(a2),a3
    tst.w 12(a2)
    bne.s .update
    cmpa.l 8(a2),a3
    blo.s .enter
    lea Steps+8,a3
.enter
    move.l a3,Current
.update
    bsr NgSequenceUpdate
    tst.l d0
    bmi.s .stop
    move.w d0,Index
    bsr MovePose
    rts
.stop
    move.l Player+8,d0
    sub.l #10,d0
    move.l d0,Current
    lea Steps+8,a0
    move.l a0,Player+4
    st Pause
    rts
.previous
    movea.l Current,a0
    cmpa.l #Steps+8,a0
    bhi.s .back
    movea.l Player+8,a0
.back
    lea -10(a0),a0
    bra.s SelectStep
.next
    movea.l Current,a0
    lea 10(a0),a0
    cmpa.l Player+8,a0
    blo.s SelectStep
    lea Steps+8,a0
    bra.s SelectStep
.done
    rts

SelectStep
    st Pause
    move.l a0,Current
    move.l a0,Player+4
    clr.w Player+12
    move.w (a0),Index
    rts

; Cadrage en longs avant réduction, même pour les deltas extrêmes.
MovePose
    ext.l d2
    move.w X,d0
    ext.l d0
    add.l d2,d0
    cmp.l #-112,d0
    bge.s .right
    moveq #-112,d0
.right
    cmp.l #318,d0
    ble.s .x
    move.l #318,d0
.x
    move.w d0,X
    ext.l d3
    moveq #0,d0
    move.w Y,d0
    add.l d3,d0
    bpl.s .bottom
    moveq #0,d0
.bottom
    move.w #200,d1
    sub.w Banque+8,d1
    cmp.w d1,d0
    bls.s .y
    move.w d1,d0
.y
    move.w d0,Y
    mulu #160,d0
    move.w d0,Ligne
    rts

; Tab, pavé + et -, L, S, Home. Verrouiller pendant la capture et le rejeu.
EditKeys dc.b $0f,$4e,$4a,$26,$1f,$47
Edit
    lea EditKeys(pc),a0
    lea OldKeys,a1
    lea Touches,a2
    moveq #0,d0
    moveq #0,d1
    moveq #5,d7
.scan
    move.b (a0)+,d1
    move.b (a2,d1.w),d2
    move.b (a1),d3
    move.b d2,(a1)+
    not.b d3
    and.b d2,d3
    add.b d3,d3
    addx.w d0,d0
    dbra d7,.scan
    tst.b Mode
    bne .done
    tst.w d0
    beq .done
    movea.l Current,a0
    btst #1,d0
    beq.s .home
    st Save
    rts
.home
    btst #0,d0
    beq.s .tab
    lea Steps+8,a0
    bra SelectStep
.tab
    btst #5,d0
    beq.s .loop
    st Pause
    addq.b #2,Field
    cmp.b #10,Field
    blo.s .done
    clr.b Field
    rts
.loop
    btst #2,d0
    beq.s .change
    eor.w #1,Steps+6
    bra.s .changed
.change
    moveq #0,d1
    move.b Field,d1
    move.w (a0,d1.w),d2
    btst #4,d0
    beq.s .minus
    addq.w #1,d2
    bra.s .check
.minus
    subq.w #1,d2
.check
    tst.w d1
    bne.s .ticks
    cmp.w Banque+4,d2
    bhs.s .done
.ticks
    cmp.w #2,d1
    bne.s .store
    tst.w d2
    beq.s .done
.store
    move.w d2,(a0,d1.w)
.changed
    clr.l Taille
    bra SelectStep
.done
    rts

; Sept colonnes hexadécimales : rang, pose, durée, événement, X, Y, boucle.
Panel
    movea.l Arriere,a2
    moveq #0,d0
    moveq #0,d1
    move.w #320,d2
    moveq #9,d3
    bsr NgTrace
    movea.l Page,a0
    moveq #8,d0
.clear
    movea.l a0,a1
    moveq #39,d1
.line
    clr.l (a1)+
    dbra d1,.line
    lea 160(a0),a0
    dbra d0,.clear
    movea.l Page,a0
    lea 320(a0),a0
    lea Titles(pc),a3
    movea.l Current,a4
    moveq #0,d7
.column
    moveq #8,d4
    moveq #0,d0
    move.b (a3)+,d0
    bsr Glyph
    tst.w d7
    bne.s .data
    move.l Current,d6
    sub.l #Steps+8,d6
    divu #10,d6
    bra.s .value
.data
    cmp.w #12,d7
    bne.s .field
    move.w Steps+6,d6
    bra.s .value
.field
    move.w (a4)+,d6
    moveq #0,d1
    move.b Field,d1
    addq.w #2,d1
    cmp.w d7,d1
    bne.s .value
    moveq #-1,d2
    lea 968(a0),a2
    bsr Ink
.value
    addq.l #8,a0
    moveq #12,d4
    moveq #3,d5
.digit
    rol.w #4,d6
    moveq #15,d0
    and.w d6,d0
    bsr Glyph
    subq.w #4,d4
    dbra d5,.digit
    lea 16(a0),a0
    addq.w #2,d7
    cmp.w #14,d7
    blo.s .column
    rts
Glyph
    mulu #5,d0
    lea Digits(pc),a1
    adda.w d0,a1
    movea.l a0,a2
    moveq #4,d1
.row
    moveq #0,d2
    move.b (a1)+,d2
    lsl.w d4,d2
    bsr Ink
    lea 160(a2),a2
    dbra d1,.row
    rts
Ink
    ifne PANEL_INK&1
    or.w d2,(a2)
    endc
    ifne PANEL_INK&2
    or.w d2,2(a2)
    endc
    ifne PANEL_INK&4
    or.w d2,4(a2)
    endc
    ifne PANEL_INK&8
    or.w d2,6(a2)
    endc
    rts
Titles dc.b 16,17,18,14,19,20,21
Digits
    dc.b 7,5,5,5,7, 2,6,2,2,7, 7,1,7,4,7, 7,1,7,1,7
    dc.b 5,5,7,1,1, 7,4,7,1,7, 7,4,7,5,7, 7,1,2,2,2
    dc.b 7,5,7,5,7, 7,5,7,1,7, 2,5,7,5,5, 6,5,6,5,6
    dc.b 7,4,4,4,7, 6,5,5,5,6, 7,4,6,4,7, 7,4,6,4,4
    dc.b 6,5,6,5,5, 6,5,7,4,4, 7,2,2,2,2, 5,5,2,5,5
    dc.b 5,5,2,2,2, 4,4,4,4,7
    even
