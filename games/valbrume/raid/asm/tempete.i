; L'orage en trois temps. La VBL charge chaque palette d'un seul bloc.
; Les éclairs évasés réutilisent les ramifications de la riposte simple.
Crepuscule
    dc.w $001,$002,$113,$225,$346,$456,$777,$012
    dc.w $023,$146,$101,$312,$532,$753,$775,$612
NuitSort
    dc.w $000,$001,$012,$124,$247,$467,$777,$002
    dc.w $014,$047,$102,$213,$435,$763,$777,$526
EclairSort
    dc.w $112,$223,$345,$467,$577,$677,$777,$235
    dc.w $246,$477,$313,$524,$645,$764,$777,$735

InvalideSort
    move.w Page,d0
    lea Ciels,a0
    clr.w (a0,d0.w)
    lea AnciensArcs,a0
    clr.w (a0,d0.w)
    add.w d0,d0
    lea Vues,a0
    move.l #-1,(a0,d0.w)
    rts


DessineTempete
    bsr InvalideSort
    move.w FinSort,d0
    sub.w Tempete,d0
    cmp.w #8,d0
    bls.s .fin
    cmp.w #2,ForceSort
    blo FerTournant
    bhi.s .odin
    bsr OndeSol
    ; Un marteau par côté, sur l'adversaire visé s'il y en a un.
    move.w AxesSort(pc),d6
    bsr.s .axe
    move.w AxesSort+2(pc),d6
.axe
    lsr.w #4,d6
    bra.s ChuteFer
.odin
    moveq #4,d6
    bsr.s ChuteFer
    moveq #10,d6
    bsr.s ChuteFer
    moveq #16,d6
    bsr.s ChuteFer
    bra Apparition
.fin
    rts

; D6 = axe par groupes. Accélération jusqu'au choc au temps 24.
ChuteFer
    move.w Tempete,d4
    subq.w #4,d4
    bmi.s .fin
    cmp.w #20,d4
    blo.s .chute
    bsr EclairCeleste
    sub.w #20,d4
    move.w #145,d0
    cmp.w #8,d4
    bhs.s .sol
    lea RebondFer(pc),a0
    sub.b (a0,d4.w),d0
.sol
    cmp.w #19,d4
    bhi.s .fin
    bra.s .peint
.chute
    mulu d4,d4
    mulu #75,d4
    lsr.w #8,d4
    moveq #28,d0
    add.w d4,d0
.peint
    mulu #160,d0
    move.w d6,d1
    subq.w #1,d1
    lsl.w #3,d1
    add.w d1,d0
    move.l Dos,a0
    adda.w d0,a0
    lea MasseCeleste,a1
    moveq #37,d7
.ligne
    move.l a0,a2
    moveq #2,d5
.groupe
    bsr.s GroupeSort
    dbra d5,.groupe
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts
RebondFer dc.b 0,0,4,7,8,7,4,1

GroupeSort
    move.w (a1)+,d0
    beq.s .opaque
    swap d0
    move.w -2(a1),d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    bra.s .suite
.opaque
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)+
.suite
    rts

; Deux moitiés réfléchies sur la même ligne, puis le bandeau d'Odin.
Apparition
    move.l Dos,a0
    lea 30*160+56(a0),a0
    lea VisageOdin,a1
    moveq #79,d7
.ligne
    move.l a0,a2
    lea 40(a0),a4
    moveq #2,d5
.groupe
    move.l a1,a3
    bsr GroupeSort
    movem.l a1-a2,-(sp)
    jsr MiroirVol
    move.l a3,a1
    move.l a4,a2
    bsr GroupeSort
    movem.l (sp)+,a1-a2
    subq.l #8,a4
    dbra d5,.groupe
    lea 160(a0),a0
    dbra d7,.ligne
    ; Le cache-œil en cuir masque l’orbite à droite de l’écran.
    lea -53*160+24(a0),a0
    lea CuirOdin,a1
    moveq #17,d7
.oeil
    move.l a0,a2
    bsr GroupeSort
    bsr GroupeSort
    lea 160(a0),a0
    dbra d7,.oeil
    ; L’œil libre luit à l'impact. Étoile à quatre branches,
    ; puis contraction ponctuelle à la fin de la décharge.
    move.w Tempete,d0
    sub.w #21,d0
    cmp.w #15,d0
    bhi.s .fin
    lea -9*160-8(a0),a0
    move.w #$1c00,d1
    cmp.w #9,d0
    bhs.s .lueur
    lea -480(a0),a1
    moveq #6,d2
.rayon
    and.w #$f7ff,(a1)
    or.w #$0800,2(a1)
    or.l #$08000800,4(a1)
    lea 160(a1),a1
    dbra d2,.rayon
    move.w #$fff0,d1
.lueur
    or.w d1,2(a0)
    or.w d1,4(a0)
    or.w d1,6(a0)
    not.w d1
    and.w d1,(a0)
.fin
    rts

FerTournant
    move.w Tempete,d4
    cmp.w #24,d4
    blo.s .arrive
    bsr TraitsFer
    moveq #16,d4
.arrive
    move.w d4,d0
    lsr.w #1,d0
    and.w #7,d0
    lsl.w #7,d0
    lea RotationFer,a1
    adda.w d0,a1
    cmp.w #9,d4
    bls.s .place
    moveq #9,d4
.place
    mulu #640,d4
    move.l Dos,a0
    lea 28*160+72(a0),a0
    adda.w d4,a0
    moveq #31,d7
.ligne
    move.l (a1)+,d0
    move.l d0,d1
    lsr.l #2,d1
    and.l d0,d1
    rept 2
    swap d0
    swap d1
    or.w d0,6(a0)
    or.w d0,4(a0)
    or.w d1,2(a0)
    not.w d0
    and.w d0,(a0)
    addq.l #8,a0
    endr
    lea 144(a0),a0
    dbra d7,.ligne
    rts

; Un trait de foudre du fer jusqu'à chaque cible, puis un de chaque
; côté de Bram. Une cible reçoit ainsi deux brins qui se croisent.
TraitsFer
    lea CiblesSort(pc),a5
    moveq #5,d7
.suite
    move.w (a5)+,d2
    cmp.w #SansCible,d2
    beq.s .vide
    move.w d7,-(sp)
    move.w #160,d0
    moveq #92,d1
    move.w #166,d3
    bsr.s TraitFoudre
    move.w (sp)+,d7
.vide
    dbra d7,.suite
    rts

; Après l'impact, des gerbes de foudre quittent les deux marteaux au
; ras du sol, de moins en moins hautes.
OndeSol
    move.w Tempete,d4
    sub.w #24,d4
    bmi.s .fin
    cmp.w #20,d4
    bhs.s .fin
    lsl.w #2,d4
    add.w #28,d4
    lea AxesSort(pc),a5
    moveq #1,d7
.fer
    bsr.s .cote
    neg.w d4
    bsr.s .cote
    neg.w d4
    addq.l #2,a5
    dbra d7,.fer
.fin
    rts
.cote
    movem.w d4/d7,-(sp)
    moveq #2,d7
.gerbe
    move.w (a5),d0
    add.w d4,d0
    cmp.w #303,d0
    bhi.s .hors
    movem.w d4/d7,-(sp)
    move.w d0,d2
    move.w d7,d1
    mulu #11,d1
    neg.w d1
    add.w #164,d1
    move.w #176,d3
    bsr.s TraitFoudre
    movem.w (sp)+,d4/d7
.hors
    ; Les gerbes suivantes traînent entre le front et le marteau.
    asr.w #1,d4
    dbra d7,.gerbe
    movem.w (sp)+,d4/d7
    rts

; D0/D1 = départ, D2/D3 = arrivée plus bas que le départ. Âme blanche
; de trois pixels, gaine azur de sept. A5 est préservé, D0-D7/A0-A2 non.
TraitFoudre
    sub.w d1,d3
    move.w Tempete,d6
    lsr.w #1,d6
    add.w d7,d6
    mulu #11,d6
    mulu #160,d1
    move.l Dos,a0
    adda.w d1,a0
    move.w d6,d1
    sub.w d0,d2
    ext.l d2
    asl.l #7,d2
    divs d3,d2
    lsl.w #7,d0
    lea Zigzag(pc),a1
.rang
    add.w d2,d0
    addq.w #1,d1
    moveq #31,d4
    and.w d1,d4
    move.b (a1,d4.w),d4
    ext.w d4
    move.w d0,d5
    lsr.w #7,d5
    add.w d5,d4
    cmp.w #303,d4
    bhi.s .hors
    move.w d4,d5
    lsr.w #4,d5
    lsl.w #3,d5
    lea (a0,d5.w),a2
    and.w #15,d4
    move.l #$fe000000,d5
    lsr.l d4,d5
    move.l #$38000000,d6
    lsr.l d4,d6
    rept 2
    swap d5
    swap d6
    or.w d5,(a2)
    eor.w d6,(a2)+
    move.w d5,d7
    not.w d7
    and.w d7,(a2)
    or.w d6,(a2)+
    or.w d5,(a2)+
    and.w d7,(a2)+
    endr
.hors
    lea 160(a0),a0
    dbra d3,.rang
    rts
Zigzag dc.b -3,-1,1,3,2,0,-2,-4,-6,-5,-3,-1,0,-2,-5,-7
       dc.b -9,-8,-6,-4,-2,0,2,1,-1,-4,-6,-8,-7,-5,-4,-3

; Abscisses relevées au lancement. Le monde reste ensuite suspendu, les
; dégâts et le dessin parlent donc des mêmes adversaires.
SansCible equ $8000
CiblesSort ds.w 4
AxesSort ds.w 2
ViseSort
    lea CiblesSort(pc),a0
    lea AxesSort(pc),a1
    move.w X,d2
    move.w d2,d0
    sub.w #64,d0
    bsr.s .borne
    move.w d0,(a1)
    move.w d2,d0
    add.w #64,d0
    bsr.s .borne
    move.w d0,2(a1)
    lea Bande,a2
    moveq #3,d1
.suite
    move.w #SansCible,(a0)+
    move.w (a2),d0
    ; Le roi occupe lui aussi la première fiche.
    tst.w VieG(a2)
    beq.s .autre
    cmp.w #5,ModeG(a2)
    beq.s .autre
    cmp.w #FuiteG,ModeG(a2)
    beq.s .autre
    bsr.s .borne
    move.w d0,-2(a0)
    cmp.w d2,d0
    slt d3
    ext.w d3
    addq.w #1,d3
    add.w d3,d3
    move.w d0,(a1,d3.w)
.autre
    lea TailleG(a2),a2
    dbra d1,.suite
    rts
.borne
    cmp.w #24,d0
    bge.s .gauche
    moveq #24,d0
.gauche
    cmp.w #280,d0
    ble.s .droite
    move.w #280,d0
.droite
    rts

; D6 = axe de la foudre en groupes de 16. D4-D6 sont préservés.
; Une âme blanche et une gaine azur sur chaque plan du Shifter.
Fourche macro
    move.w (a1)+,d0
    beq.s .vide\@
    move.w d0,d1
    lsl.w #2,d1
    or.w d1,(a0)
    or.w d1,6(a0)
    or.w d0,2(a0)
    or.w d0,4(a0)
    not.w d0
    and.w d0,(a0)
    and.w d0,6(a0)
.vide\@
    addq.l #8,a0
    endm
EclairCeleste
    move.w d6,d0
    subq.w #1,d0
    lsl.w #3,d0
    move.l Dos,a0
    lea 28*160(a0),a0
    adda.w d0,a0
    lea Orage,a1
    move.w Tempete,d0
    lsr.w #2,d0
    add.w d6,d0
    btst #0,d0
    beq.s .plein
    lea 576(a1),a1
.plein
    moveq #71,d7
.ligne
    rept 2
    Fourche
    Fourche
    lea 144(a0),a0
    endr
    dbra d7,.ligne
    rts
