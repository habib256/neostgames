; Chaque nouvelle image recouvre aussi la zone de texte de la précédente.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_FONT equ 1
NG_FADE equ 1
NG_WIPE equ 1
    section text
    include "include/asm/neost.i"
Demarre
    NgEntreePAL Retour
    NgAligneEcran Pixels,Page
    bsr PaletteStep
    lea Day,a0
    bsr DrawHeader
    lea Night,a0
    bsr DrawHeader
    move.l Page,d0
    NgAfficheEcran
    move.l #Vertical,$70.w
    movea.l Page,a0
    lea Night,a1
    lea Orders,a2
    moveq #0,d0
    move.w #500,d1
    bsr NgWipe
    clr.w Phase
FadeIn
    bsr WaitFrame
    bsr PaletteStep
    addq.w #1,Phase
    cmp.w #24,Phase
    blo.s FadeIn
    bsr WaitFrame
    bsr PaletteStep
    move.l #Messages,Next
    move.l #Orders,Order
Scene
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
    clr.w Progress
Reveal
    bsr WaitFrame
    movea.l Page,a0
    lea Day,a1
    btst #0,Number+1
    beq.s .day
    lea Night,a1
.day
    movea.l Order,a2
    move.w Progress,d0
    moveq #10,d1
    bsr NgWipe
    move.w d0,Progress
    cmp.w #500,d0
    blo.s Reveal
    add.l #1000,Order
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
    moveq #1,d1
    bsr NgText
    tst.w d0
    bne.s Dialogue
    move.l a2,Next
    moveq #49,d7
Hold
    bsr WaitFrame
    dbra d7,Hold
    cmp.w #6,Number
    blo Scene
FadeOut
    bsr WaitFrame
    subq.w #1,Phase
    bsr PaletteStep
    tst.w Phase
    bne.s FadeOut
    bra.s Finish
WaitFrame
    stop #$2300
    bsr LitClavier
    beq.s .continue
    addq.l #4,sp
    bra.s Finish
.continue
    rts
PaletteStep
    lea Shades,a0
    move.w Phase,d0
    bsr NgFade
    NgPalette (a1)
    rts
Finish
    NgSortiePAL
Retour
    rts
Vertical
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
Font incbin "font.bin"
Fixed incbin "fixed.bin"
Header incbin "header.bin"
EndHeader
Messages incbin "messages.bin"
Shades incbin "fade.bin"
Orders incbin "orders.bin"
Day incbin "day.bin"
Night incbin "night.bin"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Page ds.l 1
Order ds.l 1
Next ds.l 1
Number ds.w 1
Progress ds.w 1
Phase ds.w 1
Pixels ds.b 32256
