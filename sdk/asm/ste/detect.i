    ifnd NG_STE_DETECT_INCLUDED
NG_STE_DETECT_INCLUDED equ 1
; _VDO = 1 dans le mot fort pour la famille STE. Lecture superviseur.
; Résultat d0.l = 1 sur STE, sinon 0. Modifie aussi a0 et CCR.
NgEstSTE
    moveq #0,d0
    move.l $5a0.w,a0
    move.l a0,d0
    beq.s .fin
.suite
    move.l (a0)+,d0
    beq.s .fin
    cmp.l #$5f56444f,d0
    beq.s .video
    addq.l #4,a0
    bra.s .suite
.video
    moveq #0,d0
    cmp.w #1,(a0)
    bne.s .fin
    moveq #1,d0
.fin
    rts

    endc
