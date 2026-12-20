NG_SYSTEME equ 1
NG_PAL equ 1
NG_FONT equ 1
NG_FADE equ 1
NG_WIPE equ 1
    section text
    include "include/asm/neost.i"

Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    move.w #119,d7
Attend
    stop #$2300
    dbra d7,Attend
    move.w #$2700,sr
    lea Page,a0
    move.w #3999,d7
Fill
    move.l #$ffff0000,(a0)+
    move.l #$0000ffff,(a0)+
    dbra d7,Fill
    lea Page,a0
    lea Font,a1
    lea Dialogue,a2
    moveq #6,d0
    moveq #0,d1
    moveq #6,d2
    bsr NgText
    cmp.w #6,d0
    bne Echec
    moveq #1,d1
Letter
    bsr NgText
EndLetter
    cmp.w #5,d0
    bne Echec
    cmpa.l #Dialogue+4,a2
    bne Echec
    moveq #-1,d1
    bsr NgText
    tst.w d0
    bne Echec
    cmpa.l #Dialogue+24,a2
    bne Echec
    move.w #319,d0
    moveq #100,d1
    moveq #5,d2
    moveq #0,d3
    bsr NgGlyph
    move.w #193,d1
    bsr NgGlyph
    lea Fixed,a1
    move.w #314,d0
    move.w #192,d1
    moveq #12,d2
    moveq #-1,d3
    moveq #10,d4
    moveq #6,d5
Score
    bsr NgScore
EndScore
    lea Reference,a1
    bsr ComparePage
    lea Source,a1
    lea Ordre,a2
    moveq #0,d0
    moveq #0,d1
    bsr NgWipe
    tst.w d0
    bne Echec
    moveq #13,d1
Tiles
    bsr NgWipe
EndTiles
    cmp.w #13,d0
    bne Echec
    lea Partial,a1
    bsr ComparePage
    lea Source,a1
    moveq #-1,d1
    bsr NgWipe
    cmp.w #500,d0
    bne Echec
    moveq #5,d1
    bsr NgWipe
    bsr ComparePage
    lea FadeST,a0
    moveq #0,d0
    bsr NgFade
    cmp.w #$777,(a1)
    bne Echec
    moveq #-1,d0
    bsr NgFade
    tst.w 30(a1)
    bne Echec
    lea FadeLong,a0
    move.w #1100,d0
    bsr NgFade
    cmpa.l #FadeLong+35202,a1
    bne Echec
    lea FadeSTE,a0
    moveq #1,d0
    bsr NgFade
    cmp.w #$888,(a1)
    bne Echec
    moveq #15,d0
    bsr NgFade
    cmp.w #$fff,30(a1)
    bne Echec
    lea CompactOrder,a0
    lea DecodedOrder,a1
    bsr NgWipeExpand
    lea ExpandedOrder,a0
    move.w #499,d7
.CompareOrder
    cmpm.w (a0)+,(a1)+
    bne Echec
    dbra d7,.CompareOrder
    tst.l Before
    bne Echec
    tst.l After
    bne Echec
Succes
    nop
Echec
    NgSortiePAL
Retour
    rts
Vertical
    rte

ComparePage
    movea.l a0,a3
    movea.l a1,a4
    move.w #7999,d7
.loop
    cmpm.l (a3)+,(a4)+
    bne.s .bad
    dbra d7,.loop
    rts
.bad
    addq.l #4,sp
    bra Echec

    section data
Font incbin "font"
Fixed incbin "fixed"
Dialogue incbin "dialog"
Ordre incbin "order"
CompactOrder incbin "compact"
ExpandedOrder incbin "expanded"
Reference incbin "reference"
Partial incbin "partial"
Source incbin "source"
FadeST incbin "st"
FadeSTE incbin "ste"
FadeLong incbin "long"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
DecodedOrder ds.w 500
Before ds.l 1
Page ds.b 32000
After ds.l 1
