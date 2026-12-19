; Les anciennes tables de horde offrent 27 Ko après les 48 poses.
; Pour chaque adversaire, garder la pose miroir puis quatre phases
; déjà masquées. Aucun tampon supplémentaire dans le BSS du TOS.
MemoMines equ Horde+69120

DessineMines
    lea Bande,a5
    lea MemoMines,a6
    bsr MineSprite
    lea Bande+TailleG,a5
    lea MemoMines+12400,a6
    bsr MineSprite
    bra PeintTir

MineSprite
    move.w (a5),d1
    move.w #140,d4
    sub.w AltitudeG(a5),d4
    move.w PoseG(a5),d3
    tst.w VieG(a5)
    bne.s .debout
    cmp.w #3,ModeG(a5)
    bne .fin
    move.w TempsG(a5),d0
    cmp.w #44,d0
    bhs .fin
    add.w d0,d0
    add.w d0,d0
    lea Trajectoire,a1
    move.w (a1,d0.w),d4
    cmp.w #32000,d4
    bhs .fin
    move.w TempsG(a5),d0
    muls DirG(a5),d0
    sub.w d0,d1
    moveq #6,d3
    bra.s .ancre
.debout
    mulu #160,d4
    cmp.w #8,d3
    blo.s .pierre
    moveq #6,d3
.pierre
    cmp.w #4,RaceG(a5)
    bne.s .ancre
    cmp.w #4,d3
    bhs.s .ancre
    cmp.w #3,VieG(a5)
    bhi.s .marche
    moveq #3,d3
    cmp.w #1,VieG(a5)
    bhi.s .ancre
    moveq #7,d3
    bra.s .ancre
.marche
    cmp.w #3,d3
    bne.s .ancre
    moveq #1,d3
.ancre
    sub.w #24,d1
    bpl.s .droite
    moveq #0,d1
.droite
    cmp.w #252,d1
    ble.s .origine
    move.w #252,d1
.origine
    addq.w #2,d1
    and.w #252,d1
    move.w d1,d6
    and.w #12,d6
    lsr.w #4,d1
    lsl.w #3,d1
    move.w d4,d0
    add.w d1,d0
    lea Bande,a2
    cmpa.l a2,a5
    bne.s .second
    Marque 1,2
    bra.s .place
.second
    Marque 2,2
.place
    move.l Dos,a3
    adda.w d0,a3
    move.w RaceG(a5),d0
    lsl.w #3,d0
    add.w d3,d0
    move.w d0,d2
    tst.w DirG(a5)
    bmi.s .cle
    add.w #64,d2
.cle
    move.w d6,d1
    mulu #674,d1
    lea 1450(a6),a2
    adda.w d1,a2
    move.l a2,a4
    cmp.w (a2)+,d2
    beq .pret
    move.w d2,(a4)
    mulu #1440,d0
    lea Horde,a1
    adda.l d0,a1
    tst.w DirG(a5)
    bmi.s .prepare
    cmp.w (a6),d2
    beq.s .miroir
    move.w d2,(a6)
    lea 2(a6),a0
    lea Reflet(pc),a4
    moveq #0,d0
    moveq #47,d7
.ligne
    lea 20(a1),a1
    moveq #2,d5
.bloc
    moveq #4,d3
.plan
    move.b 1(a1),d0
    move.b (a4,d0.w),(a0)+
    move.b (a1)+,d0
    move.b (a4,d0.w),(a0)+
    addq.l #1,a1
    dbra d3,.plan
    lea -20(a1),a1
    dbra d5,.bloc
    lea 40(a1),a1
    dbra d7,.ligne
.miroir
    lea 2(a6),a1
.prepare
    move.l a2,-(sp)
    bsr DecaleMine
    move.l (sp)+,a2
.pret
    move.l Dos,a4
    lea 32000(a4),a4
.dessine
    move.w (a2)+,d1
    bmi.s .fin
    lea (a3,d1.w),a0
    cmpa.l a4,a0
    bhs.s .fin
    move.l (a2)+,d0
    rept 2
    move.l (a0),d1
    and.l d0,d1
    or.l (a2)+,d1
    move.l d1,(a0)+
    endr
    bra.s .dessine
.fin
    rts

MotMine macro
    ifeq \1
    moveq #0,d0
    else
    move.w \1-10+offsetMine(a1),d0
    swap d0
    endc
    ifeq \1-30
    clr.w d0
    else
    move.w \1+offsetMine(a1),d0
    endc
    lsr.l d6,d0
    endm
GroupeMine macro
offsetMine set 0
    MotMine \1
    tst.w d0
    beq.s .vide\@
    move.w d5,(a2)+
    not.w d0
    move.w d0,(a2)+
    move.w d0,(a2)+
    rept 4
offsetMine set offsetMine+2
    MotMine \1
    move.w d0,(a2)+
    endr
.vide\@
    addq.w #8,d5
    endm

DecaleMine
    moveq #0,d5
    moveq #47,d7
.ligne
    GroupeMine 0
    GroupeMine 10
    GroupeMine 20
    GroupeMine 30
    lea 30(a1),a1
    add.w #128,d5
    dbra d7,.ligne
    move.w #-1,(a2)
    rts

; Inversion des huit bits d'un octet.
Reflet
vMine set 0
    rept 256
bMine set vMine
rMine set 0
    rept 8
rMine set rMine*2+(bMine&1)
bMine set bMine>>1
    endr
    dc.b rMine
vMine set vMine+1
    endr

EffaceTir
    lea TracesTir,a0
    adda.w Page,a0
    move.w (a0),d0
    beq.s .fin
    clr.w (a0)
    lea Intact-84*160,a1
    adda.w d0,a1
    move.l Dos,a0
    adda.w d0,a0
    moveq #15,d1
.ligne
    movem.l (a1),d2-d5
    movem.l d2-d5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d1,.ligne
.fin
    rts

PeintTir
    move.w TirMine,d0
    beq .fin
    subq.w #8,d0
    move.w d0,d1
    and.w #12,d1
    mulu #80,d1
    lsr.w #4,d0
    lsl.w #3,d0
    add.w #162*160,d0
    cmp.w #3,GenreTir
    beq.s .place
    ; Courbe de la bombe au-dessus des éclaboussures du pont.
    move.w AgeTir,d2
    cmp.w #40,d2
    bhs.s .place
    moveq #40,d3
    sub.w d2,d3
    mulu d3,d2
    lsr.w #5,d2
    mulu #160,d2
    sub.w d2,d0
.place
    lea TracesTir,a0
    adda.w Page,a0
    move.w d0,(a0)
    move.l Dos,a0
    adda.w d0,a0
    lea Blason,a1
    cmp.w #3,GenreTir
    beq.s .boule
    lea 1280(a1),a1
    tst.w GenreTir
    bne.s .boule
    lea 1280(a1),a1
.boule
    adda.w d1,a1
    moveq #0,d0
    moveq #2,d1
    moveq #16,d2
    bra Silhouette
.fin
    rts
