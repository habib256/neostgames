    include "../../sdk/asm/common/pal.i"
    include "../../sdk/asm/common/ym.i"
    section text
    include "../../sdk/asm/common/systeme.i"
    include "scrolling/tour.i"
Demarre
    NgEntreePAL Retour,Prepare
    NgSauveMix Ancien,Ports
    NgAligneEcran Ecrans,Dos
    NgAfficheEcran
    ; Le timer déclenche le chantier après le dernier pixel du lointain.
    NgInstalleRaster Balise,Vertical
Boucle
    tst.b Quitte
    bne Fin
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    move.l Temps,d6
    ; Effacer les flocons dans l’ordre inverse, y compris les superpositions.
    move.l Dos,a0
    lea Sauve+1040,a1
    moveq #103,d7
.efface
    move.l -(a1),d2
    move.l -(a1),d1
    move.w -(a1),d0
    move.l d1,0(a0,d0.w)
    move.l d2,4(a0,d0.w)
    dbra d7,.efface
    move.w d6,d0
    and.w #3,d0
    bne.s .direct
    lea Fond,a0
.direct
    lea Sauve,a1
    lea Flocons,a2
    move.w d6,d0
    and.w #255,d0
    mulu #416,d0
    adda.l d0,a2
    moveq #103,d7
.neige
    move.w (a2)+,d0
    move.w d0,(a1)+
    lea 0(a0,d0.w),a3
    move.l (a3),(a1)+
    move.l 4(a3),(a1)+
    move.w (a2)+,d1
    swap d1
    move.w -2(a2),d1
    or.l d1,(a3)+
    or.l d1,(a3)
    dbra d7,.neige
    move.w d6,d0
    and.w #3,d0
    add.w d0,d0
    lea Etapes(pc),a1
    move.w 0(a1,d0.w),d0
    jsr 0(a1,d0.w)
    move.w d6,d0
    bsr Sol
    bra Boucle
Etapes
    dc.w Presente-Etapes,Ciel-Etapes,Vallee-Etapes,Foret-Etapes
Balise
    NgSignaleRaster Pret

Presente
    lea Fond,a2
    move.l Dos,a0
    moveq #123,d7
    bra NgBloc
Ciel
    bsr Hameau
    lea Fond,a0
    lea Cimes,a1
    moveq #55,d7
    bra Paysage
Vallee
    lea Fond+56*160,a0
    lea Pentes,a1
    moveq #67,d7
    bsr Paysage
    lea Fond+60*160,a0
    lea Pylone,a1
    move.l d6,d0
    lsr.l #3,d0
    neg.w d0
    add.w #196,d0
    moveq #3,d1
    moveq #64,d2
    bsr Silhouette
    lea Fond+64*160,a0
    lea Cabine,a1
    move.l d6,d0
    lsr.l #2,d0
    add.w #15,d0
    moveq #3,d1
    moveq #28,d2
    bsr Silhouette
    lea Fond+64*160,a0
    lea Cabine,a1
    move.l d6,d0
    lsr.l #2,d0
    add.w #271,d0
    moveq #3,d1
    moveq #28,d2
    bsr Silhouette
    moveq #66,d0
    bra Bosquet
Paysage
    move.l d6,d0
    divu #12,d0
    and.l #$ffff,d0
    divu #320,d0
    swap d0
    bra NgBande
Foret
    bsr Hameau
    move.w #322,d0
Bosquet
    lea Fond+66*160,a0
    lea Sapins,a1
    move.l d6,d3
    lsr.l #2,d3
    sub.w d3,d0
    moveq #8,d1
    moveq #58,d2
    bra Silhouette
Hameau
    move.l d6,d0
    lsr.l #1,d0
    bsr Village
    lea Flocons+106496,a2
    move.l Dos,a0
    move.w d6,d0
    lsr.w #1,d0
    and.w #127,d0
    mulu #176,d0
    adda.w d0,a2
    moveq #43,d7
.flots
    move.w (a2)+,d0
    move.w (a2)+,d1
    swap d1
    move.w -2(a2),d1
    or.l d1,0(a0,d0.w)
    or.l d1,4(a0,d0.w)
    dbra d7,.flots
    rts
    include "out/alpages.i"

NG_PANO_320 equ 1
    include "../../sdk/asm/common/bande.i"
Prepare
    lea Sources,a3
    lea Cimes,a4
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
Hauteurs dc.w 55,67,-1
    include "../../sdk/asm/common/cylindre.i"

NG_SPRITE_GAUCHE equ 192
NG_SPRITE_SAUT_VIDE equ 1
    include "../../sdk/asm/common/silhouette.i"

Vertical
    movem.l d0-d7/a0-a2,-(sp)
    NgArmeRaster 132
    NgPalette Palette
    move.w Mesure,d0
    mulu #11,d0
    lea Musique,a0
    adda.w d0,a0
    NgYm11 Ports
    addq.w #1,Mesure
    cmp.w #2048,Mesure
    blo.s .temps
    clr.w Mesure
.temps
    addq.l #1,Temps
    cmp.l #30720,Temps
    blo.s .lit
    clr.l Temps
.lit
    bsr Commande
    beq.s .fin
    st Quitte
.fin
    movem.l (sp)+,d0-d7/a0-a2
    rte
Fin
    move.w #$2700,sr
    NgStopRaster
    NgRendMix Ancien
    NgSortiePAL
Retour
    move.w Duree,d0
    rts
    section data
Palette dc.w $001,$112,$123,$235,$346,$457,$567,$677,$435,$646,$756,$764,$521,$742,$776,$777
Musique incbin "out/givre.ym"
ImageVillage incbin "out/gVillage.bin"
ImageSol incbin "out/gSol.bin"
Pylone incbin "out/gPylone.bin"
Cabine incbin "out/gCabine.bin"
Sapins incbin "out/gSapins.bin"
Flocons incbin "out/flocons.bin"
Sources incbin "out/cretes.bin"

    section bss
EtatSysteme ds.b 64
Dos ds.l 1
Temps ds.l 1
Mesure ds.w 1
Ports ds.b 1
Ancien ds.b 1
Quitte ds.b 1
Pret ds.b 1
Ecrans ds.b 32256
Sauve ds.b 1040
Fond ds.b 124*160
Cimes ds.b 192*16*56
Pentes ds.b 192*16*68
    end
