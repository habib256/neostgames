    include "../../sdk/asm/common/ikbd.i"
    include "../../sdk/asm/common/ym.i"
    include "../../sdk/asm/common/pal.i"
    section text
    include "../../sdk/asm/common/systeme.i"
NG_STRIPS_SAVE equ 1
NG_STRIPS_COMPACT equ 1
    include "out/strips.i"
NG_STRIPS_FULL equ HauteurDragon
    ifgt HauteurObus-NG_STRIPS_FULL
    fail "Projectile too tall for the unrolled renderer"
    endc
    include "../../sdk/asm/common/strips.i"
    include "../../sdk/asm/common/runs.i"
; Par page, fin du tampon, état, vies, score, position et pose du dragon.
OctetsTraces equ 14
OctetsSauve equ 4+3*SauveObus+SauveDragon
Prepare
    ; Déplier le décor sur la seconde page et les tuiles juste après.
    ; La première page réutilisera les données RLE après lecture.
    NgAligneEcran Fond,Dos
    add.l #32000,d0
    move.l d0,Face
    movea.l d0,a1
    lea 32000(a1),a0
    move.l a0,Bandeaux
    lea Fond,a0
    bsr NgRuns
    movea.l Face,a0
    movea.l Dos,a1
    move.w #799,d7
.copie
    movem.l (a0)+,d0-d6/a2-a4
    movem.l d0-d6/a2-a4,(a1)
    lea 40(a1),a1
    dbra d7,.copie
    lea Motifs,a0
    lea Dragon,a1
    bsr NgStripsInit
    lea SourceObus,a1
    bsr NgStripsInit
    ; Regrouper les deux en-têtes avant de recycler les pixels source.
    lea Obus,a0
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    rts
    ifd COLLECTION
    dc.b "MDII"
Chapitre dc.w 0
    endc
Demarre
    NgEntreePAL Retour,Prepare
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,d0
    move.b d0,Mix
    ori.b #$38,d0
    and.b #$f9,d0
    move.b d0,$ffff8802.w
    bsr YmMuet
    ; Le décor porte déjà le titre (état zéro), sans vies ni score.
    lea Traces,a0
    lea Sauvegardes,a1
    move.l #$00ffffff,d0
    rept 2
    move.l #-1,(a1)+
    move.l a1,(a0)+
    move.l d0,(a0)+
    clr.l (a0)+
    move.w #-1,(a0)+
    lea OctetsSauve-4(a1),a1
    endr
    NgPalette Palette
    move.l #Vbl,$70.w
NG_IKBD_ETAT equ 1
NG_IKBD_COMPACT equ 1
    NgBrancheIkbd Vecteur,Masque,Reception
    bsr Initialise
Boucle
    tst.b Touches+1
    bne Fin
    addq.w #1,Temps
    bsr Joue
    bsr Dessine
FinDessin
    ; Programmer la page complète avant la VBL qui va la prendre.
    ; Attendre cette VBL avant de réécrire l'ancienne page visible.
    move.w #$2700,sr
    move.l Dos,d0
    NgAfficheEcran
    clr.b Synchro
.attend
    stop #$2300
    tst.b Synchro
    beq.s .attend
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    eori.w #OctetsTraces,Page
    bra Boucle
Vbl
    st Synchro
    rte

Fin
    move.w #$2700,sr
    clr.b $fffffa07.w
    NgDebrancheIkbd Vecteur,Masque
    NgRendMix Mix
    NgSortiePAL
Retour
    rts

Reception
    NgReceptionIkbd Touches,Paquet,Manche

Initialise
    ; Garder toutes les ordonnées en octets écran, y compris pour
    ; les collisions. Seul un tir qui réapparaît demande un produit.
    move.w #48,X
    move.w #92*160,Y
    move.w #3,Vie
    clr.w Score
    clr.w Repit
    lea Debut(pc),a0
    lea Objets,a1
    moveq #8,d0
.copie
    move.w (a0)+,(a1)+
    dbra d0,.copie
    rts
Debut dc.w 150,96*160,0,238,56*160,1,306,134*160,0

Joue
    tst.b Volume
    beq.s .entree
    subq.b #1,Volume
    move.b #8,$ffff8800.w
    move.b Volume,$ffff8802.w
.entree
    NgLisManche Manche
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
    cmp.w #26*160,Y
    bls.s .bas
    sub.w #3*160,Y
.bas
    btst #1,d6
    bne.s .descend
    tst.b Touches+$50
    beq.s .gauche
.descend
    cmp.w #154*160,Y
    bhs.s .gauche
    add.w #3*160,Y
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
    bsr Vitesse
.suite
    move.w d5,d0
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
    add.w #8*160,d0
    cmp.w #24*160,d0
    bhi .autre
    tst.w 4(a5)
    beq.s .gain
    tst.w Repit
    bne .autre
    move.w #40,Repit
    move.w #650,d0
    bsr.s Son
    subq.w #1,Vie
    bne.s .nouveau
    move.w #2,Etat
    rts
.gain
    moveq #94,d0
    bsr.s Son
    cmp.w #9999,Score
    bhs.s .nouveau
    addq.w #1,Score
    bsr.s Vitesse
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
    mulu #160,d1
    move.w d1,2(a5)
    and.w #1,d0
    move.w d0,4(a5)
.autre
    addq.l #6,a5
    dbra d7,.suite
    rts
; Un changement de palier s'applique dès l'objet suivant, même si
; plusieurs cristaux sont ramassés durant la même trame.
Vitesse
    move.w Score,d5
    lsr.w #3,d5
    ifd COLLECTION
    add.w Chapitre(pc),d5
    endc
    cmp.w #3,d5
    bls.s .borne
    moveq #3,d5
.borne
    addq.w #2,d5
    rts
Son
    move.b #0,$ffff8800.w
    move.b d0,$ffff8802.w
    lsr.w #8,d0
    move.b #1,$ffff8800.w
    move.b d0,$ffff8802.w
    move.b #14,Volume
    rts

Dessine
    lea Traces,a6
    adda.w Page,a6
    movea.l (a6),a4
    bsr NgStripsRestore
    ; Deux listes empilées sur chaque page. Garder le dragon en dessous
    ; si aucun projectile ne peut le toucher. En cas de chevauchement,
    ; le redessiner en dernier pour conserver la priorité des pixels.
    subq.l #2,a4
    moveq #-1,d7
    btst #1,Repit+1
    bne.s .pose
    move.w X,d1
    sub.w #15,d1
    lea Objets,a5
    moveq #2,d6
.proche
    move.w (a5),d0
    sub.w d1,d0
    cmp.w #46,d0
    bhi.s .suite
    move.w 2(a5),d0
    sub.w Y,d0
    add.w #15*160,d0
    cmp.w #38*160,d0
    bls.s .pose
.suite
    addq.l #6,a5
    dbra d6,.proche
    move.w Temps,d7
    lsr.w #2,d7
    and.w #3,d7
.pose
    cmp.w 12(a6),d7
    bne.s .change
    tst.w d7
    bmi.s .mobiles
    move.l X,d0
    cmp.l 8(a6),d0
    beq.s .mobiles
.change
    bsr NgStripsRestore
    move.w d7,12(a6)
    bmi.s .mobiles
    move.l X,8(a6)
    bsr DessineDragon
.mobiles
    move.w #-1,(a4)+
    lea Objets,a5
    lea Obus,a1
    moveq #2,d6
.objet
    move.w (a5),d0
    movea.l Dos,a0
    adda.w 2(a5),a0
    move.w 4(a5),d1
    bsr NgStrips
    addq.l #6,a5
    dbra d6,.objet
    tst.w d7
    bpl.s .bande
    btst #1,Repit+1
    bne.s .bande
    bsr DessineDragon
.bande
    move.l a4,(a6)+
    ; Les sprites restent entre les deux bandeaux. Chaque page garde
    ; indépendamment le dernier texte, les vies et le score affichés.
    move.w Etat,d0
    cmp.b (a6),d0
    beq.s .score
    move.b d0,(a6)
    move.l Dos,a0
    lea 187*160(a0),a0
    movea.l Bandeaux,a1
    subq.w #1,d0
    mulu #1600,d0
    adda.w d0,a1
    moveq #39,d7
.copie
    movem.l (a1)+,d0-d6/a2-a4
    movem.l d0-d6/a2-a4,(a0)
    lea 40(a0),a0
    dbra d7,.copie
.score
    move.w Score,d6
    cmp.w 2(a6),d6
    beq.s .coeurs
    move.w d6,2(a6)
    move.l Dos,a0
    lea 4*160+144(a0),a0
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
.coeurs
    move.w Vie,d6
    cmp.b 1(a6),d6
    beq.s .fin
    move.b d6,1(a6)
    move.l Dos,a0
    lea 4*160+64(a0),a0
    moveq #0,d7
.vie
    moveq #10,d0
    cmp.w d6,d7
    bhs.s .vide
    addq.w #1,d0
.vide
    bsr Tuile
    addq.l #8,a0
    addq.w #1,d7
    cmp.w #3,d7
    blo.s .vie
.fin
    rts
DessineDragon
    move.w X,d0
    movea.l Dos,a0
    adda.w Y,a0
    move.w Temps,d1
    lsr.w #2,d1
    and.w #3,d1
    lea Dragon,a1
    bra NgStrips
Tuile
    movea.l Bandeaux,a1
    lea 3200(a1),a1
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
    section data
Palette dc.w $001,$112,$123,$234,$345,$456,$036,$067,$377,$301,$601,$623,$742,$764,$775,$777
Dragon incbin "out/wings.bin"
SourceObus incbin "out/drops.bin"
Obus equ Dragon+NG_STRIPS_HEADER
Sauvegardes equ Obus+NG_STRIPS_HEADER
    iflt *-Sauvegardes-2*OctetsSauve
    fail "Not enough reusable sprite storage for both pages"
    endc
Graine dc.w $3721
; Ce bloc doit rester en fin de DATA, contigu à la réserve vidéo en BSS.
Fond incbin "out/scene.rle"
    even
FinFond
    ifgt FinFond-Fond-32000
    fail "Compressed background overlaps the decode buffer"
    endc
    section bss
    ds.b 64000+256+4352-(FinFond-Fond)
Bandeaux ds.l 1
EtatSysteme ds.b 64
Vecteur ds.l 1
Page ds.w 1
Temps ds.w 1
Traces ds.b 2*OctetsTraces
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
    even
Motifs ds.b TailleDragon+TailleObus
    end
