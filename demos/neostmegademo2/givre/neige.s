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
    clr.b $fffffa1b.w
    st Pret
    rte

Presente
    lea Fond,a2
    move.l Dos,a0
    moveq #123,d7
    bra Bloc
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
    bra Bande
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

Bande
    move.w d0,d2
    and.w #15,d2
    move.w d7,d1
    addq.w #1,d1
    mulu #192,d1
    mulu d1,d2
    bsr Fenetre
    bra Copie

; Copies sans bouclage pour la publication du fond.
Bloc
i set 0
    rept 4
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,i(a0)
i set i+40
    endr
    lea 160(a0),a0
    dbra d7,Bloc
    rts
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
    bsr Cylindre
    bra.s .bande
.fin
    rts
Hauteurs dc.w 55,67,-1
Cylindre
    move.l a4,a2
    move.w d3,d5
.brut
    move.l a4,a0
    moveq #39,d6
.source
    move.l (a3)+,(a4)+
    dbra d6,.source
    bsr Raccord
    dbra d5,.brut
    ; Pour chaque plan, le mot suivant fournit les pixels entrants.

.phase
    move.w d3,d5
.ligne
    move.l a4,a0
    moveq #79,d6
.mot
    move.w (a2),d0
    swap d0
    move.w 0(a2,d2.w),d0
    lsl.l d1,d0
    swap d0
    move.w d0,(a4)+
    addq.l #2,a2
    dbra d6,.mot
    bsr Raccord
    adda.w d6,a2
    dbra d5,.ligne
    subq.w #1,d4
    bne.s .phase
    rts
Raccord
    ; d6 rend le nombre d’octets supplémentaires à sauter à la lecture.
    moveq #32,d6
    move.w d6,d0
    lsr.w #2,d0
    subq.w #1,d0
.double
    move.l (a0)+,(a4)+
    dbra d0,.double
    rts

Fenetre
    and.w #496,d0
    lsr.w #1,d0
    lea 0(a1,d0.w),a2
    adda.l d2,a2
    rts
; Un transfert MOVEM couvre cinq groupes. Quatre copies en bout de ligne
; suffisent donc pour le dernier transfert commençant au groupe 19.
; Choisir une seule fois par bande le transfert après lequel reboucler.
Tranche macro
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,\1(a0)
    endm
Copie
    cmp.w #5*8,d0
    blo.s .direct
    cmp.w #10*8,d0
    blo .apres3
    cmp.w #15*8,d0
    blo .apres2
.apres1
    Tranche 0
    lea -160(a2),a2
    Tranche 40
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 192(a2),a2
    dbra d7,.apres1
    rts
.direct
    Tranche 0
    Tranche 40
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 32(a2),a2
    dbra d7,.direct
    rts
.apres2
    Tranche 0
    Tranche 40
    lea -160(a2),a2
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 192(a2),a2
    dbra d7,.apres2
    rts
.apres3
    Tranche 0
    Tranche 40
    Tranche 80
    lea -160(a2),a2
    Tranche 120
    lea 160(a0),a0
    lea 192(a2),a2
    dbra d7,.apres3
    rts

Silhouette
    and.w #511,d0
    cmp.w #320,d0
    blo.s .visible
    sub.w #512,d0
    cmp.w #-192,d0
    blt .retour
.visible
    move.w d0,d3
    and.w #15,d3
    mulu d1,d3
    mulu d2,d3
    mulu #10,d3
    adda.l d3,a1
    asr.w #4,d0
    move.w d1,d4
    tst.w d0
    bpl.s .droite
    add.w d0,d4
    ble .retour
    neg.w d0
    mulu #10,d0
    adda.w d0,a1
    bra.s .copie
.droite
    moveq #20,d3
    sub.w d0,d3
    cmp.w d3,d4
    ble.s .place
    move.w d3,d4
.place
    lsl.w #3,d0
    adda.w d0,a0
.copie
    sub.w d4,d1
    mulu #10,d1
    moveq #20,d3
    sub.w d4,d3
    lsl.w #3,d3
    subq.w #1,d4
    subq.w #1,d2
.ligne
    move.w d4,d5
.groupe
    move.w (a1)+,d0
    beq.s .plein
    cmp.w #-1,d0
    bne.s .partiel
    addq.l #8,a0
    addq.l #8,a1
    dbra d5,.groupe
    bra.s .finLigne
.partiel
    swap d0

    move.w -2(a1),d0
    rept 2
    move.l (a0),d7
    and.l d0,d7
    or.l (a1)+,d7
    move.l d7,(a0)+
    endr
    dbra d5,.groupe
    bra.s .finLigne
.plein
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    dbra d5,.groupe
.finLigne

    adda.w d1,a1
    adda.w d3,a0
    dbra d2,.ligne
.retour
    rts

Vertical
    movem.l d0-d7/a0-a2,-(sp)
    clr.b $fffffa1b.w
    move.b #132,$fffffa21.w
    move.b #8,$fffffa1b.w
    movem.l Palette,d0-d7
    movem.l d0-d7,$ffff8240.w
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
    cmp.w #2048,Mesure
    blo.s .temps
    clr.w Mesure
.temps
    addq.l #1,Temps
    cmp.l #30720,Temps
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
