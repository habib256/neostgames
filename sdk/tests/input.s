NG_SYSTEME equ 1
NG_PAL equ 1
NG_INPUT equ 1
NG_REPLAY equ 1
    section text
    include "include/asm/neost.i"

Reject macro
    lea \1,a1
    moveq #\2,d0
    bsr NgInputInit
    cmp.l #-1,d0
    bne Echec
    endm

Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    moveq #119,d7
.wait
    stop #$2300
    dbra d7,.wait
    move.w #$2500,sr
    lea Keys,a0
    move.w #$abcd,Guard
    Reject Duplicate,2
    Reject Reserved,1
    Reject NoKey,1
    Reject BadBit,1
    Reject Codes,125
    moveq #0,d0
    bsr NgInputInit
    tst.l d0
    bne Echec
    moveq #$39,d0
    bsr NgInputKey
    tst.b $39(a0)
    beq Echec
    bsr NgInputRead
    or.w d2,d1
    bne Echec
    lea Codes,a1
    moveq #(EndCodes-Codes)/2,d0
    bsr NgInputInit
    tst.l d0
    bne Echec
    tst.b $39(a0)
    bne Echec
    lea Log,a0
    move.l #Capacity,d0
    moveq #0,d1
    moveq #50,d2
    bsr NgReplayInit
    lea Events,a3
    moveq #0,d5               ; état précédent
    moveq #0,d6               ; 0 en direct, 1 au rejeu
Next
    lea Keys,a0
    moveq #0,d0
    move.b (a3)+,d0
    beq.s Sample
    cmp.b #$ff,d0
    beq.s Port
    tst.b d6
    bne.s Next
Key
    bsr NgInputKey
EndKey
    bra.s Next
Port
    move.b (a3)+,d0
    tst.b d6
    bne.s Next
Stick
    bsr NgInputStick
EndStick
    bra.s Next
Sample
    tst.b d6
    bne.s Playback
Read
    bsr NgInputRead
EndRead
    move.w sr,d0
    and.w #$0700,d0
    cmp.w #$0500,d0
    bne Echec
    cmp.w #255,d1
    bhi Echec
    cmp.w #255,d2
    bhi Echec
    cmp.b 1(a3),d2
    bne Echec
    lea Log,a0
    move.l #Capacity,d0
    bsr NgReplayNote
    tst.l d0
    bmi Echec
    move.l d0,d7
    move.b d5,d3
    move.b d1,d5
    bsr NgActions
    bra.s Check
Playback
    bsr NgReplayLit
    cmp.l #1,d0
    bne Echec
Check
    cmp.b (a3)+,d1
    bne Echec
    cmp.b (a3)+,d2
    bne Echec
    cmp.b (a3)+,d3
    bne Echec
    cmpa.l #EndEvents,a3
    blo Next
    tst.b d6
    bne.s Done
    lea Log,a0
    move.l d7,d0
    lea Cursor,a2
    bsr NgReplayOuvre
    tst.l d0
    bne Echec
    moveq #1,d6
    lea Events,a3
    bra Next
Done
    bsr NgReplayLit
    tst.l d0
    bne Echec
    cmp.b #$ff,Keys+$3b
    bne Echec
    cmp.w #$abcd,Guard
    bne Echec
Succes
    nop
Echec
    move.w #$2700,sr
    NgSortiePAL
Retour
    rts
Vertical
    rte

    section data
Duplicate dc.b $39,7,$39,6
Reserved dc.b $7d,0
NoKey dc.b 0,1
BadBit dc.b $39,8
Codes dc.b $39,7,$1c,7,$4b,2,$7c,5,1,6,$20,4
EndCodes
; Un octet par touche, $ff suivi d'un état pour le port 1.
; Zéro précède le triplet attendu (maintien, appui, relâchement).
Events
    dc.b $3b,0,0,0,0
    dc.b $39,$39,0,$80,$80,0
    dc.b $1c,$b9,$b9,0,$80,0,0
    dc.b $ff,$80,$9c,0,$80,0,0
    dc.b $39,$ff,0,0,$80,0,0
    dc.b $b9,0,0,0,$80
    dc.b $39,$b9,0,0,$80,$80
    dc.b 0,0,0,0
    ; Un tir à droite déjà terminé ne doit pas masquer la gauche actuelle.
    dc.b $ff,$88,$ff,4,0,4,$8c,$88
    dc.b $4b,$ff,8,0,12,8,0
    dc.b $cb,$4b,0,12,4,0
    dc.b $cb,$ff,$70,0,0,0,12
    dc.b $20,$7c,1,$ff,$8f,0,$ff,$ff,0
    dc.b $a0,$fc,$81,$ff,0,0,0,0,$ff
EndEvents
Capacity equ 12+(EndEvents-Events)
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Keys ds.b NG_INPUT_BYTES
Guard ds.w 1
Cursor ds.b NG_REPLAY_BYTES
Log ds.b Capacity
