    include "../../sdk/asm/common/pal.i"
    section text
    include "../../sdk/asm/common/systeme.i"
    include "out/ruban.i"
Demarre
    moveq #0,d0
    NgEntreePAL Retour
    NgAligneEcran Ecran,Dos
    move.l d0,a0
    lea Base,a1
    move.w #7999,d1
.fond
    move.l (a1)+,(a0)+
    dbra d1,.fond
    NgAfficheEcran
    NgPalette Palette
    NgInstalleRaster Top,Vertical
Boucle
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    bsr Defile
    tst.w Delta
    bne Avance
    btst #0,$fffffc00.w
    beq.s Boucle
    moveq #0,d0
    move.b $fffffc02.w,d0
    cmp.b #1,d0
    beq Quit
    cmp.b #$1e,d0
    bne.s .normal
    moveq #5,d0
    bra Fin
.normal
    cmp.b #$48,d0
    beq.s Haut
    cmp.b #$50,d0
    beq.s Bas
    cmp.b #$1c,d0
    beq.s Lance
    cmp.b #$39,d0
    beq.s Lance
    subq.w #1,d0
    cmp.w #4,d0
    bhi.s Boucle
    bra Fin
Lance
    move.w Choix,d0
    addq.w #1,d0
    bra Fin
Haut
    move.w #-3,Delta
    subq.w #1,Choix
    bpl.s Avance
    move.w #3,Choix
    bra.s Avance
Bas
    move.w #3,Delta
    addq.w #1,Choix
    cmp.w #4,Choix
    blo.s Avance
    clr.w Choix
Avance
    move.w Ligne,d0
    add.w Delta,d0
    bpl.s .positif
    add.w #168,d0
.positif
    cmp.w #168,d0
    blo.s .ok
    clr.w d0
.ok
    move.w d0,Ligne
    move.w Choix,d1
    mulu #42,d1
    cmp.w d1,d0
    bne.s .tour
    clr.w Delta
.tour
    bra Boucle
Defile
    move.l Dos,a0
    lea 44*160+8(a0),a0
    lea Cartes,a1
    move.w Ligne,d0
    mulu #144,d0
    adda.l d0,a1
    moveq #125,d7
.ligne
i set 0
    rept 4
    movem.l (a1)+,d0-d6/a2-a3
    movem.l d0-d6/a2-a3,i(a0)
i set i+36
    endr
    lea 160(a0),a0
    dbra d7,.ligne
    lea Ruban,a1
    move.w Phase,d0
    move.w d0,d1
    and.w #15,d1
    mulu #Pas*7,d1
    adda.l d1,a1
    and.w #$fff0,d0
    lsr.w #1,d0
    adda.w d0,a1
    move.l Dos,a0
    lea 187*160(a0),a0
    moveq #6,d7
.texte
    rept 40
    move.l (a1)+,(a0)+
    endr
    lea Pas-160(a1),a1
    dbra d7,.texte
    addq.w #1,Phase
    cmp.w #Periode,Phase
    blo.s .fin
    clr.w Phase
.fin
    rts
Vertical
    NgArmeRaster 172
    move.w #$077,$ffff825e.w
    btst #4,Phase+1
    beq.s .fin
    move.w #$777,$ffff825e.w
.fin
    rte
Top
    NgSignaleRaster Pret
Quit
    moveq #0,d0
Fin
    move.w #$2700,sr
    move.w d0,Choix
    NgStopRaster
    NgSortiePAL
    moveq #0,d0
    move.w Choix,d0
Retour
    rts
    section data
Palette dc.w $001,$112,$223,$335,$457,$567,$777,$027,$057,$077,$605,$735,$620,$753,$775,$057
Base incbin "out/accueil.bin"
Cartes equ Base+32000
Ruban equ Cartes+336*144
    section bss
EtatSysteme ds.b 64
Dos ds.l 1
Phase ds.w 1
Ligne ds.w 1
Delta ds.w 1
Choix ds.w 1
Pret ds.w 1
Ecran ds.b 32256
    end
