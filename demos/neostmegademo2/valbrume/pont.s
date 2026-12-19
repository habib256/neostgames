    include "../../sdk/asm/common/pal.i"
    include "../../sdk/asm/common/ym.i"
    section text
    include "../../sdk/asm/common/systeme.i"
    include "scrolling/tour.i"
Demarre
    NgEntreePAL Retour,Prepare
    NgSauveMix Ancien,Ports
    NgAligneEcran Ecrans,Dos
    move.l d0,a0
    lea Ciel,a2
    moveq #6,d7
    bsr NgBloc
    move.l Dos,d0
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
    bsr Berge
    bra Boucle
Etapes
    dc.w Affiche-Etapes,Pays-Etapes,Brume-Etapes,Chateau-Etapes
Balise
    NgSignaleRaster Pret

; Les 100 lignes du fond se construisent en trois temps à l’abri du
; balayage. Publication d’un seul tenant au quatrième, sans déchirure.
Affiche
    lea Lointain+7*160,a2
    move.l Dos,a0
    lea 7*160(a0),a0
    moveq #76,d7
    bsr NgBloc
    bra Bourg
    include "valbrume/plans.i"

Vertical
    movem.l d0-d7/a0-a2,-(sp)
    NgArmeRaster 152
    NgPalette Palette
    move.w Temps+2,d0
    lsr.w #1,d0
    and.w #14,d0
    lea Flamme(pc),a1
    move.w 0(a1,d0.w),$ffff825e.w
    move.w Mesure,d0
    mulu #11,d0
    lea Musique,a0
    adda.w d0,a0
    NgYm11 Ports
    addq.w #1,Mesure
    cmp.w #2304,Mesure
    blo.s .temps
    clr.w Mesure
.temps
    addq.l #1,Temps
    cmp.l #73728,Temps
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
Flamme dc.w $712,$722,$731,$742,$721,$732,$722,$712
    section data
    include "out/valbrume.i"
Arches incbin "out/arches.bin"
Toits incbin "out/toits.bin"
Musique incbin "out/ballade.ym"
Ciel incbin "out/valbrume.dat"
Sources equ Ciel+52*160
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
Lointain ds.b 16640
Cretes ds.b 288*16*28
Bois ds.b 288*16*20
Maisons ds.b 288*16*20
Roseaux ds.b 288*16*13
Muret ds.b 288*16*17
    end
