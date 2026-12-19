; Le gobelin avance jusqu'à la zone de parade, marque une pause puis
; rompt la distance. Aucun état de frappe, aucune arme offensive.
Sentinelle
    tst.b Touches+$22
    beq.s .relache
    tst.b ToucheG
    bne.s .etat
    st ToucheG
    not.b Solo
    bra.s .etat
.relache
    clr.b ToucheG
.etat
    tst.b Solo
    bne .fin
    addq.w #1,Horloge
    move.w X,d1
    sub.w GX,d1
    moveq #1,d2
    tst.w d1
    bpl.s .face
    neg.w d1
    moveq #-1,d2
.face
    move.w d2,Face
    ; Fléchir sous les bottes et laisser le temps de changer de côté.
    tst.w Rebond
    beq.s .normal
    cmp.w #24,Repos
    bhi.s .flexion
    ; Au pied du mur, céder la largeur d'un corps pour la réception.
    tst.w Traverse
    bmi.s .bordG
    cmp.w #250,GX
    bls .immobile
    subq.w #2,GX
    bra .immobile
.bordG
    cmp.w #70,GX
    bhs .immobile
    addq.w #2,GX
    bra .immobile
.flexion
    subq.w #1,Repos
    move.w #120,d0
    bra .fixe
.normal
    cmp.w #8,Explosion
    bne.s .recul
    moveq #112,d0
    bra .fixe
.recul
    tst.w Poussee
    beq.s .attaquePossible
    move.w #128,d0
    cmp.w #6,Poussee
    blo .fixe
    move.w #120,d0
    bra .fixe
.attaquePossible
    ; Reculer devant la concentration, puis lever la rondache avant
    ; le choc. La distance parcourue par le projectile reste lisible.
    tst.w Canal
    bne.s .distanceSort
    tst.w Orbe
    beq.s .corps
    tst.w Explosion
    bne.s .corps
    move.w Orbe,d0
    sub.w GX,d0
    muls Cap,d0
    cmp.w #-58,d0
    blt .immobile
    moveq #104,d0
    bra .fixe
.distanceSort
    cmp.w #106,d1
    bhs .immobile
    bra .eloigne
.corps
    move.w Pose,d0
    and.w #15,d0
    move.w d0,PhaseCoup
    cmp.w #4,Etat
    beq.s .attaque
    cmp.w #18,Etat
    blo .libre
    cmp.w #20,Etat
    bls.s .attaque
    cmp.w #23,Etat
    beq.s .court
    cmp.w #27,Etat
    blo .libre
    cmp.w #31,Etat
    bhi .libre
.court
    and.w #7,d0
    add.w d0,d0
    move.w d0,PhaseCoup
.attaque
    cmp.w #46,d1
    bls.s .portee
    ; Six pixels de fente supplémentaires, uniquement pour le poignard.
    cmp.w #27,Etat
    bne .libre
    bsr Allonge
    add.w #52,d0
    cmp.w d0,d1
    bhi .libre
.portee
    move.w Sens,d0
    bne.s .oriente
    moveq #1,d0
.oriente
    cmp.w d2,d0
    beq.s .libre
    ; La rondache s'ouvre avant que le marteau atteigne sa pleine portée.
    bsr Contact
    tst.w Gel
    beq.s .pare
    moveq #112,d0
    st Recule
    move.w #6,Repos
    bra .fixe
.pare
    move.w PhaseCoup,d0
    lea Parade(pc),a0
    move.b (a0,d0.w),d0
    lsl.w #3,d0
    add.w #48,d0
    st Recule
    move.w #6,Repos
    bra .fixe
.libre
    cmp.w #30,d1
    blo.s .pousse
    tst.w Repos
    beq.s .choix
    subq.w #1,Repos
    bra .immobile
.choix
    tst.b Recule
    beq.s .approche
    cmp.w #62,d1
    blo.s .eloigne
    clr.b Recule
    move.w #12,Repos
    bra .immobile
.approche
    cmp.w #36,d1
    bhi.s .marche
    st Recule
    move.w #24,Repos
    bra .immobile
.pousse
    st Recule
    clr.w Repos
    cmp.w #14,Hauteur
    bhs.s .immobile
    neg.w d2
    bra.s .pas
.eloigne
    neg.w d2
.marche
    btst #0,Horloge+1
    bne.s .pied
.pas
    add.w d2,d2
    add.w GX,d2
    cmp.w #36,d2
    blo.s .mur
    cmp.w #284,d2
    bhi.s .mur
    move.w d2,GX
.pied
    move.w GX,d0
    lsr.w #1,d0
    and.w #15,d0
    bra.s .sens
.mur
    clr.b Recule
    move.w #10,Repos
.immobile
    move.w Horloge,d0
    and.w #24,d0
    add.w #16,d0
.fixe
    move.w GX,d1
    and.w #14,d1
    lsr.w #1,d1
    add.w d1,d0
.sens
    tst.w Face
    bmi.s .index
    add.w #136,d0
.index
    lsl.w #2,d0
    lea IndexG,a0
    lea ImagesG,a1
    adda.l (a0,d0.w),a1
    move.l a1,ImageG
.fin
    rts
Parade dc.b 0,1,2,3,4,5,6,7,7,7,7,6,5,4,2,0

; Restaurer les deux empreintes avant de dessiner les acteurs, car le
; rectangle du marteau peut recouvrir celui du bouclier.
EffaceG
    lea TraceG,a2
    move.w Page,d0
    add.w d0,d0
    adda.w d0,a2
    move.l (a2),d0
    beq.s .fin
    clr.l (a2)
    move.l d0,a1
    move.l Dos,a0
    lea Fond,a3
    move.w 12(a2),d0
    adda.w d0,a0
    adda.w d0,a3
    move.w (a1)+,d7
.bloc
    move.w (a1)+,d0
    addq.l #2,a1
    lea (a0,d0.w),a4
    lea (a3,d0.w),a5
    move.l (a5)+,(a4)+
    move.l (a5),(a4)
    dbra d7,.bloc
.fin
    rts

DessineG
    tst.b Solo
    bne.s .fin
    lea TraceG,a2
    move.w Page,d0
    add.w d0,d0
    adda.w d0,a2
    move.l ImageG,a1
    move.l a1,(a2)
    move.l Dos,a0
    move.w GX,d0
    and.w #$fff0,d0
    lsr.w #1,d0
    add.w #122*160,d0
    move.w d0,12(a2)
    adda.w d0,a0
    lea BlocsG,a3
    move.w (a1)+,d7
.bloc
    move.w (a1)+,d0
    lea (a0,d0.w),a4
    moveq #0,d1
    move.w (a1)+,d1
    lsl.l #2,d1
    lea (a3,d1.l),a5
    move.l (a5)+,d0
    move.l d0,d2
    and.l (a4),d0
    or.l (a5)+,d0
    move.l d0,(a4)+
    and.l (a4),d2
    or.l (a5)+,d2
    move.l d2,(a4)
    dbra d7,.bloc
.fin
    rts
