    section text
    include "../../sdk/asm/common/systeme.i"
    include "../../sdk/asm/common/silhouette.i"
Demarre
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
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,d0
    move.b d0,Mix
    ori.b #$38,d0
    and.b #$f9,d0
    move.b d0,$ffff8802.w
    bsr YmMuet
    move.l #Pixels+255,d0
    clr.b d0
    move.l d0,Dos
    move.l d0,a0
    add.l #32000,d0
    move.l d0,Face
    moveq #1,d2
.page
    lea Fond,a1
    move.w #7999,d1
.copie
    move.l (a1)+,(a0)+
    dbra d1,.copie
    dbra d2,.page
    movem.l Palette,d0-d7
    movem.l d0-d7,$ffff8240.w
    move.l #Vbl,$70.w
    move.l $118.w,Vecteur
    move.b $fffffa15.w,Masque
    move.l #Reception,$118.w
    bset #6,$fffffa15.w
    bset #6,$fffffa09.w
    move.w #$2300,sr
    moveq #$14,d0
    bsr EnvoieIkbd
    moveq #$16,d0
    bsr EnvoieIkbd
    bsr Initialise
Boucle
    tst.b Touches+1
    bne Fin
    addq.w #1,Temps
    bsr Joue
    bsr Dessine
    ; Présenter seulement en retour de trame, après rendu complet.
    move.w #$2700,sr
    clr.b Synchro
    stop #$2300
    tst.b Synchro
    beq.s .attend
    bra.s .montre
.attend
    stop #$2300
    tst.b Synchro
    beq.s .attend
.montre
    clr.b Synchro
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    lsr.l #8,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    eori.w #8,Page
    bra Boucle
Vbl
    st Synchro
    rte

Fin
    move.w #$2700,sr
    clr.b $fffffa07.w
    move.l Vecteur,$118.w
    move.b Masque,$fffffa15.w
    bsr YmMuet
    move.b #7,$ffff8800.w
    move.b Mix,$ffff8802.w
    bsr RendIkbd
    bsr RendSysteme
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
Retour
    rts

Reception
    movem.l d0/a0,-(sp)
.lit
    btst #0,$fffffc00.w
    beq.s .fin
    moveq #0,d0
    move.b $fffffc02.w,d0
    tst.b Paquet
    beq.s .entete
    cmp.b #$fd,Paquet
    bne.s .etat
    move.b #$ff,Paquet
    bra.s .lit
.etat
    cmp.b #$ff,Paquet
    bne.s .ignore
    move.b d0,Manche
.ignore
    clr.b Paquet
    bra.s .lit
.entete
    cmp.b #$fd,d0
    blo.s .touche
    move.b d0,Paquet
    bra.s .lit
.touche
    lea Touches,a0
    bclr #7,d0
    seq (a0,d0.w)
    bra.s .lit
.fin
    bclr #6,$fffffa11.w
    movem.l (sp)+,d0/a0
    rte

Initialise
    move.w #48,X
    move.w #92,Y
    move.w #3,Vie
    clr.w Score
    clr.w Repit
    lea Debut,a0
    lea Objets,a1
    moveq #8,d0
.copie
    move.w (a0)+,(a1)+
    dbra d0,.copie
    rts
Debut dc.w 150,96,0,238,56,1,306,134,0

Joue
    tst.b Volume
    beq.s .entree
    subq.b #1,Volume
    move.b #8,$ffff8800.w
    move.b Volume,$ffff8802.w
.entree
    move.b Manche,d6
    move.b d6,d0
    and.b #$80,d0
    or.b Touches+$39,d0
    move.b Feu,d1
    move.b d0,Feu
    cmp.w #1,Etat
    beq.s .vol
    tst.b d0
    beq.s .retour
    tst.b d1
    bne.s .retour
    move.w #1,Etat
    bra Initialise
.retour
    rts
.vol
    tst.w Repit
    beq.s .mouvement
    subq.w #1,Repit
.mouvement
    btst #0,d6
    bne.s .haut
    tst.b Touches+$48
    beq.s .bas
.haut
    cmp.w #26,Y
    bls.s .bas
    subq.w #3,Y
.bas
    btst #1,d6
    bne.s .descend
    tst.b Touches+$50
    beq.s .gauche
.descend
    cmp.w #154,Y
    bhs.s .gauche
    addq.w #3,Y
.gauche
    btst #2,d6
    bne.s .recule
    tst.b Touches+$4b
    beq.s .droite
.recule
    cmp.w #12,X
    bls.s .droite
    subq.w #3,X
.droite
    btst #3,d6
    bne.s .avance
    tst.b Touches+$4d
    beq.s .objets
.avance
    cmp.w #220,X
    bhs.s .objets
    addq.w #3,X
.objets
    lea Objets,a5
    moveq #2,d7
.suite
    move.w Score,d0
    lsr.w #3,d0
    cmp.w #3,d0
    bls.s .vitesse
    moveq #3,d0
.vitesse
    addq.w #2,d0
    add.w 4(a5),d0
    sub.w d0,(a5)
    cmp.w #-15,(a5)
    blt.s .nouveau
    move.w (a5),d0
    sub.w X,d0
    addq.w #7,d0
    cmp.w #30,d0
    bhi .autre
    move.w 2(a5),d0
    sub.w Y,d0
    addq.w #8,d0
    cmp.w #24,d0
    bhi .autre
    tst.w 4(a5)
    beq.s .gain
    tst.w Repit
    bne .autre
    move.w #40,Repit
    move.w #650,d0
    bsr Son
    subq.w #1,Vie
    bne.s .nouveau
    move.w #2,Etat
    rts
.gain
    moveq #94,d0
    bsr Son
    cmp.w #9999,Score
    bhs.s .nouveau
    addq.w #1,Score
.nouveau
    move.w #319,(a5)
    move.w Graine,d0
    mulu #25173,d0
    add.w #13849,d0
    move.w d0,Graine
    move.w d0,d1
    lsr.w #8,d1
    and.w #127,d1
    add.w #31,d1
    move.w d1,2(a5)
    and.w #1,d0
    move.w d0,4(a5)
.autre
    lea 6(a5),a5
    dbra d7,.suite
    rts
Son
    move.b #0,$ffff8800.w
    move.b d0,$ffff8802.w
    lsr.w #8,d0
    move.b #1,$ffff8800.w
    move.b d0,$ffff8802.w
    move.b #14,Volume
    rts

; Restauration des quatre empreintes sur le seul écran de travail.
Dessine
    lea Traces,a6
    adda.w Page,a6
    moveq #3,d6
.efface
    move.w (a6)+,d0
    beq.s .autre
    move.l Dos,a0
    adda.w d0,a0
    lea Fond,a1
    adda.w d0,a1
    moveq #23,d7
.ligne
    movem.l (a1),d0-d5
    movem.l d0-d5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.ligne
.autre
    dbra d6,.efface
    subq.l #8,a6
    lea Objets,a5
    moveq #2,d6
.objet
    move.w (a5),d0
    move.w 2(a5),d2
    bsr Empreinte
    lea Obus,a1
    tst.w 4(a5)
    beq.s .glace
    lea 5120(a1),a1
.glace
    moveq #2,d1
    moveq #16,d2
    bsr Silhouette
    lea 6(a5),a5
    dbra d6,.objet
    clr.w (a6)
    btst #1,Repit+1
    bne.s .bande
    move.w X,d0
    move.w Y,d2
    bsr Empreinte
    move.w Temps,d3
    lsr.w #2,d3
    and.w #3,d3
    mulu #11520,d3
    lea Dragon,a1
    adda.l d3,a1
    moveq #3,d1
    moveq #24,d2
    bsr Silhouette
.bande
    move.l Dos,a0
    lea 184*160(a0),a0
    lea Fond+32000,a1
    move.w Etat,d0
    mulu #2560,d0
    adda.w d0,a1
    move.w #639,d0
.copie
    move.l (a1)+,(a0)+
    dbra d0,.copie
    move.l Dos,a0
    lea 4*160+144(a0),a0
    move.w Score,d6
    moveq #3,d7
.chiffre
    and.l #65535,d6
    divu #10,d6
    swap d6
    move.w d6,d0
    bsr Tuile
    swap d6
    subq.l #8,a0
    dbra d7,.chiffre
    move.l Dos,a0
    lea 4*160+64(a0),a0
    moveq #0,d7
.vie
    moveq #10,d0
    cmp.w Vie,d7
    bhs.s .vide
    addq.w #1,d0
.vide
    bsr Tuile
    addq.l #8,a0
    addq.w #1,d7
    cmp.w #3,d7
    blo.s .vie
    rts
Tuile
    lea Fond+39680,a1
    mulu #96,d0
    adda.w d0,a1
    move.l a0,a2
    moveq #11,d0
.ligne
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)
    lea 156(a2),a2
    dbra d0,.ligne
    rts
Empreinte
    mulu #160,d2
    move.l Dos,a0
    adda.w d2,a0
    move.w d0,d1
    bpl.s .borne
    moveq #0,d1
.borne
    cmp.w #272,d1
    bls.s .ok
    move.w #272,d1
.ok
    lsr.w #4,d1
    lsl.w #3,d1
    add.w d1,d2
    move.w d2,(a6)+
    rts
    section data
Palette dc.w $001,$112,$123,$234,$345,$456,$036,$067,$377,$301,$601,$623,$742,$764,$775,$777
Fond incbin "out/tiles"
Dragon incbin "out/wings"
Obus incbin "out/drops"
Graine dc.w $3721
    section bss
EtatSysteme ds.b 64
Vecteur ds.l 1
Page ds.w 1
Temps ds.w 1
Traces ds.w 8
Dos ds.l 1
Face ds.l 1
Etat ds.w 1
Repit ds.w 1
X ds.w 1
Y ds.w 1
Score ds.w 1
Vie ds.w 1
Objets ds.w 9
Touches ds.b 128
Paquet ds.b 1
Masque ds.b 1
Synchro ds.b 1
Manche ds.b 1
Feu ds.b 1
Mix ds.b 1
Volume ds.b 1
Pixels ds.b 64256
    end
