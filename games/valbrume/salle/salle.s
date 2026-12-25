    include "../../sdk/asm/common/ikbd.i"
    include "../../sdk/asm/common/ym.i"
    include "../../sdk/asm/common/pal.i"
    section text
    ifd RAID
    include "raid/asm/colonnes.i"
    ifd DISQUETTE
    ifd CONTINENT
    ifd LANCEUR
FiltresDisque equ 1
    ; Avec -opt-size, ne permettre que les branches courtes et les
    ; formes immédiates MOVEQ / ADDQ / SUBQ. Laisser intact le démarrage,
    ; les interruptions, la musique et les lecteurs du SDK.
    opt o-
RetablitPlans macro
    lea \1,a0
    move.l a0,a1
    move.w #\2/8-1,d7
    jsr NgPairs
    endm
    endc
    endc
    endc
    ifnd CONTINENT
    ifnd DISQUETTE
MiroirsRaid equ 1
    endc
    endc
Campagne
    ifd LANCEUR
    ifd CONTINENT
    move.l 4(sp),BaseEnfant
    endc
    jsr MemoriseTitre
    endc
    ifd DISQUETTE
    ifd FiltresDisque
    ; Ecran sert ensuite de tampon à Recompose. Les retours au titre
    ; par GEMDOS conservent leurs données brutes sur disque.
    lea Ecran,a2
    jsr NgPairsInit
    RetablitPlans FondMatin,32000
    RetablitPlans Intact,116*160
    RetablitPlans Horizon,84*160
    RetablitPlans Portraits,7680
    jsr DeltaChutes
    Recompose IndexArcher,BoisArcher,2
    endc
    Recompose MasquesMatin,FinMasquesMatin,10
    Recompose Horde,Motifs,4
    Recompose Motifs,BanqueRaid,2
    Recompose Actifs,Inverse,2
    Recompose BlocsActifs,FinBlocs,10
    Recompose BlocsChutes,Arcade,10
    ifnd ILES
    Recompose BoisArcher,FinBoisArcher,10
    endc
    ; Reconstituer une fois les reflets fréquents, avant toute entrée
    ; en jeu. La pile TOS est intacte et les pages vidéo encore libres.
    lea Inverse,a0
    lea BlocsActifs,a1
    lea Reflets,a2
    moveq #0,d0
    move.w #TailleReflets/2-1,d1
.miroir
    move.b (a1)+,d0
    move.b (a0,d0.w),1(a2)
    move.b (a1)+,d0
    move.b (a0,d0.w),(a2)
    addq.l #2,a2
    dbra d1,.miroir
    endc
    jsr LitProfil
    ifd CONTINENT
    ifd LANCEUR
    jsr RecoitRetour
    tst.l d0
    bne.s .sortie
    endc
    endc
    jsr DisqueInitial
    tst.l d0
    bne.s .sortie
.acte
    ; Revenir en mode utilisateur pour les lectures GEMDOS entre les actes.
    pea Demarre
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    tst.w Transition
    beq.s .sortie
    ifd CONTINENT
    cmp.w #5,Transition
    bne.s .lit
    jsr RetourVal
    tst.l d0
    beq .acte
    bra.s .sortie
.lit
    endc
    jsr Embarque
    tst.l d0
    beq .acte
.sortie
    jsr EcritProfil
    clr.w -(sp)
    trap #1
    ; Avant Demarre pour garder les branches relatives entre la boucle
    ; des commandes et le corps du combat dans la portée du 68000.
    include "raid/asm/marque.i"
    ifd CONTINENT
    include "raid/asm/tempete.i"
    include "raid/asm/poudre.i"
    endc
    endc
    include "../../sdk/asm/common/systeme.i"
Demarre
    ifd RAID
    ifnd ILES
    NgEntreeCouleur Retour
    ; Le TOS a déjà choisi le mode vidéo. Seule l'attente de la
    ; démo se compte en secondes. Les gestes restent en tops VBL.
    move.w #30*50,SeuilDemo
    btst #1,$ffff820a.w
    bne.s .video
    move.w #30*60,SeuilDemo
.video
    else
    NgEntreePAL Retour
    move.w #30*50,SeuilDemo
    endc
    else
    NgEntreePAL Retour
    endc
    NgAligneEcran Ecran,Dos
    move.w #160,X
    ifd ROUTE
    st Solo
    move.w #1,Sens
    move.l #36864,Camera
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,Registre
    move.b Registre,d0
    and.b #$c0,d0
    move.b d0,Ports
    bsr Panorama
    ifd RAID
    jsr FabriquePont
    ifd CONTINENT
    tst.w FinChargee
    beq.s .normal
    jsr DebutPhare
    bra SuiteDepart
.normal
    ifd BENCH
    ifeq BENCH-19
    tst.w Port
    beq.s .jeu
    move.w #6,Quartier
    move.w #6,Page
    jsr LargueAmarres
    bra Fin
.jeu
    endc
    endc
    tst.w Port
    beq.s .initialise
    tst.w Epreuve
    beq.s .recit
    ; L'arène installe le quartier choisi dès la lecture de la côte.
    cmp.w #Arene,Epreuve
    bne.s .initialise
    move.w LieuArene,d0
    subq.w #6,d0
    bmi.s .initialise
    jsr InstalleQuartier
    bra.s .initialise
.recit
    cmp.w #5,NiveauDepart
    bls.s .initialise
    jsr ReprendQuartier
    bne .initialise
    bsr NouvellePartie
    bra SuiteDepart
.initialise
    endc
    bsr NouvellePartie
    tst.w Port
    beq.s .accueil
    tst.w AccueilIles
    bne.s .accueil
    move.w Butin,Points
    ifd CONTINENT
    move.w Butin,ScoreVague
    endc
    move.w Meilleur,Record
    cmp.w #DefiRois,Epreuve
    beq.s .duel
    cmp.w #1,Port
    bne SuiteDepart
    tst.w EnMer
    bne.s .calme
    cmp.w #Siege,Epreuve
    bhi SuiteDepart
    moveq #1,d0
    jsr FilmPort
    bra SuiteDepart
.calme
    moveq #3,d0
    jsr FilmPort
    bra SuiteDepart
.duel
    jsr EntreeRoi
    bra SuiteDepart
.accueil
    ifd CONTINENT
    tst.w TitreDemande
    beq.s .selection
    jsr TitreRecharge
    bra SuiteDepart
.selection
    tst.w RetourDirect
    beq.s .titre
    clr.w RetourDirect
    ifd LANCEUR
    jsr ProchaineVue
    endc
    jsr LanceChoix
    bra SuiteDepart
.titre
    endc
    include "raid/asm/essai.i"
SuiteDepart
    endc
    move.w HorlogeRoute+2,DernierPas
    else
    move.w #246,GX
    move.l d0,a0
    moveq #2,d2
.page
    lea Fond,a1
    move.w #7999,d1
.copie
    move.l (a1)+,(a0)+
    dbra d1,.copie
    dbra d2,.page
    endc
    ifd RAID
    ifd CONTINENT
    movem.l d0-d6/a0-a3,-(sp)
    lea TablesRideau,a0
    lea OrdreJeu,a1
    jsr NgWipeExpand
    movem.l (sp)+,d0-d6/a0-a3
    endc
    endc
    ifd LANCEUR
    ifd CONTINENT
    ; L'image de chargement du lanceur est encore à l'écran : passer au
    ; noir, les encres du jeu viendront avec sa première page.
    NgPalette NoirDepart
    move.l #Palette,TeinteSort
    else
    NgPalette Palette
    endc
    else
    NgPalette Palette
    endc
    move.l #Vertical,$70.w
    ifd RAID
NG_IKBD_ETAT equ 1
    endc
    NgBrancheIkbd Vecteur,Masque,Reception
    ifd DISQUETTE
    tst.w Port
    bne.s Boucle
    tst.w ValCharge
    bne.s Boucle
    jsr Prologue
    move.w #4,Transition
    bra Fin
    endc
Boucle
    ifd RAID
    include "raid/asm/cadence.i"
    else
    ifd ROUTE
    ; Deux trames logiques au plus par dessin, y compris pendant
    ; la composition du fond. Les contacts IKBD restent interruptibles.
    move.w HorlogeRoute+2,d0
    move.w d0,d1
    sub.w DernierPas,d0
    move.w d1,DernierPas
    cmp.w #2,d0
    shs PasRoute
.rejoue
    endc
    endc
    tst.w Action
    bne.s .commandes
    tst.w Charge
    bne.s .commandes
    bsr Oriente
.commandes
    bsr Commandes
    ifd RAID
    jsr GardeEclair
    endc
    ifnd CONTINENT
    tst.b Touches+1
    bne Fin
    else
    tst.w Tempete
    bne FinPas
    endc
    tst.w Gel
    beq.s .joue
    subq.w #1,Gel
    ifd RAID
    bra FinPas
    else
    bra.s .dessin
    endc
.joue
    bsr Mouvement
    ifd RAID
    jsr ReposNain
    endc
    bsr Plongeon
    bsr Fente
    bsr ReculG
    ifnd CONTINENT
    bsr Trajet
    endc
    ifd ROUTE
    bsr Suivi
    ifd RAID
    bsr Affrontement
    ifd CONTINENT
    tst.w Transition
    bne Fin
    endc
FinPas
    move.w SignalVbl,d0
    cmp.w HorlogeJeu,d0
    bne TickRaid
    ifd CONTINENT
    tst.w Panneau
    beq.s .jeu
    tst.w ARepeindre
    beq Boucle
    bra.s .dessin
.jeu
    endc
    ; Le Shifter peut conserver un panneau fixe pendant que la VBL,
    ; la manette et la préparation des frises continuent à chaque VBL.
    move.w PauseRecit,d0
    beq.s .dessin
    moveq #1,d1
    cmp.w #126,d0
    bhi.s .panneau
    addq.w #1,d1
.panneau
    cmp.w EtatRecit,d1
    beq Boucle
    move.w d1,EtatRecit
    else
    tst.b PasRoute
    beq.s .dessin
    clr.b PasRoute
    bra .rejoue
    endc
    else
    bsr Sentinelle
    endc
.dessin
    ifd RAID
    tst.w EffetDemo
    bgt Boucle
    endc
    ifd CONTINENT
    ; Les trois premières passes partagent la quatrième page avec la visite.
    ; Attendre la bascule avant toute restauration des personnages.
    tst.w Exhibition
    beq.s .pageLibre
    tst.w VisiteUsee
    bne.s .pageLibre
    jsr AttendPage
.pageLibre
    endc
    bsr Affiche
    ifd RAID
    tst.w EffetDemo
    bpl.s .publie
    jsr ArmeRideau
    bra Boucle
.publie
    endc
    ; Le Shifter peut encore lire l'écran précédent. Trois pages permettent
    ; de préparer la suivante sans réécrire celle en cours de balayage.
    move.l Dos,d0
    lsr.l #8,d0
    ifd ROUTE
    ; Pendant que la VBL présente la page terminée, le processeur
    ; peut déjà travailler sur la troisième page.
.attend
    tst.w EnAttente
    ifd RAID
    beq.s .liberee
    move.l MilieuxManquants,d1
    beq.s .attend
    move.l d0,-(sp)
    jsr AnticipeCourse
    move.l (sp)+,d0
    bra.s .attend
.liberee
    ; Publier la teinte avec la page. En quittant le film avec Feu,
    ; la voile doit rester rouge jusqu'au dernier balayage du navire.
    move.w FilmMer,VoilePrete
    else
    bne.s .attend
    endc
    ifd CONTINENT
    ; Les encres demandées pendant ce tour appartiennent à la page qui
    ; vient d'être dessinée : la VBL les posera en la présentant, jamais
    ; sur l'image précédente.
    move.l TeinteSort,d1
    beq.s .memesEncres
    move.l d1,TeintePrete
    clr.l TeinteSort
.memesEncres
    endc
    ifd RAID
    ; La page présentée sert de départ au prochain rideau.
    move.l Dos,PagePubliee
    endc
    move.w d0,EnAttente
    else
    clr.b Pret
.attend
    tst.b Pret
    beq.s .attend
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    endc
    add.l #32000,Dos
    addq.w #2,Page
    ifd ROUTE
    ; La page prête peut attendre une VBL. Garder séparées la page
    ; balayée, celle du prochain balayage, la file et le dessin.
    ifd RAID
    ifd CONTINENT
    tst.w Exhibition
    bne.s .accueil
    endc
    cmp.w #3,Bilan
    ifd CONTINENT
    beq.s .accueil
    cmp.w #1,Panneau
    bne.s .quatre
.accueil
    tst.w VisiteUsee
    bne.s .quatre
    else
    bne.s .quatre
    endc
    cmp.w #6,Page
    blo Boucle
    clr.w Page
    sub.l #96000,Dos
    bra Boucle
.quatre
    endc
    cmp.w #8,Page
    blo Boucle
    clr.w Page
    sub.l #128000,Dos
    else
    cmp.w #6,Page
    blo Boucle
    clr.w Page
    sub.l #96000,Dos
    endc
    bra Boucle
Vertical
    ifd RAID
    addq.w #1,SignalVbl
    move.w VoileSuivante,VoileVisible
    ifd CONTINENT
    tst.l TeinteSuivante
    beq.s .memesEncres
    movem.l d0-d7/a0,-(sp)
    move.l TeinteSuivante,a0
    clr.l TeinteSuivante
    NgPalette (a0)
    movem.l (sp)+,d0-d7/a0
.memesEncres
    endc
    endc
    ifd ROUTE
    tst.w EnAttente
    beq.s .musique
    movem.l d0/a0,-(sp)
    move.w EnAttente,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    ifd RAID
    move.w VoilePrete,VoileSuivante
    endc
    clr.w EnAttente
    movem.l (sp)+,d0/a0
    ifd RAID
    ifd CONTINENT
    ; L'adresse écrite ici n'est balayée qu'à la trame suivante : les
    ; encres de cette page attendent donc la prochaine VBL, comme la voile.
    move.l TeintePrete,TeinteSuivante
    clr.l TeintePrete
    endc
    endc
.musique
    ifd RAID
    tst.w EffetDemo
    ble.s .son
    jsr RideauVbl
.son
    endc
    bsr Ballade
    else
    st Pret
    endc
    rte

    ifd FiltresDisque
    opt o1+,o4+,o5+
    endc
    include "salle/pilote.i"
    ifnd RAID
    include "salle/cache.i"
    else
    include "raid/asm/pose.i"
    endc
    ifnd ROUTE
    include "salle/sentinelle.i"
    endc
    include "salle/marteau.i"
    include "salle/saut.i"
    include "salle/duelliste.i"
Mouvement
    ifd RAID
    cmp.w #6,Action
    beq PoseEcu
    else
    tst.w Canal
    bne Incante
    cmp.w #42,Action
    beq Projette
    endc
    cmp.w #22,Action
    bhs Technique
    cmp.w #3,Action
    beq Vol
    tst.w Charge
    bne Arme
    moveq #0,d3
    clr.w Hauteur
    cmp.w #15,Duree
    bhs .anime
    tst.w Action
    bne .deplace
    tst.w Echelle
    bne.s .barreaux
    tst.w Duree
    bne .anime
    tst.b MemoSaut
    beq .deplace
    ifd ROUTE
    bra Impulsion
.barreaux
    bra Impulsion
    else
    move.b Gauche,d0
    or.b Droite,d0
    bne Impulsion
    cmp.w #35,X
    blo Impulsion
    cmp.w #53,X
    bhi Impulsion
.barreaux
    tst.b Haut
    beq.s .monte
    move.b Gauche,d0
    or.b Droite,d0
    bne Impulsion
.monte
    clr.b MemoSaut
    move.w #44,X
    move.w #1,Sens
    moveq #14,d3
    tst.b Bas
    bne.s .descend
    tst.b Haut
    beq.s .posefixe
    cmp.w #64,Echelle
    bhs.s .posefixe
    addq.w #1,Echelle
    bra.s .posefixe
.descend
    subq.w #1,Echelle
.posefixe
    move.w Echelle,Hauteur
    move.w Echelle,Temps
    move.w d3,Etat
    bra .anime
    endc

.deplace
    move.w Action,d3
    cmp.w #4,d3
    bhs .anime
    tst.b Bas
    beq.s .direction
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    bne PasBas
    moveq #5,d3
    bra .anime

.direction
    moveq #0,d0
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    beq .anime
    move.w d0,Marche
    moveq #1,d3
    tst.b Solo
    beq.s .duel
    move.w d0,Sens
.duel
    cmp.w Sens,d0
    bne.s .avance
    tst.w Elan
    beq.s .avance
.course
    add.w d0,d0
    moveq #2,d3
.avance
    bsr Limites
    cmp.w d1,d0
    beq.s .bloque
    tst.b Solo
    bne.s .anime
    cmp.w #1,d3
    beq PasGarde
    bra.s .anime
.bloque
    moveq #0,d3
.anime
    ; Le freinage ne bloque jamais une nouvelle commande. Au retour au
    ; sol, terminer le mouvement du marteau avant de reprendre la garde.
    tst.w d3
    bne.s .controle
    tst.b Amorti
    beq.s .freine
    ifd RAID
    ; Deux tops par pose de réception, interrompus dès une commande.
    moveq #8,d0
    sub.b Amorti,d0
    lsr.w #1,d0
    add.w #60,d0
    else
    moveq #64,d0
    sub.b Amorti,d0
    endc
    move.w d0,Pose
    subq.b #1,Amorti
    clr.w Etat
    rts
.freine
    cmp.w #2,Etat
    beq.s .amorti
    cmp.w #17,Etat
    bne.s .controle
    cmp.w #8,Temps
    bhs.s .controle
.amorti
    moveq #17,d3
.controle
    clr.b Amorti
    cmp.w Etat,d3
    beq.s .suite
    move.w d3,Etat
    clr.w Temps
.suite
    bsr Tempo
    move.w Temps,d0
    cmp.w #5,d3
    bne.s .autre
    ; Fléchir en cinq trames puis rester sous les coups médians.
    cmp.w #4,d0
    blo.s .flexion
    moveq #4,d0
.flexion
    add.w d0,d0
    bra.s .indice
.autre
    cmp.w #17,d3
    beq.s .indice
    lsr.w #1,d0
    tst.w d3
    bne.s .pas
    ifd RAID
    ; Respiration sur 128 tops. Le pas reste lié au déplacement.
    lsr.w #2,d0
    else
    lsr.w #1,d0
    endc
.pas
    cmp.w #1,d3
    beq.s .intercale
    cmp.w #2,d3
    bne.s .indice
.intercale
    btst #0,Temps+1
    beq.s .indice
    add.w #14,d3
.indice
    and.w #15,d0
    lsl.w #4,d3
    add.w d3,d0
    cmp.w #20,Etat
    bne.s .pose
    cmp.w #10,Puissance
    blo.s .pose
    add.w #16,d0
.pose
    move.w d0,Pose
    addq.w #1,Temps
    cmp.w #32,Temps
    blo.s .fin
    clr.w Action
    cmp.w #5,Etat
    bne.s .fin
    move.w #16,Temps
.fin
    rts
Limites
    move.w X,d1
    add.w d1,d0
    cmp.w #35,d0
    bge.s .droite
    moveq #35,d0
.droite
    cmp.w #284,d0
    ble.s .limite
    move.w #284,d0
.limite
    ifd CONTINENT
    tst.w ObjetPort
    beq.s .garde
    jsr LimitePiste
.garde
    endc
    ; Au sol, garder un espace entre les corps si le garde est acculé.
    tst.b Solo
    bne.s .valide
    tst.w Plonge
    bne.s .corps
    cmp.w #14,HauteurPrecedente
    bhs.s .valide
.corps
    move.w GX,d2
    sub.w d0,d2
    bpl.s .distance
    neg.w d2
.distance
    cmp.w #24,d2
    bhs.s .valide
    move.w GX,d4
    sub.w d1,d4
    bpl.s .ancienne
    neg.w d4
.ancienne
    cmp.w d4,d2
    bhs.s .valide
    move.w d1,d0
.valide
    move.w d0,X
    rts

; Réintroduire les marges implicites des orbes de campagne.
PaireOrbe macro
    ifeq \2-4
    ifeq \1
    moveq #0,\4
    move.w \3(a1),\4
    endc
    ifeq \1-2
    move.l \3(a1),\4
    endc
    ifeq \1-4
    moveq #0,\4
    move.w 2+\3(a1),\4
    swap \4
    endc
    else
    move.l \1+\3(a1),\4
    endc
    endm
; Éviter les quatre décalages et écritures des groupes transparents.
Groupe macro
    PaireOrbe \1,\2,0,d0
    lsr.l d6,d0
    tst.w d0
    bne.s .plein\@
    addq.l #8,a0
    bra.s .apres\@
.plein\@
    not.w d0
plan set 0
    rept 4
    PaireOrbe \1,\2,\2+plan*\2,d1
    lsr.l d6,d1
    move.w (a0),d2
    and.w d0,d2
    or.w d1,d2
    move.w d2,(a0)+
plan set plan+1
    endr
.apres\@
    endm

    include "salle/orbe.i"
Affiche
    ifd ROUTE
    ifd RAID
    ifd CONTINENT
    tst.w Generique
    beq.s .sansMerci
    jmp PeintMerci
.sansMerci
    tst.w Panneau
    bne DessineMenu
    endc
    tst.w Traversee
    beq.s .terre
    jmp DepartValbrume
.terre
    tst.w PauseRecit
    beq.s .action
    jmp ImageChapitre
.action
    ifd CONTINENT
    jsr RetireAttache
    endc
    jsr RetireArc
    bsr PrepareFond
    ifd CONTINENT
    tst.w PasScene
    beq.s .normal
    ; Les jambes sont dans Intact. Garder la cuirasse affaissée et la
    ; couronne aussi pendant la marche vers la sortie, derrière Bram.
    tst.w Couronne
    beq.s .marche
    jsr PeintRoi
.marche
    jsr BramAuBord
    bra .decor
.normal
    tst.w Flacon
    beq.s .acteurs
    jsr DessineFlacon
.acteurs
    tst.w NbPieges
    beq.s .actuel
    jsr DessinePieges
.actuel
    tst.w ObjetPort
    beq.s .horde
    jsr DessineObstacle
.horde
    tst.w PieceLibre
    beq.s .sansPiece
    jsr DessinePiece
.sansPiece
    endc
    bsr DessineHorde
    lea Ancien,a3
    adda.w Page,a3
    tst.w Envol
    bne .decor
    btst #2,Protection+1
    ifd CONTINENT
    beq.s .visible
    ; En démonstration la protection après l’orage ne signale pas de coup.
    tst.w Exhibition
    beq .decor
.visible
    else
    bne .decor
    endc
    else
    move.w Hauteur,HauteurPrecedente
    bsr PublieRoute
    endc
    else
    bsr EffaceOrbe
    move.w Hauteur,HauteurPrecedente
    bsr EffaceG
    ; Restaurer uniquement l'empreinte laissée sur cette page.
    lea Ancien,a3
    adda.w Page,a3
    move.l Dos,a0
    lea Fond,a1
    adda.w (a3),a0
    adda.w (a3),a1
    moveq #47,d7
.efface
    movem.l (a1),d0-d6/a2/a4-a5
    movem.l d0-d6/a2/a4-a5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.efface
    endc
    move.w X,d6
    cmp.w #27,Etat
    bne.s .ancre
    bsr Allonge
    tst.w Sens
    bpl.s .avance
    neg.w d0
.avance
    add.w d0,d6
.ancre
    sub.w #29,d6
    tst.w Sens
    bpl.s .origine
    subq.w #5,d6
.origine
    move.w d6,d0
    and.w #15,d6
    lsr.w #4,d0
    lsl.w #3,d0
    move.w #SolNain,d1
    sub.w Hauteur,d1
    mulu #160,d1
    add.w d1,d0
    move.w d0,(a3)
    move.l Dos,a0
    adda.w d0,a0
    ifd RAID
    bsr CadreNain
    endc
    ifd ROUTE
    tst.w d6
    bne.s .decale
    bsr Aligne
    bra .decor
.decale
    endc
    ifd RAID
    bsr NainRapide
    else
    bsr Prepare
    moveq #47,d7
.ligne
    Groupe 0,12
    Groupe 2,12
    Groupe 4,12
    Groupe 6,12
    Groupe 8,12
    lea 60(a1),a1
    lea 120(a0),a0
    dbra d7,.ligne
    endc
    ifd ROUTE
.decor
    bsr Brasero
    ifd CONTINENT
    jsr LueurCharge
    else
    bsr DessineOrbe
    endc
    ifd RAID
    bsr Sorties
    jsr PeintFleche
    ifd CONTINENT
    jsr PeintBombe
    endc
    bsr DessineChoc
    bsr Statut
    ifd CONTINENT
    tst.w ChronoQuai
    beq.s .repos
    jsr DelaiEscorte
.repos
    tst.w AvanceRaid
    beq.s .sansDepart
    jsr JaugeDepart
.sansDepart
    endc
    tst.w Suspendu
    beq.s .jauge
    jsr PanneauPause
    bra.s .points
.jauge
    jsr JaugeRoyale
.points
    jsr Palmares
    jsr CartelDefi
    jsr PoseArc
    ifd CONTINENT
    tst.w Bilan
    bne.s .finAffiche
    jsr AfficheReserve
    tst.w Tempete
    bne DessineTempete
.finAffiche
    endc
    endc
    rts
    else
    bsr DessineG
    bsr Etincelles
    bsr DessineOrbe
    move.l Dos,a0
    lea 176*160+48(a0),a0
    lea Fond+176*160+48,a1
    moveq #96,d1
    cmp.w #10,Charge
    blo.s .menu
    move.w Charge,d0
    sub.w #10,d0
    lsr.w #2,d0
    add.w #24,d0
    bra.s .libelle
.menu
    cmp.w #15,Duree
    blo.s .bande
    move.w Choix,d0
.libelle
    lea Libelles,a1
    mulu #1024,d0
    adda.l d0,a1
    moveq #0,d1
.bande
    moveq #15,d7
.texte
    rept 16
    move.l (a1)+,(a0)+
    endr
    adda.w d1,a1
    lea 96(a0),a0
    dbra d7,.texte
    tst.w Canal
    beq.s .fin
    cmp.w #10,Charge
    blo.s .fin
    lea -2560(a0),a0
    lea NomOrbe,a1
    moveq #15,d7
.nom
    movem.l (a1)+,d0-d3
    movem.l d0-d3,(a0)
    lea 160(a0),a0
    dbra d7,.nom
.fin
    rts
    endc

Fin
    ifd CONTINENT
    ifd LANCEUR
    tst.w TitreDemande
    bne.s .montre
    cmp.w #5,Transition
    bne.s .garde
.montre
    jsr VueRetour
.garde
    endc
    endc
    ifd ILES
    ; Après la traversée, montrer la ville insulaire dès le premier
    ; secteur lu. Les quatre pages du jeu vont servir de tampon disque.
    cmp.w #2,Transition
    bne.s .rendre
    tst.w EnMer
    beq.s .rendre
    lea Berges+26624,a1
    lea NomEscale,a2
    jsr VueAttente
.rendre
    endc
    move.w #$2700,sr
    NgStopRaster
    NgDebrancheIkbd Vecteur,Masque
    ifd ROUTE
    NgRendMix Registre
    endc
    NgSortiePAL
Retour
    rts
    ifd ROUTE
    ifd FiltresDisque
    opt o-
    endc
    include "traversee/route.i"
    ifd RAID
    ifd FiltresDisque
    opt o1+,o4+,o5+
    endc
    include "raid/asm/combat.i"
    ifd CONTINENT
    include "raid/asm/aventure.i"
    include "raid/asm/potions.i"
    endc
    include "raid/asm/memoire.i"
    include "raid/asm/nain.i"
    include "raid/asm/envol.i"
    include "raid/asm/legende.i"
    ifd CONTINENT
    include "raid/asm/deux.i"
    endc
    ifd FiltresDisque
    opt o-
    endc
    include "raid/asm/sons.i"
    include "raid/asm/partition.i"
    include "raid/asm/regne.i"
    include "raid/asm/roi.i"
    include "../../sdk/asm/common/checksum.i"
    include "raid/asm/campagne.i"
    include "raid/asm/record.i"
    include "raid/asm/serments.i"
    include "raid/asm/depart.i"
    include "raid/asm/chapitre.i"
    include "raid/asm/rideaux.i"
    ifd CONTINENT
    ifd FiltresDisque
    opt o1+,o4+,o5+
    endc
    include "raid/asm/maitrise.i"
    include "raid/asm/projection.i"
    include "raid/asm/retour.i"
    include "raid/asm/marees.i"
    include "raid/asm/piste.i"
    include "raid/asm/balade.i"
    include "raid/asm/lamento.i"
    include "raid/asm/raccord.i"
    include "raid/asm/merci.i"
    include "raid/asm/exhibition.i"
    include "raid/asm/rafale.i"
    include "raid/asm/exploits.i"
    endc
    ifd DISQUETTE
    ifd FiltresDisque
    opt o-
    endc
    include "raid/asm/prologue.i"
    endc
    ifd LANCEUR
    include "raid/asm/attente.i"
    endc
    ifnd CONTINENT
    include "raid/asm/kraken.i"
    endc
    ; Toutes les banques externes passent par le lecteur borné.
NG_PACK_SAFE_ONLY equ 1
    ifd CONTINENT
NG_PACK_FAST equ 1
    endc
    include "../../sdk/asm/common/pack.i"
    endc
SolNain equ 140
    section data
Palette incbin "out/route.pal"
    ifd RAID
    ifd FiltresDisque
Horizon incbin "out/horizon.paires"
    else
Horizon incbin "out/horizon.dat",0,2560
    incbin "out/citadelle.ciel"
    endc
    else
Horizon incbin "out/horizon.dat"
    endc
    ifd RAID
    include "raid/asm/donnees.i"
    else
Arches incbin "out/arches-route.dat"
Village incbin "out/village.dat"
Berges incbin "out/berges.dat"
    endc
    ifd DISQUETTE
Muret incbin "out/rempart.dat",0,1632
    dcb.b 16*1088-1632,0
    else
    ifd RAID
Muret incbin "out/muret.dat"
    else
Muret incbin "out/rempart.dat"
    endc
    endc
    ifnd CONTINENT
Vasque incbin "out/torche.dat"
    endc
    ifd RAID
Musique incbin "out/pont.mus"
    else
Musique incbin "out/ballade.ym"
    endc
    ifd RAID
    ifd CONTINENT
Orbes
    else
Orbes incbin "out/sort.idx"
    endc
    else
Orbes incbin "out/sort.dat"
    endc
    else
    section data
SolNain equ 122
NomOrbe incbin "out/orbe-nom.dat"
Orbes incbin "out/orbes.dat"
    endc
FerLourd incbin "out/lourd.dat"
Fers incbin "out/fers.dat"
    ifnd ROUTE
Palette incbin "out/salle.pal"
Fond incbin "out/salle.dat"
    endc
    ifd RAID
    ifd CONTINENT
    ifnd LANCEUR
    ifd PROFIL_CYCLES
    ; Même budget de miroirs que le jeu sur disquette.
    include "out/miroirs.i"
    else
    ; GEMDOS occupe davantage de mémoire basse que le lanceur. Décoder
    ; tous les miroirs sauf le bloc vide dans le PRG de développement.
TailleReflets equ 10
    endc
    endc
    endc
    ifd DISQUETTE
    ifnd TailleReflets
    include "out/miroirs.i"
    endc
LignesActives incbin "out/colonnes.lig"
Actifs incbin "out/colonnes.dat"
Inverse incbin "out/inverse.dat"
BlocsActifs incbin "out/colonnes.blc"
FinBlocs
    else
LignesActives incbin "out/campagne.lig"
Actifs incbin "out/poses.dat"
Inverse incbin "out/inverse.dat"
    ifd CONTINENT
Reflets incbin "out/miroirs.blc",0,TailleReflets
    else
Reflets incbin "out/miroirs.blc"
    endc
BlocsActifs incbin "out/raid.blc"
    endc
    else
LignesActives incbin "out/actifs.lig"
    ifnd ROUTE
LignesReserve incbin "out/reserve.lig"
    endc
Actifs incbin "out/actifs.dat"
    ifd ROUTE
Inverse incbin "out/inverse.dat"
Reflets incbin "out/reflets.blc"
BlocsActifs incbin "out/route.blc"
    endc
    endc
    ifd ROUTE
    ifd RAID
CadresNain incbin "out/cadres.dat"
    ; Sur disque, récupérer le blason du lanceur dans le tampon des
    ; arches. En développement, le logo est à la fin de DATA.
Arches
    ifd LANCEUR
Blason equ Arches
    dcb.b 10240,0
    else
    ifd EXTRA
Blason equ Horizon
    else
    ifd ILES
Blason incbin "out/titre2.dat"
    else
Blason incbin "out/titre.dat"
    endc
    endc
    endc
    ifd DISQUETTE
    ; Les listes du prologue sont consommées avant les premières frises.
ListesMatin incbin "out/scenes.dat",0,36864
    endc
FinBlason
    endc
    section bss
    ifd RAID
    include "raid/asm/variables.i"
    endc
HorlogeRoute ds.l 1
Camera ds.l 1
PasRoute ds.w 1
DernierPas ds.w 1
EnAttente ds.w 1
Mesure ds.w 1
Registre ds.b 1
Ports ds.b 1
    else
Inverse incbin "out/inverse.dat"
Reflets incbin "out/salle-reflets.blc"
BlocsActifs incbin "out/salle-actifs.blc"
Reserve incbin "out/reserve.dat"
RefletsReserve incbin "out/reserve-reflets.blc"
BlocsReserve incbin "out/salle-reserve.blc"
    ifne (BlocsReserve-RefletsReserve)-(BlocsActifs-Reflets)
    fail "Mismatched mirror tables"
    endc
Libelles incbin "out/gestes.dat"
IndexG incbin "out/garde.idx"
ImagesG incbin "out/garde.dat"
BlocsG incbin "out/garde.blc"
    section bss
    endc
TracesOrbe ds.w 4
Etape ds.w 1
    ifd RAID
Inactif ds.w 1
    endc
QuartTemps ds.w 1
Canal ds.w 1
Energie ds.w 1
Orbe ds.w 1
Cap ds.w 1
VitesseOrbe ds.w 1
Explosion ds.w 1
Lueur ds.w 1
ImageG ds.l 1
TraceG ds.l 3
OffsetG ds.l 3
MancheAvant ds.w 1
Appui ds.w 1
Delai ds.w 1
Marche ds.w 1
Traverse ds.w 1
Rebond ds.w 1
Plonge ds.w 1
PhaseCoup ds.w 1
GX ds.w 1
Face ds.w 1
HauteurPrecedente ds.w 1
Repos ds.w 1
Horloge ds.w 1
ToucheG ds.b 1
Solo ds.b 1
Recule ds.w 1
Vibration ds.w 1
Gel ds.w 1
PointY ds.w 1
Poussee ds.w 1
Eclat ds.w 1
Charge ds.w 1
Puissance ds.w 1
Fenetre ds.w 1
Dernier ds.w 1
Feu ds.b 1
Suivant ds.b 1
Finale ds.b 1
Touche ds.b 1
    ifd RAID
ViseeSuivante ds.b 1
ViseeFinale ds.b 1
GesteReserve ds.b 1
SensReserve ds.b 1
DureeReserve ds.w 1
FenetreEcu ds.w 1
DureeBond ds.w 1
SensBond ds.w 1
    endc
    even
Vecteur ds.l 1
Cles ds.w 2
Valides ds.w 2
Victime ds.w 1
    ifd RAID
RefletsRares ds.b 4*10
    else
Courante ds.b 2880
    ifd ROUTE
    ; Aligne consomme chaque bloc miroir avant de lire le suivant.
RefletsRares ds.b 10
    endc
    endc
    ifnd ROUTE
Cases ds.b 92160
    endc
Elan ds.w 1
Echelle ds.w 1
Duree ds.w 1
Choix ds.w 1
Masque ds.b 1
Paquet ds.b 1
Manche ds.b 1
    even
Haut ds.b 1
Bas ds.b 1
Gauche ds.b 1
Droite ds.b 1
Precedent ds.b 1
    even
EtatSysteme ds.b 64
Dos ds.l 1
Page ds.w 1
Ancien ds.w 4
X ds.w 1
Sens ds.w 1
Hauteur ds.w 1
Action ds.w 1
Etat ds.w 1
Temps ds.w 1
Pose ds.w 1
Pret ds.b 1
Verrou ds.b 1
MemoSaut ds.b 1
Amorti ds.b 1
Altitude ds.w 1
VitesseY ds.w 1
VitesseX ds.w 1
FractionX ds.w 1
Touches ds.b 128
    ifd CONTINENT
TouchesPhysiques ds.b 128
    endc
    ifd ROUTE
Ecran ds.b 128256
    ifd CONTINENT
    ifgt OrdreRideau+1000-Ecran-128000
    fail "Transition exceeds spare page"
    endc
    endc
    ifd DISQUETTE
Reflets ds.b TailleReflets
    endc
    else
Ecran ds.b 96256
    endc
    end
