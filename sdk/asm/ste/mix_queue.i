; Deux demandes différables triées par priorité décroissante, FIFO en
; cas d'égalité. Chaque entrée contient début, fin, priorité et durée.
    ifnd NG_DMA_MIX
    fail "NG_MIX_QUEUE requires NG_DMA_MIX"
    endc
NgMixPriorityA equ EtatFile
NgMixPriorityB equ EtatFile+2
NgMixExpired equ EtatFile+4
NgMixDropped equ EtatFile+6
NgMixHead equ EtatFile+8
NgMixTail equ EtatFile+20
NG_MIX_QUEUE_BYTES equ 32

NgMixQueueReset
    clr.l NgMixPriorityA
    clr.l NgMixExpired
    clr.l NgMixHead
    clr.l NgMixTail
    rts

; A0/D0.L = NGP1, D4.W = priorité, D5.W = délai maximal en VBL.
; Délai nul : remplacer une voix maintenant, sans attendre dans la file.
NgMixRequest
    bsr NgDmaCheck
    cmp.l #NG_MIX_MODE,d0
    bne .bad
    tst.b NgMixActive
    beq .off
    tst.w d5
    bne.s .queue
    move.l NgMixA+4,d6
    sub.l NgMixA,d6
    beq.s .a
    move.l NgMixB+4,d7
    sub.l NgMixB,d7
    beq.s .b
    move.w NgMixPriorityA,d3
    cmp.w NgMixPriorityB,d3
    blo.s .tryA
    bhi.s .tryB
    cmp.l d7,d6
    bhi.s .tryB
.tryA
    cmp.w NgMixPriorityA,d4
    blo.s .drop
.a
    lea NgMixA,a0
    lea NgMixPriorityA,a1
    bra.s .play
.tryB
    cmp.w NgMixPriorityB,d4
    blo.s .drop
.b
    lea NgMixB,a0
    lea NgMixPriorityB,a1
.play
    move.l d1,(a0)
    move.l d2,4(a0)
    move.w d4,(a1)
    moveq #1,d0
    rts
.queue
    lea NgMixHead,a0
    lea NgMixTail,a1
    tst.l (a0)
    beq.s .insert
    tst.l (a1)
    beq.s .rank
    cmp.w 8(a1),d4
    bls.s .drop
    addq.w #1,NgMixDropped
.rank
    cmp.w 8(a0),d4
    bls.s .last
    move.l (a0),(a1)
    move.l 4(a0),4(a1)
    move.l 8(a0),8(a1)
    bra.s .insert
.last
    movea.l a1,a0
.insert
    move.l d1,(a0)+
    move.l d2,(a0)+
    move.w d4,(a0)+
    move.w d5,(a0)
    moveq #2,d0
    rts
.drop
    addq.w #1,NgMixDropped
.off
    moveq #0,d0
    rts
.bad
    moveq #-1,d0
    rts

; D0.L = nombre de VBL écoulées. Au dernier pas autorisé, tenter
; l'affectation avant expiration. Vieillir chaque demande une seule fois.
NgMixService
    lea NgMixHead,a0
    tst.l (a0)
    beq.s .end
    bsr.s .one
    lea NgMixTail,a0
    tst.l (a0)
    beq.s .end
    bsr.s .one
    tst.l NgMixHead
    bne.s .end
    lea NgMixHead,a1
    move.l (a0),(a1)+
    move.l 4(a0),(a1)+
    move.l 8(a0),(a1)
    clr.l (a0)
.end
    rts
.one
    sub.w d0,10(a0)
    bcs.s .expired
    lea NgMixA,a1
    lea NgMixPriorityA,a2
    move.l (a1),d1
    cmp.l 4(a1),d1
    beq.s .start
    lea NgMixB,a1
    addq.l #2,a2
    move.l (a1),d1
    cmp.l 4(a1),d1
    beq.s .start
    tst.w 10(a0)
    bne.s .keep
.expired
    addq.w #1,NgMixExpired
    clr.l (a0)
.keep
    rts
.start
    move.l (a0),(a1)
    move.l 4(a0),4(a1)
    move.w 8(a0),(a2)
    clr.l (a0)
    rts
