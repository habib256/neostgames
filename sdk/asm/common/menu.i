; NGM1 compilé et résident. Une instance par page dans A2.
NgMenuIndex  equ 4
NgMenuMask   equ 6
NgMenuValues equ 8
NG_MENU_BYTES equ 40

; A0 page, D0.B non nul sur STE. Retour 0 ou -1.
NgMenuInit
    cmp.l #'NGM1',(a0)
    bne.s .bad
    move.w 4(a0),d1
    cmp.w #16,d1
    bhi.s .bad
    move.l a0,(a2)
    move.w #-1,NgMenuIndex(a2)
    moveq #7,d2
    tst.b d0
    beq.s .mask
    moveq #3,d2
.mask
    move.w d2,NgMenuMask(a2)
    lea 8(a0),a1
    moveq #0,d3
.loop
    cmp.w d1,d3
    bhs.s .end
    move.w d3,d4
    add.w d4,d4
    move.w 4(a1),NgMenuValues(a2,d4.w)
    tst.w NgMenuIndex(a2)
    bpl.s .next
    move.b 1(a1),d4
    and.b d2,d4
    bne.s .next
    move.w d3,NgMenuIndex(a2)
.next
    lea 12(a1),a1
    addq.w #1,d3
    bra.s .loop
.end
    moveq #0,d0
    rts
.bad
    moveq #-1,d0
    rts

; D2.B fronts de NgActions ou NgReplayLit. Retour -1 retour, -2
; changement visuel, 0 repos, ID positif si validation d'une action.
NgMenuStep
    moveq #-1,d0
    btst #6,d2
    bne .end
    moveq #0,d0
    move.w NgMenuIndex(a2),d3
    bmi .end
    movea.l (a2),a0
    move.w d3,d4
    mulu #12,d4
    lea 8(a0,d4.w),a1
    btst #7,d2
    beq.s .direction
    tst.b (a1)
    bne .end
    move.w 2(a1),d0
    rts
.direction
    and.w #15,d2
    beq .end
    moveq #-1,d5
    cmp.w #1,d2
    beq.s .navigate
    moveq #1,d5
    cmp.w #2,d2
    beq.s .navigate
    add.w d3,d3
    move.w NgMenuValues(a2,d3.w),d4
    cmp.w #4,d2
    beq.s .left
    cmp.w #8,d2
    bne.s .end
    addq.w #1,d4
    bra.s .limit
.left
    subq.w #1,d4
.limit
    cmp.w 6(a1),d4
    bhi.s .end
    move.w d4,NgMenuValues(a2,d3.w)
    moveq #-2,d0
    rts
.navigate
    move.w 4(a0),d6
.scan
    add.w d5,d3
    bpl.s .positive
    move.w 4(a0),d3
    subq.w #1,d3
.positive
    cmp.w 4(a0),d3
    blo.s .check
    clr.w d3
.check
    cmp.w NgMenuIndex(a2),d3
    beq.s .end
    move.w d3,d4
    mulu #12,d4
    move.b 9(a0,d4.w),d4
    and.b NgMenuMask+1(a2),d4
    beq.s .found
    dbra d6,.scan
.end
    rts
.found
    move.w d3,NgMenuIndex(a2)
    moveq #-2,d0
    rts

; A0 écran restauré, A1 police du compilateur. Encres titre, sélection,
; texte et verrou respectivement 15, 14, 11 et 5.
NgMenuDraw
    movem.l d0-d7/a2-a5,-(sp)
    movea.l a2,a3
    movea.l (a3),a4
    moveq #15,d2
    move.w 6(a4),d0
    bsr.s .text
    lea 8(a4),a5
    moveq #0,d6
.loop
    cmp.w 4(a4),d6
    bhs.s .end
    move.b 1(a5),d4
    btst #0,d4
    bne.s .next
    moveq #5,d2
    and.b NgMenuMask+1(a3),d4
    bne.s .draw
    moveq #11,d2
    cmp.w NgMenuIndex(a3),d6
    bne.s .draw
    moveq #14,d2
.draw
    move.w 8(a5),d0
    bsr.s .text
    tst.b (a5)
    beq.s .next
    move.w d6,d4
    add.w d4,d4
    move.w NgMenuValues(a3,d4.w),d4
    add.w d4,d4
    add.w 10(a5),d4
    move.w (a4,d4.w),d0
    bsr.s .text
.next
    lea 12(a5),a5
    addq.w #1,d6
    bra.s .loop
.end
    movem.l (sp)+,d0-d7/a2-a5
    rts
.text
    lea (a4,d0.w),a2
    move.w (a2)+,d0
    move.w d0,d1
    bra NgText
