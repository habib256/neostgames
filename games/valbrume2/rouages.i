; Ressorts et tapis roulants des plateformes. Au plus un de chaque par salle.
; Un ressort relance Bram quand il s'y reçoit ou saute depuis lui ; tenir bas
; à la réception l'annule, et marcher dessus ne fait rien. Un tapis déplace
; les semelles posées, écu levé ou non, et ne touche ni sauts ni échelles.
; Fiches, voir campagne.rb. Ressort : x, y au seizième, élan. Tapis :
; hauteur, bords, vitesse, adresse écran des chevrons, groupes moins un.
    include "out/rouages.i"
PorteeRessort equ 10*16
DureeRessort equ 12

; Entrée de salle. Conserve A0.
RouagesDebut
    clr.w DetenteRessort
    move.w Etape,d0
    bne.s .salle
    ; Aucune fiche de ressort ni de tapis dans la crique.
    clr.w RessortV
    clr.w TapisSol
    rts
.salle
    move.l a0,-(sp)
    subq.w #1,d0
    mulu #18,d0
    lea Rouages,a0
    adda.w d0,a0
    lea RessortX,a1
    moveq #8,d0
.copie
    move.w (a0)+,(a1)+
    dbra d0,.copie
    move.l (sp)+,a0
    rts

; Un pas, avant le déplacement de Bram. Détruit D0.
RouagesPas
    tst.w DetenteRessort
    beq.s .tapis
    subq.w #1,DetenteRessort
.tapis
    move.w TapisSol,d0
    beq.s .fin
    cmp.w Sol,d0
    bne.s .fin
    tst.l Echelle
    bne.s .fin
    move.w BramX,d0
    cmp.w TapisG,d0
    blt.s .fin
    cmp.w TapisD,d0
    bgt.s .fin
    add.w TapisV,d0
    move.w d0,BramX
.fin
    rts

; Bram quitte ou touche le sol D0. Z=0 s'il est sur le ressort, et Chute
; reçoit alors son élan. Conserve D0 et A0, détruit D3.
Rebondit
    tst.w RessortV
    beq.s .non
    cmp.w RessortY,d0
    bne.s .non
    move.w BramX,d3
    sub.w RessortX,d3
    add.w #PorteeRessort,d3
    cmp.w #2*PorteeRessort,d3
    bhi.s .non
    move.w RessortV,Chute
    neg.w Chute
    move.w #DureeRessort,DetenteRessort
    move.w #300,Note
    move.w #16,Duree
    moveq #1,d3
    rts
.non
    moveq #0,d3
    rts

; Les chevrons du tapis, sur le fond restauré et sous les acteurs. A6 =
; page. Quatre phases de deux pixels. Détruit D0-D2/D7/A0-A1.
TapisDessine
    tst.w TapisSol
    beq.s .fin
    move.w TempsPlage,d0
    mulu #12,d0
    lsr.w #5,d0
    tst.w TapisV
    bpl.s .sens
    neg.w d0
.sens
    and.w #3,d0
    mulu #6*8,d0
    lea Chevrons,a1
    tst.w TapisV
    bpl.s .motif
    lea 4*6*8(a1),a1
.motif
    adda.w d0,a1
    move.w TapisAdresse,d0
    lea (a6,d0.w),a0
    moveq #5,d7
.ligne
    move.l (a1)+,d0
    move.l (a1)+,d1
    move.w TapisGroupes,d2
    move.l a0,-(sp)
.groupe
    move.l d0,(a0)+
    move.l d1,(a0)+
    dbra d2,.groupe
    move.l (sp)+,a0
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts

; Le ressort détendu par-dessus celui du paysage. Utilise l'empreinte que
; laisse libre l'archer, absent de ces salles.
RessortDessine
    tst.w DetenteRessort
    beq.s .fin
    lea Detendu,a1
    move.w RessortX,d0
    lsr.w #4,d0
    move.w RessortY,d1
    lsr.w #4,d1
    sub.w #20,d1
    bra PetitActeur
.fin
    rts

    section data
Chevrons incbin "out/rouages.bin"
Detendu equ Chevrons+8*6*8
    section bss
RessortX ds.w 1
RessortY ds.w 1
RessortV ds.w 1
TapisSol ds.w 1
TapisG ds.w 1
TapisD ds.w 1
TapisV ds.w 1
TapisAdresse ds.w 1
TapisGroupes ds.w 1
DetenteRessort ds.w 1
    section text
