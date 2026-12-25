; Valbrume III, physique à 50 Hz sur ST PAL. Voir README.md.
    include "../../sdk/asm/common/ikbd.i"
    include "../../sdk/asm/common/ym.i"
    include "../../sdk/asm/common/pal.i"
HAUT equ 12
BAS equ 200
PAS_FOND equ 160           ; même pas que la page vidéo
H_FOND equ BAS-HAUT
CIEL_VIDE equ 30           ; lignes du panorama sans aucune montagne
H_PAYS equ H_FOND-CIEL_VIDE
    include "out/pistes.i"
    include "out/poses.i"
NG_IKBD_ETAT equ 1
NG_IKBD_COMPACT equ 1
Depart0 equ 1600
NbFlocons equ 8
M_OURS equ 5
M_DRAGON equ 6
M_LIEVRE equ 7
DUREE_PASSAGE equ 340
FV equ 16
FTaille equ 18
    section text
    include "../../sdk/asm/common/systeme.i"

STUB equ 1                    ; la banque est vérifiée à la construction
NG_PACK_FAST equ 1
    include "../../sdk/asm/common/pack.i"
    include "../../sdk/asm/common/pack_move.i"
    include "../../sdk/asm/common/interleave.i"
Demarre
    NgEntreePAL Retour
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,Mix
    move.b Mix,d0
    and.b #$c0,d0
    move.b d0,Ports
    move.w #-1,Bruitage
    or.b #%00111000,d0        ; trois tons
    move.b d0,$ffff8802.w
    bsr YmMuet
    NgAligneEcran Pixels,Dos
    add.l #32000,d0
    move.l d0,Face
    lea Lignes,a0
    moveq #0,d0
    move.w #BAS,d1
.lignes
    move.w d0,(a0)+
    add.w #160,d0
    dbra d1,.lignes
    lea Banque+BANQUE_RANGE,a0
    lea Banque+BANQUE_ZONE,a1
    NgPackMove BANQUE_RANGE
    move.l a1,a0
    lea Banque,a1
    move.l #BANQUE_FLUX,d0
    bsr Decompacte
    ; Avant les panoramas, réutiliser le début de Fond comme demi-bloc.
    lea Banque,a0
    lea Fond,a1
    move.w #BANQUE_BLOC/32-1,d6
    move.w #BANQUE_NB-1,d7
    bsr NgInterleave
    ; La phase zéro de chaque panorama reste dans la banque. Les trois autres
    ; tiennent dans deux places : l'air libre et la grotte.
    lea Panoramas,a3
    lea Phases,a4
    moveq #3,d3
.contree
    move.l (a3)+,(a4)+
    lea Fond,a1
    tst.w d3
    bne.s .place
    lea FondGrotte,a1
.place
    moveq #2,d2
.phase
    move.l a1,(a4)+
    adda.l #PAS_FOND*H_PAYS,a1
    dbra d2,.phase
    dbra d3,.contree
    move.w #3,PasImage
    move.w #-1,Preparee
    moveq #3,d1
    bsr Assure
    moveq #0,d1
    bsr Assure
    move.l Dos,a0
    move.l Face,a1
    lea Barre,a2
    move.w #HAUT*40-1,d0
.barre
    move.l (a2),(a0)+
    move.l (a2)+,(a1)+
    dbra d0,.barre
    move.l #Lumieres,Lumiere
    move.w #1,Mult
    move.l #-1,Sale
    lea Bordures,a0
    moveq #39,d0
.bordures
    move.w #BAS,(a0)+
    dbra d0,.bordures
    moveq #0,d6
    bsr Initialise
    bsr PanneauTitre
    bsr Dessine
    move.l Dos,d0
    NgAfficheEcran
    NgInstalleRaster Ciel,Vbl
    move.w #$2700,sr
    NgBrancheIkbd Vecteur,Masque,Reception
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
Boucle
    tst.b Touches+1
    bne Fin
    bsr Commandes
    tst.w EnPause
    beq.s .marche
    ; Interroger le clavier une fois par trame, sans toucher à la partie
    ; ni aux deux pages du défilement.
    move.w Trames,d1
.attente
    cmp.w Trames,d1
    beq.s .attente
    bra Boucle
.marche
    ; Un pas de 20 ms par trame réellement écoulée. Les règles et
    ; fondus gardent leur rythme de trois pas, indépendant du dessin.
    move.w PasImage,d7
    subq.w #1,d7
.pas
    move.w d7,-(sp)
    bsr Pas
    addq.w #1,PhaseSuite
    cmp.w #3,PhaseSuite
    blo.s .continue
    clr.w PhaseSuite
    bsr Suite
.continue
    move.w (sp)+,d7
    dbra d7,.pas
    bsr Dessine
    ; La base du Shifter est lue au retour vertical. L'écrire pendant la
    ; trame qui précède l'échéance, puis attendre ce retour.
FinCalcul
    move.w Trames,Mesure
    moveq #1,d4              ; viser deux trames en descente
    tst.w Joue
    bne.s .avant
    moveq #2,d4              ; titre et bilan : trois trames fixes
.avant
    cmp.w Trames,d4
    ble.s .echeance
    ; Le temps libre prépare le prochain panorama, une ligne à la fois.
    moveq #1,d7
    bsr Prepare
    bra.s .avant
.echeance
    move.l Dos,d0
    NgAfficheEcran
    move.w Trames,d3
.apres
    moveq #1,d7
    bsr Prepare
    cmp.w Trames,d3
    beq.s .apres
    ; Une image lourde coûte trois trames. La rattraper dès l'image
    ; suivante, sans accumuler de retard lors du chargement d'un décor.
    move.w Trames,d0
    cmp.w #3,d0
    bls.s .duree
    moveq #3,d0
.duree
    move.w d0,PasImage
    clr.w Trames
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    addq.w #1,Images
    bra Boucle
Fin
    move.w #$2700,sr
    NgStopRaster
    NgDebrancheIkbd Vecteur,Masque
    NgRendMix Mix
    bsr YmMuet
    NgSortiePAL
Retour
    rts

Vbl
    movem.l d0-d7/a0-a2,-(sp)
    move.l Lumiere,a0
    tst.w EnPause
    beq.s .palette
    lea Lumieres,a0           ; garder le texte lisible même pendant un fondu
.palette
    movem.l (a0)+,d0-d7
    movem.l d0-d7,$ffff8240.w
    lea 32(a0),a1
    move.l a1,FinCiel
    addq.l #2,a0
    move.w (a0)+,TeinteCiel
    move.l a0,Bande
    addq.w #1,Trames
    NgArmeRaster 5
    tst.w EnPause
    bne.s .tempo
    bsr Musique
    ; En super vitesse, la musique presse le pas d'un quart.
    tst.w Super
    beq.s .tempo
    subq.w #1,Presse
    bpl.s .tempo
    move.w #3,Presse
    bsr Musique
.tempo
    movem.l (sp)+,d0-d7/a0-a2
    rte
; Le ciel change de teinte toutes les cinq lignes, jusqu'à la ligne 75.
Ciel
    ; Écrire dès la première instruction, dans la bordure gauche.
    ; Charger ensuite la teinte suivante, sauf à la dernière bande.
    move.w TeinteCiel,$ffff8240.w
    move.l a0,-(sp)
    move.l Bande,a0
    cmpa.l FinCiel,a0
    bhs.s .derniere
    move.w (a0)+,TeinteCiel
    move.l a0,Bande
    move.l (sp)+,a0
    rte
.derniere
    clr.b $fffffa1b.w
    move.l (sp)+,a0
    rte
Reception
    ; Avant de remplacer un état du manche, retenir les fronts de l'état
    ; précédent, même si tout le geste tient entre deux images.
    tst.b Paquet
    beq.s .decode
    move.w d0,-(sp)
    bsr Joystick
    move.w (sp)+,d0
.decode
    NgReceptionIkbd Touches,Paquet,Manche,,Clavier,MancheZero

; Entre deux images, conserver les appuis même si la touche est déjà
; relâchée. Les rappels IKBD reçoivent D0.W et A0, et les laissent libres
; pour l'octet suivant. Une répétition ne constitue pas un nouvel appui.
Clavier
    bclr #7,d0
    bne.s .relache
    tst.b (a0,d0.w)
    bne.s .fin
    st (a0,d0.w)
    move.b Actions(pc,d0.w),d0
    or.b d0,Impulsions
.fin
    rts
.relache
    clr.b (a0,d0.w)
    rts
Actions
    dcb.b 16,0
    dc.b 128,128,0,0,0,0,0,1,0,16,0,0,128,0,128,128
    dc.b 0,0,0,0,4,2,8,0,0,0,0,0,128,128,0,0
    dcb.b 9,0
    dc.b 32                   ; Espace ($39)
    dcb.b 14,0
    dc.b 1,0,0,4,0,8,0,0,2
    dcb.b 47,0
Joystick
    move.b Manche,d0
    or.b MancheZero,d0
    and.b #$8f,d0
    move.b d0,-(sp)
    eor.b d0,Manette
    and.b Manette,d0
    or.b d0,Impulsions
    move.b (sp)+,Manette
    rts

; D6 = état voulu, connu avant de tracer la piste : le niveau en dépend.
Initialise
    lea Variables,a0
    move.w #(FinVariables-Variables)/2-1,d0
.vide
    clr.w (a0)+
    dbra d0,.vide
    move.w d6,Etat
    ; Après un retour du glacier ou du royaume, préparer la forêt dès
    ; le départ à l'arrêt, pendant que l'ancienne contrée s'estompe.
    cmp.w #3,d6
    beq.s .piste
    moveq #0,d0
    bsr Commence
.piste
    move.w #3,Vies
    bsr Reglage
    move.w #2,RestaureBarre
    move.w Graine,Grains
    lea Objectifs,a0
    move.w SerieDefis,d0
    mulu #3*TAILLE_DEFI,d0
    adda.w d0,a0
    move.l a0,ListeDefis
    move.w #-1,Dernier
    move.l #212,Prochain
    move.w #1,PhasePiste
    ; Cycle des quatre ateliers, tiré une fois pour la montagne.
    move.w Graine,Atelier
    cmp.w #1,Etat
    bne.s .sansRecord
    tst.w Choix
    beq.s .descente
    bsr Fiche
    move.l a4,Exercice
    move.w 4(a4),Niveau
    clr.w Temps                ; mêmes pas pairs à chaque essai
    bra.s .sansRecord
.descente
    move.l RecordMetres,d0
    beq.s .sansRecord
    lsl.l #3,d0
    add.l #Depart0,d0
    move.l d0,Repere
.sansRecord
    ; Pente douce pour le départ. Partir de haut garde les ordonnées positives.
    move.l #4095*256,Hauts
    move.l #1365*256,HautsE
    ; Les deux pages repartent d'une neige à redessiner en entier.
    lea Bordures,a0
    moveq #39,d0
.bordures
    move.w #BAS,(a0)+
    dbra d0,.bordures
    move.w #129,Reste
    ; Le tronçon de lancement est calculé dans Genere.
    move.l #(Depart0*256),PivotX
    bsr Genere
    move.l #Depart0*256,d0
    bsr Sol
    move.l d1,d5
    lea Points,a0
    lea Placement,a1
    moveq #2+NbEcharpe,d7
.point
    move.l (a1)+,d0
    add.l #Depart0*256,d0
    move.l (a1)+,d1
    add.l d5,d1
    movem.l d0-d1,(a0)
    ; Seule la démonstration commence lancée. En jeu, la planche
    ; démarre au repos, ancienne position égale à la position courante.
    cmp.w #3,Etat
    bne.s .repos
    sub.l #1800,d0
    sub.l #540,d1
.repos
    movem.l d0-d1,8(a0)
    lea 16(a0),a0
    dbra d7,.point
    move.l d5,d0
    bsr Tiers
    sub.l #104*256,d0
    move.l d0,VueY
    move.l #(Depart0-420)*256,Avalanche
    move.w #480,Poussee
    cmp.w #3,Etat
    bne.s .vitesse
    move.w #1500,Poussee
.vitesse
    move.w Niveau,Mult
    bne.s .niveau
    move.w #1,Mult
.niveau
    move.w #VIE_MAX,Vie
    move.w #30,ButRunes
    move.w #30,PasRunes
    move.w #-1,Bete
    bra Physique
Placement
    dc.l 3584,-256,-3584,-256,0,-7424
    dc.l 0,-5000,-1152,-5000,-2304,-5000,-3456,-5000,-4608,-5000,-5760,-5000

; Commandes communes aux Valbrume : joystick, ou IJKL avec A Z Q S W X pour
; le feu, par position donc sur tout clavier. Espace est réservé à l'extra.
Commandes
    ; En-tête reçu juste avant la VBL : laisser finir l'octet suivant
    ; (1,28 ms). IRQ ouvertes, attente bornée même si le câble se coupe.
    tst.b Paquet
    beq.s .pret
    move.w #400,d0
.octet
    tst.b Paquet
    dbeq d0,.octet
.pret
    move.w sr,-(sp)
    ori.w #$0700,sr
    bsr Joystick
    move.b Impulsions,d5
    clr.b Impulsions
    move.b Manette,d6
    move.w (sp)+,sr
    move.b d6,d1
    or.b d5,d1
    and.b #$8f,d1
    move.b d1,Entrees
    and.b #$80,d6
    or.b Touches+$1c,d6
    or.b Touches+$10,d6
    or.b Touches+$11,d6
    or.b Touches+$1e,d6
    or.b Touches+$1f,d6
    or.b Touches+$2c,d6
    or.b Touches+$2d,d6
    sne d6
    move.b d6,Tenu
    and.b #$80,d6
    or.b d6,Entrees
    ; Seuls les nouveaux appuis déclenchent un saut, une pause ou l'extra.
    ; Les fronts saisis pendant la pause sont consommés à la reprise.
    move.b d5,d0
    and.b #$80,d0
    move.b d5,d2
    and.b #16,d2
    tst.w EnPause
    bne.s .pause
    tst.b d2
    beq.s .jeu
    cmp.w #1,Etat
    bne.s .jeu
    move.w #1,EnPause
    bsr YmMuet
    bsr PanneauPause
    bra EchangePause
.pause
    or.b d0,d2
    beq .fin
    tst.l Exercice
    beq.s .reprend
    tst.b d0
    beq.s .reprend
    bsr LisDirections
    btst #2,d1
    bne RetourMenu
    btst #3,d1
    bne LanceExercice
.reprend
    bsr EchangePause
    clr.w EnPause
    clr.w Trames
    clr.w DelaiBas
    bra Directions
.jeu
    btst #5,d5
    beq.s .direction
    bsr Declenche
.direction
    bsr Directions
    tst.w Etat
    bne.s .partie
    ; Priorité au départ, même si le manche est déjà incliné.
    btst #0,d1
    bne.s .go
    tst.b d0
    bne.s .go
    btst #5,d5
    bne.s .go
    tst.b Touches+$20
    bne LanceDemo
    bra Choisit
.go
    tst.w Choix
    bne LanceExercice
    bra .lance
.partie
    tst.b d0
    beq .fin
    cmp.w #1,Etat
    beq .joue
    cmp.w #2,Etat
    bne.s .lance
    tst.w Attente
    bne .fin
    tst.l Exercice
    bne BilanExercice
    btst #3,d1
    bne RetourMenu
    ; Gauche + feu reprend aussi la phase des pas pairs et impairs.
    btst #2,d1
    bne.s .rejoue
    tst.w Victoire
    bne.s .autre
    tst.w Vies
    bne ReprendNiveau
    bra.s .autre
.rejoue
    move.w DepartGraine,Graine
    move.w DepartTemps,Temps
    bra.s .depart
.autre
    addq.w #1,SerieDefis
    cmp.w #NbSeries,SerieDefis
    blo.s .lance
    clr.w SerieDefis
.lance
    move.w Temps,d0
    add.w d0,Graine
    move.w Graine,DepartGraine
    move.w Temps,DepartTemps
.depart
    moveq #1,d6
    bsr Initialise
    move.w #1,Joue
    rts
.joue
    tst.w Chute
    beq.s .saut
    bra Secours
.saut
    move.w #1,FeuVol
    move.w #10,Demande          ; pas courant et neuf pas de marge
.fin
    rts

; Joystick, IJKL ou flèches. Haut et bas choisissent une figure : la suivante de la
; série à chaque nouvelle poussée en vol. Gauche et droite font tourner.
; Conserve D0.
Directions
    bsr.s LisDirections
    cmp.w #1,Etat
    beq.s RegleDir
    rts
LisDirections
    move.b Entrees,d1
    and.w #15,d1
    move.b Touches+$48,d2
    or.b Touches+$17,d2
    beq.s .bas
    bset #0,d1
.bas
    move.b Touches+$50,d2
    or.b Touches+$25,d2
    beq.s .gauche
    bset #1,d1
.gauche
    move.b Touches+$4b,d2
    or.b Touches+$24,d2
    beq.s .droite
    bset #2,d1
.droite
    move.b Touches+$4d,d2
    or.b Touches+$26,d2
    beq.s .regle
    bset #3,d1
.regle
    or.b d1,Entrees
    rts
    ; D1 = directions. Détruit D1-D2.
RegleDir
    move.w Dir,d2
    move.w d1,Dir
    not.w d2
    and.w d1,d2
    btst #1,d2
    beq.s .classique
    tst.w Visiteur
    beq.s .classique
    cmp.w #80,Passage
    blo.s .classique
    cmp.w #DUREE_PASSAGE-80,Passage
    bhi.s .classique
    tst.w Appui
    beq.s .classique
    tst.w Chute
    bne.s .classique
    move.l d0,-(sp)
    bsr MonteGeant
    move.l (sp)+,d0
    rts
.classique
    tst.w Vol
    bne.s .enVol
    clr.w Manuel
    ; En descente, haut au sol sert aussi de petit saut. En l'air le
    ; joueur doit relâcher puis pousser de nouveau pour une figure.
    btst #0,d2
    beq.s .bas
    tst.w Chute
    bne.s .bas
    st d0
.bas
    ; Deux impulsions distinctes au sol. Tenir le schuss n'en donne qu'une.
    btst #1,d2
    beq .pasBas
    tst.w Appui
    beq .pasBas
    tst.w Chute
    bne .pasBas
    tst.w DelaiBas
    beq.s .premiere
    clr.w DelaiBas
    bsr Declenche
    bra.s .pasBas
.premiere
    move.w #18,DelaiBas
    bra.s .pasBas
.enVol
    ; Seule une nouvelle poussée en l'air engage la rotation. Un frein ou
    ; une accélération déjà tenus restent des commandes de glisse.
    and.w d1,Manuel
    tst.w Chute
    bne.s .pasBas
    move.w d2,d1
    and.w #12,d1
    or.w d1,Manuel
    move.w Dir,d1
    tst.w Monture
    bne.s .pasBas
    ; La relance ne peut être armée qu'une fois par saut, en redescendant.
    btst #1,d2
    beq.s .figure
    tst.w AppuiBas
    bne.s .figure
    move.l Altitude,d1
    cmp.l AltitudeAvant,d1
    bge.s .figure
    move.w Vol,AppuiBas
.figure
    move.w Dir,d1
    and.w #3,d2
    beq.s .pasBas
    move.w d2,Arme
    clr.w FigureEnCours
.pasBas
    clr.w Sens
    cmp.w #1,Etat
    bne.s .rotation
    move.w Manuel,d1
.rotation
    btst #3,d1
    beq.s .arriere
    move.w #-1,Sens
    rts
.arriere
    btst #2,d1
    beq.s .fin
    move.w #1,Sens
.fin
    rts

; Pilote de la démo. Il ne lit que l'état du jeu et avance d'un
; pas à la fois : une graine donnée redonne toujours la même descente.
Demonstration
    clr.b Tenu
    moveq #0,d1
    cmp.w #3,Etat
    bne.s .libre
    cmp.w #FinFigures-Circuit,EtapeDemo
    blo DemoSauts
    ; Sur le pont et à l'approche des bêtes, rester sur la neige.
    cmp.w #2,Monture
    bne .fin
.libre
    cmp.w #2,Monture
    bne.s .planche
    cmp.l #50*256,Altitude
    bgt .fin
    st Tenu
    bra .fin
.planche
    tst.w Appui
    beq .vol
    ; Schuss, puis saut devant un rocher, au bord d'une rampe ou d'ennui.
    moveq #2,d1
    move.l PivotX,d2
    asr.l #8,d2
    lea Solides,a2
    lea Objets,a0
    move.w DernierObjet,d3
.objet
    move.w OT(a0),d0
    tst.b (a2,d0.w)
    beq.s .autre
    move.l (a0),d0
    sub.l d2,d0
    sub.l #35,d0
    cmp.l #55,d0
    bls.s .saute
.autre
    lea OTaille(a0),a0
    dbra d3,.objet
    lsr.l #4,d2
    and.w #127,d2
    add.w d2,d2
    lea Pentes,a0
    move.w (a0,d2.w),d0
    addq.w #4,d2
    and.w #255,d2
    move.w (a0,d2.w),d2
    sub.w d0,d2
    cmp.w #2300,d2
    bge.s .saute
    move.w Temps,d0
    and.w #127,d0
    bne .fin
.saute
    tst.w Demande
    bne .fin
    move.w #3,Demande
    addq.w #1,Sauts
    bra .fin
.vol
    tst.w Chute
    bne .fin
    cmp.w #16,Vol
    bge.s .lache
    st Tenu                   ; sauter haut
.lache
    ; Près du sol, tout lâcher : le moteur redresse la planche.
    move.l PivotY,d2
    sub.l AncienY,d2          ; négatif quand il monte
    move.w Tour,d0
    bpl.s .tour
    neg.w d0
.tour
    cmp.l #34*256,Altitude
    bge.s .haut
    tst.l d2
    bpl .fin
.haut
    ; Un saut sur trois enchaîne deux figures, les autres font un tour avant.
    move.w Sauts,d3
    and.l #$ffff,d3
    divu #3,d3
    swap d3
    tst.w d3
    beq.s .serie
    cmp.w #190,d0
    bge.s .serie
    cmp.w #20,d0
    bge.s .engage
    ; N'engager un tour qu'en montant, ou de très haut.
    tst.l d2
    bmi.s .tourne
    cmp.l #110*256,Altitude
    blt.s .serie
    bra.s .tourne
.engage
    ; Trop tard pour finir : lâcher avant le quart de tour.
    cmp.w #90,d0
    bge.s .tourne
    tst.l d2
    bmi.s .tourne
    cmp.l #60*256,Altitude
    blt .fin
.tourne
    moveq #4,d1
    cmp.w #1,d3
    beq.s .fin
    moveq #8,d1
    bra.s .fin
.serie
    ; Seize pas par figure, deux de relâche, haut et bas en alternance.
    cmp.l #32*256,Altitude
    blt.s .fin
    move.w Vol,d0
    ext.l d0
    divu #18,d0
    move.w d0,d2
    swap d0
    cmp.w #16,d0
    bge.s .fin
    moveq #2,d1
    btst #0,d2
    beq.s .fin
    moveq #1,d1
.fin
    move.l PivotY,AncienY
    bra RegleDir

; Les mêmes sauts assistés qu'à la manette. Un saut sur deux est
; réservé aux figures, toutes relâchées avant de toucher la neige.
DemoSauts
    tst.w Appui
    beq.s .air
    tst.w Demande
    bne RegleDir
    tst.w PauseDemo
    bne.s .attend
    st Tenu
    move.w #3,Demande
    move.w #20,PauseDemo
    addq.w #1,Sauts
    bra RegleDir
.attend
    subq.w #1,PauseDemo
    bra RegleDir
.air
    tst.w SautVoulu
    beq RegleDir
    btst #0,Sauts+1
    beq.s .figures
    st Tenu
    bra RegleDir
.figures
    cmp.w #8,Vol
    bhs.s .haut
    st Tenu
    bra RegleDir
.haut
    cmp.w #22,Vol
    bhs.s .bas
    moveq #1,d1
    bra RegleDir
.bas
    cmp.w #25,Vol
    blo RegleDir
    cmp.w #45,Vol
    bhs RegleDir
    moveq #2,d1
    bra RegleDir

LanceDemo
    clr.w Choix
    move.w GraineDemo,Graine
    clr.w Temps
    moveq #3,d6
    bsr Initialise
    move.w #1,Joue
    move.w #3000,Vitrine
    rts

Pas
    addq.w #1,Temps
    tst.w Etat
    beq.s .rien
    cmp.w #3,Etat
    bne.s .manuel
    ; La démo dure une minute, puis le titre revient.
    subq.w #1,Vitrine
    beq.s .retour
    bsr Demonstration
    bra.s .manuel
.retour
    moveq #0,d6
    bsr Initialise
    bra PanneauTitre
.manuel
    cmp.w #2,Etat
    bne.s .actif
    tst.w Attente
    beq.s .rien
    subq.w #1,Attente
.rien
    rts
.actif
    addq.w #1,Course
    cmp.w #1,Etat
    bne.s .signal
    tst.l Exercice
    bne.s .signal
    bsr ChronoPiste
    tst.w Victoire
    bne .bilan
.signal
    tst.w SignalSaut
    beq.s .meteo
    subq.w #1,SignalSaut
.meteo
    tst.w Accalmie
    beq.s .bas
    subq.w #1,Accalmie
.bas
    tst.w DelaiBas
    beq.s .repit
    subq.w #1,DelaiBas
.repit
    tst.w Repit
    beq.s .monte
    subq.w #1,Repit
.monte
    tst.w Monture
    beq.s .saut
    tst.w Protection
    beq.s .reste
    subq.w #1,Protection
.reste
    subq.w #1,Selle
    bne.s .saut
    clr.w Compagnons
    clr.w Monture
    cmp.w #2,Niveau
    beq.s .saut
    move.w #50,Repit
.saut
    ; Saut mémorisé neuf pas avant l'appui, toléré cinq pas après.
    bsr Geants
    tst.w Demande
    beq .physique
    tst.w Appui
    beq.s .sansAppui
    ; Pendant les deux premiers pas d'une réception, les pieds peuvent
    ; encore descendre plus vite que l'impulsion. Laisser le contact
    ; absorber le choc sans consommer le saut déjà demandé.
    cmp.w #8,Tasse
    bhi .physique
.sansAppui
    subq.w #1,Demande
    cmp.w #2,Monture
    beq .physique
    cmp.w #M_DRAGON,Monture
    beq .physique
    tst.w Appui
    bne.s .bondit
    ; Le loup rebondit une fois en plein vol, le lièvre deux fois.
    cmp.w #8,Vol
    blt .physique
    cmp.w #M_LIEVRE,Monture
    bne.s .loup
    cmp.w #2,Double
    bhs .physique
    tst.w Double
    beq.s .rebond
    addq.w #1,Compteurs+2*C_TRIPLE
    lea BanTripleBond,a0
    bsr Message
    bra.s .rebond
.loup
    cmp.w #4,Monture
    bne .physique
    tst.w Double
    bne .physique
.rebond
    addq.w #1,Double
    move.l Points+PN+4,Points+PN+12
    move.l Points+PT+4,Points+PT+12
    move.l Points+PH+4,Points+PH+12
.bondit
    move.w #1,FeuVol
    move.w #1,SautVoulu
    clr.w AutoTour
    clr.w DelaiBas
    clr.w Demande
    clr.w Appui
    clr.w Tour
    clr.w SurCorde
    move.w #1,Bondit
    clr.w Vol
    move.w Monture,d1
    add.w d1,d1
    lea Bonds,a0
    moveq #0,d0
    move.w (a0,d1.w),d0
    ; Se détendre depuis le schuss donne un saut plus haut.
    tst.w Schuss
    beq.s .impulsion
    add.w #150,d0
.impulsion
    add.l d0,Points+PN+12
    add.l d0,Points+PT+12
    add.l d0,Points+PH+12
    moveq #S_SAUT,d0
    bsr Son
.physique
    bsr Assistance
    bsr Physique
    tst.w Touche
    beq .air
    tst.w Appui
    bne.s .pose
    bsr Reception2
.pose
    clr.w AppuiBas
    clr.w FeuVol
    clr.w Manuel
    clr.w Assiste
    clr.w SautVoulu
    clr.w AutoTour
    move.w #5,Appui
    clr.w Tour
    clr.w Vol
    clr.w Figure
    clr.w Arme
    clr.w Bondit
    ; Schuss : ramassé, moins de frottement.
    clr.w Schuss
    tst.w Monture
    bne.s .trace
    btst #1,Dir+1
    beq.s .trace
    move.w #1,Schuss
    ; Rester ramassé fait monter l'élan, en une demi-seconde.
    cmp.w #24,Lance
    bge.s .trace
    addq.w #1,Lance
    bra.s .glisse
.trace
    ; Debout, l'élan retombe deux fois plus vite qu'il n'est monté.
    tst.w Schuss
    bne.s .glisse
    subq.w #2,Lance
    bpl.s .glisse
    clr.w Lance
.glisse
    bsr Souffle
    bra .tete
.air
    clr.w DelaiBas
    clr.w Schuss
    addq.w #1,Vol
    cmp.w #M_DRAGON,Monture
    beq.s .ailes
    cmp.w #2,Monture
    bne.s .saute
.ailes
    clr.w Vol
.saute
    clr.w Figure
    move.w Dir,d1
    and.w #3,d1
    beq.s .appui
    tst.w Monture
    bne.s .appui
    tst.w Chute
    bne.s .appui
    cmp.w #6,Vol
    blt.s .appui
    ; La poussée doit venir en vol : le schuss tenu ne lance rien.
    ; Avancer dans la série à la première pose seulement. Un appui trop
    ; bref pour être montré ne consomme pas la figure suivante.
    and.w Arme,d1
    beq.s .appui
    lea RangBas,a0
    moveq #1,d0
    btst #1,d1
    bne.s .choisie
    lea RangHaut,a0
    moveq #4,d0
.choisie
    tst.w FigureEnCours
    bne.s .continue
    add.w (a0),d0
    addq.w #1,(a0)
    cmp.w #3,(a0)
    blo.s .retenue
    clr.w (a0)
.retenue
    move.w d0,FigureEnCours
.continue
    move.w FigureEnCours,d0
    move.w d0,Figure
    lea FigureT,a0
    add.w d0,d0
    addq.w #1,(a0,d0.w)
    cmp.w #TENUE,(a0,d0.w)
    bne.s .appui
    bsr ValideFigure
.appui
    tst.w Appui
    beq.s .tete
    subq.w #1,Appui
.tete
    tst.w Tasse
    beq.s .choc
    subq.w #1,Tasse
.choc
    tst.w Chute
    beq.s .debout
    subq.w #1,Chute
    bne.s .decor
    bsr Repart
    bra.s .decor
.debout
    tst.w TeteSol
    beq.s .decor
    bsr Tombe
.decor
    bsr Genere
    bsr Rencontres
    bsr SuitCorde
    bsr Neige
    bsr Chaine
    ; Le front accélère lentement et ne se laisse pas distancer.
    tst.w Joue
    beq .attend
    tst.l Exercice
    bne .attend
    moveq #0,d0
    move.w Poussee,d0
    tst.w Deferle
    bne .plein
    ; Rafales de cinq secondes, puis relâche. Elles ne poussent le front
    ; que s'il reste de la marge. Un sauvetage donne deux secondes de répit.
    cmp.w #1,Etat
    bne.s .normal
    move.w Voile,d1
    or.w Accalmie,d1
    bne.s .grace
    tst.w Abri
    beq.s .rafale
    subq.w #1,Abri
    bra.s .normal
.rafale
    move.w Course,d1
    and.w #768,d1
    cmp.w #512,d1
    bne.s .normal
    move.l PivotX,d1
    sub.l Avalanche,d1
    cmp.l #200*256,d1
    ble.s .normal
    add.w Rafale,d0
.normal
    cmp.w #1,Niveau           ; au premier niveau, elle ne gagne qu'à bout de vie
    beq.s .grace
    tst.w Chute
    beq.s .plein
.grace
    ; Tant qu'il reste de la vie, le front s'arrête à distance pendant une
    ; chute : de 288 à 92 pixels, même au-delà du niveau dix.
    moveq #0,d1
    move.w MargeFront,d1
    lsl.l #8,d1
    neg.l d1
    add.l PivotX,d1
    cmp.l Avalanche,d1
    bgt.s .plein
    moveq #0,d0
.plein
    add.l d0,Avalanche
    move.w Temps,d0
    and.w #7,d0
    bne.s .borne
    ; La démo montre la descente : le front y garde sa première vitesse.
    cmp.w #3,Etat
    beq.s .borne
    move.w Poussee,d1
    cmp.w LimiteFront,d1
    bhs.s .borne
    addq.w #1,Poussee
.borne
    move.l PivotX,d0
    move.l d0,d1
    sub.l #600*256,d0
    cmp.l Avalanche,d0
    ble.s .rattrape
    move.l d0,Avalanche
.rattrape
    sub.l #14*256,d1
    cmp.l Avalanche,d1
    bgt .fin
    ; En plein vol, le front passe dessous et attend la réception.
    tst.w Chute
    bne.s .prend
    tst.w SautVoulu
    bne.s .dessous
    cmp.l #40*256,Altitude
    ble.s .prend
.dessous
    move.l d1,Avalanche
    rts
.prend
    cmp.w #3,Etat
    beq .retour
    subq.w #1,Vies            ; une seule fois, quand le front a rejoint Bram
    beq.s .bilan
    ; Dans la grotte, la place de plein air contient déjà le décor
    ; suivant. Profiter du bilan pour rétablir celui du point de reprise.
    move.w Pays,d0
    bsr Commence
.bilan
    clr.w Repit               ; au bilan, Bram ne clignote plus
    clr.w Dir
    move.w #2,Etat
    clr.w Joue
    bsr MesureDistance
    bsr Defis
    move.w #50,Attente
    moveq #S_AVALANCHE,d0
    tst.w Victoire
    beq.s .finSon
    moveq #S_BUT,d0
.finSon
    bsr Son
    bra PanneauFin
.fin
    rts
.attend
    move.l PivotX,d0
    sub.l #420*256,d0
    move.l d0,Avalanche
    rts
Bonds dc.w 900,1100,0,960,920,820,0,1060

; Une impulsion prolongée engage un seul tour, même si le feu reste
; enfoncé. Dès qu'une direction horizontale intervient, le joueur reprend
; la main pour tout le reste du vol. Détruit D0-D6 et A1.
Assistance
    tst.w Lueur
    beq.s .pret
    subq.w #1,Lueur
.pret
    tst.b Tenu
    bne.s .maintient
    clr.w Maintien
    bra.s .direction
.maintient
    cmp.w #10,Maintien
    bge.s .direction
    addq.w #1,Maintien
.direction
    tst.w Manuel
    beq.s .seul
    tst.w Appui
    bne .fin
    move.w #2,AutoTour
    tst.w Tourne
    beq .fin
    ; En rotation libre, signaler chaque fenêtre de redressement. Ne
    ; compter que le sens demandé, jamais le retour d'un demi-tour.
    move.w Tour,d0
    tst.w Sens
    bpl.s .seuil
    neg.w d0
.seuil
    sub.w #190,d0
    bmi .fin
    cmp.b #12,d0
    bhi .fin
    move.w #9,Lueur
    rts
.seul
    clr.w Sens
    move.w Appui,d0
    or.w Chute,d0
    bne .fin
    cmp.w #2,AutoTour
    beq .fin
    tst.w Monture
    beq.s .possible
    cmp.w #3,Monture
    bne .fin
.possible
    tst.w AutoTour
    bne.s .engage
    tst.w FeuVol
    beq.s .fin
    cmp.w #10,Maintien
    blt.s .fin
    tst.w SurCorde
    bne.s .fin
    cmp.w #10,Vol
    blt.s .fin
    cmp.l #56*256,Altitude
    blt.s .fin
    ; Éviter de partir en fin de descente ou juste au-dessus du sol.
    move.l Altitude,d0
    cmp.l AltitudeAvant,d0
    ble.s .fin
    ; Une tentative par vol. Si le prochain relief interdit le saut,
    ; ne pas le relancer plus tard au-dessus de la même crête.
    move.w #2,AutoTour
    bsr PlaceSalto
    blt.s .fin
    move.w #1,AutoTour
    move.w #1,Assiste
.engage
    cmp.w #190,Tour
    bge.s .termine
    move.w #1,Sens
    rts
.termine
    move.w #2,AutoTour
    move.w #12,Lueur
.fin
    rts

; Prévoir le milieu de la planche après 12, 18 et 24 pas.
; Vitesses des deux extrémités en 24.8, pesanteur de 40 par pas. Garder
; une marge pour le casque. Retour LT s'il manque de la place, D0-D6/A1
; libres. Les directions manuelles restent indépendantes de cette aide.
PlaceSalto
    move.l MilieuX,d4
    add.l d4,d4
    sub.l Points+PN+8,d4
    sub.l Points+PT+8,d4
    muls #3,d4
    move.l MilieuY,d5
    add.l d5,d5
    sub.l Points+PN+12,d5
    sub.l Points+PT+12,d5
    muls #3,d5
    move.l MilieuX,d0
    add.l d4,d0
    add.l d4,d0
    move.l d5,d6
    add.l d5,d6
    bsr.s .hauteur
    cmp.l #40*78+44*256,d1
    blt.s .fin
    add.l d4,d0
    add.l d5,d6
    bsr.s .hauteur
    cmp.l #40*171+44*256,d1
    blt.s .fin
    add.l d4,d0
    add.l d5,d6
    bsr.s .hauteur
    cmp.l #40*300+32*256,d1
.fin
    rts
.hauteur
    bsr Sol
    ; Un pont plus haut que le fond du ravin limite aussi le saut.
    tst.w CordeN
    beq.s .sol
    move.l d0,d2
    moveq #12,d3
    lsr.l d3,d2
    sub.l CordeX,d2
    cmp.l #32,d2
    bhi.s .sol
    cmp.w CordeN,d2
    bhs.s .sol
    lsl.w #3,d2
    lea CordeP,a1
    cmp.l (a1,d2.w),d1
    ble.s .sol
    move.l (a1,d2.w),d1
.sol
    sub.l MilieuY,d1
    sub.l d6,d1
    rts

; Une monture encaisse le choc et s'enfuit. Sinon Bram roule dans la neige.
ANGLE_PLANTE equ 60
VIE_MAX equ 6                 ; trois cœurs, comptés par moitiés
Tombe
    tst.w Joue
    beq Releve
    tst.w Repit
    bne Releve
    tst.w Chute
    bne .fin
    bsr OublieFigures
    clr.w DureeGain
    clr.w Lueur
    moveq #S_CHUTE,d0
    bsr Son
    tst.w Monture
    beq.s .roule
    tst.w Compagnons
    beq.s .perdue
    ; Un compagnon encaisse : Bram garde sa monture.
    subq.w #1,Compagnons
    move.l #AmiSauve,InfoVie
    move.w #50,DureeVie
    bra Releve
.perdue
    move.l #BetePerdue,InfoVie
    move.w #50,DureeVie
    clr.w Monture
    bra Releve
.roule
    ; Seule une vraie chute coupe la série et la distance sans chute.
    clr.w Elan
    clr.w Combo
    clr.w DernierGeste
    clr.w Fenetre
    clr.w DureeMessage
    clr.w SignalSaut
    move.l Metres,DerniereChute
    move.w Temps,Impact
    clr.w Redressement
    ; Cause de la chute, également utilisée dans le bilan.
    move.w #1,Cause
    tst.w Degat
    beq.s .reception
    move.w #2,Cause
    bsr FreinImpact
.reception
    clr.w Demande
    move.w #75,Chute
    addq.w #1,Culbutes
    ; Plus d'un quart de tour d'écart : tête la première, il se plante.
    tst.w SurCorde            ; une corde ne le retient pas la tête en bas
    bne.s .coup
    bsr PenteVisee
    move.b Cap,d1
    sub.b d0,d1
    ext.w d1
    bpl.s .angle
    neg.w d1
.angle
    cmp.w #ANGLE_PLANTE,d1
    blt.s .coup
    move.w #1,Plante
    move.w #3,Cause
    move.w #110,Chute
    move.w #3,Degat           ; la tête la première : un cœur et demi
    bsr Gerbe
.coup
    move.w Degat,d0
    bne.s .connu
    moveq #2,d0               ; mauvaise réception : un cœur
.connu
    clr.w Degat
    ; La difficulté des terrasses ajoute un demi-cœur par choc.
    cmp.w #5,Famille
    blt.s .fragile
    addq.w #1,d0
.fragile
    bra.s Blesse
.fin
    rts
; D0 = demi-cœurs perdus. Sans vie, l'avalanche se décroche derrière Bram.
Blesse
    tst.l Exercice
    bne.s .fin
    cmp.w #1,Etat
    bne.s .fin
    tst.w Deferle
    bne.s .fin
    sub.w d0,Vie
    ble.s .emporte
    mulu #12,d0
    lea Pertes-12,a0
    adda.w d0,a0
    move.l a0,InfoVie
    move.w #50,DureeVie
    rts
.emporte
    clr.w DureeVie
    clr.w Vie
    move.w #1,Deferle
    move.w #7200,Poussee
    move.w #600,Chute
    move.l PivotX,d0
    sub.l #330*256,d0
    cmp.l Avalanche,d0
    ble.s .fin
    move.l d0,Avalanche
.fin
    rts
; Un cœur rendu, trois au plus. Conserve tout.
Soigne
    tst.w Deferle
    bne.s .fin
    cmp.w #VIE_MAX,Vie
    bge.s .fin
    move.w #50,DureeVie
    move.l #GainCoeur,InfoVie
    addq.w #2,Vie
    cmp.w #VIE_MAX,Vie
    ble.s .fin
    move.l #GainDemi,InfoVie
    move.w #VIE_MAX,Vie
.fin
    rts
; Redresser le triangle sur la pente, vitesse moyenne conservée.
Releve
    clr.w AppuiBas
    clr.w Manuel
    clr.w FeuVol
    clr.w Assiste
    clr.w Arme
    clr.w AutoTour
    clr.w SautVoulu
    clr.w Plante
    ; Ni salto ni figure à payer, et un cap déjà juste pour l'image en cours.
    clr.w Tour
    clr.w Tourne
    clr.w Vol
    clr.w Figure
    bsr OublieFigures
    move.w #5,Appui
    bsr PenteVisee
    move.b d0,Cap
    move.b d0,CapVu
    move.w #50,Repit
    move.l PivotX,d0
    bsr Sol
    move.l PivotY,d3
    add.l #4480,d3
    cmp.l d3,d1
    ble.s .cote
    move.l d3,d1
.cote
    move.l Points+PN,d4
    sub.l Points+PN+8,d4
    cmp.l #1000,d4
    bge.s .vite
    move.l #1000,d4
.vite
    ; Demi-planche : sept huitièmes d'un nœud.
    ext.l d2
    move.l d2,d5
    asr.l #3,d5
    sub.l d5,d2
    lea Points,a0
    add.l #3584,d0
    add.l d2,d1
    bsr.s .pose
    sub.l #7168,d0
    sub.l d2,d1
    sub.l d2,d1
    bsr.s .pose
    add.l #3584,d0
    add.l d2,d1
    sub.l #7168,d1
.pose
    movem.l d0-d1,(a0)
    sub.l d4,d0
    movem.l d0-d1,8(a0)
    add.l d4,d0
    lea 16(a0),a0
    rts

; Particules. Position et déplacement en 24.8, puis durée.
Neige
    lea Flocons,a0
    moveq #NbFlocons-1,d7
.flocon
    tst.w FV(a0)
    beq.s .autre
    subq.w #1,FV(a0)
    move.l 8(a0),d0
    add.l d0,(a0)
    move.l 12(a0),d0
    add.l d0,4(a0)
    add.l #26,12(a0)
.autre
    lea FTaille(a0),a0
    dbra d7,.flocon
    rts
; La neige gicle deux fois plus au-delà de sept pixels par pas.
Souffle
    moveq #3,d1
    move.l Points+PN,d0
    sub.l Points+PN+8,d0
    cmp.l #7*256,d0
    blt.s .lent
    moveq #1,d1
.lent
    ; Lancé à fond, la neige gicle à chaque pas.
    tst.w Super
    beq.s .sage
    moveq #0,d1
.sage
    cmp.w #20,Lance
    blt.s .calme
    moveq #0,d1
.calme
    and.w Temps,d1
    bne.s SouffleFin
Flocon
    lea Flocons,a0
    move.w Tirage,d1
    addq.w #1,d1
    and.w #NbFlocons-1,d1
    move.w d1,Tirage
    mulu #FTaille,d1
    adda.w d1,a0
    move.l Points+PT,(a0)
    move.l Points+PT+4,d0
    sub.l #512,d0
    move.l d0,4(a0)
    bsr HasardNeige
    and.l #511,d0
    add.l #250,d0
    move.l d0,8(a0)
    bsr HasardNeige
    and.l #511,d0
    neg.l d0
    move.l d0,12(a0)
    move.w #22,FV(a0)
SouffleFin
    rts
; Une gerbe supplémentaire ne doit jamais changer le prochain tronçon.
HasardNeige
    cmp.w #1,Etat
    bne Hasard
    move.w Grains,d0
    mulu #25173,d0
    add.w #13849,d0
    move.w d0,Grains
    lsr.w #4,d0
    rts
Gerbe
    movem.l d5-d7/a5,-(sp)
    moveq #NbFlocons-1,d7
.un
    bsr Flocon
    dbra d7,.un
    movem.l (sp)+,d5-d7/a5
    rts

; Une fois par image : heure du jour, un palier tous les 1 024 pixels. Au
; passage d'une contrée à l'autre un blizzard blanchit tout, le panorama
; change au plus fort du voile, puis l'air s'éclaircit.
Suite
    move.l PivotX,d0
    moveq #18,d1
    lsr.l d1,d0
    move.l d0,-(sp)
    bsr ZoneDe                ; lieu sous la planche
    move.w d0,d1
    move.l (sp)+,d0
    ; En descente, un seul cycle de lumière sur les 96 secondes.
    ; Les teintes de grotte sont réservées au véritable passage sous terre.
    lea Lumieres,a0
    cmp.w #3,Etat
    beq.s .circuitCiel
    move.w #5,d0
    cmp.w #3,d1
    beq.s .lumiere
    lea NbLumieres*64(a0),a0
    cmp.w #1,d1
    bne.s .jour
    lea NbLumieres*64(a0),a0
.jour
    moveq #0,d0
    move.w PasNiveau,d0
    divu #100,d0
    bra.s .lumiere
.circuitCiel
    divu #NbLumieres,d0
    swap d0
.lumiere
    lsl.w #6,d0
    adda.w d0,a0
    tst.w Voile
    bne.s .voile
    cmp.w Zone,d1
    bne.s .leve
    move.l a0,Lumiere
    move.l a0,Source
    bra Regles
.leve
    move.w #1,Voile
    ; On entre sous terre dans le noir, on en sort ébloui.
    cmp.w #3,d1
    seq Ombre3
.voile
    move.w Voile,d2
    cmp.w #8,d2
    bne.s .milieu
    move.w d1,Zone
    move.l #-1,Sale
    move.l a0,Source
    ; La forêt peut défiler dès sa phase zéro, présente dans la banque.
    tst.w d1
    bne.s .charge
    moveq #0,d0
    bsr Commence
    bra.s .surface
.charge
    bsr Assure
    cmp.w #3,d1
    bne.s .surface
    ; Sous terre, préparer par petits morceaux la contrée suivante.
    cmp.w #3,Etat
    beq.s .circuit
    bsr PaysSuivant
    bra.s .prepare
.circuit
    move.l PivotX,d0
    moveq #18,d2
    lsr.l d2,d0
    addq.l #3,d0
    bsr ZoneDe
.prepare
    cmp.w #3,d0
    beq.s .surface
    bsr Commence
.surface
    move.w Voile,d2
    tst.w Joue
    beq.s .milieu
    lsl.w #2,d1
    lea NomsContrees,a0
    move.l (a0,d1.w),a0
    bsr Message
.milieu
    addq.w #1,Voile
    cmp.w #16,Voile
    blo.s .force
    clr.w Voile
    move.w #50,Accalmie
.force
    ; D3 = force de 1 à 8, au plus fort au milieu.
    move.w d2,d3
    cmp.w #8,d3
    ble.s .monte
    neg.w d3
    add.w #16,d3
.monte
    move.w d3,d5
    lsl.w #3,d5
    lea Fondus,a3
    tst.b Ombre3
    beq.s .blanc
    lea Noircis,a3
.blanc
    adda.w d5,a3
    lea Teintes,a1
    btst #0,d2
    beq.s .tampon
    lea 64(a1),a1
.tampon
    move.l a1,a2
    move.l Source,a0
    moveq #31,d7
.encre
    move.w (a0)+,d0
    moveq #0,d4
    moveq #2,d6
.canal
    lsl.w #4,d0
    move.w d0,d1
    lsr.w #8,d1
    lsr.w #4,d1
    and.w #7,d1
    lsl.w #4,d4
    or.b (a3,d1.w),d4
    dbra d6,.canal
    move.w d4,(a1)+
    dbra d7,.encre
    move.l a2,Lumiere
    bra Regles
; Force 0 à 8, puis valeur 0 à 7 : la part de blanc.
Fondus
    dc.b 0,1,2,3,4,5,6,7
    dc.b 0,1,2,3,4,5,6,7
    dc.b 1,2,3,4,4,5,6,7
    dc.b 2,3,3,4,5,5,6,7
    dc.b 3,4,4,5,5,6,6,7
    dc.b 4,4,5,5,5,6,6,7
    dc.b 5,5,5,6,6,6,6,7
    dc.b 6,6,6,6,6,6,6,7
    dc.b 7,7,7,7,7,7,7,7
; Même table vers le noir.
Noircis
    dc.b 0,1,2,3,4,5,6,7
    dc.b 0,0,1,2,3,4,5,6
    dc.b 0,0,1,2,3,3,4,5
    dc.b 0,0,1,1,2,3,3,4
    dc.b 0,0,1,1,2,2,3,3
    dc.b 0,0,0,1,1,1,2,2
    dc.b 0,0,0,0,1,1,1,1
    dc.b 0,0,0,0,0,0,0,0
    dc.b 0,0,0,0,0,0,0,0
NomsContrees dc.l BanForet,BanGlacier,BanRoyaume,BanGrotte
Panoramas dc.l Foret,Glacier,Royaume,Grotte

; Phases décalées d'un panorama, ligne par ligne. La grotte garde sa place ;
; les trois contrées se partagent l'autre, remplie pendant la grotte.
LIGNES_PREP equ 3*H_PAYS
; D0.W = contrée à préparer dans la place de l'air libre. Conserve D1.
Commence
    cmp.w Preparee,d0
    beq.s Deja
    move.w d0,Preparee
    lea Fond,a1
; D0.W = lieu, A1 = place.
Commence2
    lsl.w #2,d0
    lea Panoramas,a0
    move.l (a0,d0.w),PrepSource
    move.l a1,PrepCible
    move.w #LIGNES_PREP,PrepReste
Deja
    rts
; D1.W = lieu qui doit être prêt. Conserve D1.
Assure
    move.w d1,-(sp)
    cmp.w #3,d1
    bne.s .surface
    tst.b GrottePrete
    bne.s .prete
    st GrottePrete
    moveq #3,d0
    lea FondGrotte,a1
    bsr.s Commence2
    bra.s .tout
.surface
    move.w d1,d0
    bsr.s Commence
.tout
    move.w #LIGNES_PREP,d7
    bsr.s Prepare
.prete
    move.w (sp)+,d1
    rts
; D7.W = nombre de lignes au plus. Quatre pixels de plus par phase : chaque
; phase se déduit de la précédente. Détruit D0-D2, D7 et A0-A1.
Prepare
    move.w PrepReste,d2
    beq .fin
    move.l PrepSource,a0
    move.l PrepCible,a1
    subq.w #1,d7
.ligne
    ; La première phase part de la banque, les suivantes de la place même.
    cmp.w #2*H_PAYS,d2
    bne.s .suit
    move.l a1,a0
    suba.l #PAS_FOND*H_PAYS,a0
.suit
    ; Le groupe de droite emprunte les quatre pixels du groupe zéro.
DecaleGroupe macro
    rept 4
    move.w (a0)+,d0
    swap d0
    move.w \1(a0),d0
    rol.l #4,d0
    swap d0
    move.w d0,(a1)+
    endr
    endm
    moveq #19-1,d1
.groupe
    DecaleGroupe 6
    dbra d1,.groupe
    DecaleGroupe 6-PAS_FOND
    subq.w #1,d2
    dbeq d7,.ligne
    move.w d2,PrepReste
    move.l a0,PrepSource
    move.l a1,PrepCible
.fin
    rts

; D0 = période. Voix A, extinction en quatorze images.
; D0.W = numéro S_, qui vaut aussi priorité. Conserve les autres registres.
Son
    cmp.w Bruitage,d0
    blt.s .fin
    move.l a0,-(sp)
    move.w #-1,Bruitage       ; la VBL ne lit rien pendant l'échange
    lea Sons,a0
    add.w d0,d0
    adda.w (a0,d0.w),a0
    move.l a0,LitBruit
    lsr.w #1,d0
    move.w d0,Bruitage
    move.l (sp)+,a0
.fin
    rts

; Une trame de musique, appelée par la VBL. La partition est déjà en
; registres. Les bruitages et l'avalanche n'empruntent que la voix C.
; Détruit D0-D2/A0-A2.
Musique
    lea $ffff8800.w,a0
    subq.w #1,MesureReste
    bpl.s .joue
    move.w #MESURE_AIR-1,MesureReste
    ; Changer d'air seulement entre deux mesures.
    lea AirPiste,a2
    lea RangPiste,a1
    cmp.w #3,Zone
    bne.s .air
    lea AirGrotte,a2
    lea RangGrotte,a1
.air
    move.w (a1),d0
    move.w (a2,d0.w),d1
    bpl.s .bloc
    clr.w (a1)
    move.w (a2),d1
.bloc
    addq.w #2,(a1)
    mulu #PAS_BLOC,d1
    lea Air,a2
    adda.l d1,a2
    move.l a2,LitAir
.joue
    move.l LitAir,a1
i set 0
    rept 4
    move.b #i,(a0)
    move.b (a1)+,2(a0)
i set i+1
    endr
    ; Voix C, bruit et mélange, sauf si un effet les prend.
    move.b (a1)+,d0
    lsl.w #8,d0
    move.b (a1)+,d0
    ror.w #8,d0
    move.b (a1)+,d1           ; période du bruit
    move.b (a1)+,d2           ; mélange
    move.b #8,(a0)
    move.b (a1)+,2(a0)
    move.b #9,(a0)
    move.b (a1)+,2(a0)
    swap d2
    move.b (a1)+,d2           ; volume de C
    swap d2
    move.l a1,LitAir
    tst.w Bruitage
    bmi.s .front
    move.l LitBruit,a2
    move.w (a2)+,d0
    bmi.s .fini
    swap d2
    move.b (a2)+,d2
    swap d2
    and.b #%11111011,d2       ; ton sur C
    or.b #%00100000,d2
    tst.b (a2)
    beq.s .pur
    move.b (a2),d1
    and.b #%11011111,d2
    tst.w d0
    bne.s .pur
    or.b #%00000100,d2        ; souffle seul
.pur
    addq.l #1,a2
    move.l a2,LitBruit
    bra.s .ecrit
.fini
    move.w #-1,Bruitage
    moveq #1,d0
    swap d2
    clr.b d2
    swap d2
    bra.s .ecrit
.front
    ; L'avalanche gronde quand elle entre à l'écran.
    cmp.w #1,Etat
    blt.s .ecrit
    cmp.w #2,Etat
    beq.s .ecrit
    cmp.w #-40,Front
    blt.s .ecrit
    moveq #31,d1
    and.b #%11011111,d2
    or.b #%00000100,d2
    swap d2
    move.b Trames+1,d2
    and.b #1,d2
    addq.b #8,d2
    swap d2
.ecrit
    move.b #4,(a0)
    move.b d0,2(a0)
    lsr.w #8,d0
    move.b #5,(a0)
    move.b d0,2(a0)
    move.b #6,(a0)
    move.b d1,2(a0)
    move.b Ports,d0
    or.b d0,d2
    move.b #7,(a0)
    move.b d2,2(a0)
    swap d2
    move.b #10,(a0)
    move.b d2,2(a0)
    rts

    include "jeu.i"
    include "ecole.i"
    include "acrobaties.i"
    include "secours.i"
    include "verlet.i"
    include "piste.i"
    include "geants.i"
    include "rendu.i"

    section data
Graine dc.w $5a31
; Une minute sans chute : quatre montures, six figures, un pont. test.rb le
; vérifie, en choisir une autre après tout réglage de la physique.
GraineDemo dc.w 10
    even
Normales incbin "out/normales.bin"
Bords incbin "out/bords.bin"
Pistes incbin "out/pistes.bin"
Lumieres incbin "out/lumieres.bin"
Barre incbin "out/barre.bin"
Entete incbin "out/entete.bin"
ChoixFin incbin "out/actions.bin"
Chiffres incbin "out/chiffres.bin"
Arcs incbin "out/arcs.bin"
    include "out/air.i"
Air incbin "out/air.bin"
    even
Coeurs incbin "out/coeurs.bin"
Flammes incbin "out/flammes.bin"
Police incbin "out/police.bin"
ModAide dc.b ' AZQSWX / I START    P GOALS'
ModSki dc.b ' J BRAKE    K TUCK    L PUSH'
ModSaut dc.b ' TAP FIRE TO JUMP  HOLD FLIP'
ModTouches dc.b 'IJKL FIRE'
BitsTouches dc.b 0,2,1,3
ModPause dc.b ' PAUSED   P / FIRE TO RESUME'
ModRunes dc.b 'RUNES 000000  NEXT  000000  '
ModRelance dc.b '  DOWN ON LANDING FOR SPEED '
ModBoost dc.b ' 3 FLIPS  DOWN DOWN TO BOOST'
ModRecord dc.b '        BEST 000000         '
ModScore dc.b '       SCORE 000000         '
ModDistance dc.b ' RUN  000000 M BEST 000000 M'
ModVictoire dc.b '     ALL LEVELS CLEARED     '
ModFin dc.b '     AVALANCHE CAUGHT UP    '
       dc.b ' BAD LANDING - OUT OF HEARTS'
       dc.b '  HIT OBSTACLE - NO HEARTS  '
       dc.b ' HEAD FIRST - OUT OF HEARTS '
CausesCourtes dc.b 'AVALANCHE ','BAD FALL  ','COLLISION ','HEAD FIRST'
              dc.b 'TRY AGAIN ','GOAL CLEAR','GAME OVER ','ALL CLEAR '
BilanVies dc.b ' 0 LIVES  ',' 1 LIFE   ',' 2 LIVES  '
ModFigures dc.b '  FLIPS 0000  PERFECT 0000  '
ModBetes dc.b ' MOUNTS 0000  TOP COMBO X0  '
ModDefis dc.b '         RUN GOALS          '
    even
    include "out/defis.i"
    include "out/ecole.i"
    include "out/muets.i"
    include "out/types.i"
    include "out/banque.i"
    ifgt BANQUE_BLOC/2-PAS_FOND*H_PAYS*3
    fail "Not enough workspace in Fond"
    endc
    ; La banque se déplie sur elle-même et déborde dans le début du BSS :
    ; rien ne doit s'intercaler entre les deux.
    even
Banque incbin "out/banque.lz"

    section bss
    ds.b BANQUE_ZONE-BANQUE_RANGE
EtatSysteme ds.b NG_SYSTEM_BYTES
Vecteur ds.l 1
Dos ds.l 1
Face ds.l 1
Lumiere ds.l 1
Bande ds.l 1
Trames ds.w 1
PasImage ds.w 1
EnPause ds.w 1
RestaureBarre ds.w 1
AncreY ds.l 1                 ; référence verticale du sprite, indépendante des contacts
MemBarres ds.b 2*BRTaille
Mesure ds.w 1
Images ds.w 1
Bruitage ds.w 1               ; numéro en cours, -1 si aucun
LitBruit ds.l 1
LitAir ds.l 1
MesureReste ds.w 1
Presse ds.w 1
RangPiste ds.w 1
RangGrotte ds.w 1
PhaseFond ds.l 1
ColFond ds.w 1
Epargne ds.w 1
PageSale ds.l 1
Voulu ds.l 1
BanPages ds.l 2
PageBan ds.l 1
Sale ds.w 2
Zone ds.w 1
Voile ds.w 1
Source ds.l 1
FinCiel ds.l 1
TeinteCiel ds.w 1
Phases ds.l 16
PrepSource ds.l 1
PrepCible ds.l 1
PrepReste ds.w 1
Preparee ds.w 1
Ombre3 ds.b 1
GrottePrete ds.b 1
Teintes ds.w 64
PageBord ds.l 1
PageEclats ds.l 1
Bordures ds.w 40
Eclats ds.w 80
Front ds.w 1
Cotes ds.w 24
FondBas ds.w 4
Lignes ds.w BAS+1
Rangees ds.l 3
; Remis à zéro au départ de chaque descente.
    even
Variables
PhaseSuite ds.w 1
Exercice ds.l 1               ; nul hors entraînement
Progres ds.w 1
Points ds.b 16*(3+NbEcharpe)
PivotX ds.l 1
PivotY ds.l 1
Altitude ds.l 1
AltitudeAvant ds.l 1
VueX ds.l 1
VueY ds.l 1
Avalanche ds.l 1
Noeud ds.l 1
Trace ds.l 1
Annonce ds.l 1
Hauts ds.l 128
HautsE ds.l 64
Pentes ds.w 128
Tierce ds.w 1
RangE ds.w 1
MilieuX ds.l 1
MilieuY ds.l 1
VueMX ds.l 1
VueMY ds.l 1
DernierObjet ds.w 1           ; indice le plus haut utilisé sur cette piste
Objets ds.b OTaille*NbObjets
FanionRecord ds.b OTaille
Flocons ds.b FTaille*NbFlocons
AxeX ds.w 1
AxeY ds.w 1
Tour ds.w 1
SautVoulu ds.w 1
AutoTour ds.w 1
Assiste ds.w 1
Manuel ds.w 1
FeuVol ds.w 1
FigureEnCours ds.w 1
Maintien ds.w 1
Lueur ds.w 1
DelaiBas ds.w 1
AppuiBas ds.w 1               ; numéro du pas de vol de la poussée vers le bas
Relances ds.w 1
SignalSaut ds.w 1
Grains ds.w 1
Appui ds.w 1
Touche ds.w 1
TeteSol ds.w 1
Chute ds.w 1
Impact ds.w 1                ; horloge du choc, indépendante des pressions
Redressement ds.w 1
ReprisesVives ds.w 1
InfoVie ds.l 1
DureeVie ds.w 1
Alerte ds.l 1
Repit ds.w 1
Elan ds.w 1
Tasse ds.w 1
Demande ds.w 1
Monture ds.w 1
Visiteur ds.w 1               ; animal qui accompagne la descente
Passage ds.w 1                ; durée restante de sa visite en pas de 20 ms
HauteVoie ds.w 1              ; vol continu au-dessus de la ligne des 100
Selle ds.w 1
Reste ds.w 1
Dernier ds.w 1
Tirage ds.w 1
Runes ds.w 1
Metres ds.l 1
Saltos ds.w 1
Culbutes ds.w 1
Poussee ds.w 1
DureeMessage ds.w 1
Etat ds.w 1
Attente ds.w 1
Cap ds.w 1
Score ds.l 1
CordeX ds.l 1
CordeP ds.l 2*34
Compteurs ds.w NbCompteurs
ListeDefis ds.l 1
Reussis ds.w 1
AideChoix ds.w 1             ; consigne donnée à la première bifurcation
PrimeDefi ds.w 1              ; laisser d'abord le joueur lire sa figure
Serie ds.w 1
ButRunes ds.w 1
PasRunes ds.w 1
FigureT ds.w 7
Prises ds.w 6                ; indices des poses, par ordre de validation
NbPrises ds.w 1
Familles ds.w 1              ; bit 0 = basse, bit 1 = haute
DureeGain ds.w 1
GainSaut ds.l 1
Figure ds.w 1
Vol ds.w 1
Double ds.w 1
Schuss ds.w 1
Lance ds.w 1
Plante ds.w 1                 ; fiché la tête en bas
Compagnons ds.w 1            ; bêtes qui suivent, deux au plus
Souffles ds.w 1              ; charges de boost, une par salto réussi
Tours ds.w 1
Vie ds.w 1                   ; en demi-cœurs ; à zéro, l'avalanche déferle
Degat ds.w 1                 ; demi-cœurs du choc en cours, 0 = réception
Deferle ds.w 1
Cause ds.w 1
Niveau ds.w 1                ; numéro annoncé, de 1 à NbNiveaux
Victoire ds.w 1
; Les huit mots de Campagne, chargés par Reglage.
Famille ds.w 1
EcartSolides ds.w 1
LimiteFront ds.w 1
Rafale ds.w 1
MargeFront ds.w 1
DelaiSaut ds.w 1
Intervalle ds.w 1             ; espacement en pas de 20 ms
ProchainSaut ds.w 1           ; prochaine ouverture sur l'horloge du niveau
DernierSolide ds.l 1
Prochain ds.l 1
Repere ds.l 1
Atelier ds.w 1
PhasePiste ds.w 1
Relief ds.b 1
    even
Protection ds.w 1
DureeSelle ds.w 1
DernierX ds.l 2
DernierY ds.l 2
PasX ds.w 1
PasY ds.w 1
Accalmie ds.w 1
Tourne ds.w 1                ; le joueur a tourné pendant ce saut
Flexion ds.w 1               ; degré affiché, 0 debout à 3 ramassé
PoseVue ds.w 1                ; pose affichée, relevée par test.rb
Super ds.w 1                  ; pas de super vitesse restants
Allure ds.w 1                 ; pixels du monde par pas
Dir ds.w 1
Sens ds.w 1
Rot ds.w 1
Arme ds.w 1
Bondit ds.w 1
CapVu ds.b 1
    even
RangHaut ds.w 1
RangBas ds.w 1
Combo ds.w 1
DernierGeste ds.w 1
Reprises ds.w 1
Acrobatie ds.w 1
Parfait ds.w 1
Sauvetages ds.w 1
Abri ds.w 1
Course ds.w 1
PasNiveau ds.w 1
Etage ds.w 1
Pays ds.w 1
Fenetre ds.w 1
TexteGain ds.b 24
Payes ds.l 1
DerniereChute ds.l 1
CordeN ds.w 1
CordeType ds.w 1
CordeTemps ds.w 1
SurCorde ds.w 1
Bete ds.w 1
Joue ds.w 1
Vitrine ds.w 1
EtapeDemo ds.w 1
PauseDemo ds.w 1
Sauts ds.w 1
AncienY ds.l 1
FinVariables
; Les vies, le record et la musique restent hors de l'instantané du niveau.
Vies ds.w 1
GraineEtape ds.w 1
TempsEtape ds.w 1
Refuge ds.b FinVariables-Variables
Temps ds.w 1
; Conservés d'une descente à l'autre.
Mult ds.w 1
Record ds.l 1
RecordMetres ds.l 1
DepartGraine ds.w 1
DepartTemps ds.w 1
SerieDefis ds.w 1
Choix ds.w 1                 ; 0 = descente, 1..7 = école
DirMenu ds.w 1
RecordsEcole ds.l NbExercices
PanSuite ds.l 1
PanHaut ds.w 1
Ligne ds.b 28
Touches ds.b 128
Paquet ds.b 1
Masque ds.b 1
Manche ds.b 1
MancheZero ds.b 1
Manette ds.b 1
Impulsions ds.b 1
Entrees ds.b 1
Tenu ds.b 1
Mix ds.b 1
Ports ds.b 1
    even
Fond ds.b PAS_FOND*H_PAYS*3
FondGrotte ds.b PAS_FOND*H_PAYS*3
Panneau ds.b PAN_PAS*PAN_H
Pixels ds.b 64256
    end
