; Un seul choc par vol. Après le choc, suivre la même parabole.
; Le dernier coup peut aussi lancer un corps déjà vaincu.
; Un coup plein accélère le vol horizontal des cibles légères.
; Les adversaires lourds restent au sol et le roi conserve sa parade.
Enclume
    jsr ProjetteG
    tst.w Couronne
    bne.s .fin
    cmp.w #17,Bruit
    beq.s .fin
    move.w #27,Bruit
    move.w #6,Gel
    cmp.w #VolG,ModeG(a5)
    bne.s .fin
    move.w #EnclumeG,ModeG(a5)
.fin
    rts

ProjetteG
    tst.w Lecon
    bne.s .normal
    tst.w Couronne
    bne.s .normal
    cmpa.l #Archer,a5
    beq.s .normal
    cmpa.l #Eclaireur,a5
    beq.s .leger
    tst.w Port
    bne.s .normal
    cmp.w #4,Secteur
    bhs.s .normal
    cmp.w #3,VieG(a5)
    bhi.s .normal
    movem.l d0/a0,-(sp)
    bsr EstLancier
    movem.l (sp)+,d0/a0
    bne.s .normal
.leger
    jsr CompteTouche
    move.w #VolG,ModeG(a5)
    move.w #12,PoseG(a5)
    rts

.normal
    jmp CompteTouche

; t(32-t)/8 pixels au-dessus du sol. Le rectangle de restauration
; est calculé depuis la même origine sur chacune des pages.
HauteurVolG
    move.w TempsG(a5),d4
    moveq #32,d0
    sub.w d4,d0
    mulu d4,d0
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .arc
    lsr.w #1,d0
.arc
    lsr.w #3,d0
    mulu #160,d0
    suba.w d0,a3
    rts

AvanceVolG
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #32,d0
    bhs.s .sol
    lsr.w #4,d0
    add.w #12,d0
    move.w d0,PoseG(a5)
    cmp.w #ChuteG,ModeG(a5)
    beq.s .fin
    cmp.w #RebondG,ModeG(a5)
    beq.s .fin
    move.w DirG(a5),d2
    cmp.w #EnclumeG,ModeG(a5)
    bne.s .pas
    sub.w d2,(a5)
    sub.w d2,(a5)
.pas
    sub.w d2,(a5)
    jsr BorneG
    lea Bande,a0
    moveq #3,d7
.cherche
    cmpa.l a0,a5
    beq.s .suite
    tst.w VieG(a0)
    beq.s .suite
    cmp.w #5,ModeG(a0)
    beq.s .suite
    cmp.w #FuiteG,ModeG(a0)
    bhs.s .suite
    move.w (a5),d0
    sub.w (a0),d0
    muls d2,d0
    cmp.w #24,d0
    bls.s .choc
.suite
    lea TailleG(a0),a0
    dbra d7,.cherche
.fin
    rts
.sol
    clr.w TempsG(a5)
    clr.w ModeG(a5)
    tst.w VieG(a5)
    beq.s .fin
    move.w #6,ModeG(a5)
    move.w #12,PoseG(a5)
    rts
.choc
    ; Conserver la hauteur de la trajectoire basse après collision.
    cmp.w #EnclumeG,ModeG(a5)
    bne.s .rebond
    move.w #ChuteG,ModeG(a5)
    bra.s .cible
.rebond
    move.w #RebondG,ModeG(a5)
.cible
    move.l a5,-(sp)
    move.l a0,a5
    jsr ChocEnnemi
    move.w #3,Gel
    move.w #4,Bruit
    moveq #1,d0
    jsr CompteTouche
    move.l (sp)+,a5
    rts
