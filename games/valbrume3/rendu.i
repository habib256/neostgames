; Le terrain est vu au tiers. Unités : « monde » pour la physique, « écran »
; pour le rendu. Une colonne de seize pixels couvre trois nœuds.
ENFONCE equ 2*RayonTour-5    ; en planté, conserver la hauteur du casque dans la neige
BRAM_X equ 80                 ; abscisse de Bram à l'écran
    ifne BRAM_X&15
    fail Les poses de Bram ne sont dessinées que pour un multiple de 16
    endc
; Couches de neige sous la surface : blanc, bleu pâle, lilas, puis fond.
E1 equ 2
E2 equ 8
E3 equ 22

; D0.L positif divisé par trois. Détruit D1-D2.
Tiers
    move.l d0,d1
    clr.w d1
    swap d1
    divu #3,d1
    move.w d1,d2
    move.w d0,d1
    divu #3,d1
    move.w d2,d0
    swap d0
    move.w d1,d0
    rts

; Remplir la colonne A6 de D0 inclus à D1 exclu avec D6 et D7. Le code
; déroulé finit toujours sur la dernière ligne : on y entre plus ou moins tôt.
; Détruit D0, D1, A0, A1.
Bloc
    cmp.w #HAUT,d0
    bge.s .haut
    moveq #HAUT,d0
.haut
    cmp.w #BAS,d1
    ble.s .bas
    move.w #BAS,d1
.bas
    sub.w d1,d0
    bge.s .rien
    add.w d1,d1
    lea Lignes,a0
    move.w (a0,d1.w),d1
    lea -(BAS-HAUT)*160(a6),a0
    adda.w d1,a0
    lsl.w #3,d0
    lea FinBloc,a1
    jmp (a1,d0.w)
.rien
    rts
DebutBloc
LIGNE set 0
    rept BAS-HAUT
    move.l d6,LIGNE(a0)
    move.l d7,LIGNE+4(a0)
LIGNE set LIGNE+160
    endr
FinBloc
    rts

Dessine
    bsr Cadrage
    move.w d0,PoseVue
    ; Au sol, cadrer la semelle. Pour les tours complets, cadrer le centre
    ; des trois masses de Vrille. Suivre un talon ferait osciller le décor.
    ; La tête est à 28 unités du milieu à plat : conserver cette hauteur
    ; de référence au décollage. Les décalages tiennent en 16 bits signés.
    move.l MilieuY,AncreY
    cmp.w #PoseVrille,d0
    blo.s .semelle
    cmp.w #PoseBelier,d0
    blo.s .tour
    cmp.w #PoseBoule,d0
    blo.s .semelle
    cmp.w #PoseLoup,d0
    bhs.s .semelle
.tour
    tst.w Plante
    bne.s .semelle
    move.l Points+PH+4,d1
    sub.l MilieuY,d1
    add.w #28*256,d1
    muls #21845,d1
    swap d1
    ext.l d1
    add.l d1,AncreY
    move.l Points+PH,d0
    sub.l MilieuX,d0
    muls #21845,d0
    swap d0
    ext.l d0
    add.l MilieuX,d0
    bra.s .viseX
.semelle
    move.l MilieuX,d0
.viseX
    bsr Tiers
    asr.l #8,d0
    sub.l #BRAM_X,d0
    move.l d0,VueX
    move.l d0,d1
    add.l d0,d0
    add.l d1,d0
    move.l d0,VueMX
    ; En hauteur, viser un peu plus bas pour garder la réception à l'écran.
    move.l AncreY,d0
    bsr Tiers
    move.l d0,d3
    move.l Altitude,d2
    bpl.s .vol
    moveq #0,d2
.vol
    asr.l #3,d2
    cmp.l #40*256,d2
    ble.s .vise
    move.l #40*256,d2
.vise
    move.l d3,d1
    add.l d2,d1
    ; À grande vitesse, regarder la rupture de pente dix nœuds devant.
    ; Décalage vertical amorti par le même filtre que le suivi de Bram.
    cmp.w #9,Allure
    blt.s .centre
    move.l MilieuX,d0
    moveq #12,d2
    lsr.l d2,d0
    add.w #10,d0
    and.w #127,d0
    lsl.w #2,d0
    lea Hauts,a0
    move.l (a0,d0.w),d2
    sub.l MilieuY,d2
    sub.l #40*256,d2
    ble.s .centre
    asr.l #3,d2
    cmp.l #22*256,d2
    ble.s .avance
    move.l #22*256,d2
.avance
    add.l d2,d1
.centre
    sub.l #104*256,d1
    sub.l VueY,d1
    asr.l #2,d1
    add.l d1,VueY
    ; Ne jamais perdre Bram de vue.
    move.l d3,d1
    sub.l VueY,d1
    move.l #42*256,d2
    cmp.w #M_OURS,Monture
    blo.s .hauteur
    move.l #68*256,d2
.hauteur
    cmp.l d2,d1
    bge.s .bas
    sub.l d2,d3
    move.l d3,VueY
    bra.s .cadre
.bas
    cmp.l #130*256,d1
    ble.s .cadre
    sub.l #130*256,d3
    move.l d3,VueY
.cadre
    ; Vibration d'un pixel à l'approche du front, jamais sur le titre.
    cmp.w #1,Etat
    bne.s .stable
    move.l PivotX,d0
    sub.l Avalanche,d0
    cmp.l #160*256,d0
    bgt.s .stable
    move.w Images,d0
    and.w #1,d0
    add.w d0,d0
    subq.w #1,d0
    ext.l d0
    asl.l #8,d0
    add.l d0,VueY
.stable
    move.l VueY,d0
    move.l d0,d1
    add.l d0,d0
    add.l d1,d0
    move.l d0,VueMY
    ; Hauteur de neige aux 21 bords de colonnes.
    move.l VueX,d0
    move.w d0,d6
    and.w #15,d6
    asr.l #4,d0
    move.w d0,d5
    lsl.w #2,d5
    lea Cotes,a2
    lea HautsE,a3
    move.l VueY,d4
    moveq #22,d7
.cote
    and.w #252,d5
    move.l (a3,d5.w),d1
    addq.w #4,d5
    and.w #252,d5
    move.l (a3,d5.w),d2
    sub.l d1,d2
    muls d6,d2
    asr.l #4,d2
    add.l d2,d1
    sub.l d4,d1
    asr.l #8,d1
    move.w d1,(a2)+
    dbra d7,.cote

    ; Panorama, moitié de la vitesse, par quarts d'écran. Chaque quart
    ; s'arrête à la neige la plus haute ; Tranche complète les colonnes.
    move.l VueX,d0
    lsr.l #1,d0
    divu #320,d0
    swap d0
    moveq #12,d1
    and.w d0,d1
    move.w Zone,d2
    ; Pendant un redémarrage, la phase zéro de chaque paysage reste
    ; disponible. Ne jamais afficher une phase décalée encore incomplète.
    cmp.w #3,d2
    beq.s .phase
    cmp.w Preparee,d2
    bne.s .phaseZero
    tst.w PrepReste
    beq.s .phase
    move.l #LIGNES_PREP,d3
    sub.w PrepReste,d3
    divu #H_PAYS,d3
    lsl.w #2,d3
    cmp.w d3,d1
    bls.s .phase
    move.w d3,d1
    bra.s .phase
.phaseZero
    moveq #0,d1
.phase
    lsl.w #4,d2
    add.w d2,d1
    and.w #$fff0,d0
    lsr.w #1,d0
    move.w d0,ColFond
    lea Phases,a4
    move.l (a4,d1.w),a0
    lea -(HAUT+CIEL_VIDE)*PAS_FOND(a0),a0
    move.l a0,PhaseFond
    ; Le ciel vide ne se recopie que sur une page où un motif l'a touché.
    lea Sale,a5
    move.l Dos,d1
    cmp.l Face,d1
    bhi.s .page
    addq.l #2,a5
.page
    move.l a5,PageSale
    lea Bordures,a0
    lea Eclats,a1
    cmpa.l #Sale,a5
    beq.s .bordure
    lea 40(a0),a0
    lea 80(a1),a1
.bordure
    move.l a0,PageBord
    move.l a1,PageEclats
    ; Éteindre les éclats de cette page : seul le plan 2 les distingue.
    move.w (a1),d1
    clr.w (a1)+
    subq.w #1,d1
    bmi.s .eteints
    move.l Dos,a2
.eteint
    move.w (a1)+,d2
    lea (a2,d2.w),a0
    clr.w 4(a0)
    clr.w 12(a0)
    dbra d1,.eteint
.eteints
    ; Le bandeau tient dans ce ciel. S'il change, il faut aussi recopier.
    moveq #0,d1
    tst.w Joue
    bne.s .course2
    tst.w Etat
    bne .voulu
    move.l #BanLogo,d1
    bra .voulu
.course2
    tst.w Chute
    beq.s .annonce
    move.l #BanDeferle,d1
    tst.w Deferle
    bne .voulu
    move.w Cause,d0
    lsl.w #2,d0
    lea BansChute,a0
    move.l (a0,d0.w),d1
    bra .voulu
.annonce
    tst.w SignalSaut
    beq.s .figure
    tst.w Appui
    beq.s .figure
    tst.w Super
    bne.s .figure
    move.l #BanSaute,d1
    bra .voulu
.figure
    move.w Figure,d0
    cmp.w #4,d0
    blo.s .normal
    ; Ne pas demander de lâcher une pose encore blanche, sauf si le
    ; sol approche déjà : la sécurité du joueur garde la priorité.
    add.w d0,d0
    lea FigureT,a0
    cmp.w #TENUE,(a0,d0.w)
    bhs.s .lache
    move.l Altitude,d0
    cmp.l AltitudeAvant,d0
    bge.s .normal
    cmp.l #48*256,d0
    bgt.s .normal
.lache
    move.l #BanLache,d1
    bra .voulu
.normal
    ; Signaler la fenêtre de rencontre uniquement à portée et sur la neige.
    move.w Visiteur,d0
    beq.s .message
    tst.w Appui
    beq.s .message
    cmp.w #80,Passage
    blo.s .message
    cmp.w #DUREE_PASSAGE-80,Passage
    bhi.s .message
    subq.w #M_OURS,d0
    lsl.w #2,d0
    lea AppelsGeants,a0
    move.l (a0,d0.w),d1
    bra.s .voulu
.message
    tst.w DureeMessage
    beq.s .defi
    move.l Annonce,d1
    bra.s .voulu
.defi
    ; En campagne, consulter les objectifs dans la pause ou au bilan.
    tst.l Exercice
    beq.s .voulu
    move.l Exercice,d1
    tst.w Reussis
    beq.s .voulu
    move.l #BanMission,d1
.voulu
    move.l d1,Voulu
    lea BanPages,a0
    cmpa.l #Sale,a5
    beq.s .pageBan
    addq.l #4,a0
.pageBan
    moveq #CIEL_VIDE,d0
    move.l a0,PageBan
    cmp.l (a0),d1
    bne.s .recopie
    tst.w (a5)
    beq.s .propre
.recopie
    moveq #0,d0
.propre
    move.w d0,Epargne
    bne.s .cielPret
    ; Ces lignes sont toujours d'encre zéro sous le dégradé du raster.
    ; Si la page est sale, les effacer par blocs de 48 octets. D0 est nul.
    move.l Dos,a6
    lea (HAUT+CIEL_VIDE)*160(a6),a6
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    moveq #0,d5
    moveq #0,d6
    movea.l d0,a0
    movea.l d0,a1
    movea.l d0,a2
    movea.l d0,a3
    movea.l d0,a4
    moveq #CIEL_VIDE*160/480-1,d7
.effaceCiel
    rept 10
    movem.l d0-d6/a0-a4,-(a6)
    endr
    dbra d7,.effaceCiel
.cielPret
    clr.w (a5)
    move.l Avalanche,d0
    bsr Tiers
    asr.l #8,d0
    sub.l VueX,d0
    cmp.l #-200,d0
    bge.s .front
    move.w #-200,d0
.front
    move.w d0,Front
    lea Cotes,a5
    lea FondBas,a4
    moveq #0,d7               ; 0,40,80,120 octets dans la page
.quart
    move.w ColFond,d2
    add.w d7,d2
    cmp.w #160,d2
    blo.s .source
    sub.w #160,d2
.source
    move.w (a5),d0
    moveq #4,d1
.max
    addq.l #2,a5
    cmp.w (a5),d0
    ble.s .garde
    move.w (a5),d0
.garde
    dbra d1,.max
    cmp.w #BAS,d0
    ble.s .court
    move.w #BAS,d0
.court
    cmp.w #HAUT+CIEL_VIDE,d0
    bgt.s .panorama
    move.w #HAUT+CIEL_VIDE,(a4)+
    bra .suivant
.panorama
    move.w d0,(a4)+
    move.w d7,-(sp)
    move.w d0,d1
    add.w d1,d1
    lea Lignes,a2
    move.w (a2,d1.w),d1
    move.l Dos,a1
    adda.w d7,a1
    adda.w d1,a1
    move.l PhaseFond,a0
    adda.w d2,a0
    adda.w d1,a0
    moveq #HAUT+CIEL_VIDE,d1
    sub.w d0,d1
    cmp.w #120,d2
    bls.s .entier
    ; À cheval sur le raccord : deux lectures sur la même ligne.
    ; Laisser au plus sept lignes au tracé par colonne.
    neg.w d1
    move.w d1,d3
    and.w #7,d3
    sub.w d3,-2(a4)
    lsr.w #3,d1
    beq.s .vide
    move.w d1,d7
    subq.w #1,d7
    mulu #160,d3
    suba.w d3,a0
    suba.w d3,a1
    sub.w #128,d2
    lsr.w #2,d2
    lea Raccords,a2
    adda.w (a2,d2.w),a2
    move.l a4,-(sp)
    jsr (a2)
    move.l (sp)+,a4
    bra.s .vide
.entier
    move.w d1,d2
    add.w d1,d1
    add.w d2,d1
    lsl.w #2,d1
    lea FinBande,a2
    jsr (a2,d1.w)
.vide
    move.w (sp)+,d7
.suivant
    add.w #40,d7
    cmp.w #160,d7
    blo .quart

    ; Colonnes de neige.
    move.l Dos,a6
    lea Cotes,a5
    moveq #0,d5
.colonne
    movem.w (a5)+,d2-d3
    subq.l #2,a5
    cmp.w d2,d3
    bge.s .ordre
    exg d2,d3
.ordre
    ; D2 = haut du bord, D3 = première ligne pleine.
    move.w d3,d0
    bsr Tranche
    cmp.w #BAS,d2
    blt.s .visible
    move.l PageBord,a0
    move.w d5,d1
    add.w d1,d1
    move.w #BAS,(a0,d1.w)
    bra .finColonne
.visible
    move.w (a5),d0
    sub.w -2(a5),d0
    cmp.w #63,d0
    ble.s .descend
    moveq #63,d0
.descend
    cmp.w #-63,d0
    bge.s .monte
    moveq #-63,d0
.monte
    add.w #63,d0
    add.w d0,d0
    lea Bords,a4
    adda.w (a4,d0.w),a4
    ; Colonne entièrement visible : les trois aplats sont contigus.
    ; Éviter les sept cadrages du chemin général. D2, D3 = bords haut et bas.
    cmp.w #HAUT,d2
    blt .coupee
    cmp.w #BAS-E3,d3
    bgt .coupee
    move.w d3,d0
    add.w d0,d0
    lea Lignes,a0
    move.w (a0,d0.w),d0
    lea (a6,d0.w),a0
    moveq #-1,d6
    moveq #-1,d7
NeigeY set 0
    rept E1
    movem.l d6-d7,NeigeY(a0)
NeigeY set NeigeY+160
    endr
    move.l #$0000ffff,d6
    rept E2-E1
    movem.l d6-d7,NeigeY(a0)
NeigeY set NeigeY+160
    endr
    moveq #0,d6
    rept E3-E2
    movem.l d6-d7,NeigeY(a0)
NeigeY set NeigeY+160
    endr
    ; Du bas vers le haut, pour que chaque ombre vienne après la surface
    ; qu'elle recouvre. Le même masque commande les quatre épaisseurs.
    move.w d3,d1
    sub.w d2,d1
    beq .profonde
    add.w d1,d1
    adda.w d1,a4
    lsr.w #1,d1
    subq.w #1,d1
.pente
    lea -160(a0),a0
    move.w -(a4),d0
    swap d0
    move.w (a4),d0
    or.l d0,(a0)
    or.l d0,4(a0)
    not.w d0
    and.w d0,E1*160(a0)
    and.w d0,E2*160+2(a0)
    and.w d0,E3*160+4(a0)
    dbra d1,.pente
    bra .profonde
.coupee
    move.w d2,d0
    move.w d3,d1
    move.l a4,a3
    bsr Lisere
    ; Chaque couche se remplit droit, puis son bord haut suit la pente en
    ; éteignant un plan de la couche précédente.
    move.w d3,d0
    move.w d3,d1
    addq.w #E1,d1
    moveq #-1,d6
    moveq #-1,d7
    bsr Bloc
    move.w d2,d0
    addq.w #E1,d0
    move.w d3,d1
    addq.w #E1,d1
    move.l a4,a3
    bsr Ombre
    move.w d3,d0
    addq.w #E1,d0
    move.w d3,d1
    addq.w #E2,d1
    clr.w d6
    swap d6
    bsr Bloc
    addq.l #2,a6
    move.w d2,d0
    addq.w #E2,d0
    move.w d3,d1
    addq.w #E2,d1
    move.l a4,a3
    bsr Ombre
    subq.l #2,a6
    move.w d3,d0
    addq.w #E2,d0
    move.w d3,d1
    add.w #E3,d1
    moveq #0,d6
    bsr Bloc
    addq.l #4,a6
    move.w d2,d0
    add.w #E3,d0
    move.w d3,d1
    add.w #E3,d1
    move.l a4,a3
    bsr Ombre
    subq.l #4,a6
.profonde
    ; Neige profonde. Sous l'ancien bord de cette page rien n'a bougé : les
    ; acteurs ne descendent pas si bas, les éclats sont effacés.
    move.w d3,d0
    add.w #E3,d0
    move.l PageBord,a0
    move.w d5,d1
    add.w d1,d1
    adda.w d1,a0
    move.w (a0),d1
    bpl.s .neige
    move.w #BAS,d1
.neige
    move.w d0,(a0)
    addq.w #8,(a0)
    ; Un motif posé plus bas, à droite, déborde sur cette colonne.
    move.w 2(a5),d6
    cmp.w 4(a5),d6
    bge.s .voisin
    move.w 4(a5),d6
.voisin
    addq.w #8,d6
    cmp.w (a0),d6
    ble.s .borne
    move.w d6,(a0)
.borne
    moveq #0,d6
    tst.w Joue
    beq.s .tout
    cmp.w #-40,Front
    ble.s .partiel
    ; La vague mord plus bas dans la pente, près du front seulement.
    move.w d5,d6
    lsl.w #4,d6
    sub.w #4,d6
    cmp.w Front,d6
    bgt.s .partiel0
    add.w #34,(a0)
.partiel0
    moveq #0,d6
    bra.s .partiel
.tout
    move.w #BAS,(a0)
.partiel
    clr.w d7
    swap d7
    bsr Bloc
.finColonne
    addq.l #8,a6
    addq.w #1,d5
    cmp.w #20,d5
    blo .colonne
    ; Éclats lilas dans la neige profonde : ils donnent la vitesse.
    move.l VueX,d6
    move.w d6,d5
    asr.l #4,d6
    mulu #45,d6                ; pas constant entre éclats, modulo 64
    neg.w d5
    and.w #15,d5
    moveq #0,d2
    tst.w d5
    bne.s .aligne
    moveq #16,d5
    moveq #8,d2
.aligne
    ; Tous les éclats de cette image ont le même décalage horizontal.
    ; D2 = position de la colonne en octets, D3-D4 = masque sur deux groupes.
    move.l #$fe000000,d3
    moveq #15,d1
    and.w d5,d1
    lsr.l d1,d3
    move.l d3,d4
    swap d4
    move.l PageEclats,a4
    lea 2(a4),a1
    lea Lignes,a3
    move.l Dos,a2
    lea Cotes,a5
    moveq #17,d7
.eclat
    add.w #45,d6
    moveq #63,d0
    and.w d6,d0
    addq.l #2,a5
    ; Partir du plus bas des deux bords : l'éclat reste sous une arête vive.
    move.w (a5),d1
    cmp.w 2(a5),d1
    bge.s .plusBas
    move.w 2(a5),d1
.plusBas
    add.w d1,d0
    add.w #E3+4,d0
    cmp.w #BAS-1,d0
    bge.s .sans
    cmp.w #HAUT,d0
    blt.s .sans
    cmp.w Front,d5
    ble.s .sans
    add.w d0,d0
    move.w (a3,d0.w),d0
    add.w d2,d0
    move.w d0,(a1)+          ; pour l'effacement au passage suivant
    lea (a2,d0.w),a0
    or.w d3,12(a0)
    or.w d4,4(a0)
.sans
    addq.w #8,d2
    add.w #16,d5
    dbra d7,.eclat
    move.l a1,d0
    sub.l a4,d0
    lsr.w #1,d0
    subq.w #1,d0
    move.w d0,(a4)
    bra Acteurs
QuartDe dc.b 0,0,0,0,0,2,2,2,2,2,4,4,4,4,4,6,6,6,6,6

; Panorama de la colonne D5, depuis la fin de son quart jusqu'à la ligne D0
; exclue. A6 = colonne dans la page. Détruit D0-D1, D4, D6 et A0-A2.
Tranche
    cmp.w #BAS,d0
    ble.s .dans
    move.w #BAS,d0
.dans
    moveq #0,d1
    move.b QuartDe(pc,d5.w),d1
    lea FondBas,a0
    move.w d0,d6
    sub.w (a0,d1.w),d6
    ble.s .rien
    ; Source et destination ont le même pas. Les deux adresses
    ; pointent juste après la dernière ligne copiée.
    add.w d0,d0
    lea Lignes,a2
    move.w (a2,d0.w),d1
    lea (a6,d1.w),a1
    move.w d5,d4
    lsl.w #3,d4
    add.w ColFond,d4
    cmp.w #160,d4
    blo.s .dedans
    sub.w #160,d4
.dedans
    add.w d4,d1
    move.l PhaseFond,a0
    adda.w d1,a0
    move.w d6,d4
    add.w d6,d6
    add.w d4,d6
    lsl.w #2,d6                ; deux MOVE.L, douze octets par ligne
    neg.w d6
    lea FinTranche,a2
    jmp (a2,d6.w)
.rien
    rts
TS set -H_PAYS*PAS_FOND
TE set -H_PAYS*160
    rept H_PAYS
    move.l TS(a0),TE(a1)
    move.l TS+4(a0),TE+4(a1)
TS set TS+PAS_FOND
TE set TE+160
    endr
FinTranche
    rts

; Bande de cinq colonnes sur toute la hauteur. On y entre selon la hauteur.
; Les déplacements négatifs tiennent sur 16 bits.
LS set -H_PAYS*PAS_FOND
LE set -H_PAYS*160
    rept H_PAYS
    movem.l LS(a0),d0-d7/a2-a3
    movem.l d0-d7/a2-a3,LE(a1)
LS set LS+PAS_FOND
LE set LE+160
    endr
FinBande
    rts

; Les quatre façons de répartir les cinq colonnes de part et d'autre
; du bord de la source. D7 = nombre de blocs de huit lignes moins un.
Raccord macro
.serie\@
Lr set -8*160
    rept 8
    movem.l Lr(a0),\2
    movem.l Lr+\1*8-160(a0),\3
    movem.l d0-d6/a2-a4,Lr(a1)
Lr set Lr+160
    endr
    lea -8*160(a0),a0
    lea -8*160(a1),a1
    dbra d7,.serie\@
    rts
    endm
Raccords
    dc.w .quatre-Raccords,.trois-Raccords,.deux-Raccords,.un-Raccords
.quatre
    Raccord 4,d0-d6/a2,a3-a4
.trois
    Raccord 3,d0-d5,d6/a2-a4
.deux
    Raccord 2,d0-d3,d4-d6/a2-a4
.un
    Raccord 1,d0-d1,d2-d6/a2-a4

; Cadrage commun : D0 à D1 exclu, A3 masques. Saute la ligne si vide.
Cadre macro
    cmp.w #BAS,d1
    ble.s .c1\@
    move.w #BAS,d1
.c1\@
    cmp.w #HAUT,d0
    bge.s .c2\@
    sub.w #HAUT,d0
    add.w d0,d0
    suba.w d0,a3
    moveq #HAUT,d0
.c2\@
    sub.w d0,d1
    ble.s .rien
    subq.w #1,d1
    add.w d0,d0
    lea Lignes,a0
    move.w (a0,d0.w),d0
    lea (a6,d0.w),a0
    endm
Lisere
    Cadre
.ligne
    move.w (a3),d0
    swap d0
    move.w (a3)+,d0
    or.l d0,(a0)+
    or.l d0,(a0)
    lea 156(a0),a0
    dbra d1,.ligne
.rien
    rts
Ombre
    Cadre
.ligne
    move.w (a3)+,d0
    not.w d0
    and.w d0,(a0)
    lea 160(a0),a0
    dbra d1,.ligne
.rien
    rts

; D0,D1 = X,Y signés, A1 = motif à huit phases. Une pose centrée
; entre à TracePose avec A1 sur les colonnes, D4 = largeur en groupes
; et D5 = hauteur déjà rognée si Bram est planté dans la neige.
; Détruit D0-D5 et A0-A4. Conserve D6-D7 et A5-A6.
TraceMotif
    cmp.w #320,d0
    bge.s .non
    movem.w (a1)+,d4-d5
    moveq #14,d3
    and.w d0,d3
    adda.w (a1,d3.w),a1
    bra.s TracePose
.non
    rts
TracePose
    cmp.w #BAS,d1
    bge .fin
    add.w d1,d5
    cmp.w #HAUT,d5
    ble .fin
    cmp.w #BAS,d5
    ble.s .bas
    move.w #BAS,d5
.bas
    cmp.w #HAUT+CIEL_VIDE,d1
    bge.s .net
    move.l PageSale,a0
    st (a0)
.net
    add.w d1,d1
    add.w d5,d5
    and.w #$fff0,d0
    asr.w #1,d0
    move.l Dos,a0
    adda.w d0,a0
    lea Lignes,a4
    subq.w #1,d4
.col
    cmp.w #160,d0
    bhs.s .saute
    move.w (a1)+,d2
    move.w (a1)+,d3
    beq.s .vide
    lea 2(a1),a2
    adda.w (a1)+,a2
    add.w d1,d2
    cmp.w #2*HAUT,d2
    blt.s .decoupe
.tranche
    sub.w d2,d5
    ble.s .hors
    cmp.w d5,d3
    ble.s .hauteur
    move.w d5,d3
.hauteur
    add.w d2,d5
    move.w (a4,d2.w),d2
    lea (a0,d2.w),a3
    move.w .sauts(pc,d3.w),d3
    jmp .sauts(pc,d3.w)
.hors
    add.w d2,d5
    bra .suite
.decoupe
    sub.w #2*HAUT,d2
    add.w d2,d3
    ble .suite
    ; D2 = -2 fois le nombre de lignes à retirer, 10 octets par ligne.
    suba.w d2,a2
    lsl.w #2,d2
    suba.w d2,a2
    moveq #2*HAUT,d2
    bra.s .tranche
.saute
    addq.l #4,a1
.vide
    addq.l #2,a1
    bra .suite
.fin
    rts
.sauts
HtPose set 0
    rept MaxPose+1
    dc.w .suite-.sauts-HtPose*(.deux-.une)
HtPose set HtPose+1
    endr
LignePose macro
    move.w (a2),d2
    swap d2
    move.w (a2)+,d2
    rept 2
    move.l (a3),d3
    and.l d2,d3
    or.l (a2)+,d3
    move.l d3,(a3)+
    endr
    lea 152(a3),a3
    endm
.une
    LignePose
.deux
    rept MaxPose-1
    LignePose
    endr
.suite
    addq.w #8,d0
    addq.l #8,a0
    dbra d4,.col
    rts

; Bandeaux et étoile : une phase, X aligné sur 16 et rectangle entièrement
; dans la page. D0,D1 = X,Y, A1 = groupes de 10 octets par lignes,
; D4,D5 = largeur en groupes et hauteur. Détruit D0-D6 et A0-A1.
TraceFixe
    cmp.w #HAUT+CIEL_VIDE,d1
    bge.s .net
    move.l PageSale,a0
    st (a0)
.net
    add.w d1,d1
    lea Lignes,a0
    lsr.w #1,d0
    add.w (a0,d1.w),d0
    move.l Dos,a0
    adda.w d0,a0
    moveq #20,d6
    sub.w d4,d6
    lsl.w #3,d6
    subq.w #1,d4
    subq.w #1,d5
.ligne
    move.w d4,d3
.groupe
    move.w (a1),d0
    swap d0
    move.w (a1)+,d0
    rept 2
    move.l (a0),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a0)+
    endr
    dbra d3,.groupe
    adda.w d6,a0
    dbra d5,.ligne
    rts

; Grain de 2 x 2 pixels en D0,D1. A4 = 0 pour le rouge (13), sinon blanc.
; Conserve D6-D7 et A4-A6.
Grain
    cmp.w #304,d0
    bhs .rien
    sub.w #HAUT,d1
    cmp.w #BAS-HAUT-2,d1
    bhs .rien
    cmp.w #CIEL_VIDE,d1
    bge.s .net
    move.l PageSale,a0
    st (a0)
.net
    add.w #HAUT,d1
    add.w d1,d1
    lea Lignes,a0
    move.w (a0,d1.w),d1
    move.l Dos,a0
    adda.w d1,a0
    move.l #$c0000000,d2
    moveq #15,d1
    and.w d0,d1
    lsr.l d1,d2
    lsr.w #4,d0
    lsl.w #3,d0
    adda.w d0,a0
    move.w d2,d3
    swap d2
    tst.w d3
    beq.s .demi
    bsr.s .demi
    move.w d3,d2
    addq.l #8,a0
.demi
    move.w d2,d4
    swap d4
    move.w d2,d4
    or.l d4,(a0)
    or.l d4,4(a0)
    or.l d4,160(a0)
    or.l d4,164(a0)
    cmpa.w #0,a4
    bne.s .rien
    move.w d2,d0
    not.w d0
    and.w d0,2(a0)
    and.w d0,162(a0)
.rien
    rts

; D0,D1 = position du monde en 24.8, rendue en pixels d'écran. Détruit D2.
Projette
    sub.l VueMY,d1
    asr.l #4,d1
    muls #21845,d1
    swap d1
    asr.w #4,d1
    asr.l #8,d0
    sub.l VueMX,d0
    muls #21845,d0
    swap d0
    rts

Acteurs
    ; Décor derrière Bram.
    move.l VueMY,d6
    asr.l #8,d6
    lea Objets,a5
    move.w DernierObjet,d7
.objet
    move.w OT(a5),d4
    beq.s .autre
    move.l (a5),d0
    sub.l VueMX,d0
    cmp.l #1030,d0
    bgt.s .autre
    cmp.l #-90,d0
    blt.s .autre
    move.l OY(a5),d1
    sub.l d6,d1
    cmp.l #-60,d1
    blt.s .autre
    cmp.l #710,d1
    bgt.s .autre
    muls #21845,d0
    swap d0
    muls #21845,d1
    swap d1
    ; L'avalanche recouvre ce qu'elle a dépassé.
    move.w d0,d2
    add.w #14,d2
    cmp.w Front,d2
    blt.s .autre
    subq.w #1,d4
    lsl.w #3,d4
    lea Types,a0
    adda.w d4,a0
    move.l (a0)+,a1
    sub.w (a0)+,d0
    sub.w (a0),d1
    bsr TraceMotif
.autre
    lea OTaille(a5),a5
    dbra d7,.objet
    ; Le fanion reste au premier plan, même avec des cases libres.
    tst.w FanionRecord+OT
    beq.s .corde
    cmpa.l #FanionRecord+OTaille,a5
    bhs.s .corde
    lea FanionRecord,a5
    moveq #0,d7
    bra .objet
.corde
    bsr DessineCorde
    bsr DessineVisiteur
    ; Écharpe : un grain par maille. Elle disparaît avec la tête.
    cmp.w #M_OURS,Monture
    bhs.s .sansEcharpe
    tst.w Plante
    bne.s .sansEcharpe
    lea Points+PE,a5
    suba.l a4,a4
    moveq #NbEcharpe-1,d7
.maille
    movem.l (a5),d0-d1
    bsr Projette
    subq.w #1,d1
    bsr Grain
    lea 16(a5),a5
    dbra d7,.maille
.sansEcharpe
    move.w Repit,d0
    and.w #4,d0
    bne .eclipse
    move.w PoseVue,d0
    lea Bram,a1
    lsl.w #2,d0
    adda.l (a1,d0.w),a1
    movem.w (a1)+,d0-d1/d4-d5
    add.w #BRAM_X-48,d0
    move.l AncreY,d2
    sub.l VueMY,d2
    asr.l #4,d2
    muls #21845,d2
    swap d2
    asr.w #4,d2
    add.w d2,d1
    tst.w Plante
    beq.s .entier
    ; Enfoncer Bram, puis couper le dessin au ras de la neige.
    add.w #ENFONCE,d1
    move.w Cotes+BRAM_X/8,d2
    addq.w #3,d2
    sub.w d1,d2
    ble.s .eclipse
    cmp.w d2,d5
    ble.s .entier
    move.w d2,d5
.entier
    bsr TracePose
    tst.w Lueur
    beq.s .eclipse
    tst.w Chute
    bne.s .eclipse
    ; Étoile d'or au bord du bouclier. Un seul groupe de seize pixels.
    move.l MilieuY,d1
    sub.l VueMY,d1
    asr.l #4,d1
    muls #21845,d1
    swap d1
    asr.w #4,d1
    subq.w #6,d1
    moveq #BRAM_X,d0
    moveq #1,d4
    moveq #9,d5
    lea Etoile,a1
    bsr TraceFixe
.eclipse
    ; Neige soulevée par la planche.
    lea Flocons,a5
    move.w #1,a4
    moveq #NbFlocons-1,d7
.flocon
    tst.w FV(a5)
    beq.s .eteint
    movem.l (a5),d0-d1
    bsr Projette
    ; Super vitesse : un grain de feu sur deux.
    move.w #1,a4
    tst.w Super
    beq.s .blanc
    moveq #1,d2
    and.w d7,d2
    move.w d2,a4
.blanc
    bsr Grain
.eteint
    lea FTaille(a5),a5
    dbra d7,.flocon

    ; Poudreuse entraînée devant la vague, même encore hors champ.
    tst.w Joue
    beq.s .vague
    cmp.w #-58,Front
    blt.s .vague
    moveq #3,d7
    move.w #1,a4
.poudre
    move.w Images,d0
    move.w d7,d1
    mulu #13,d1
    add.w d1,d0
    and.w #31,d0
    move.w Cotes,d1
    sub.w d0,d1
    add.w Front,d0
    add.w #42,d0
    cmp.w #66,d0
    bge.s .suivante
    bsr Grain
.suivante
    dbra d7,.poudre
.vague
    ; Front de l'avalanche : une seule vague peinte, qui tangue un peu.
    cmp.w #-40,Front
    ble.s .calme
    move.w Front,d0
    ; Hauteur de la neige sous la vague, entre deux colonnes.
    move.w d0,d2
    sub.w #26,d2
    move.w d2,d3
    asr.w #4,d3
    bpl.s .gauche
    moveq #0,d3
.gauche
    cmp.w #19,d3
    ble.s .cadree
    moveq #19,d3
.cadree
    move.w d3,d4
    lsl.w #4,d4
    sub.w d4,d2
    add.w d3,d3
    lea Cotes,a0
    adda.w d3,a0
    move.w (a0)+,d1
    move.w (a0),d4
    sub.w d1,d4
    muls d2,d4
    asr.l #4,d4
    add.w d4,d1
    move.w Temps,d2
    lsr.w #2,d2
    and.w #7,d2
    subq.w #4,d2
    bpl.s .tangue
    neg.w d2
.tangue
    sub.w d2,d1
    sub.w #VAGUE_X,d0
    sub.w #VAGUE_Y,d1
    lea SprVague,a1
    bsr TraceMotif
.calme
    bra Etiquettes
VAGUE_Y equ 42                ; lignes au-dessus de la neige, au milieu
Etoile incbin "out/etoile.bin"

; Tablier de planches ou câble, par tranches de huit pixels alignées sur
; l'écran, soit 24 du monde. Le joint entre deux planches suit le terrain.
DessineCorde
    tst.w CordeN
    beq .fin
    move.l CordeX,d5
    lsl.l #4,d5
    sub.l VueMX,d5            ; début, en pixels du monde
    cmp.l #960,d5
    bge .fin
    move.w CordeN,d1
    lsl.w #4,d1
    ext.l d1
    add.l d5,d1               ; fin
    ble .fin
    cmp.l #960,d1
    ble.s .large
    move.l #960,d1
.large
    ; D6 = première tranche dont le milieu, à 12, est sur la corde.
    moveq #0,d6
    move.l d5,d0
    add.l #11,d0
    bmi.s .place
    divu #24,d0
    move.w d0,d6
.place
    add.w #11,d1
    ext.l d1
    divu #24,d1
    sub.w d6,d1
    ble .fin
    subq.w #1,d1
    move.w d1,d7
    ; Trois rangées, joint compris.
    move.w VueX+2,d0
    neg.w d0
    and.w #7,d0
    move.w #$80,d1
    lsr.w d0,d1
    move.b d1,d0
    lsl.w #8,d0
    move.b d1,d0
    move.w d0,d1
    swap d1
    move.w d0,d1
    move.l d1,d2
    and.l #$ff000000,d2
    lea Planches,a0
    cmp.w #2,CordeType
    bne.s .bois
    lea Brins,a0
    moveq #0,d1
    moveq #0,d2
.bois
    not.l d1
    lea Rangees,a1
    moveq #2,d3
.rangee
    move.l (a0)+,d0
    and.l d1,d0
    or.l d2,d0
    move.l d0,(a1)+
    dbra d3,.rangee
    ; D0-D2 = rangées, D5 = abscisse dans la corde, A3 = colonne d'écran.
    moveq #0,d0
    move.w d6,d0
    mulu #24,d0
    add.l #12,d0
    sub.l d5,d0
    move.l d0,d5
    lsr.w #1,d6
    scs d0
    neg.b d0
    ext.w d0
    lsl.w #3,d6
    add.w d0,d6
    move.l Dos,a3
    adda.w d6,a3
    lea CordeP,a1
    lea Lignes,a2
    move.l VueMY,a6
    movem.l Rangees,d0-d2
.tranche
    move.w d5,d6
    lsr.w #4,d6
    cmp.w CordeN,d6
    bge.s .fin
    lsl.w #3,d6
    lea (a1,d6.w),a0
    move.l 8(a0),d4
    sub.l (a0),d4
    moveq #15,d6
    and.w d5,d6
    muls d6,d4
    asr.l #4,d4
    add.l (a0),d4
    sub.l a6,d4
    asr.l #4,d4
    cmp.l #HAUT*48,d4
    blt.s .suite
    cmp.l #(BAS-4)*48,d4
    bgt.s .suite
    muls #21845,d4
    swap d4
    asr.w #4,d4
    cmp.w #HAUT+CIEL_VIDE,d4
    bge.s .net
    move.l PageSale,a0
    st (a0)
.net
    add.w d4,d4
    move.w (a2,d4.w),d4
    lea (a3,d4.w),a0
    movep.l d0,0(a0)
    movep.l d1,160(a0)
    movep.l d2,320(a0)
.suite
    addq.l #1,a3
    move.w a3,d4
    btst #0,d4
    bne.s .impair
    addq.l #6,a3
.impair
    add.w #24,d5
    dbra d7,.tranche
.fin
    rts
; Une rangée : un octet par plan. Encres 10, 9 et 1, ou 10, 9, 1 en cordage.
Planches dc.l $00ff00ff,$ff0000ff,$ff000000
Brins dc.l $00ff00ff,$ff000000,$ff000000
TexteDemo dc.b ' DEMO '
    even

; D0 = numéro de la pose d'après la monture, l'état et le cap.
Cadrage
    ; Ne changer de pose que pour un vrai mouvement : plus de trois crans
    ; d'écart. Hors rotation, rattraper la moitié de l'écart à chaque image.
    move.b Cap,d1
    move.b CapVu,d0
    sub.b d1,d0
    ext.w d0
    move.w d0,d2
    bpl.s .ecart
    neg.w d0
.ecart
    cmp.w #3,d0
    ble.s .stable
    move.w Figure,d0
    or.w Chute,d0
    or.w Monture,d0
    or.w Tourne,d0
    bne.s .exact
    asr.w #1,d2
    cmp.w #6,d2               ; jamais plus de huit degrés de retard
    ble.s .retard
    moveq #6,d2
.retard
    cmp.w #-6,d2
    bge.s .avance
    moveq #-6,d2
.avance
    add.b d2,d1
.exact
    move.b d1,CapVu
.stable
    moveq #0,d1
    move.b CapVu,d1
    cmp.w #M_OURS,Monture
    bhs CadreGeant
    cmp.w #1,Monture
    beq .belier
    cmp.w #2,Monture
    beq .corbeau
    cmp.w #3,Monture
    beq .yeti
    cmp.w #4,Monture
    beq .loup
    tst.w Plante
    bne .plante
    tst.w Chute
    bne .chute
    ; En vol, les mêmes poses que sur la neige tant que rien ne tourne.
    ; Une figure effleurée ne s'affiche pas : attendre trois pas.
    move.w Figure,d0
    beq.s .pose
    add.w d0,d0
    lea FigureT,a0
    cmp.w #3,(a0,d0.w)
    bge .vrille
.pose
    ; Garder la même articulation lorsque le bouclier passe à
    ; l'horizontale en plein tour. La réception libère Tourne.
    tst.w Tourne
    bne .vrille
    ; Un cran de pose tous les 5,6 degrés.
    ext.w d1
    addq.w #2,d1
    asr.w #2,d1
    addq.w #4,d1
    cmp.w #17,d1
    blo.s .cadre
    cmp.w #-3,d1              ; bien au-delà d'une pente : la planche s'est retournée
    blt.s .vrille
    cmp.w #19,d1
    bgt.s .vrille
    ; Pente extrême sans salto : la pose de glisse la plus penchée.
    tst.w d1
    bmi.s .montee
    moveq #16,d1
    bra.s .cadre
.montee
    moveq #0,d1
.cadre
    ; Flexion visée : ramassé tant que la direction est tenue, bosses
    ; comprises ; à demi sur une vraie réception. Un degré par image.
    moveq #3,d0
    btst #1,Dir+1
    bne.s .flexion
    tst.w Sens                ; se ramasser avant de tourner
    beq.s .droit
    cmp.w #6,Vol
    bge.s .flexion
.droit
    moveq #2,d0
    tst.w Tasse
    bne.s .flexion
    moveq #0,d0
.flexion
    cmp.w Flexion,d0
    beq.s .flechi
    bgt.s .plie
    subq.w #1,Flexion
    bra.s .flechi
.plie
    addq.w #1,Flexion
.flechi
    move.w Flexion,d0
    mulu #17,d0
    add.w d1,d0
    add.w #PoseGlisse,d0
    rts
.vrille
    moveq #0,d1
    move.b CapVu,d1
    move.w Figure,d0
    beq.s .salto
    add.w d0,d0
    lea FigureT,a0
    cmp.w #3,(a0,d0.w)
    blt.s .salto
    move.w Figure,d0
    ; Seize caps décalés de 15 degrés, puis l'image de transition.
    subq.w #1,d0
    mulu #17,d0
    add.w #PoseFsaisie,d0
    sub.w #11,d1
    addq.w #8,d1
    lsr.w #4,d1
    and.w #15,d1
    bne.s .prise
    lea FigureT,a0
    move.w Figure,d2
    add.w d2,d2
    cmp.w #8,(a0,d2.w)
    bge.s .prise
.transition
    moveq #16,d1
.prise
    add.w d1,d0
    rts
.salto
    move.w #3,Flexion         ; en sortir ramassé, puis se déplier
    moveq #24,d2
    bsr.s .tour
    add.w #PoseVrille,d0
    rts
.chute
    moveq #16,d2
    bsr.s .tour
    add.w #PoseChute,d0
    rts
.plante
    ; Tête dans la neige : le bouclier gigote.
    moveq #1,d0
    btst #3,Temps+1
    beq.s .gigote
    moveq #0,d0
.gigote
    add.w #PoseChute+8,d0
    rts
.tour
    mulu d2,d1
    add.w #128,d1
    lsr.w #8,d1
    cmp.w d2,d1
    blo.s .ok
    moveq #0,d1
.ok
    move.w d1,d0
    rts
.yeti
    move.w #PoseYeti,d2
    moveq #4,d3
    tst.w Appui
    bne.s .marche
    cmp.w #8,Vol
    blt.s .marche
    moveq #16,d2
    bsr.s .tour
    add.w #PoseBoule,d0
    rts
.loup
    move.w #PoseLoup,d2
    moveq #6,d3
.marche
    ; Quatre inclinaisons, D3 phases, figées pattes tendues en l'air.
    ext.w d1
    addq.w #4,d1
    asr.w #3,d1
    bpl.s .m1
    moveq #0,d1
.m1
    cmp.w #3,d1
    ble.s .m2
    moveq #3,d1
.m2
    moveq #0,d0
    tst.w Appui
    beq.s .m3
    move.w Temps,d0
    lsr.w #2,d0
    and.l #$ffff,d0
    divu d3,d0
    swap d0
.m3
    lsl.w #2,d0
    add.w d1,d0
    add.w d2,d0
    rts
.belier
    ext.w d1
    addq.w #4,d1
    asr.w #3,d1
    addq.w #1,d1
    bpl.s .b1
    moveq #0,d1
.b1
    cmp.w #4,d1
    ble.s .b2
    moveq #4,d1
.b2
    ; En l'air le galop se fige, pattes tendues.
    moveq #0,d0
    tst.w Appui
    beq.s .fige
    move.w Temps,d0
    lsr.w #2,d0
    and.l #$ffff,d0
    divu #6,d0
    swap d0
.fige
    mulu #5,d0
    add.w d1,d0
    add.w #PoseBelier,d0
    rts
.corbeau
    ext.w d1
    addq.w #4,d1
    asr.w #3,d1
    addq.w #1,d1
    bpl.s .c1
    moveq #0,d1
.c1
    cmp.w #2,d1
    ble.s .c2
    moveq #2,d1
.c2
    moveq #1,d0
    tst.b Tenu
    beq.s .plane
    move.w Temps,d0
    lsr.w #2,d0
    and.l #$ffff,d0
    divu #6,d0
    swap d0
.plane
    mulu #3,d0
    add.w d1,d0
    add.w #PoseCorbeau,d0
    rts

; Voyants au menu et dans les leçons. Or pendant l'appui,
; y compris un appui bref déjà relâché au dessin de cette image.
Temoin
    move.l Dos,a1
    move.l PageSale,a0
    st (a0)
    lea 29*160+8(a1),a1
    tst.w Etat
    bne.s .montre
    lea 10*160(a1),a1
.montre
    lea ModTouches,a0
    lea BitsTouches,a4
    move.w #160,d3
    moveq #3,d6
.dir
    move.b (a4)+,d2
    btst d2,Entrees
    seq d5
    moveq #0,d7
    bsr EcritTexte
    dbra d6,.dir
    tst.b Entrees
    spl d5
    moveq #4,d7
    bra EcritTexte

; D0 = Y, A1 = bandeau.
Bandeau
    move.w d0,d1
    movem.w (a1)+,d0/d4-d5
    bra TraceFixe
; Dernières valeurs peintes sur chaque page, hors de la sauvegarde de
; niveau. A6 reste réservé à la barre jusqu'à la fin des jauges.
BRRunes equ 0
BRNiveau equ 2
BRVies equ 4
BRFlammes equ 6
BRCoeurs equ 8
BRFront equ 10
BRSelle equ 12
BRAmis equ 14
BRTaille equ 16
Etiquettes
    lea MemBarres,a6
    cmp.l #Sale,PageSale
    beq.s .page
    lea BRTaille(a6),a6
.page
    tst.w RestaureBarre
    beq.s .prete
    subq.w #1,RestaureBarre
    moveq #-1,d0
    move.l d0,BRRunes(a6)
    move.l d0,BRVies(a6)
    move.l d0,BRCoeurs(a6)
    move.l d0,BRSelle(a6)
    lea Barre,a0
    move.l Dos,a1
    move.w #HAUT*40-1,d0
.barre
    move.l (a0)+,(a1)+
    dbra d0,.barre
.prete
    ; Collé seulement quand le ciel vient d'être recopié sur cette page.
    tst.w Epargne
    bne.s .colle
    move.l Voulu,d0
    move.l PageBan,a0
    move.l d0,(a0)
    beq.s .colle
    move.l d0,a1
    cmp.l Exercice,d0
    bne.s .image
    lea 12(a1),a0
    move.l Dos,a1
    lea 18*160+24(a1),a1
    move.w #160,d3
    moveq #0,d5
    moveq #27,d7
    bsr EcritTexte
    bra.s .colle
.image
    move.l PageSale,a0
    move.w (a0),-(sp)
    moveq #14,d0
    cmpa.l #BanLogo,a1
    bne.s .nom
    moveq #HAUT,d0
.nom
    bsr Bandeau
    move.l PageSale,a0
    move.w (sp)+,(a0)
.colle
    tst.w Joue
    bne .etat
    cmp.w #2,Etat
    beq.s .bilan
    tst.w Choix
    beq.s .titre
    move.w #138,d0
    bsr MontrePanneau
    bra.s .depart
.titre
    ; Quatre lignes en bas, les objectifs restent dans la pause.
    move.w #155,d0
    bsr MontrePanneau
.depart
    lea BanFeu,a1
    moveq #38,d0
    bsr Bandeau
    bra .etat
.bilan
    bra Resultats
.etat
    cmp.w #3,Etat
    bne.s .pasDemo
    ; La démonstration se nomme en bas de l'écran.
    lea TexteDemo,a0
    move.l Dos,a1
    lea 188*160+56(a1),a1
    move.w #160,d3
    moveq #0,d5
    moveq #5,d7
    bsr EcritTexte
.pasDemo
    tst.w Etat
    beq.s .voyants
    tst.l Exercice
    beq.s .suite
    tst.b Entrees
    beq.s .suite
.voyants
    bsr Temoin
.suite
    cmp.w #1,Etat
    bne.s .chaine
    bsr IndicationVol
    bsr AfficheSecours
.chaine
    ; Chaîne en cours, sous le bandeau.
    tst.w Joue
    beq.s .sansChaine
    tst.w Combo
    beq.s .sansChaine
    move.b Combo+1,d0
    add.b #'0',d0
    lea TexteGain,a0
    move.b #'X',(a0)
    move.b d0,1(a0)
    moveq #2,d7
    ; Centrer au groupe de seize pixels, sous le ciel conservé.
    move.w d7,d0
    addq.w #3,d0
    lsr.w #2,d0
    lsl.w #3,d0
    neg.w d0
    add.w #80,d0
    move.l Dos,a1
    adda.w d0,a1
    lea (HAUT+CIEL_VIDE+1)*160(a1),a1
    move.w #160,d3
    moveq #0,d5
    subq.w #1,d7
    move.l a1,-(sp)
    bsr EcritTexte
    move.l (sp)+,a1
    ; Jauge de 16 pixels en or sur fond sombre, sous la ligne de texte.
    move.w Fenetre,d0
    mulu #26,d0
    lsr.w #8,d0
    addq.w #1,d0
    moveq #-1,d1
    lsr.w d0,d1
    move.w d1,8*160(a1)
    not.w d1
    move.w d1,8*160+2(a1)
    clr.w 8*160+4(a1)
    move.w d1,8*160+6(a1)
.sansChaine
    ; Les compteurs changent peu : sur les deux pages au départ, ensuite
    ; une image sur quatre en moyenne.
    tst.w BRNiveau(a6)
    bmi.s .compteurs
    ; Dès le décompte d'un saut, montrer le nouveau total sur les deux pages.
    cmp.w #39,DureeGain
    bhs.s .compteurs
    move.w Images,d0
    and.w #6,d0
    bne .jauges
.compteurs
    ; Les totaux d'une campagne dépassent la largeur de la barre.
    ; Garder toutes les unités dans la pause et le bilan.
    move.l Score,d6
    cmp.l #999999,d6
    bls.s .tient
    move.l d6,d0
    lea Ligne+12,a1
    moveq #11,d1
    bsr Chiffre
    lea Ligne+4,a0
    move.b #'K',5(a0)
    cmp.l #100000000,d6
    blo.s .milliers
    lea Ligne+1,a0
    move.b #'M',5(a0)
.milliers
    move.l Dos,a1
    lea 2*160+1(a1),a1
    moveq #5,d7
    bsr CompteurCourt
    bra.s .runes
.tient
    divu #1000,d6
    move.l d6,-(sp)
    move.l Dos,a0
    lea 2*160+9(a0),a0
    moveq #2,d7
    bsr Nombre
    move.l (sp)+,d6
    swap d6
    move.l Dos,a0
    lea 2*160+24(a0),a0
    moveq #2,d7
    bsr Nombre
.runes
    moveq #0,d6
    move.w Runes,d6
    cmp.w BRRunes(a6),d6
    beq.s .niveau
    move.w d6,BRRunes(a6)
    cmp.w #999,d6
    bls.s .unites
    move.l d6,d0
    lea Ligne+5,a1
    moveq #4,d1
    bsr Chiffre
    lea Ligne,a0
    move.b #'K',2(a0)
    move.l Dos,a1
    lea 2*160+49(a1),a1
    moveq #2,d7
    bsr CompteurCourt
    bra.s .niveau
.unites
    move.l Dos,a0
    lea 2*160+57(a0),a0
    moveq #2,d7
    bsr Nombre
.niveau
    move.w Niveau,d6
    bne.s .numero
    moveq #1,d6
.numero
    cmp.w BRNiveau(a6),d6
    beq.s .vies
    move.w d6,BRNiveau(a6)
    move.l Dos,a0
    lea 2*160+89(a0),a0
    moveq #1,d7
    bsr Nombre
.vies
    move.w Vies,d6
    cmp.w BRVies(a6),d6
    beq.s .jauges
    move.w d6,BRVies(a6)
    move.l Dos,a0
    lea 2*160+97(a0),a0
    moveq #0,d7
    bsr Nombre
.jauges
    ; À pied, remplir la barre d'or depuis le dernier palier de runes.
    ; À dos de bête, y compter le temps restant et les compagnons.
    moveq #0,d0
    moveq #0,d2
    tst.w Monture
    bne.s .monte
    move.w PasRunes,d0
    beq.s .selle
    sub.w ButRunes,d0
    add.w Runes,d0
    ble.s .vide
    lsl.l #4,d0
    divu PasRunes,d0
    moveq #16,d1
    sub.w d0,d1
    moveq #-1,d0
    lsl.w d1,d0
    bra.s .selle
.vide
    moveq #0,d0
    bra.s .selle
.monte
    move.w Selle,d0
    lsl.l #4,d0
    subq.l #1,d0
    divu DureeSelle,d0
    moveq #15,d1
    sub.w d0,d1
    moveq #-1,d0
    lsl.w d1,d0
    tst.w Compagnons
    beq.s .selle
    move.w #$3800,d2
    cmp.w #2,Compagnons
    blo.s .selle
    move.w #$3838,d2
.selle
    cmp.w BRSelle(a6),d0
    bne.s .redessine
    cmp.w BRAmis(a6),d2
    beq .flammes
.redessine
    move.w d0,BRSelle(a6)
    move.w d2,BRAmis(a6)
    move.l Dos,a0
    lea 4*160+64(a0),a0
    move.w d0,d3
    not.w d3
    move.w d2,d4
    and.w #$1010,d4
    move.w d2,d1
    lsl.w #1,d1
    or.w d2,d1
    lsr.w #1,d2
    or.w d1,d2
SL set 0
    rept 3
    move.w d3,SL+160(a0)
    move.w d0,SL+162(a0)
    move.w d0,SL+166(a0)
SL set SL+160
    endr
    move.w d4,12(a0)
    move.w d4,14(a0)
    move.w d4,4*160+12(a0)
    move.w d4,4*160+14(a0)
    move.w d2,2*160+12(a0)
    move.w d2,2*160+14(a0)
    and.w #$3838,d2
    move.w d2,160+12(a0)
    move.w d2,160+14(a0)
    move.w d2,3*160+12(a0)
    move.w d2,3*160+14(a0)
.flammes
    ; Trois flammes : dorées quand elles sont chargées, pâles sinon. Pleines,
    ; elles clignotent : Espace est prêt.
    move.w Souffles,d0
    cmp.w #CHARGES,d0
    blt.s .charge
    btst #2,Images+1
    beq.s .charge
    moveq #0,d0
.charge
    cmp.w BRFlammes(a6),d0
    beq .mode
    move.w d0,BRFlammes(a6)
    mulu #28,d0
    lea Flammes,a1
    lea (a1,d0.w),a2
    lea CHARGES*28(a1),a1
    move.l Dos,a0
    lea 3*160+32(a0),a0
    moveq #6,d1
.flamme
FL set 0
    rept 2
    move.w (a1)+,d0
    move.w (a2)+,d2
    move.w d0,FL+6(a0)
    move.w d2,FL+2(a0)
    eor.w d0,d2
    move.w d2,FL+4(a0)
    not.w d0
    move.w d0,FL(a0)
FL set FL+8
    endr
    lea 160(a0),a0
    dbra d1,.flamme
.mode
    tst.l Exercice
    bne JaugeEcole
    ; Trois cœurs, par moitiés. Les emplacements vides restent visibles.
    ; Le dernier cœur pulse du rouge au blanc sans disparaître.
    moveq #0,d3
    move.w Vie,d0
    cmp.w #2,d0
    bgt.s .vie
    btst #3,Images+1
    beq.s .vie
    moveq #-1,d3
.vie
    move.w d0,d2
    sub.w d3,d2
    add.w d0,d2               ; deux états par demi-cœur, selon le clignotement
    cmp.w BRCoeurs(a6),d2
    beq .avance
    move.w d2,BRCoeurs(a6)
    mulu #28,d0
    lea Coeurs,a1
    adda.w d0,a1
    move.l Dos,a0
    lea 3*160+104(a0),a0
    lea Coeurs+6*28,a2
    moveq #6,d1
.coeur
    move.l (a1)+,d0
    move.l (a2)+,d2
    move.l d0,d4
    not.l d4
    or.l d3,d4
    and.l d4,d2
    move.w d2,10(a0)
    move.w d0,12(a0)
    move.w d0,14(a0)
    swap d0
    swap d2
    move.w d2,2(a0)
    move.w d0,4(a0)
    move.w d0,6(a0)
    lea 160(a0),a0
    dbra d1,.coeur
.avance
    ; Huit segments couvrent toute la distance au front, de 0 à 600.
    move.l PivotX,d0
    sub.l Avalanche,d0
    asr.l #8,d0
    add.w #37,d0
    divu #75,d0
    cmp.w BRFront(a6),d0
    beq.s .fin
    move.w d0,BRFront(a6)
    move.l Dos,a0
    lea 3*160+128(a0),a0
    moveq #3,d1
.jauge
    move.w #$7e7e,d2
    tst.w d0
    bgt.s .reste
    moveq #0,d2
    bra.s .allume
.reste
    cmp.w #1,d0
    bne.s .allume
    move.w #$7e00,d2
.allume
JL set 0
    rept 5
    move.w d2,JL+4(a0)
    move.w d2,JL+6(a0)
JL set JL+160
    endr
    subq.w #2,d0
    addq.l #8,a0
    dbra d1,.jauge
.fin
    rts

; A0 = nombre abrégé, A1 = écran, D7 = longueur moins un.
CompteurCourt
    move.w #160,d3
    moveq #-1,d5
    bra EcritTexte

; D6.W écrit vers la gauche en D7+1 chiffres depuis l'octet A0.
Nombre
.chiffre
    and.l #$ffff,d6
    divu #10,d6
    swap d6
    move.w d6,d0
    lsl.w #3,d0
    lea Chiffres,a1
    adda.w d0,a1
    move.l a0,a2
    moveq #7,d1
.ligne
    move.b (a1)+,d0
    move.b #$ff,(a2)
    move.b d0,2(a2)
    move.b d0,4(a2)
    move.b d0,6(a2)
    lea 160(a2),a2
    dbra d1,.ligne
    swap d6
    ; Octet précédent : gauche du groupe, puis droite du groupe voisin.
    move.l a0,d0
    btst #0,d0
    beq.s .pair
    subq.l #1,a0
    dbra d7,.chiffre
    rts
.pair
    subq.l #7,a0
    dbra d7,.chiffre
    rts

; Une ligne de bilan à la place du score, une ligne de commandes au pied
; de la piste. Haut seul révèle les détails tant qu'il est maintenu.
Resultats
    lea Entete,a0
    move.l Dos,a1
    move.w #HAUT*40-1,d0
.haut
    move.l (a0)+,(a1)+
    dbra d0,.haut
    lea ChoixFin,a0
    moveq #0,d0
    tst.l Exercice
    beq.s .descente
    lea 17*160(a0),a0
    moveq #4,d0
    tst.w Reussis
    beq.s .aide
    addq.w #1,d0
    bra.s .aide
.descente
    moveq #7,d0
    tst.w Victoire
    bne.s .aide
    moveq #6,d0
    tst.w Vies
    beq.s .aide
    lea 2*17*160(a0),a0
    move.w Vies,d0
    addq.w #8,d0
.aide
    move.l Dos,a1
    lea 183*160(a1),a1
    move.w #17*40-1,d1
.bas
    move.l (a0)+,(a1)+
    dbra d1,.bas
    mulu #10,d0
    lea CausesCourtes,a0
    adda.w d0,a0
    move.l Dos,a1
    lea 2*160+8(a1),a1
    move.w #160,d3
    moveq #0,d5
    moveq #9,d7
    bsr EcritTexte
    move.l Score,d0
    lea Ligne+10,a1
    moveq #9,d1
    bsr Chiffre
    lea Ligne,a0
    move.l Dos,a1
    lea 2*160+56(a1),a1
    moveq #-1,d5
    moveq #9,d7
    bsr EcritTexte
    move.l Metres,d0
    lea Ligne+6,a1
    moveq #5,d1
    bsr Chiffre
    lea Ligne,a0
    move.l Dos,a1
    lea 2*160+120(a1),a1
    moveq #5,d7
    bsr EcritTexte
    tst.w Attente
    bne.s .fin
    btst #0,Entrees
    beq.s .fin
    ; Deux moitiés de cinq lignes. Garder la silhouette au milieu.
    move.l PageSale,a0
    st (a0)
    lea Panneau,a0
    move.l Dos,a1
    lea 15*160+24(a1),a1
    moveq #48,d7
    bsr CopiePanneau
    move.l Dos,a1
    lea 121*160+24(a1),a1
    moveq #47,d7
    bsr CopiePanneau
    tst.w Victoire
    bne.s .fin
    tst.l Exercice
    beq ConseilFin
.fin
    rts
