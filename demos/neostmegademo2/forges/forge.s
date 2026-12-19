    include "../../sdk/asm/common/pal.i"
    include "../../sdk/asm/common/ym.i"
    include "out/colosse.i"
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
    move.l d6,d0
    and.w #3,d0
    add.w d0,d0
    lea Etapes(pc),a1
    move.w 0(a1,d0.w),d0
    jsr 0(a1,d0.w)
    bra Boucle
Etapes
    dc.w Presente-Etapes,Fourneaux-Etapes,Mecanisme-Etapes,Gardien-Etapes
Balise
    NgSignaleRaster Pret

; Composer la cité à part, puis publier les roues et les piliers ensemble.
Presente
    bsr Parvis
    moveq #99,d7
    lea Fond,a2
    move.l Dos,a0
    bsr NgBloc
    bra Convoi
Fourneaux
    bsr Parvis
    bsr Frappe
    lea Fond,a0
    lea Cavite,a1
    move.l d6,d0
    divu #12,d0
    and.l #$ffff,d0
    divu #320,d0
    swap d0
    moveq #99,d7
    bra NgBande
Mecanisme
    bsr Parvis
    bsr Convoi
    lea Fond,a0
    lea Masque,a1
    move.l d6,d0
    lsr.l #2,d0
    neg.w d0
    add.w #213,d0
    moveq #3,d1
    moveq #100,d2
    bsr Silhouette
    move.w #112,d0
    bra Rouage
Gardien
    bsr Parvis
    bsr Frappe
    lea Fond,a0
    lea Colosse,a1
    move.l d6,d0
    lsr.l #2,d0
    neg.w d0
    add.w #268,d0
    moveq #Groupes,d1
    moveq #100,d2
    bra Silhouette

Frappe
    move.l d6,d0
    lsr.l #1,d0
    bra Atelier
Rouage
    lea Fond,a0
    lea Roue,a1
    move.l d6,d3
    lsr.l #2,d3
    sub.w d3,d0
    moveq #6,d1
    moveq #100,d2
    bra Silhouette
Convoi
    move.l d6,d0
    lsr.l #2,d0
    bsr Rail
    move.l Dos,a0
    lea 148*160(a0),a0
    lea Wagon,a1
    move.l d6,d0
    lsr.l #1,d0
    add.w #42,d0
    moveq #4,d1
    moveq #24,d2
    bra Silhouette
; Traiter le sol à la même échéance, même quand le colosse occupe tout le fond.
Parvis
    move.w d6,d0
    bra Sol
    include "out/galeries.i"

NG_PANO_320 equ 1
    include "../../sdk/asm/common/bande.i"
Prepare
    lea Sources,a3
    lea Cavite,a4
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
Hauteurs dc.w 99,-1
    include "../../sdk/asm/common/cylindre.i"

NG_SPRITE_GAUCHE equ 192
NG_SPRITE_SAUT_VIDE equ 1
    include "../../sdk/asm/common/silhouette.i"

Vertical
    movem.l d0-d7/a0-a2,-(sp)
    NgArmeRaster 178
    NgPalette Palette
    move.w Temps+2,d0
    lsr.w #1,d0
    neg.w d0
    and.w #6,d0
    lea Coulee(pc),a1
    move.l 0(a1,d0.w),$ffff8258.w
    move.l 4(a1,d0.w),$ffff825c.w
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
Coulee dc.w $730,$752,$764,$741,$730,$752,$764
    section data
Palette dc.w $000,$101,$112,$223,$345,$567,$210,$421,$632,$753,$776,$710,$730,$752,$764,$741
Musique incbin "out/frappe.ym"
ImageAtelier incbin "out/fAtelier.bin"
ImageRail incbin "out/fRail.bin"
ImageSol incbin "out/fSol.bin"
Roue incbin "out/roue.bin"
Masque incbin "out/gardien.bin"
Wagon incbin "out/wagon.bin"
Colosse incbin "out/colosse.bin"
Sources incbin "out/grotte.bin"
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
Fond ds.b 16000
Cavite ds.b 192*16*100
    end
