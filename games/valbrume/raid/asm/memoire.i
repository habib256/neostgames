; Une seule phase sur disque. Décaler deux mots consécutifs du même
; plan. Conserver 64 octets par ligne, les raccords sont lus par PontCompact.
RestituePont
    tst.l SourceCourse
    beq.s .arches
    ; Les phases zéro du village et de la rive sont toujours en place.
    ; Produire la seule vue demandée, puis compléter les autres pendant
    ; le dialogue. Une sortie immédiate ne demande jamais toute la banque.
    clr.l SourceCourse
    clr.l MilieuxManquants
    bsr VideFrises
    move.l #$fefeffff,PontManquant
.arches
    tst.l PontManquant
    bne AssurePont
    tst.l PhaseMilieu
    beq.s .pret
    ; En accès direct depuis le titre, seules les arches manquent.
    bsr.s VideFrises
    move.w #-1,PontManquant+2
    bra AssurePont
.pret
    rts
FabriquePont
    clr.l SourceCourse
    clr.l MilieuxManquants
    clr.l PontManquant
    bsr.s VideFrises
    ifnd BENCH
    tst.w AccueilIles
    bne.s .titre
    tst.w Port
    bne.s .tout
.titre
    ; Aucun calcul d'arches au titre. Le blason et les frises occupent
    ; ce tampon jusqu'à la première visite du pont.
    move.l #-1,PhaseMilieu
    rts
.tout
    endc
    ; La traversée en bateau lit directement les seize phases.
    lea Arches,a0
    moveq #0,d2
.phase
    bsr.s DecaleArche
    addq.w #1,d2
    cmp.w #16,d2
    blo.s .phase
    rts
VideFrises
    clr.w LigneCourse
    clr.w ReculCamera
    move.w Camera+2,DerniereCamera
    clr.b CheminPret
    clr.w DecorCache
    lea PhaseMilieu,a1
    rept 6
    clr.l (a1)+
    endr
    rts
DecaleArche
    lea PontBrut,a1
    moveq #45,d7
LignesArche
    ; Les trois dernières phases du pont recouvrent CacheChemin.
    ; Invalider dès la première tranche, même si Échap coupe le calcul.
    clr.b CheminPret
    moveq #7,d3
    bra DecaleAvecRaccord

; Mêmes divisions que PublieRoute. Une phase paire par vue pour les
; maisons et la rive, les seize décalages pour le tablier du pont.
AssurePont
    bsr SuitCamera
    move.w Camera+2,d2
    lsr.w #1,d2
    and.w #15,d2
    bsr PhasePont
    move.w Camera+2,d2
    lsr.w #3,d2
    and.w #7,d2
    add.w #16,d2
    bsr PhasePont
    move.l Camera,d2
    divu #3,d2
    and.w #7,d2
    add.w #24,d2
    bra PhasePont

AnticipePont
    tst.w d1
    beq.s .autres
    ; Même vitesse que l'avant-plan. Ne pas confondre les bits hauts
    ; du pont (maisons, berges) avec ceux du plan médian des champs.
    and.l #65535,d1
    bsr ProchainePhase
    bra.s .trouve
.autres
    moveq #16,d2
.cherche
    btst d2,d1
    bne.s .trouve
    addq.w #1,d2
    bra.s .cherche
.trouve
    ; En Siège ou après un dialogue écourté, ne prendre que deux
    ; lignes entre deux lectures des commandes. Les autres rives
    ; se préparent pendant la conversation ou à la demande.
    tst.w PauseRecit
    bne.s PhasePont
    cmp.w #16,d2
    bhs.s .fin
    moveq #1,d7
    bsr.s ReprendArche
    addq.w #2,LigneCourse
    cmp.w #46,LigneCourse
    blo.s .fin
    clr.w LigneCourse
    move.l PontManquant,d1
    bclr d2,d1
    move.l d1,PontManquant
.fin
    rts
ReprendArche
    move.w d2,d0
    mulu #2944,d0
    lea Arches,a0
    adda.l d0,a0
    move.w LigneCourse,d3
    lsl.w #6,d3
    adda.w d3,a0
    move.w LigneCourse,d0
    lsl.w #3,d0
    add.w d3,d0
    lea PontBrut,a1
    adda.w d0,a1
    bra LignesArche
PhasePont
    move.l PontManquant,d1
    bclr d2,d1
    beq .fin
    move.l d1,PontManquant
    cmp.w #16,d2
    bhs.s .ville
    cmp.w PhaseCourse,d2
    bne.s .entier
    moveq #45,d7
    sub.w LigneCourse,d7
    bsr.s ReprendArche
    clr.w LigneCourse
    rts
.entier
    move.w d2,d0
    mulu #2944,d0
    lea Arches,a0
    adda.l d0,a0
    bra DecaleArche
.ville
    sub.w #16,d2
    cmp.w #8,d2
    bhs.s .rive
    lea Village,a0
    cmp.w #2,Port
    beq.s .talus
    tst.w EnMer
    bne.s .talus
    move.w d2,d0
    mulu #4608,d0
    adda.l d0,a0
    add.w d2,d2
    bra DecalePignons
.talus
    move.w #5120,d3
    moveq #39,d4
    moveq #59,d5
    bra.s .rang
.rive
    subq.w #8,d2
    lea Berges,a0
    move.w #3328,d3
    moveq #12,d4
    moveq #123,d5
.rang
    move.w d2,d0
    mulu d3,d0
    lea (a0,d0.l),a1
    add.w d2,d2
    bra DecalePlan
.fin
    rts

ChargeBande
    tst.w Couronne
    beq.s BanquePrete
    clr.w Couronne
    bra.s ChargeActeurs
ChargeRoi
    tst.w Couronne
    bne.s BanquePrete
    move.w #1,Couronne
ChargeActeurs
    ; Permutation réversible sans troisième copie des motifs.
    lea BanqueRaid,a0
    lea BanqueRoi,a1
    move.w #(FinRoi-BanqueRoi)/2-1,d0
.copie
    move.w (a0),d1
    move.w (a1),(a0)+
    move.w d1,(a1)+
    dbra d0,.copie
BanquePrete
    rts

; Chaque page mémorise les rectangles du dernier dessin. Le fond commun
; reste valide tant que la caméra ne bouge pas. Après un changement,
; une première page est produite normalement, puis copiée au premier
; réemploi de la même position. Pas de sauvegarde pendant une course.
PrepareFond
    cmp.w #3,Bilan
    beq ChampsTitre
    ifnd CONTINENT
    bsr EffaceTir
    endc
    bsr CielEtape
    move.w Page,d0
    add.w d0,d0
    lea Vues,a1
    adda.w d0,a1
    lsl.w #3,d0
    lea Zones,a2
    adda.w d0,a2
    move.l Camera,d6
    cmp.l (a1),d6
    beq .stable
    ; La zone 84..137 ne bouge plus hors des ponts. Ne la reprendre que sur la
    ; première vue ou après un saut ou une projection dans cette zone.
    tst.l (a1)
    bmi .change
    tst.w Couronne
    bne.s .change
    tst.w 2(a2)
    beq.s .bas0
    cmp.w #138*160,0(a2)
    blo.s .reprend
.bas0
    tst.w 6(a2)
    beq.s .bas4
    cmp.w #138*160,4(a2)
    blo.s .reprend
.bas4
    tst.w 10(a2)
    beq.s .bas8
    cmp.w #138*160,8(a2)
    blo.s .reprend
.bas8
    lea 12(a2),a0
    moveq #4,d1
.hautes
    move.l (a0)+,d0
    tst.w d0
    beq.s .suivante
    swap d0
    cmp.w #138*160,d0
    blo.s .reprend
.suivante
    dbra d1,.hautes
    bra.s .libre
.reprend
    ; Le panorama des champs, de la forêt et des îles ne défile pas.
    ; Un saut ou un corps en vol ne justifie pas de relire 54 lignes.
    ; En l'absence de fond mémorisé, garder la reconstruction complète.
    tst.w Paysage
    beq.s .change
    tst.l VueFond
    bmi .change
    movem.l a1-a2,-(sp)
    move.l a2,a6
    move.l Dos,a0
    lea Intact-84*160,a1
    bsr RestitueHaut
    movem.l (sp)+,a1-a2
    move.l Camera,d6
.libre
    st HautIntact
.change
    move.l d6,(a1)
    clr.l (a2)
    clr.l 4(a2)
    clr.l 8(a2)
    clr.l 12(a2)
    clr.l 16(a2)
    clr.l 20(a2)
    clr.l 24(a2)
    clr.l 28(a2)
    ; Une autre page peut déjà avoir préparé cette position de caméra.
    tst.w Couronne
    bne.s .copie
    cmp.l VueFond,d6
    bne.s .route
.copie
    lea PositionToits,a1
    adda.w Page,a1
    move.w #-1,(a1)
    move.l Dos,a0
    lea 84*160(a0),a0
    lea Intact,a1
    tst.b HautIntact
    beq.s .entier
    clr.b HautIntact
    tst.w Paysage
    beq.s .entier
    lea 54*160(a0),a0
    lea 54*160(a1),a1
    suba.l a6,a6
    moveq #61,d7
    bra CopieRoute
.entier
    suba.l a6,a6
    moveq #115,d7
    bra CopieRoute
.route
    bsr DessineEtape
    clr.b HautIntact
    move.l Camera,d6
    cmp.l VueFond,d6
    beq FinFond
    lea Vues,a1
    moveq #3,d7
    moveq #0,d0
.compte
    cmp.l (a1)+,d6
    bne .autre
    addq.w #1,d0
.autre
    dbra d7,.compte
    cmp.w #2,d0
    blo FinFond
    move.l Dos,a1
    lea 84*160(a1),a1
    lea Intact,a0
    moveq #115,d7
    tst.l VueFond
    bmi.s .conserve
    tst.w Paysage
    beq.s .conserve
    lea 54*160(a0),a0
    lea 54*160(a1),a1
    moveq #61,d7
.conserve
    move.l d6,VueFond
    suba.l a6,a6
    bra CopieRoute
.stable
    cmp.l VueFond,d6
    bne DessineEtape
    ifd EXTRA
    move.l a2,-(sp)
    bsr EffaceFigurants
    move.l (sp)+,a2
    endc
    move.l Dos,a0
    lea Intact,a1
    lea -84*160(a1),a1
    move.l a2,a6
    moveq #7,d7
ZoneMobile
    move.w (a6)+,d0
    move.w (a6)+,d1
    beq SuiteZone
    clr.w -2(a6)
    lea (a0,d0.w),a2
    lea (a1,d0.w),a3
    cmp.w #256,d1
    bhs .rectangle
    cmp.w #5,d1
    bne.s .acteurOuTir
    moveq #23,d1
.eclat
    movem.l (a3),d2-d5
    movem.l d2-d5,(a2)
    lea 160(a2),a2
    lea 160(a3),a3
    dbra d1,.eclat
    bra SuiteZone
.acteurOuTir
    cmp.w #1,d1
    beq .orbe
    cmp.w #3,d1
    beq .roi
    moveq #47,d1
    cmp.w #152*160,d0
    blo.s .acteur
    ; Dernières lignes du vol. Ne jamais restaurer la page suivante.
    move.w #31999,d1
    sub.w d0,d1
    LigneEcran d1
.acteur
    movem.l (a3),d0/d2-d6/a0-a1/a4-a5
    movem.l d0/d2-d6/a0-a1/a4-a5,(a2)
    lea 160(a2),a2
    lea 160(a3),a3
    dbra d1,.acteur
    move.l Dos,a0
    lea Intact-84*160,a1
    bra SuiteZone
.orbe
    moveq #15,d1
.magie
    movem.l (a3),d2-d6/a4
    movem.l d2-d6/a4,(a2)
    lea 160(a2),a2
    lea 160(a3),a3
    dbra d1,.magie
    bra SuiteZone
.rectangle
    move.w d1,d0
    and.w #63,d1
    cmp.w #320,d0
    blo .eclat
    cmp.w #384,d0
    blo.s .magie
    cmp.w #448,d0
    bhs .acteur
.quatre
    movem.l (a3),d0/d2-d6/a4-a5
    movem.l d0/d2-d6/a4-a5,(a2)
    lea 160(a2),a2
    lea 160(a3),a3
    dbra d1,.quatre
    bra SuiteZone
.roi
    lea RoiArt,a4
    adda.w d0,a4
    lea FinRangRoi(pc),a5
BandeMobile
    move.w (a4)+,d0
    bmi SuiteZone
    lea (a0,d0.w),a2
    lea (a1,d0.w),a3
    move.w (a4)+,d1
    move.w (a4)+,d2
    move.w (a4)+,d3
RangMobile
    jmp (a5,d3.w)
    rept 20
    move.l (a3)+,(a2)+
    endr
FinRangRoi
    adda.w d2,a2
    adda.w d2,a3
    dbra d1,RangMobile
    bra BandeMobile
SuiteZone
    dbra d7,ZoneMobile
FinFond
    rts

; Réutiliser la largeur, la hauteur et le rognage de ZoneMobile.
; Une entrée peut être vide. Chaque passage consomme quatre octets.
ZoneHaute macro
    cmp.w #138*160,(a6)
    bhs.s .saute\@
    moveq #0,d7
    bsr ZoneMobile
    bra.s .suite\@
.saute\@
    addq.l #4,a6
.suite\@
    endm
RestitueHaut
    rept 8
    ZoneHaute
    endr
    rts

    include "raid/asm/voyage.i"
