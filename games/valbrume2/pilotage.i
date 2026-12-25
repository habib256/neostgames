; D1 = durée du vol. Comparer à la même plage que ReceptionNette.
; Ne pas confondre l'instant de la réception et l'inclinaison de la proue.
ConseilPose
    cmp.w #8,d1
    blo .fin
    cmp.w #1,Etat
    bne .fin
    move.w DepartVol,d0
    and.w #255,d0
    sub.w #160,d0
    cmp.w #52,d0
    bhi.s .fin
    addq.w #1,EssaisSurf
    movem.l d2-d3/a0,-(sp)
    move.w DepartVol,d2
    clr.b d2
    neg.w d2
    add.w Onde,d2
    moveq #0,d3
    move.b DepartVol,d3
    addq.w #1,d3
    and.w #7,d3
    add.w d3,d3
    lea Caps,a0
    sub.w (a0,d3.w),d2
    sub.w #464,d2
    moveq #28,d0
    tst.w d2
    bmi.s .aide
    cmp.w #80,d2
    bls.s .rend
    moveq #29,d0
.aide
    tst.w Voilure
    beq.s .rend
    clr.w Chaine
    clr.w Serie
    move.w d0,MessageMer
    move.w #36,DureeMer
.rend
    movem.l (sp)+,d2-d3/a0
.fin
    rts

; Reflets en or dans le couloir déjà rafraîchi derrière la poupe.
FileOr
    cmp.w #5,Chaine
    blo .fin
    move.w Hauteur,d0
    asr.w #8,d0
    add.w #139,d0
    cmp.w #2,PlanMer
    bne.s .proche
    sub.w #20,d0
.proche
    cmp.w #22,d0
    blt.s .fin
    cmp.w #159,d0
    bgt.s .fin
    mulu #160,d0
    lea 32(a6,d0.w),a0
    move.w Temps,d0
    move.w #$4301,d1
    rol.w d0,d1
    moveq #2,d7
    tst.w RafaleSurf
    beq.s .trait
    move.w #$ffcf,d1
    moveq #3,d7
.trait
    or.w d1,2(a0)
    or.w d1,4(a0)
    not.w d1
    and.w d1,6(a0)
    not.w d1
    rol.w #5,d1
    lea -152(a0),a0
    dbra d7,.trait
.fin
    rts

; À quai, le chronomètre en haut reste figé. Une ligne en bas par page.
PortBilan
    lea TexteMerFin(pc),a0
    lea RangTexte,a1
    bsr CopieTexte
    moveq #0,d0
    move.w Surfs,d0
    mulu #100,d0
    tst.w EssaisSurf
    beq.s .nul
    divu EssaisSurf,d0
    cmp.w #100,d0
    bls.s .pourcent
    moveq #100,d0
    bra.s .pourcent
.nul
    moveq #0,d0
.pourcent
    lea RangTexte+9,a1
    moveq #2,d1
    bsr EcritNombre
    move.w Heurts,d0
    lea RangTexte+23,a1
    moveq #2,d1
    bsr EcritNombre
    move.w RecordRoute,d0
    lea RangTexte+36,a1
    moveq #1,d1
    bsr EcritNombre
    ; Neuf lignes sous le bilan, cinq longs par écriture.
    lea 198*160(a6),a0
    moveq #0,d0
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    moveq #9*40/5-1,d5
.noir
    movem.l d0-d4,-(a0)
    dbra d5,.noir
    lea 190*160(a6),a0
    bra EcritTexte
TexteMerFin dc.b " SURF 000 PCT  HITS 000  BEST RUN 00",0
    even
