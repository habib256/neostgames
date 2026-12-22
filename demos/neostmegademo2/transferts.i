; Appel C -mshort : zone écran, sauvegarde compacte, sens (0 = empiler).
; Deux adresses paires en RAM ST. Détruit A0-A1 et CCR, aucune pile locale.
TransfertBilles
    move.l 4(sp),a0
    move.l 8(sp),a1
    tst.w 12(sp)
    bne RemetBille

SauveBille
    tst.b NgBlitterReady
    beq.s SauveCPU
    move.l #$00020092,$ffff8a20.w   ; 2, 160 - 7*2
    move.l #$00020002,$ffff8a2e.w
    bra BlocBille
SauveCPU
y set 0
    rept 16
x set 0
    rept 4
    move.l y+x(a0),(a1)+
x set x+4
    endr
y set y+160
    endr
    rts
RemetBille
    tst.b NgBlitterReady
    beq.s RemetCPU
    exg a0,a1
    move.l #$00020002,$ffff8a20.w
    move.l #$00020092,$ffff8a2e.w
BlocBille
    move.l a0,$ffff8a24.w
    move.l a1,$ffff8a32.w
    move.l #-1,$ffff8a28.w
    move.w #-1,$ffff8a2c.w
    move.w #$0203,$ffff8a3a.w
    move.l #$00080010,$ffff8a36.w
    move.w #$c000,$ffff8a3c.w
    nop
.attente
    tst.b $ffff8a3c.w
    bmi.s .attente
    rts
RemetCPU
y set 0
    rept 16
x set 0
    rept 4
    move.l (a1)+,y+x(a0)
x set x+4
    endr
y set y+160
    endr
    rts

; A2 pointe sur des couples (source,destination) pairs en RAM ST.
; D7 = nombre de rectangles moins un. Détruit A0-A3, D0-D1, D7, CCR.
; Une bande dure au plus 160 mots en mode exclusif. Rendre le bus entre
; deux bandes pour la VBL et attendre la fin avant de publier la page.
TransfertPlans
    tst.b NgBlitterReady
    beq.s PlansCPU
    move.l #$00020012,d0      ; 2, 56 - 19*2
    move.l #$00140008,d1
    lea $ffff8a20.w,a3
    move.l #$00080008,14(a3)
    bra CopieBlitter
PlansCPU
    move.l (a2)+,a0
    move.l (a2)+,a1
    moveq #7,d0
.ligne
x set 0
    rept 20
    move.w (a0)+,x(a1)
x set x+8
    endr
    lea 16(a0),a0
    lea 160(a1),a1
    dbra d0,.ligne
    dbra d7,PlansCPU
    rts

CopieBlitter
    move.l d0,(a3)
    move.l #-1,8(a3)
    move.w #-1,12(a3)
    move.w #$0203,26(a3)
    clr.b 29(a3)
.bloc
    move.l (a2)+,4(a3)
    move.l (a2)+,18(a3)
    move.l d1,22(a3)
    move.b #$c0,28(a3)
    nop
.attente
    tst.b 28(a3)
    bmi.s .attente
    dbra d7,.bloc
    rts
