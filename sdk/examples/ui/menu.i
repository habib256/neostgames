    NgAligneEcran ExtraPixels,MenuBuffer
    lea SettingsPage,a0
    lea Settings,a2
    move.b EtatExtensions+NG_RESTORE_STE,d0
    bsr NgMenuInit
    lea ScenesPage,a0
    lea Scenes,a2
    move.b EtatExtensions+NG_RESTORE_STE,d0
    bsr NgMenuInit
    NgRestoreIkbd MenuReceive
    move.w #24,Phase
    bsr PaletteStep
MenuHome
    move.l #Settings,CurrentMenu
    bra.s MenuRedraw
MenuClear
    movea.l MenuBuffer,a0
    move.w #7999,d0
.clear
    clr.l (a0)+
    dbra d0,.clear
    movea.l MenuBuffer,a0
    lea Font,a1
    rts
MenuRedraw
    bsr MenuClear
    lea MenuHelp,a2
    moveq #(EndHelp-MenuHelp)/4,d0
    move.w d0,d1
    moveq #7,d2
    bsr NgText
    movea.l CurrentMenu,a2
    bsr NgMenuDraw
    stop #$2300
    move.l MenuBuffer,d0
    move.l Page,MenuBuffer
    move.l d0,Page
    NgAfficheEcran
MenuPoll
    stop #$2300
    ; Le front feu peut être plus bref qu'une VBL.
    move.w #$2700,sr
    move.b Stick,d1
    move.b Fire,d2
    clr.b Fire
    move.w #$2300,sr
    and.b #$8f,d1
    and.b #$80,d2
    lea MenuKeys,a0
    lea MenuCodes,a1
    moveq #0,d4
    moveq #0,d5
.keys
    move.b (a1)+,d4
    tst.b (a0,d4.w)
    beq.s .next
    bset d5,d1
.next
    addq.w #1,d5
    cmp.w #4,d5
    bne.s .check
    moveq #6,d5
.check
    cmp.w #8,d5
    blo.s .keys
    tst.b MenuKeys+$39
    beq.s .input
    bset #7,d1
.input
    move.b Held,d3
    ; Une validation maintenue sur une touche absorbe le front du feu.
    bpl.s .merge
    clr.b d2
.merge
    move.b d1,Held
    bsr NgActions
    movea.l CurrentMenu,a2
    bsr NgMenuStep
    tst.l d0
    beq MenuPoll
    cmp.w #-2,d0
    beq MenuRedraw
    cmpa.l #Settings,a2
    bne.s .sub
    cmp.w #1,d0
    beq.s MenuPlay
    cmp.w #2,d0
    bne Finish
    move.l #Scenes,CurrentMenu
    bra MenuRedraw
.sub
    cmp.w #10,d0
    blt MenuHome
    cmp.w #20,d0
    beq MenuHome
    sub.w #10,d0
    move.w d0,Number
MenuPlay
    stop #$2300
    tst.b MenuKeys+$39
    bne.s MenuPlay
    clr.w Phase
    bsr PaletteStep
    bra MenuReady
MenuReceive
    NgReceptionIkbd MenuKeys,Packet,Stick,Fire
RecordScene
    move.w Number,d0
    mulu #1250,d0
    moveq #1,d1
    lea Scores,a0
    bsr CoastRank
    move.w SceneTicks,d0
    moveq #0,d1
    lea Times,a0
    bsr CoastRank
    rts
    include "examples/ui/rank.i"
MenuResults
    clr.b Fire
    bsr MenuClear
    lea ResultLabels,a2
    moveq #(EndLabels-ResultLabels)/4,d0
    move.w d0,d1
    moveq #15,d2
    bsr NgText
    lea Fixed,a1
    lea Scores,a2
    moveq #48,d2
    bsr DrawRanks
    lea Times,a2
    move.w #184,d2
    bsr DrawRanks
    move.l MenuBuffer,d0
    NgAfficheEcran
    stop #$2300
    move.w #24,Phase
    bsr PaletteStep
.wait
    stop #$2300
    tst.b MenuKeys+$39
    bne Finish
    tst.b MenuKeys+1
    bne Finish
    tst.b Fire
    beq.s .wait
    bra Finish
DrawRanks
    move.w d2,-(sp)
    moveq #14,d2
    moveq #80,d1
    moveq #6,d5
    move.w (a2)+,d7
    subq.w #1,d7
.row
    move.w d7,-(sp)
    move.w 2(sp),d0
    moveq #0,d3
    move.w 2(a2),d3
    moveq #2,d4
    bsr NgScore
    move.w 2(sp),d0
    add.w #66,d0
    moveq #0,d3
    move.w (a2),d3
    moveq #6,d4
    bsr NgScore
    addq.l #4,a2
    add.w #22,d1
    move.w (sp)+,d7
    dbra d7,.row
    addq.l #2,sp
    rts
MenuReady
