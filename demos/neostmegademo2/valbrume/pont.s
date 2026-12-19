    section text
    include "../../sdk/asm/common/systeme.i"
Demarre
    btst #1,$ffff8260.w
    bne Retour
    movem.l d2-d7/a2-a6,-(sp)
    bsr Prepare
    move.w sr,-(sp)
    move.w #$2700,sr
    bsr SauveSysteme
    bsr CoupeIkbd
    clr.b $fffffa07.w
    clr.b $fffffa09.w
    clr.b $fffffa1b.w
    clr.b $ffff8260.w
    move.b #2,$ffff820a.w
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,d0
    move.b d0,Ancien
    and.b #$c0,d0
    move.b d0,Ports
    move.l #Ecrans+255,d0
    clr.b d0
    move.l d0,Dos
    move.l d0,a0
    lea Ciel,a2
    moveq #6,d7
    bsr Bloc
    move.l Dos,d0
    lsr.l #8,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    ; Le timer déclenche le chantier après le dernier pixel du lointain.
    bclr #3,$fffffa17.w
    bset #0,$fffffa13.w
    bset #0,$fffffa07.w
    move.l #Balise,$120.w
    move.l #Vertical,$70.w
    move.w #$2300,sr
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
    clr.b $fffffa1b.w
    st Pret
    rte

; Les 100 lignes du fond se construisent en trois temps à l’abri du
; balayage. Publication d’un seul tenant au quatrième, sans déchirure.
Affiche
    lea Lointain+7*160,a2
    move.l Dos,a0
    lea 7*160(a0),a0
    moveq #76,d7
    bsr Bloc
    bra Bourg
    include "valbrume/plans.i"

Vertical
    movem.l d0-d7/a0-a2,-(sp)
    clr.b $fffffa1b.w
    move.b #152,$fffffa21.w
    move.b #8,$fffffa1b.w
    movem.l Palette,d0-d7
    movem.l d0-d7,$ffff8240.w
    move.w Temps+2,d0
    lsr.w #1,d0
    and.w #14,d0
    lea Flamme(pc),a1
    move.w 0(a1,d0.w),$ffff825e.w
    move.w Mesure,d0
    mulu #11,d0
    lea Musique,a0
    adda.w d0,a0
    lea $ffff8800.w,a1
r set 0
    rept 11
    move.b #r,(a1)
    move.b (a0)+,d0
    ifeq r-7
    or.b Ports,d0
    endc
    move.b d0,2(a1)
r set r+1
    endr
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
    bsr LitClavier
    beq.s .fin
    st Quitte
.fin
    movem.l (sp)+,d0-d7/a0-a2
    rte
Fin
    move.w #$2700,sr
    clr.b $fffffa1b.w
    clr.b $fffffa07.w
    bsr YmMuet
    move.b #7,$ffff8800.w
    move.b Ancien,$ffff8802.w
    bsr RendIkbd
    bsr RendSysteme
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
Retour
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
