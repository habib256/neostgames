    section text
    include "../../sdk/asm/common/systeme.i"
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
    move.l #Ecran+255,d0
    clr.b d0
    move.l d0,Dos
    move.l d0,a0
    lea Cadre,a1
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
    move.w #7,Page
    bsr Habille
Boucle
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    btst #0,$fffffc00.w
    beq .auto
    moveq #0,d0
    move.b $fffffc02.w,d0
    cmp.b #1,d0
    beq Fin
    cmp.b #$23,d0
    bne.s .page
    not.b Zones
    moveq #7,d0
    bra.s .choix
.page
    cmp.b #2,d0
    blo .auto
    cmp.b #9,d0
    bhi.s .pause
    subq.w #2,d0
.choix
    cmp.w Page,d0
    beq .image
    move.w d0,Page
    clr.w Attente
    clr.w Pose
    clr.w Marche
    bsr Habille
    bra .image
.pause
    cmp.b #$39,d0
    bne.s .gauche
    not.b Pause
    bra .image
.gauche
    cmp.b #$4b,d0
    bne.s .droite
    st Pause
    add.w #111,Pose
    add.w #31,Marche
    bra.s .pas
.droite
    cmp.b #$4d,d0
    bne.s .auto
    st Pause
    addq.w #1,Pose
    addq.w #1,Marche
.pas
    clr.w Attente
    cmp.w #112,Pose
    blo.s .court
    sub.w #112,Pose
.court
    and.w #31,Marche
    bra .image
.auto
    tst.b Pause
    bne .image
    cmp.w #7,Page
    bne.s .galerie
    lea Rythme,a0
    move.w Pose,d0
    addq.b #1,Attente
    move.b Attente,d1
    cmp.b (a0,d0.w),d1
    blo Boucle
    addq.w #1,Pose
    bra .pas
.galerie
    addq.w #1,Temps
    cmp.w #6,Temps
    blo.s .suite
    clr.w Temps
.suite
    move.w Temps,d0
    btst #0,d0
    bne.s .lent
    addq.w #1,Pose
.lent
    tst.w d0
    beq.s .avance
    cmp.w #3,d0
    bne .pas
.avance
    addq.w #1,Marche
    bra .pas
.image
    cmp.w #7,Page
    beq Duel
    moveq #0,d6
    clr.w Colonne
.panneau
    move.w Page,d0
    mulu #3,d0
    add.w Colonne,d0
    move.w Pose,d1
    cmp.w #1,d0
    beq.s .marche
    cmp.w #16,d0
    bne.s .normal
.marche
    move.w Marche,d1
    btst #4,d1
    beq.s .normal
    ; Seconde moitié du décor : rang 1 vers 21, rang 16 vers 22.
    lsr.w #4,d0
    add.w #21,d0
.normal
    and.w #15,d1
    lsl.w #4,d0
    add.w d1,d0
    mulu #576,d0
    lea Poses,a1
    adda.l d0,a1
    bsr Curseur
    move.l Dos,a0
    adda.w d6,a0
    lea 52*160(a0),a0
    bsr Dessine
    add.w #56,d6
    addq.w #1,Colonne
    cmp.w #3,Colonne
    blo .panneau
    bra Boucle
Duel
    moveq #0,d6
.suivi
    move.w Pose,d1
    and.w #15,d1
    bsr Curseur
    add.w #56,d6
    cmp.w #168,d6
    blo.s .suivi
    move.w Pose,d0
    tst.b Zones
    beq.s .sans
    add.w #112,d0
.sans
    mulu #1152,d0
    lea Combat,a1
    adda.l d0,a1
    move.l Dos,a0
    lea 52*160+32(a0),a0
    bsr Large
    bra Boucle
Curseur
    move.l Dos,a2
    adda.w d6,a2
    mulu #48,d1
    lea Regle,a3
    adda.w d1,a3
    lea 178*160(a2),a2
    moveq #11,d2
.copie
    move.l (a3)+,d0
    move.l d0,160(a2)
    move.l d0,(a2)+
    dbra d2,.copie
    rts
Habille
    move.l Dos,a0
    lea 159*160(a0),a0
    lea Labels,a1
    move.w Page,d0
    mulu #2560,d0
    adda.l d0,a1
    move.w #639,d0
.texte
    move.l (a1)+,(a0)+
    dbra d0,.texte
    move.l Dos,a0
    lea 52*160(a0),a0
    lea Cadre+52*160,a1
    cmp.w #7,Page
    bne.s .fond
    lea Decor,a1
.fond
    move.w #3839,d0
.copie
    move.l (a1)+,(a0)+
    dbra d0,.copie
    rts
; Un indice de 16 bits par bloc. Le décalage se fait sur 32 bits.
Dessine
    lea Blocs,a2
    moveq #47,d7
.ligne
decal set 0
    rept 6
    moveq #0,d0
    move.w (a1)+,d0
    lsl.l #2,d0
    movem.l 0(a2,d0.l),d1-d2
    movem.l d1-d2,decal(a0)
    movem.l d1-d2,160+decal(a0)
decal set decal+8
    endr
    lea 320(a0),a0
    dbra d7,.ligne
    rts
Large
    lea Blocs,a2
    moveq #47,d7
.ligne
decal set 0
    rept 12
    moveq #0,d0
    move.w (a1)+,d0
    lsl.l #2,d0
    movem.l 0(a2,d0.l),d1-d2
    movem.l d1-d2,decal(a0)
    movem.l d1-d2,160+decal(a0)
decal set decal+8
    endr
    lea 320(a0),a0
    dbra d7,.ligne
    rts

Vertical
    clr.b $fffffa1b.w
    move.b #181,$fffffa21.w
    move.b #8,$fffffa1b.w
    rte
Top
    clr.b $fffffa1b.w
    st Pret
    rte
Fin
    move.w #$2700,sr
    clr.b $fffffa1b.w
    clr.b $fffffa07.w
    bsr RendIkbd
    bsr RendSysteme
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
Retour
    rts
    section data
Palette dc.w $000,$101,$112,$223,$345,$567,$210,$421,$632,$753,$776,$710,$121,$241,$452,$673
Cadre incbin "out/cadre.dat"
Regle incbin "out/regle.dat"
Poses incbin "out/poses.dat"
Labels incbin "out/labels.dat"
Decor incbin "out/decor.dat"
Blocs incbin "out/blocs.dat"
Rythme incbin "out/rythme.dat"
Combat incbin "out/duel.dat"
    section bss
Attente ds.w 1
Page ds.w 1
Colonne ds.w 1
Zones ds.w 1
EtatSysteme ds.b 64
Dos ds.l 1
Temps ds.w 1
Pose ds.w 1
Marche ds.w 1
Pause ds.b 1
Pret ds.b 1
Ecran ds.b 32256
    end
