; Aucune écriture de configuration GEM. Le mot brut conserve les deux
; indicateurs XBIOS, même quand le chemin choisi reste logiciel.
    ifnd NG_RESTORE
    fail "NG_BLITTER requires NG_RESTORE"
    endc
NG_BLITTER_BYTES equ 36
NgBlitterStatus equ EtatBlitter
NgBlitterReady equ EtatBlitter+2
NgBlitterMode equ EtatBlitter+3
NgBlitterLast equ EtatBlitter+4
NgBlitterSaved equ EtatBlitter+6

; Sous Supexec, avant la prise du MFP. TOS 1.00 ne connaît pas Blitmode.
NgBlitterProbe
    move.w #-1,NgBlitterStatus
    clr.w NgBlitterReady
    clr.w NgBlitterLast
    movea.l $4f2.w,a0
    cmp.w #$0102,2(a0)
    blo.s .done
    move.w #-1,-(sp)
    move.w #64,-(sp)
    trap #14
    addq.l #4,sp
    move.w d0,NgBlitterStatus
.done
    rts

; SR=$2700. Sauvegarder exclusivement les 15 mots que le pilote programme.
NgBlitterOpen
    cmp.w #3,NgBlitterStatus
    bne.s .done
    tst.b $ffff8a3c.w
    bmi.s .done
    lea $ffff8a20.w,a0
    lea NgBlitterSaved,a1
    moveq #14,d0
.save
    move.w (a0)+,(a1)+
    dbra d0,.save
    NgRestoreBlitter NgBlitterClose
    st NgBlitterReady
    move.b #1,NgBlitterMode
.done
    rts

NgBlitterClose
    bsr NgBlitWait
    lea NgBlitterSaved,a0
    lea $ffff8a20.w,a1
    moveq #14,d0
.restore
    move.w (a0)+,(a1)+
    dbra d0,.restore
    clr.w NgBlitterReady
    rts

; Même entrée que NgRestaureTraces. D0-D4/A3-A5 et CCR libres.
; 0 = logiciel, 1 = choix automatique, 2 = matériel si disponible.
NgBlitTraces
    bsr NgBlitBegin
; Barrière avant accès à la page, au fond ou au pilote. Préserve Dn/An.
NgBlitWait
    tst.b NgBlitterReady
    beq.s .done
.busy
    tst.b $ffff8a3c.w
    bmi.s .busy
.done
    rts

; La liste est réutilisable dès le retour. Seul le dernier rectangle
; peut encore être en vol. Sérialiser aussi deux lancements consécutifs.
NgBlitBegin
    bsr NgBlitWait
    clr.w NgBlitterLast
    tst.b NgBlitterReady
    beq NgRestaureTraces
    cmp.b #2,NgBlitterMode
    beq.s .force
    cmp.b #1,NgBlitterMode
    bne NgRestaureTraces
    ; Réserver le bus partagé aux longues colonnes isolées.
    cmp.w #1,(a2)
    bne NgRestaureTraces
    cmp.w #1,4(a2)
    bne NgRestaureTraces
    cmp.w #64,6(a2)
    blo NgRestaureTraces
.force
    move.w (a2),d0
    beq NgBlitDone
    cmp.w #NG_TRACE_MAX,d0
    bhi.s .full
    lea 2(a2),a3
    bra.s .go
.full
    lea NgBlitFull(pc),a3
    moveq #1,d0
.go
    move.w d0,NgBlitterLast
    clr.w (a2)
    subq.w #1,d0
    lea $ffff8a20.w,a4
    lea 28(a4),a5
    move.w #2,(a4)
    move.w #2,14(a4)
    move.l #-1,8(a4)
    move.w #-1,12(a4)
    move.w #$0203,26(a4)
    clr.b 29(a4)
NgBlitRect
    moveq #0,d1
    move.w (a3)+,d1
    move.l a1,d2
    add.l d1,d2
    move.l d2,4(a4)
    add.l a0,d1
    move.l d1,18(a4)
    move.w (a3)+,d2
    lsl.w #2,d2
    move.w d2,22(a4)
    add.w d2,d2
    move.w #162,d3
    sub.w d2,d3
    move.w d3,2(a4)
    move.w d3,16(a4)
    move.w (a3)+,24(a4)
NgBlitStart
    move.b #$80,(a5)
    nop
    tst.w d0
    beq.s NgBlitDone
.wait
    tst.b (a5)
    bmi.s .wait
NgBlitIdle
    dbra d0,NgBlitRect
NgBlitDone
    rts
NgBlitFull dc.w 0,20,200
