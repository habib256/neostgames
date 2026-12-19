NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
NG_IKBD equ 1
NG_IKBD_ETAT equ 1
NG_YM equ 1
NG_BLITTER equ 1
NG_TRACE_MAX equ 8
    section text
    include "include/asm/neost.i"
Demarre
    NgEntreePAL Retour,Mask
    ; Désactivé, absent, réponse inconnue. Aucun accès aux registres.
    move.w NgBlitterStatus,d5
    move.b NgBlitterReady,d4
    moveq #0,d7
    clr.b NgBlitterReady
    moveq #2,d6
Invalid
    move.w d6,NgBlitterStatus
    bsr NgBlitterOpen
    or.b NgBlitterReady,d7
    subq.w #1,d6
    cmp.w #-2,d6
    bne.s Invalid
    move.b d4,NgBlitterReady
    move.w d5,NgBlitterStatus
    NgSauveMix OldMix,Ports
    move.l #Vertical,$70.w
    NgRestoreIkbd Reception
    tst.b d7
    bne Fail
    move.w #119,d7
Attend
    stop #$2300
    dbra d7,Attend
    lea Tables,a6
    move.w #Cases-1,Remain
    move.l #$76543210,GuardA
    move.l #$76543210,GuardB
    move.l #$76543210,GuardC
Loop
    move.w (a6)+,d0
    move.b d0,NgBlitterMode
    lea CpuPage,a0
    lea BlitPage,a1
    move.w #7999,d0
Fill
    move.l #$abcdef12,(a0)+
    move.l #$abcdef12,(a1)+
    dbra d0,Fill
    lea ListA,a0
    lea ListB,a1
    moveq #24,d0
Clone
    move.w (a6),(a0)+
    move.w (a6)+,(a1)+
    dbra d0,Clone
    lea CpuPage,a0
    lea Background,a1
    lea ListA,a2
Cpu
    bsr NgRestaureTraces
EndCpu
    lea BlitPage,a0
    lea ListB,a2
Blit
    bsr NgBlitTraces
EndBlit
    tst.w (a2)
    bne Fail
    tst.w ListA
    bne Fail
    tst.w NgBlitterLast
    beq.s Software
Hardware
    tst.b $ffff8a3c.w
    bmi Fail
Software
    lea CpuPage,a1
    move.w #7999,d0
Compare
    cmpm.l (a0)+,(a1)+
    bne Fail
    dbra d0,Compare
    cmp.l #$76543210,GuardA
    bne Fail
    cmp.l #$76543210,GuardB
    bne Fail
    cmp.l #$76543210,GuardC
    bne Fail
    subq.w #1,Remain
    bpl Loop
    ; Deux objets se croisent puis disparaissent. Le fond entier doit
    ; redevenir visible après chaque restauration, même en cas de fusion.
    move.b #2,NgBlitterMode
    lea BlitPage,a0
    lea Background,a1
    lea ListB,a2
    move.w #-1,(a2)
    bsr NgBlitTraces
    moveq #0,d6
Cross
    move.w d6,d0
    bsr Object
    moveq #64,d0
    sub.w d6,d0
    bsr Object
    bsr NgBlitTraces
    movea.l a0,a3
    movea.l a1,a4
    move.w #7999,d0
.clean
    cmpm.l (a3)+,(a4)+
    bne Fail
    dbra d0,.clean
    add.w #16,d6
    cmp.w #64,d6
    bls Cross
    bsr NgBlitTraces
    tst.w NgBlitterLast
    bne Fail
    tst.b NgBlitterReady
    beq OpsDone
    ; Partir du même fond pour les deux opérations.
    lea CpuPage,a0
    move.w #7999,d0
.copy
    move.l (a1)+,(a0)+
    dbra d0,.copy
    include "benchmarks/blitter_ops.i"
    cmp.l #$76543210,GuardA
    bne Fail
    cmp.l #$76543210,GuardB
    bne Fail
    cmp.l #$76543210,GuardC
    bne Fail
    ; Même préparation de huit traces, en série puis en parallèle.
    move.b #2,NgBlitterMode
    lea BlitPage,a0
    lea Background,a1
    lea ListB,a2
    move.w #15,Remain
Repeat
    bsr Column
Serial
    bsr NgRestaureTraces
    bsr Prepare
EndSerial
    bsr Column
    not.l (a0)
Blocking
    bsr NgBlitTraces
    bsr Prepare
EndBlocking
    bsr Column
    not.l (a0)
Parallel
    bsr NgBlitBegin
Work
    bsr Prepare
Barrier
    bsr NgBlitWait
EndParallel
    cmp.w #8,(a2)
    bne Fail
    movea.l a0,a3
    movea.l a1,a4
    move.w #199,d0
ColumnCheck
    cmpm.l (a3)+,(a4)+
    bne Fail
    cmpm.l (a3)+,(a4)+
    bne Fail
    lea 152(a3),a3
    lea 152(a4),a4
    dbra d0,ColumnCheck
    subq.w #1,Remain
    bpl Repeat
    ; Sortie anticipée sans barrière explicite.
    move.w #-1,(a2)
    bsr NgBlitBegin
    tst.b Seen
    beq Fail
    move.w #$2700,sr
    NgRendMix OldMix
    NgSortiePAL
    tst.b NgBlitterReady
    bne Echec
    lea BlitPage,a0
    lea Background,a1
    move.w #7999,d0
.final
    cmpm.l (a0)+,(a1)+
    bne Echec
    dbra d0,.final
    cmp.w #3,NgBlitterStatus
    bne.s Succes
    lea NgBlitterSaved,a0
    lea $ffff8a20.w,a1
    moveq #14,d0
Check
    cmpm.w (a0)+,(a1)+
    bne.s Echec
    dbra d0,Check
Succes
    move.w OldSr,sr
    rts
Fail
    move.w #$2700,sr
    NgRendMix OldMix
    NgSortiePAL
Echec
    move.w OldSr,sr
Retour
    rts
; Maintenir le masque jusqu'au contrôle des registres, même si une VBL
; du bureau est déjà en attente à la sortie du pilote.
Mask
    move.w sr,OldSr
    move.w #$2700,sr
    rts
Object
    move.w d0,d1
    lsr.w #1,d1
    lea (a0,d1.w),a3
    move.l #$cccccccc,(a3)+
    move.l #$33333333,(a3)+
    moveq #0,d1
    moveq #16,d2
    moveq #1,d3
    bra NgTrace
Column
    move.l #$00010000,(a2)
    move.l #$000100c8,4(a2)
    rts
Prepare
    moveq #7,d7
.next
    moveq #32,d0
    move.w d7,d1
    moveq #12,d2
    moveq #1,d3
    bsr NgTrace
    dbra d7,.next
    rts
Reception
    NgReceptionIkbd Keys,Packet,Stick
Vertical
    movem.l d0/a0-a1,-(sp)
    move.b Stick,d0
    or.b d0,Seen
    lea Music,a0
    NgYm11 Ports
    movem.l (sp)+,d0/a0-a1
    rte
Music dc.b 91,1,14,2,63,3,7,56,8,7,6
    even
    section data
MaskData
    rept 32
    dc.l $55aa55aa
    endr
InkData
    rept 16
    dc.l $aa550000,$0000aa55
    endr
Tables incbin "tables.bin"
Background incbin "background.bin"
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatBlitter ds.b NG_BLITTER_BYTES
ListA ds.b NG_TRACE_BYTES
ListB ds.b NG_TRACE_BYTES
Remain ds.w 1
OldSr ds.w 1
Keys ds.b 128
Packet ds.b 1
Stick ds.b 1
Seen ds.b 1
Ports ds.b 1
OldMix ds.b 1
    even
GuardA ds.l 1
CpuPage ds.b 32000
GuardB ds.l 1
BlitPage ds.b 32000
GuardC ds.l 1
