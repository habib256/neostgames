
Pays
    lea Ciel+7*160,a2
    lea Lointain+7*160,a0
    moveq #44,d7
    bsr Bloc
    lea Cretes,a1
    move.l d6,d0
    divu #24,d0
    moveq #27,d7
    bsr Bande
    bra Pont
Brume
    bsr Bourg
    lea Lointain+80*160,a0
    lea Bois,a1
    move.l d6,d0
    divu #12,d0
    moveq #19,d7
    bsr Bande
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
    bra Bloc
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
    bra Bande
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
    bsr Bande
    lea Muret,a1
    move.w d6,d0
    moveq #16,d7
    bsr Bande
    move.l Dos,a0
    lea 170*160(a0),a0
    lea Vasque,a1
    move.w d6,d0
    neg.w d0
    add.w #270,d0
    moveq #2,d1
    moveq #30,d2
    bra Silhouette

Bande
    move.w d0,d2
    and.w #15,d2
    move.w d7,d1
    addq.w #1,d1
    mulu #288,d1
    mulu d1,d2
    bsr Fenetre
    bra Copie

; Copies sans bouclage pour le ciel et la publication du fond.
Bloc
i set 0
    rept 4
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,i(a0)
i set i+40
    endr
    lea 160(a0),a0
    dbra d7,Bloc
    rts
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
    bsr Cylindre
    bra.s .bande
.fin
    rts
Hauteurs dc.w 27,19,19,12,16,-1
Cylindre
    move.l a4,a2
    move.w d3,d5
.brut
    move.l a4,a0
    move.w d2,d6
    lsl.w #3,d6
    subq.w #1,d6
.source
    move.l (a3)+,(a4)+
    dbra d6,.source
    bsr Raccord
    dbra d5,.brut
    ; Pour chaque plan, le mot suivant fournit les pixels entrants.

.phase
    move.w d3,d5
.ligne
    move.l a4,a0
    move.w d2,d6
    lsl.w #4,d6
    subq.w #1,d6
.mot
    move.w (a2),d0
    swap d0
    move.w 0(a2,d2.w),d0
    lsl.l d1,d0
    swap d0
    move.w d0,(a4)+
    addq.l #2,a2
    dbra d6,.mot
    bsr Raccord
    adda.w d6,a2
    dbra d5,.ligne
    subq.w #1,d4
    bne.s .phase
    rts
Raccord
    ; d6 rend le nombre d’octets supplémentaires à sauter à la lecture.
    moveq #32,d6
    move.w d6,d0
    lsr.w #2,d0
    subq.w #1,d0
.double
    move.l (a0)+,(a4)+
    dbra d0,.double
    rts

Fenetre
    and.w #496,d0
    lsr.w #1,d0
    lea 0(a1,d0.w),a2
    adda.l d2,a2
    rts
; Un transfert MOVEM couvre cinq groupes. Quatre copies en bout de ligne
; suffisent donc pour le dernier transfert commençant au groupe 31.
; Choisir une seule fois par bande le transfert après lequel reboucler.
Tranche macro
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,\1(a0)
    endm
Copie
    cmp.w #17*8,d0
    blo.s .direct
    cmp.w #22*8,d0
    blo .apres3
    cmp.w #27*8,d0
    blo .apres2
.apres1
    Tranche 0
    lea -256(a2),a2
    Tranche 40
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 384(a2),a2
    dbra d7,.apres1
    rts
.direct
    Tranche 0
    Tranche 40
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 128(a2),a2
    dbra d7,.direct
    rts
.apres2
    Tranche 0
    Tranche 40
    lea -256(a2),a2
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 384(a2),a2
    dbra d7,.apres2
    rts
.apres3
    Tranche 0
    Tranche 40
    Tranche 80
    lea -256(a2),a2
    Tranche 120
    lea 160(a0),a0
    lea 384(a2),a2
    dbra d7,.apres3
    rts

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
