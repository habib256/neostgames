
Pays
    lea Ciel+7*160,a2
    lea Lointain+7*160,a0
    moveq #44,d7
    bsr NgBloc
    lea Cretes,a1
    move.l d6,d0
    divu #24,d0
    moveq #27,d7
    bsr NgBande
    bra Pont
Brume
    bsr Bourg
    lea Lointain+80*160,a0
    lea Bois,a1
    move.l d6,d0
    divu #12,d0
    moveq #19,d7
    bsr NgBande
    lea Lointain+100*160,a0
    moveq #3,d7
    bsr BandeBas
    ; Nuages jumeaux à mi-tour, toujours au moins un dans le cadre.
    lea Lointain+36*160,a0
    lea Nuage,a1
    move.l d6,d0
    divu #48,d0
    neg.w d0
    add.w #448,d0
    moveq #5,d1
    moveq #12,d2
    bsr Silhouette
    lea Lointain+13*160,a0
    lea Nuage,a1
    move.l d6,d0
    divu #72,d0
    neg.w d0
    add.w #268,d0
    moveq #5,d1
    moveq #12,d2
    bsr Silhouette
    lea Lointain+28*160,a0
    lea Nuage,a1
    move.l d6,d0
    divu #48,d0
    neg.w d0
    add.w #192,d0
    moveq #5,d1
    moveq #12,d2
    bsr Silhouette
    lea Lointain+7*160,a0
    lea Nuage,a1
    move.l d6,d0
    divu #72,d0
    neg.w d0
    add.w #12,d0
    moveq #5,d1
    moveq #12,d2
    bsr Silhouette
    ; Vol en trois poses, sur un cycle de battement de 16 trames.
    move.l d6,d0
    divu #4,d0
    move.w d0,d3
    and.w #3,d3
    lsl.w #2,d3
    lea Ailes(pc),a1
    move.l 0(a1,d3.w),a1
    add.w #157,d0
    lea Lointain+23*160,a0
    moveq #3,d1
    moveq #12,d2
    bsr Silhouette
    lea Ruines,a1
    lea Lointain+46*160,a0
    move.l d6,d0
    divu #4,d0
    neg.w d0
    add.w #369,d0
    moveq #5,d1
    moveq #54,d2
    bsr Silhouette
    rts
BandeBas
    lea Lointain+96*160,a2
    bra NgBloc
Ailes dc.l VolA,VolB,VolC,VolB
Chateau
    lea Lointain+8*160,a0
    lea Fort,a1
    move.l d6,d0
    lsr.l #2,d0
    neg.w d0
    add.w #114,d0
    moveq #8,d1
    moveq #92,d2
    bsr Silhouette
    bra Pont
Bourg
    ; Relire le fond avant sa reconstruction, pour intercaler un second
    ; pas des toits entre deux déplacements de la forteresse.
    move.l Dos,a0
    lea 84*160(a0),a0
    lea Lointain+84*160,a2
    lea Toits,a1
    move.l d6,d0
    lsr.l #1,d0
    move.w d0,d1
    and.w #15,d1
    mulu #350*20,d1
    adda.l d1,a1
    lsr.w #4,d0
    and.w #15,d0
    mulu #10,d0
    adda.w d0,a1
    moveq #19,d7
.ligne
    rept 20
    move.w (a1)+,d1
    swap d1
    move.w -2(a1),d1
    rept 2
    move.l (a2)+,d0
    and.l d1,d0
    or.l (a1)+,d0
    move.l d0,(a0)+
    endr
    endr
    lea 150(a1),a1
    dbra d7,.ligne
    lea Maisons,a1
    move.l d6,d0
    lsr.l #1,d0
    moveq #19,d7
    bra NgBande
Pont
    move.l Dos,a0
    lea 124*160(a0),a0
    lea Arches,a1
    move.l d6,d0
    lsr.l #1,d0
    move.w d0,d1
    and.w #15,d1
    mulu #64*28,d1
    adda.w d1,a1
    lsr.w #3,d0
    and.w #14,d0
    lea Travees(pc),a2
    move.w 0(a2,d0.w),d0
    moveq #27,d7
    jmp 0(a2,d0.w)
    include "out/travees.i"

Berge
    move.l Dos,a0
    lea 170*160(a0),a0
    lea Roseaux,a1
    move.l d6,d0
    add.l d0,d0
    divu #3,d0
    moveq #12,d7
    bsr NgBande
    lea Muret,a1
    move.w d6,d0
    moveq #16,d7
    bsr NgBande
    move.l Dos,a0
    lea 170*160(a0),a0
    lea Vasque,a1
    move.w d6,d0
    neg.w d0
    add.w #270,d0
    moveq #2,d1
    moveq #30,d2
    bra Silhouette

    include "../../sdk/asm/common/bande.i"
Prepare
    lea Sources,a3
    lea Cretes,a4
    lea Hauteurs(pc),a5
    moveq #8,d2
    moveq #1,d1
.bande
    move.w (a5)+,d3
    bmi.s .fin
    moveq #15,d4
    bsr NgCylindre
    bra.s .bande
.fin
    rts
Hauteurs dc.w 27,19,19,12,16,-1
    include "../../sdk/asm/common/cylindre.i"

Riviere
    move.l Dos,a0
    lea 152*160(a0),a1
    lea 150*160(a0),a0
    move.w d6,d0
    lsr.w #2,d0
    and.w #15,d0
    add.w d0,d0
    lea Ondes(pc),a3
    adda.w d0,a3
    moveq #17,d7
.ligne
    move.w (a3)+,d1
    lea 0(a0,d1.w),a2
    lea -320(a0),a0
    btst #0,d7
    bne .clair
    move.l #$55555555,d2
    rept 20
    move.l (a2)+,(a1)+
    move.l (a2)+,d0
    and.l d2,d0
    move.l d0,(a1)+
    endr
    bra.s .suite
.clair
    rept 40
    move.l (a2)+,(a1)+
    endr
.suite
    dbra d7,.ligne
    move.l Dos,a0
    lea 152*160(a0),a0
    lea Nef,a1
    move.l d6,d0
    lsr.l #2,d0
    add.w #185,d0
    moveq #3,d1
    moveq #18,d2
    bra Silhouette
Ondes
    rept 3
    dc.w 0,160,0,0,-160,-160,0,160,160,0,0,0,-160,0,0,160
    endr

    include "../../sdk/asm/common/silhouette.i"
