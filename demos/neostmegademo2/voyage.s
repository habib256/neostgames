    include "../../sdk/asm/common/ym.i"
    section text
    include "../../sdk/asm/common/systeme.i"
    ifd SUITE
NG_SYSTEME equ 1
NG_PAL equ 1
NG_RESTORE equ 1
    include "asm/common/restore.i"
    include "asm/common/traces.i"
    include "asm/common/blitter.i"
    include "transferts.i"
Ecart equ 65536
PalettePage equ 64512
NumeroPage equ PalettePage+32
    else
Ecart equ 32000
    endc
    ifd COLLECTION
    dc.b "MDII"
Chapitre dc.w 0
    endc
Demarre
    btst #1,$ffff8260.w
    bne Retour
    ifd SUITE
    bsr NgBlitterProbe
    endc
    move.w sr,-(sp)
    move.w #$2700,sr
    bsr SauveSysteme
    ifd SUITE
    bsr NgRestoreInit
    ifnd SANS_BLITTER
    bsr NgBlitterOpen
    endc
    endc
    clr.b $fffffa07.w
    clr.b $fffffa09.w
    clr.b $fffffa1b.w
    bclr #3,$fffffa17.w
    bset #0,$fffffa13.w
    bset #0,$fffffa07.w
    move.l #Lumiere,$120.w
    clr.b $ffff8260.w
    move.b #2,$ffff820a.w
    lea $ffff8240.w,a0
    moveq #7,d0
.noir
    clr.l (a0)+
    dbra d0,.noir
    move.l #Ecrans+255,d0
    clr.b d0
    move.l d0,Face
    add.l #Ecart,d0
    move.l d0,Dos
    add.l #Ecart,d0
    move.l d0,Reserve
    move.l sp,Pile
    lea FinPile,sp
    ifd COLLECTION
    tst.w Chapitre
    bpl.s .manuel
    st Visite
    clr.w Chapitre
.manuel
    tst.w Chapitre
    beq.s .complet
    bsr ChoisitTableau
.complet
    endc
    ifd DEBUT
    move.w #DEBUT,Phase
    endc
    bsr Dessine
    bsr Publie
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,d0
    move.b d0,Ancien
    and.b #$c0,d0
    move.b d0,Ports
    ifnd SUITE
    move.l #Partition,Note
    endc
    move.l #Vertical,$70.w
    move.w #$2300,sr
Boucle
    ifd SUITE
    ; Avec deux pages, attendre la prise en compte de la base par le Shifter.
    ; Les autres tableaux conservent la rotation à trois pages.
    tst.b AttendPage
    beq.s .dessine
.attend
    stop #$2300
    tst.b Quitte
    bne.s Fin
    tst.b AttendPage
    bne.s .attend
    tst.w Fixe
    bne.s .attend
.dessine
    endc
    bsr Dessine
    ; Exclure la VBL pendant la publication, mais laisser passer le
    ; timer B (niveau 6) pour ne pas manquer la fenêtre du bord bas.
    move.w #$2500,sr
    tst.b Quitte
    bne.s Fin
    bsr Publie
    move.w #$2300,sr
    bra.s Boucle
Fin
    move.w #$2700,sr
    clr.b $fffffa1b.w
    clr.b $fffffa07.w
    bsr YmMuet
    move.b #7,$ffff8800.w
    move.b Ancien,$ffff8802.w
    ifd SUITE
    bsr NgRestoreRelease
    endc
    bsr RendSysteme
    ifd SUITE
    bsr NgRestoreVideo
    endc
    move.l Pile,sp
    move.w (sp)+,sr
Retour
    ifd COLLECTION
    move.w Enchaine,d0
    endc
    rts
    ifd COLLECTION
; Les dates sont celles du montage et de la partition. D1/A0 temporaires.
ChoisitTableau
    move.w Chapitre,d1
    subq.w #1,d1
    add.w d1,d1
    lea Debuts,a0
    move.w (a0,d1.w),Phase
    move.w Phase,Reprise
    move.w 2(a0,d1.w),LimitePhase
    rts
    endc
Publie
    move.l Face,d1
    move.l Dos,d0
    move.l d0,Face
    ifd SUITE
    move.l d0,a0
    adda.l #NumeroPage,a0
    cmp.w #8,(a0)
    bne.s .triple
    move.l d1,Dos
    ; Deux images de 32 000 octets par page. La seconde commence à
    ; 126 blocs de 256 octets. L'adresse logique de Face reste inchangée.
    btst #1,Alternance+1
    beq.s .premiere
    add.l #32256,d0
.premiere
    addq.w #1,Alternance
    cmp.w #1536,Alternance
    blo.s .avance
    clr.w Alternance
.avance
    st AttendPage
    bra.s .adresse
.triple
    cmp.w #15,(a0)
    beq.s .vis
    cmp.w #16,(a0)
    bne.s .libre
.vis
    addq.w #1,Alternance
    and.w #127,Alternance
    st AttendPage
    bra.s .rotation
.libre
    cmp.w #2,(a0)
    bne.s .sansAttente
    st AttendPage
.sansAttente
    clr.w Alternance
.rotation
    endc
    move.l Reserve,Dos
    move.l d1,Reserve
.adresse
    lsr.l #8,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    rts
Dessine
    ifd SUITE
    include "Montage.i"
    else
    move.w Decale,-(sp)
    move.w Phase,-(sp)
    move.l Dos,-(sp)
    jsr Moteur
    addq.l #8,sp
    rts
    endc
Vertical
    ifd SUITE
    clr.b AttendPage
    endc
    movem.l d0-d7/a0-a2,-(sp)
    clr.b $fffffa1b.w
    ifd SUITE
    move.l Face,a0
    adda.l #PalettePage,a0
    cmp.w #1,32(a0)
    beq.s .carte
    movem.l (a0),d0-d7
    movem.l d0-d7,$ffff8240.w
    cmp.w #15,32(a0)
    blo .temps
    cmp.w #16,32(a0)
    bhi .temps
    ; Figer la table de cette page pendant toute la trame. Face peut
    ; déjà désigner l'image suivante lorsque le timer B se déclenche.
    lea 34(a0),a1
    move.l a1,Suite
    ; Démarrage 60 Hz puis retour PAL une fois le haut franchi.
    move.b #0,$ffff820a.w
    move.l #BordHaut,$120.w
    move.b #6,$fffffa21.w
    move.b #8,$fffffa1b.w
    bra .temps
.carte
    move.l #Lumiere,$120.w
    endc
    movem.l Palette,d0-d7
    movem.l d0-d7,$ffff8240.w
    move.l Teintes,Prochain
    move.l #Teintes+4,Suite
    moveq #0,d0
    move.w Phase,d0
    divu #24,d0
    swap d0
    add.w d0,d0
    lea Cuivre,a0
    move.w 0(a0,d0.w),$ffff8254.w
    move.b #10,$fffffa21.w
    move.b #8,$fffffa1b.w
.temps
    tst.w Fixe
    bne.s .actif
    addq.w #1,Phase
    ifd COLLECTION
    move.w Phase,d0
    cmp.w LimitePhase,d0
    blo.s .actif
    tst.b Visite
    beq.s .reprise
    move.w #1,Enchaine
    st Quitte
.reprise
    move.w Reprise,Phase
    else
    ifd SUITE
    cmp.w #DureeSuite,Phase
    else
    cmp.w #768,Phase
    endc
    blo.s .actif
    clr.w Phase
    endc
.actif
    move.w Vitesse,d0
    add.w d0,Decale
    cmp.w #240,Decale
    bgt.s .borne
    cmp.w #-240,Decale
    bge.s .son
.borne
    sub.w d0,Decale
.son
    ifd SUITE
    include "Son.i"
    else
    move.l Note,a0
    endc
    NgYm11 Ports
    ifnd SUITE
    cmp.l #FinPartition,a0
    blo.s .note
    lea Partition,a0
.note
    move.l a0,Note
    endc
    btst #0,$fffffc00.w
    beq .fin
    move.b $fffffc02.w,d0
    ifd SUITE
    cmp.b #$4e,d0
    beq.s .suivant
    cmp.b #$31,d0
    bne.s .manuel
.suivant
    ifd COLLECTION
    tst.w Chapitre
    beq.s .avance
    addq.w #1,Chapitre
    cmp.w #18,Chapitre
    bls.s .choisi
    move.w #1,Chapitre
.choisi
    bsr ChoisitTableau
    bra.s .recentre
.avance
    endc
    move.l Face,a0
    adda.l #NumeroPage,a0
    move.w (a0),d1
    add.w d1,d1
    lea Suivants,a0
    move.w 0(a0,d1.w),Phase
    ifd COLLECTION
    ; La VBL suivante franchira la borne et rendra la main au chargeur.
    cmp.w #DureeSuite,Phase
    bne.s .recentre
    move.w #DureeSuite-1,Phase
    endc
.recentre
    clr.w Decale
    clr.w Fixe
    bra.s .fin
.manuel
    endc
    cmp.b #$4b,d0
    bne.s .droite
    move.w #-2,Vitesse
.droite
    cmp.b #$4d,d0
    bne.s .relache
    move.w #2,Vitesse
.relache
    cmp.b #$cb,d0
    beq.s .stop
    cmp.b #$cd,d0
    bne.s .espace
.stop
    clr.w Vitesse
.espace
    cmp.b #$19,d0
    bne.s .quitte
    not.w Fixe
.quitte
    ifd COLLECTION
    cmp.b #1,d0
    beq.s .retour
    endc
    cmp.b #$39,d0
    bne.s .fin
.retour
    st Quitte
.fin
    movem.l (sp)+,d0-d7/a0-a2
    rte
    ifd SUITE
BordHaut
    move.b #2,$ffff820a.w
    clr.b $fffffa1b.w
    move.l a0,-(sp)
    move.l Suite,a0
    tst.w (a0)+
    beq.s .titre
    ; La table défile à chaque VBL, indépendamment du rendu des vis.
    move.l d0,-(sp)
    move.w Phase,d0
    and.w #127,d0
    mulu #440,d0
    lea Prismes,a0
    adda.l d0,a0
    move.l (sp)+,d0
    move.l a0,Suite
    move.w #109,Restants
    move.l #Ruban,$120.w
    move.b #2,$fffffa21.w
    move.b #8,$fffffa1b.w
    move.l (sp)+,a0
    rte
.titre
    move.l (sp)+,a0

    move.l #BordBas,$120.w
    move.b #222,$fffffa21.w
    move.b #8,$fffffa1b.w
    rte
Ruban
    move.l a0,-(sp)
    move.l Suite,a0
    move.l (a0)+,$ffff8240.w
    move.l a0,Suite
    move.l (sp)+,a0
    subq.w #1,Restants
    bpl.s .suite
    move.l #BasRuban,$120.w
.suite
    rte
BasRuban
    move.l d0,-(sp)
    moveq #2,d0
    bra.s AttendBas
BordBas
    move.l d0,-(sp)
    move.w #222,d0
AttendBas

.attend
    cmp.b $fffffa21.w,d0
    beq.s .attend
    clr.b $fffffa1b.w
    move.b #0,$ffff820a.w
    rept 12
    nop
    endr
    move.b #2,$ffff820a.w
    move.l (sp)+,d0
    rte
    endc
; La lumière du métal et celle du vernis évoluent séparément.
Lumiere
    move.l #0,$ffff8244.w
Prochain equ Lumiere+2
    move.l a0,-(sp)
    move.l Suite,a0
    move.l (a0)+,$ffff8258.w
    cmpa.l #FinTeintes,a0
    bhs.s .dernier
    move.l (a0)+,Prochain
    move.l a0,Suite
    move.l (sp)+,a0
    rte
.dernier
    clr.b $fffffa1b.w
    move.l (sp)+,a0
    rte
Cuivre dc.w $777,$777,$776,$775,$774,$773,$763,$763
    dc.w $753,$753,$752,$752,$742,$742,$742,$742
    dc.w $742,$742,$742,$742,$742,$742,$742,$752
Palette dc.w $001,$011,$012,$023,$276,$112,$223,$345
    dc.w $421,$632,$752,$775,$345,$456,$677,$777
Teintes
    dc.w $012,$023,$345,$456
    dc.w $012,$034,$456,$567
    dc.w $022,$034,$567,$677
    dc.w $022,$034,$567,$677
    dc.w $022,$034,$456,$567
    dc.w $022,$034,$345,$456
    dc.w $022,$034,$345,$456
    dc.w $022,$044,$456,$567
    dc.w $022,$044,$567,$677
    dc.w $022,$044,$677,$777
    dc.w $022,$044,$567,$677
    dc.w $022,$044,$456,$567
    dc.w $022,$044,$345,$456
    dc.w $022,$044,$234,$345
    dc.w $022,$044,$345,$456
    dc.w $022,$034,$456,$567
    dc.w $022,$034,$567,$677
    dc.w $012,$023,$456,$567
    dc.w $012,$023,$345,$456
FinTeintes
    section data
    ifd SUITE
    ifd COLLECTION
Visite dc.w 0
Enchaine dc.w 0
Reprise dc.w 0
LimitePhase dc.w DureeSuite
    endc
    include "out/dates.i"
    ifd COLLECTION
    dc.w DureeSuite
    else
    dc.w 0
    endc
Notes incbin "out/notes"
Partition incbin "out/partition2"
Niveaux incbin "out/niveaux"
Prismes incbin "out/prismes"
Art incbin "out/art"
Tableaux incbin "out/suite.bin"
    else
Partition incbin "out/son"
    endc
FinPartition
Moteur incbin "out/carte.bin"
    section bss
EtatSysteme ds.b 64
Face ds.l 1
Dos ds.l 1
Reserve ds.l 1
Note ds.l 1
Suite ds.l 1
Phase ds.w 1
Ancien ds.b 1
Ports ds.b 1
Quitte ds.w 1
Fixe ds.w 1
Vitesse ds.w 1
Decale ds.w 1
Pile ds.l 1
    ds.b 8192
FinPile
    ifd SUITE
EtatExtensions ds.b NG_RESTORE_BYTES
EtatBlitter ds.b NG_BLITTER_BYTES
Restants ds.w 1
Paquet ds.b 12
Alternance ds.w 1
AttendPage ds.w 1
Travail ds.b 33000+2   ; liste des plans jusqu’à 32804, puis témoin de la loupe
    endc
Ecrans ds.b 3*Ecart+256
    end
