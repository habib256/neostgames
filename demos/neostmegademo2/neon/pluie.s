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
    ; Dessiner après le passage du faisceau sur les enseignes.
    clr.b $fffffa1b.w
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
    move.w Orbite,d6
    btst #0,d6
    bne Bas
    ; Trames paires. Ciel et horizon d'un pixel à la fois.
    move.l Dos,a0
    lea Ville,a1
    moveq #0,d0
    move.w d6,d0
    divu #12,d0
    swap d0
    cmp.w #2,d0
    bne.s .toits
    swap d0
    move.w d0,d2
    and.w #15,d2
    mulu #288*16,d2
    moveq #15,d7
    bsr Fenetre
    bsr Copie
.toits
    move.l Dos,a0
    lea 16*160(a0),a0
    lea Horizon,a1
    move.w d6,d0
    lsr.w #2,d0
    move.w d0,d2
    and.w #15,d2
    mulu #288*70,d2
    moveq #69,d7
    ; Une entrée de hauteur 16 désigne le dirigeable dans le ciel haut.
    ; L’ancienne position doit aussi être effacée à la sortie du champ.
    moveq #0,d1
    move.w d6,d1
    divu #1536,d1
    swap d1
    lsl.w #3,d1
    lea Vols,a3
    adda.w d1,a3
    move.l a3,-(sp)
    cmp.b #16,7(a3)
    beq.s .complet
    btst #1,d6
    beq.s .complet
    ; Entre deux pas des tours lointaines, ne restaurer que la zone des silhouettes.
    lea 22*160(a0),a0
    lea 22*288(a1),a1
    moveq #47,d7
.complet
    bsr Fenetre
    bsr Copie
    ; La coque doit être tracée avant le retour du faisceau en haut.
    move.l (sp),a3
    cmp.b #16,7(a3)
    bne.s .tours
    bsr Trafic
.tours
    move.w d6,d0
    lsr.w #1,d0
    neg.w d0
    move.w d0,-(sp)
    add.w #80,d0
    lea Tours,a1
    bsr Tour
    move.w (sp)+,d0
    add.w #336,d0
    lea Tours+48*30*8,a1
    move.l Dos,a0
    lea 56*160(a0),a0
    moveq #3,d1
    moveq #30,d2
    bsr Silhouette
    move.l (sp)+,a3
    cmp.b #16,7(a3)
    beq.s .rue
    bsr Trafic
.rue
    bsr Facades
    lea Grains,a1
    move.w #48*6,d5
    moveq #47,d7
    bsr Pluie
    bra Boucle

Facades
    move.l Dos,a0
    lea 86*160(a0),a0
    lea Rue,a1
    move.w d6,d0
    move.w d0,d2
    and.w #15,d2
    mulu #288*41,d2
    moveq #40,d7
    bsr Fenetre
    bsr Copie
    lea Grains+32*48*6,a1
    moveq #20*6,d5
    moveq #19,d7
    bra Pluie

Bas
    ; Trames impaires. Les façades progressent aussi pendant le passage du train.
    bsr Facades
    move.l Dos,a0
    lea 127*160(a0),a0
    lea Metro,a1
    move.w d6,d0
    neg.w d0
    add.w d0,d0
    move.w d0,d2
    and.w #14,d2
    mulu #288*16,d2
    moveq #31,d7
    bsr Fenetre
    bsr Copie
    lea Quai,a1
    move.w d6,d0
    add.w d0,d0
    move.w d0,d2
    and.w #12,d2
    mulu #288*22/4,d2
    moveq #12,d7
    bsr Fenetre
    bsr Copie
    lea 19*160(a0),a0
    ; Repartir du début du quai, quelle que soit la variante de copie.
    lea Quai+13*288,a1
    move.w d6,d0
    add.w d0,d0
    move.w d0,d2
    and.w #12,d2
    mulu #288*22/4,d2
    moveq #8,d7
    bsr Fenetre
    bsr Copie
    bsr Reflets
    bsr Mobilier
    lea Grains+32*(48+20)*6,a1
    move.w #64*6,d5
    moveq #63,d7
    bsr Pluie
    bra Boucle

Balise
    clr.b $fffffa1b.w
    st Pret
    rte

Prepare
    lea Originaux,a3
    lea Ville,a4
    moveq #8,d2
    moveq #15,d3
    moveq #15,d4
    moveq #1,d1
    bsr Cylindre
    moveq #69,d3
    moveq #15,d4
    bsr Cylindre
    moveq #40,d3
    moveq #15,d4
    bsr Cylindre
    moveq #31,d3
    moveq #7,d4
    moveq #2,d1
    bsr Cylindre
    moveq #21,d3
    moveq #3,d4
    moveq #4,d1

Cylindre
    move.l a4,a2
    move.w d3,d5
.brut
    move.l a4,a0
    move.w d2,d6
    lsl.w #3,d6
    subq.w #1,d6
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
    move.w d2,d6
    lsl.w #4,d6
    subq.w #1,d6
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
    cmp.w #8,d2
    beq.s .plans
    move.w #200,d6
.plans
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
; suffisent donc pour le dernier transfert commençant au groupe 31.
; Choisir une seule fois par bande le transfert après lequel reboucler.
Tranche macro
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,\1(a0)
    endm
Copie
    cmp.w #17*8,d0
    blo.s .direct
    cmp.w #22*8,d0
    blo .apres3
    cmp.w #27*8,d0
    blo .apres2
.apres1
    Tranche 0
    lea -256(a2),a2
    Tranche 40
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 384(a2),a2
    dbra d7,.apres1
    rts
.direct
    Tranche 0
    Tranche 40
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 128(a2),a2
    dbra d7,.direct
    rts
.apres2
    Tranche 0
    Tranche 40
    lea -256(a2),a2
    Tranche 80
    Tranche 120
    lea 160(a0),a0
    lea 384(a2),a2
    dbra d7,.apres2
    rts
.apres3
    Tranche 0
    Tranche 40
    Tranche 80
    lea -256(a2),a2
    Tranche 120
    lea 160(a0),a0
    lea 384(a2),a2
    dbra d7,.apres3
    rts

; Réfléchir le train et les lumières après composition. Les rides
; perturbent la hauteur échantillonnée et atténuent les plans de couleur.
Reflets
    move.l Dos,a0
    lea 172*160(a0),a1
    lea 162*160(a0),a0
    move.w d6,d0
    lsr.w #2,d0
    and.w #15,d0
    add.w d0,d0
    lea Ondes(pc),a3
    adda.w d0,a3
    moveq #18,d7
.ligne
    move.w (a3)+,d1
    lea 0(a0,d1.w),a2
    lea -320(a0),a0
    moveq #-1,d2
    btst #0,d7
    beq.s .clair
    move.l #$55555555,d2
.clair
    rept 20
    move.l (a2)+,(a1)+
    move.l (a2)+,d0
    and.l d2,d0
    move.l d0,(a1)+
    endr
    dbra d7,.ligne
    rts
Ondes
    rept 3
    dc.w 0,160,0,0,-160,-160,0,160,160,0,0,0,-160,0,0,160
    endr

; d0 = origine horizontale modulo 512, d1 = groupes de 16 pixels,
; d2 = hauteur, a0 = écran à la bonne ligne, a1 = huit variantes.
Silhouette
    and.w #511,d0
    cmp.w #320,d0
    blo.s .visible
    sub.w #512,d0
    cmp.w #-48,d0
    blt .retour
.visible
    move.w d0,d3
    and.w #14,d3
    mulu d1,d3
    mulu d2,d3
    mulu #5,d3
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
    beq.s .vide
    swap d0

    move.w -2(a1),d0
    rept 2
    move.l (a0),d7
    and.l d0,d7
    or.l (a1)+,d7
    move.l d7,(a0)+
    endr
    bra.s .suite
.plein
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    bra.s .suite
.vide
    addq.l #8,a0
    addq.l #8,a1
.suite
    dbra d5,.groupe

    adda.w d1,a1
    adda.w d3,a0
    dbra d2,.ligne
.retour
    rts

; Les tours défilent deux fois plus vite que l’horizon.
Tour
    move.l Dos,a0
    lea 38*160(a0),a0
    moveq #3,d1
    moveq #48,d2
    bra Silhouette
; Une seule origine pour les deux objets du quai. Les quatre phases des
; passants imposent le même pas de quatre pixels que le bord de la rue.
Mobilier
    moveq #0,d0
    move.w d6,d0
    divu #384,d0
    lea Ombres,a1
    btst #0,d0
    beq.s .date
    lea 64*12*4(a1),a1
.date
    swap d0
    and.w #$fffe,d0
    add.w d0,d0
    neg.w d0
    add.w #404,d0
    move.w d0,-(sp)
    bsr Passants
    move.w (sp)+,d0
    add.w #96,d0
    ; Éviter le rebouclage à 512 de Silhouette sur ce quai de 768 pixels.
    cmp.w #-16,d0
    ble.s .retour
    cmp.w #320,d0
    bge.s .retour
    lea Poteau,a1
    move.l Dos,a0
    lea 127*160(a0),a0
    moveq #2,d1
    moveq #64,d2
    bra Silhouette
.retour
    rts

; L’encre 8 est le noir pur : effacer trois plans et lever le dernier.
Passants
    cmp.w #-32,d0
    ble .retour
    cmp.w #320,d0
    bge .retour
    move.w d0,d1
    and.w #12,d1
    mulu #64*3,d1
    adda.w d1,a1
    move.l Dos,a0
    lea 136*160(a0),a0
    asr.w #4,d0
    moveq #3,d2
    tst.w d0
    bpl.s .droite
    add.w d0,d2
    neg.w d0
    lsl.w #2,d0
    adda.w d0,a1
    bra.s .copie
.droite
    cmp.w #20,d0
    bge .retour
    cmp.w #17,d0
    ble.s .place
    moveq #20,d2
    sub.w d0,d2
.place
    lsl.w #3,d0
    adda.w d0,a0
.copie
    ; Au milieu de la rue, les trois groupes sont toujours présents.
    cmp.w #3,d2
    bne.s .bord
    moveq #63,d7
.plein
    rept 3
    move.l (a1)+,d1
    and.l d1,(a0)+
    and.w d1,(a0)+
    not.w d1
    or.w d1,(a0)+
    endr
    lea 136(a0),a0
    dbra d7,.plein
    rts
.bord
    moveq #3,d3
    sub.w d2,d3
    lsl.w #2,d3
    moveq #20,d4
    sub.w d2,d4
    lsl.w #3,d4
    subq.w #1,d2
    moveq #63,d7
.ligne
    move.w d2,d5
.groupe
    move.l (a1)+,d1
    and.l d1,(a0)+
    and.w d1,(a0)+
    not.w d1
    or.w d1,(a0)+
    dbra d5,.groupe
    adda.w d3,a1
    adda.w d4,a0
    dbra d7,.ligne
.retour
    rts

; Deux couloirs au maximum. Chaque entrée donne x, l’offset vertical,
; l’offset du masque, le nombre de groupes et la hauteur en lignes.
Trafic
    bsr.w .engin
.engin
    move.w (a3)+,d0
    move.l Dos,a0
    adda.w (a3)+,a0
    lea Voitures,a1
    adda.w (a3)+,a1
    moveq #0,d1
    moveq #0,d2
    move.b (a3)+,d1
    move.b (a3)+,d2
    bne Silhouette
    rts

; La traînée pâle est suivie d’une goutte cyan plus vive. Les plus
; lointaines ne touchent que deux plans.
Pluie
    move.w d6,d0
    lsr.w #1,d0
    and.w #31,d0
    mulu d5,d0
    adda.l d0,a1
    move.l Dos,a0
.goutte
    move.w (a1)+,d0
    lea 0(a0,d0.w),a2
    move.w (a1)+,d1
    move.w (a1)+,d2
    or.w d1,2(a2)
    or.w d1,162(a2)
    or.w d1,322(a2)
    or.w d1,324(a2)
    or.w d2,484(a2)
    btst #0,d7
    beq.s .suite
    or.w d2,482(a2)
    or.w d2,642(a2)
    or.w d2,644(a2)
    or.w d2,640(a2)
    or.w d2,802(a2)
.suite
    dbra d7,.goutte
    rts

Vertical
    movem.l d0-d7/a0-a2,-(sp)
    clr.b $fffffa1b.w
    move.b #128,$fffffa21.w
    move.b #8,$fffffa1b.w
    movem.l Palette,d0-d7
    movem.l d0-d7,$ffff8240.w
    ; Le front rose retombe sur une noire, sans toucher aux phares.
    moveq #0,d0
    move.w Phase,d0
    divu #24,d0
    swap d0
    and.w #$fffe,d0
    lea Neon(pc),a0
    move.w 0(a0,d0.w),$ffff8252.w
    include "Son.i"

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
    addq.w #1,Orbite
    cmp.w #6144,Orbite
    blo.s .musique
    clr.w Orbite
.musique
    addq.w #1,Phase

    cmp.w #1536,Phase
    blo.s .lit
    clr.w Phase
.lit
    bsr LitClavier
    beq.s .fin
    st Quitte
.fin
    movem.l (sp)+,d0-d7/a0-a2
    rte
Fin
    move.w #$2700,sr
    bsr YmMuet
    move.b #7,$ffff8800.w
    move.b Ancien,$ffff8802.w
    bsr RendIkbd
    bsr RendSysteme
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
Retour
    rts
Neon dc.w $757,$747,$737,$726,$726,$716,$716,$716,$716,$716,$616,$616
Palette
    dc.w $001,$012,$123,$235,$425,$636,$046,$277
    dc.w $000,$716,$742,$757,$367,$765,$577,$777
    section data
Grains incbin "out/pluie.bin"
Ombres incbin "out/passants.bin"
Vols incbin "out/trafic.bin"
Voitures incbin "out/volantes.bin"
Notes incbin "out/notes"
Partition incbin "out/neon.ym"
Tours incbin "out/plans.bin"
Poteau equ Tours+(48+30)*30*8
Originaux incbin "out/neon.bin"
    section bss
EtatSysteme ds.b 64
Dos ds.l 1
Phase ds.w 1
Orbite ds.w 1
Paquet ds.b 12
Ports ds.b 1
Ancien ds.b 1
Quitte ds.b 1
Pret ds.b 1
Ecrans ds.b 32256
Ville ds.b 288*16*16
Horizon ds.b 288*70*16
Rue ds.b 288*41*16
Metro ds.b 288*32*8
Quai ds.b 288*22*4
    end
