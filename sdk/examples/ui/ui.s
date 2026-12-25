; Chaque nouvelle image recouvre aussi la zone de texte de la précédente.
    ifd COAST_SCRIPT
NG_CUTSCENE equ 1
    include "ids.i"
    endc
    ifd COAST_MENU
NG_MENU equ 1
NG_REPLAY equ 1
NG_IKBD equ 1
NG_INPUT equ 1
NG_SAVE equ 1
NG_SAVE_PAYLOAD equ 6+14*2
NG_IKBD_ETAT equ 1
NG_RESTORE equ 1
    endc
NG_SYSTEME equ 1
NG_PAL equ 1
NG_FONT equ 1
NG_FADE equ 1
NG_WIPE equ 1
    section text
    ifd COAST_MENU
    bra CoastStart
    endc
    include "include/asm/neost.i"
    ifd COAST_MENU
    include "examples/ui/profile.i"
    endc
Demarre
    NgEntreePAL Retour
    NgAligneEcran Pixels,Page
    ifd COAST_SCRIPT
    move.l #Fade,Gradient
    endc
    bsr PaletteStep
    lea Day,a0
    bsr DrawHeader
    lea Night,a0
    bsr DrawHeader
    move.l Page,d0
    NgAfficheEcran
    move.l #Vertical,$70.w
    ifd COAST_MENU
    include "examples/ui/menu.i"
    endc
    movea.l Page,a0
    lea Night,a1
    ifd COAST_SCRIPT
    lea Wipe0,a2
    else
    lea Orders,a2
    endc
    moveq #0,d0
    move.w #500,d1
    bsr NgWipe
    clr.w Phase
    ifd COAST_SCRIPT
    include "examples/ui/script.i"
    endc
FadeIn
    bsr WaitFrame
    bsr PaletteStep
    addq.w #1,Phase
    cmp.w #24,Phase
    blo.s FadeIn
    bsr WaitFrame
    bsr PaletteStep
    ifd COAST_SCRIPT
    bra Completed
    else
    move.l #Messages,Next
    move.l #Orders,Order
    endc
Scene
    ifd COAST_MENU
    clr.w SceneTicks
    endc
    ; Effacer les champs variables avant la transition. Les deux décors
    ; contiennent déjà le même en-tête et la commande de sortie.
    bsr WaitFrame
    movea.l Page,a0
    lea 24800(a0),a1
    move.w #799,d0
.clear
    clr.l (a1)+
    dbra d0,.clear
    lea 1256(a0),a1
    moveq #7,d0
.score
    clr.l (a1)
    clr.l 4(a1)
    clr.l 8(a1)
    clr.l 12(a1)
    clr.l 16(a1)
    clr.l 20(a1)
    lea 160(a1),a1
    dbra d0,.score
    ifd COAST_SCRIPT
    bra Completed
    else
    clr.w Progress
    endc
Reveal
    bsr WaitFrame
    movea.l Page,a0
    ifd COAST_SCRIPT
    movea.l Background,a1
    else
    lea Day,a1
    btst #0,Number+1
    beq.s .day
    lea Night,a1
.day
    endc
    movea.l Order,a2
    move.w Progress,d0
    moveq #10,d1
    bsr NgWipe
    move.w d0,Progress
    cmp.w #500,d0
    blo.s Reveal
    ifd COAST_SCRIPT
    bra Completed
ShowText
    else
    add.l #1000,Order
    endc
    bsr WaitFrame
    movea.l Page,a0
    lea Fixed,a1
    move.w #302,d0
    moveq #7,d1
    moveq #14,d2
    addq.w #1,Number
    move.w Number,d3
    mulu #1250,d3
    moveq #6,d4
    moveq #6,d5
    bsr NgScore
    movea.l Next,a2
    move.w (a2)+,d0
    lea Font,a1
    moveq #15,d2
Dialogue
    bsr WaitFrame
    ifd COAST_MENU
    move.w Settings+NgMenuValues+4,d1
    addq.w #1,d1
    else
    moveq #1,d1
    endc
    bsr NgText
    tst.w d0
    bne.s Dialogue
    ifd COAST_MENU
    bsr RecordScene
    move.w Settings+NgMenuValues+6,d7
    mulu #25,d7
    subq.w #1,d7
    bmi Completed
.read
    bsr WaitFrame
    dbra d7,.read
    endc
    ifd COAST_SCRIPT
    bra Completed
    else
    move.l a2,Next
    moveq #49,d7
Hold
    bsr WaitFrame
    dbra d7,Hold
    cmp.w #6,Number
    blo Scene
    endc
FadeOut
    bsr WaitFrame
    subq.w #1,Phase
    bsr PaletteStep
    tst.w Phase
    bne.s FadeOut
    ifd COAST_SCRIPT
    bra Completed
    else
    bra Finish
    endc
WaitFrame
    ifd COAST_MENU
    move.w SceneTicks,-(sp)
.vbl
    stop #$2300
    move.w (sp),d1
    cmp.w SceneTicks,d1
    beq.s .vbl
    addq.l #2,sp
    else
    stop #$2300
    endc
    ifd COAST_MENU
    tst.b MenuKeys+$39
    bne.s .exit
    tst.b MenuKeys+1
.exit
    else
    bsr LitClavier
    endc
    beq.s .continue
    addq.l #4,sp
    ifd COAST_SCRIPT
    lea CoastState,a2
    bsr NgCutSkip
    endc
    bra Finish
.continue
    ifd COAST_SCRIPT
    move.l a2,-(sp)
    lea CoastState,a2
    bsr NgCutTick
    movea.l (sp)+,a2
    endc
    rts
PaletteStep
    ifd COAST_SCRIPT
    movea.l Gradient,a0
    else
    lea Shades,a0
    endc
    ifd COAST_MENU
    tst.w Settings+NgMenuValues+8
    beq.s .normal
    lea Enhanced,a0
.normal
    endc
    move.w Phase,d0
    bsr NgFade
    NgPalette (a1)
    rts
Finish
    ifd COAST_MENU
    move.w #$2700,sr
    move.l Settings+NgMenuValues+4,Preferences
    ; Sur ST, conserver la préférence STE sans l'activer ni l'effacer.
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s .ready
    move.w Settings+NgMenuValues+8,Preferences+4
.ready
    endc
    NgSortiePAL
Retour
    rts
Vertical
    ifd COAST_MENU
    addq.w #1,SceneTicks
    endc
    rte
DrawHeader
    lea Font,a1
    lea Header,a2
    moveq #(EndHeader-Header)/4,d0
    move.w d0,d1
    moveq #15,d2
    bsr NgText
    rts

    section data
    ifd COAST_MENU
MenuHelp incbin "help.bin"
EndHelp
ResultLabels incbin "results.bin"
EndLabels
SettingsPage incbin "settings.ngm"
ScenesPage incbin "scenes.ngm"
Enhanced incbin "enhanced.bin"
MenuCodes dc.b $48,0,$50,1,$4b,2,$4d,3,$39,7,$1c,7,1,6
MenuCodesEnd
    endc
Font incbin "font.bin"
Fixed incbin "fixed.bin"
Header incbin "header.bin"
EndHeader
    ifd COAST_SCRIPT
    include "scripts.i"
CoastBank incbin "COAST.NGB"
    even
Pointers
    include "pointers.i"
    else
Messages incbin "messages.bin"
Shades incbin "fade.bin"
Orders incbin "orders.bin"
Day incbin "day.bin"
Night incbin "night.bin"
    endc
    section bss
    ifd COAST_SCRIPT
CoastState ds.b NG_CUT_BYTES
Active ds.w 1
Gradient ds.l 1
Background ds.l 1
    endc
    ifd COAST_MENU
EtatExtensions ds.b NG_RESTORE_BYTES
Settings ds.b NG_MENU_BYTES
Scenes ds.b NG_MENU_BYTES
CurrentMenu ds.l 1
MenuBuffer ds.l 1
SceneTicks ds.w 1
Profile ds.b NG_SAVE_BYTES
Preferences equ Profile+NG_SAVE_DATA
Scores equ Preferences+6
Times equ Scores+14
    even
MenuKeys ds.b NG_INPUT_BYTES
Held ds.b 1
    even
ExtraPixels ds.b 32256
    endc
EtatSysteme ds.b NG_SYSTEM_BYTES
Page ds.l 1
Order ds.l 1
Next ds.l 1
Number ds.w 1
Progress ds.w 1
Phase ds.w 1
Pixels ds.b 32256
