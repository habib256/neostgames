    section text
    include "../../sdk/asm/common/systeme.i"
    include "out/ruban.i"
Demarre
    moveq #0,d0
    btst #1,$ffff8260.w
    bne Retour
    movem.l d2-d7/a2-a6,-(sp)
    move.w sr,-(sp)
    move.w #$2700,sr
    bsr SauveSysteme
    bsr CoupeIkbd
    clr.b $fffffa07.w
    clr.b $fffffa09.w
    clr.b $fffffa1b.w
    clr.b $ffff8260.w
    move.b #2,$ffff820a.w
    move.l #Ecran+255,d0
    clr.b d0
    move.l d0,Dos
    move.l d0,a0
    lea Base,a1
    move.w #7999,d1
.fond
    move.l (a1)+,(a0)+
    dbra d1,.fond
    lsr.l #8,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    movem.l Palette,d0-d7
    movem.l d0-d7,$ffff8240.w
    bclr #3,$fffffa17.w
    bset #0,$fffffa13.w
    bset #0,$fffffa07.w
    move.l #Top,$120.w
    move.l #Vertical,$70.w
    move.w #$2300,sr
Boucle
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    bsr Defile
    tst.w Delta
    bne.s Avance
    btst #0,$fffffc00.w
    beq.s Boucle
    moveq #0,d0
    move.b $fffffc02.w,d0
    cmp.b #1,d0
    beq Quit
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
    clr.b $fffffa1b.w
    move.b #172,$fffffa21.w
    move.b #8,$fffffa1b.w
    move.w #$077,$ffff825e.w
    btst #4,Phase+1
    beq.s .fin
    move.w #$777,$ffff825e.w
.fin
    rte
Top
    clr.b $fffffa1b.w
    st Pret
    rte
Quit
    moveq #0,d0
Fin
    move.w #$2700,sr
    move.w d0,Choix
    clr.b $fffffa1b.w
    clr.b $fffffa07.w
    bsr RendIkbd
    bsr RendSysteme
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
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
