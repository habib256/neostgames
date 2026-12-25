    NgAligneEcran ExtraPixels,MenuBuffer
    lea SettingsPage,a0
    lea Settings,a2
    move.b EtatExtensions+NG_RESTORE_STE,d0
    bsr NgMenuInit
    move.l Preferences,Settings+NgMenuValues+4
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s .normal
    move.w Preferences+4,Settings+NgMenuValues+8
.normal
    lea ScenesPage,a0
    lea Scenes,a2
    move.b EtatExtensions+NG_RESTORE_STE,d0
    bsr NgMenuInit
    lea MenuKeys,a0
    lea MenuCodes,a1
    moveq #(MenuCodesEnd-MenuCodes)/2,d0
    bsr NgInputInit
    tst.l d0
    bmi Finish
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
    lea MenuKeys,a0
    bsr NgInputRead
    move.b Held,d3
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
    NgInputReceive MenuKeys
RecordScene
    move.w Number,d0
    move.w d0,d5
    add.w d5,d5
    lea SceneKeys(pc),a0
    move.w -2(a0,d5.w),d5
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
    ; Écarter les appuis de la scène avant d'afficher les résultats.
    lea MenuKeys,a0
    bsr NgInputRead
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
    lea MenuKeys,a0
    bsr NgInputRead
    and.b #$c0,d2
    beq.s .wait
    bra Finish
DrawRanks
    move.w d2,-(sp)
    moveq #14,d2
    moveq #80,d1
    moveq #6,d5
    move.w (a2)+,d7
    beq.s .done
    subq.w #1,d7
.row
    move.w d7,-(sp)
    move.w 2(sp),d0
    move.w 2(a2),d6
    bsr CoastSceneNumber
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
.done
    addq.l #2,sp
    rts
MenuReady
