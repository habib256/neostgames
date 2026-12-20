; La banque des gobelins est disponible pendant l'exploration des îles.
; 48 fiches et lignes, motifs, reflets, lignes inversées, huit phases,
; tirs. Chaque phase tient 48 x 4 groupes, la clé et la sentinelle.
BlocsInverses equ Horde+12000
BlocsMines equ BlocsInverses+28000
LignesInverses equ BlocsMines+28000
MemoMines equ LignesInverses+12000
PhaseMine equ 2696
TirsMines equ MemoMines+8*PhaseMine

RefletsMines
    lea Horde+388,a0
    lea LignesInverses+388,a1
    move.w -4(a0),d7
.ligne
    move.w 4(a0),(a1)+
    move.w 2(a0),(a1)+
    move.w (a0),(a1)+
    addq.l #6,a0
    dbra d7,.ligne
    ; Déployer les dix colonnes de la banque triée directement dans
    ; la seconde moitié. La première peut alors recevoir les reflets.
    lea BlocsInverses,a0
    lea 2800(a0),a1
    lea BlocsMines,a2
    moveq #4,d6
.plan
    move.l a2,a3
    move.w #2799,d7
.bloc
    move.b (a0)+,(a3)+
    move.b (a1)+,(a3)+
    addq.l #8,a3
    dbra d7,.bloc
    move.l a1,a0
    lea 2800(a0),a1
    addq.l #2,a2
    dbra d6,.plan
    lea Inverse,a0
    lea BlocsMines,a1
    lea BlocsInverses,a2
    moveq #0,d0
    move.w Horde+386,d7
.mot
    move.b (a1)+,d0
    move.b (a0,d0.w),1(a2)
    move.b (a1)+,d0
    move.b (a0,d0.w),(a2)
    addq.l #2,a2
    dbra d7,.mot
    rts
DessineMines
    lea Bande,a5
    lea MemoMines,a6
    bsr MineSprite
    lea Bande+TailleG,a5
    lea MemoMines+4*PhaseMine,a6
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
    ; Le rectangle utile commence à la première ligne non vide.
    move.w RaceG(a5),d4
    lsl.w #3,d4
    add.w d3,d4
    move.w d4,d1
    lsl.w #3,d1
    lea Horde,a4
    adda.w d1,a4
    add.w 2(a4),d0
    cmp.w #32000,d0
    bhs .fin
    move.w 4(a4),d7
    cmp.w #152*160,d0
    blo.s .complet
    ; Pendant la chute, borner la peinture ET sa restauration à la page.
    moveq #0,d2
    move.w #31999,d2
    sub.w d0,d2
    divu #160,d2
    cmp.w d7,d2
    bhs.s .complet
    move.w d2,d7
.complet
    move.w d7,d1
    lsl.w #8,d1
    or.w d1,d4
    move.l Dos,a0
    adda.w d0,a0
    move.w 6(a4),d1
    tst.w DirG(a5)
    bmi.s .marges
    ori.w #64,d4
    ror.w #8,d1
.marges
    moveq #47,d2
    sub.b d1,d2
    lsr.w #8,d1
    add.w d6,d1
    add.w d6,d2
    lsr.w #4,d1
    lsr.w #4,d2
    sub.w d1,d2
    lsl.w #3,d1
    add.w d1,d0
    lsl.w #6,d2
    add.w #192,d2
    add.w d7,d2
    move.w Page,d1
    lsl.w #4,d1
    lea Bande,a2
    cmpa.l a2,a5
    beq.s .zone
    addq.w #4,d1
.zone
    lea Zones+4,a2
    move.w d0,(a2,d1.w)
    move.w d2,2(a2,d1.w)
    move.w d6,d1
    mulu #PhaseMine/4,d1
    lea (a6,d1.w),a2
    cmp.w (a2),d4
    beq.s .pret
    move.w d4,(a2)+
    move.l a0,a6
    move.w (a4),d1
    lea Horde,a4
    lea BlocsMines,a3
    btst #6,d4
    beq.s .prepare
    lea LignesInverses,a4
    lea BlocsInverses,a3
.prepare
    adda.w d1,a4
    bra DecaleMine
.pret
    addq.l #2,a2
.dessine
    move.w (a2)+,d1
    bmi.s .fin
    lea (a0,d1.w),a1
    move.l (a2)+,d0
    rept 2
    move.l (a1),d1
    and.l d0,d1
    or.l (a2)+,d1
    move.l d1,(a1)+
    endr
    bra.s .dessine
.fin
    rts

; Les indices sont déjà des déplacements en octets. Comme pour Bram,
; écrire la première exposition en même temps que le cache de la pose.
RangsMine macro
.ligne\@
    move.l a3,a0
    rept 3
    move.w (a4)+,d1
    lea (a3,d1.w),a1
    DecaleNain \1
    endr
    move.l a3,a1
    DecaleNain \1
    add.w #128,d5
    lea 128(a6),a6
    dbra d7,.ligne\@
    move.w #-1,(a2)
    rts
    endm

BlocFixeMine macro
    move.w (a4)+,d1
    beq.s .vide\@
    lea (a3,d1.w),a1
    move.w d5,(a2)+
    move.w (a1)+,d0
    not.w d0
    move.w d0,d1
    swap d0
    move.w d1,d0
    move.l d0,(a2)+
    rept 2
    move.l (a1)+,d1
    move.l d1,(a2)+
    move.l (a6),d2
    and.l d0,d2
    or.l d1,d2
    move.l d2,(a6)+
    endr
    bra.s .suite\@
.vide\@
    addq.l #8,a6
.suite\@
    addq.w #8,d5
    endm

DecaleMine
    moveq #0,d5
    tst.w d6
    bne .decale
.ligne
    rept 3
    BlocFixeMine
    endr
    add.w #136,d5
    lea 136(a6),a6
    dbra d7,.ligne
    move.w #-1,(a2)
    rts
.decale
    cmp.w #8,d6
    bhi .gauche
    RangsMine 0
.gauche
    moveq #4,d6
    RangsMine 1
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
    lea TirsMines,a1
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
