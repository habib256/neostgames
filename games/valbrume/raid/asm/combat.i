    include "traversee/talus.i"
; Chaque attaquant garde son orientation pendant toute la fente.
VieMaxBram dc.w 5
    ifd CONTINENT
; Même ordre que le menu et le profil. Ne jamais indexer avec un profil invalide.
VieInitiale
    move.w Difficulte,d0
    add.w d0,d0
    lea .vie(pc),a0
    move.w (a0,d0.w),VieMaxBram
    rts
.vie dc.w 6,5,4

; D0 = nombre de rencontres. Le roi et les défis restent hors du port.
; Z si la vague courante termine le lieu. Préserver les registres d'adresse.
LongueurLieu
    moveq #5,d0
    tst.w Port
    beq.s .fin
    tst.w Epreuve
    bne.s .fin
    move.w Quartier,d0
    move.b .port(pc,d0.w),d0
.fin
    cmp.w Vague,d0
    rts
.port incbin "out/vagues.dat"
    endc
VieG equ 2
ModeG equ 4
TempsG equ 6
DirG equ 8
PoseG equ 10
RaceG equ 12
AltitudeG equ 14
TailleG equ 16
    ifd CONTINENT
FuiteG equ 8
VolG equ 9
RebondG equ 10
EnclumeG equ 11
ChuteG equ 12
RelaisG equ 13
RenvoiG equ 14
RetombeG equ 15
    endc

Relance
    move.w sr,-(sp)
    ori.w #$0700,sr
    move.b FrontFeu,d0
    bne.s .front
    move.b Manche,d0
.front
    clr.b FrontFeu
    move.w (sp)+,sr
    move.b d0,d2
    and.b #$80,d0
    or.b Touches+$1d,d0
    ifd CONTINENT
    or.b Touches+$1c,d0
    or.b Touches+1,d0
    endc
    move.b Feu,d1
    move.b d0,Feu
    beq .fin
    tst.b d1
    bne .fin
    cmp.w #1,Bilan
    bne.s .titre
    ifd CONTINENT
    tst.w Epreuve
    bne OuvreMenu
    jmp SortDuVal
    else
    cmp.w #2,Port
    beq .joue
    jsr RelaisDuel
    cmp.w #DefiRois,Epreuve
    bne.s .suiteActe
    tst.w Port
    beq.s .embarque
.suiteActe
    move.w Port,Transition
    addq.w #1,Transition
    rts
    endc
.titre
    ifnd CONTINENT
    cmp.w #3,Bilan
    bne .revanche
    endc
    clr.w EffetDemo
    clr.w PlanDemo
    ifd CONTINENT
    ; Un appui bref peut échapper à AvanceDemo : rendre ici aussi les
    ; dalles du val avant le menu. Sans effet hors de la visite.
    move.w d2,-(sp)
    jsr FinBalade
    move.w (sp)+,d2
    endc
    ifd LANCEUR
    ; À partir du premier combat, Intact redevient le fond de l'arène.
    ; Utiliser la page TOS invisible pour garder la prochaine étape.
    ifd CONTINENT
    tst.w VisiteUsee
    bne.s .deja
    endc
    move.w d2,-(sp)
    jsr ProchaineVue
    move.w (sp)+,d2
.deja
    endc
    ifd CONTINENT
    bra OuvreMenu
    else
    tst.w AccueilIles
    beq.s .continent
    clr.w AccueilIles
    cmp.w #Reprise,Epreuve
    bne.s .suiteActe1
    jmp ReprendActe
.suiteActe1
    cmp.w #Survie,Epreuve
    beq .joue
.embarque
    jmp VersMer
.continent
    cmp.w #Reprise,Epreuve
    bne.s .suiteActe2
    jmp ReprendActe
.suiteActe2
    btst #2,d2
    bne.s .mines
    tst.b Touches+$4b
    bne.s .mines
    btst #3,d2
    bne.s .suite
    tst.b Touches+$4d
    bne.s .suite
    ; Depuis le titre, Haut + Feu lance directement le duel.
    btst #0,d2
    bne.s .duel
    tst.b Touches+$48
    beq .joue
.duel
    st Raccourci
    bsr NouvellePartie
    st Verrou
    bra EntreeRoi
.suite
    st Raccourci
    move.w #1,Transition
    rts
.mines
    st Raccourci
    move.w #2,Transition
    rts
.revanche
    tst.w EnMer
    beq.s .terre
    jmp RejoueKraken
.terre
.joue
    move.w #13,Bruit
    bsr NouvellePartie
    cmp.w #DefiRois,Epreuve
    beq EntreeRoi
    endc
.fin
    rts
NouvellePartie
    ifnd CONTINENT
    bsr NettoieGardien
    else
    bsr EffacePanneau
    clr.w Flacon
    clr.w NbPieges
    ; Ni pièce ni voleur de la partie précédente dans la suivante.
    clr.w PieceLibre
    clr.w Tempete
    clr.w OrageDemande
    clr.w PrepareMagie
    clr.w PauseRecit
    clr.w Suspendu
    clr.w OndeRoi
    clr.w HauteurEcu
    clr.w DirectionEcu
    clr.w ArriereRecent
    clr.w ArriereReserve
    clr.w ReversPossible
    clr.w RiposteArc
    endc
    clr.l TracesTir
    clr.l TracesTir+4
    clr.b FrontFeu
    clr.w DureeChoc
    ifd CONTINENT
    clr.l ScoreComplet
    else
    clr.w Points
    endc
    clr.w Serie
    clr.w DureeSerie
    clr.w Ruban
    clr.w DelaiRuban
    clr.w Foudre
    clr.w TemoinBas
    move.l #-1,AncienScore
    move.l #-1,AncienScore+4
    clr.w Envol
    clr.w ChuteRoi
    clr.w SensFleche
    clr.w ChuteFleche
    move.w #-1,CleArcher
    bsr ChargeBande
    move.l #-1,DerniereCle
    ifd CONTINENT
    move.l #-1,AutreCle
    clr.w DernierCache
    endc
    move.l #-1,VueFond
    clr.w RoiChoc
    clr.w RoiFurie
    lea Etape,a0
    lea Vecteur,a1
.raz
    clr.w (a0)+
    cmpa.l a1,a0
    blo.s .raz
    lea X,a0
    lea Touches,a1
.heros
    clr.w (a0)+
    cmpa.l a1,a0
    blo.s .heros
    st Feu
    clr.w Elan
    clr.w Duree
    clr.w Echelle
    move.w #160,X
    move.w #1,Sens
    ifd CONTINENT
    bsr VieInitiale
    endc
    move.w VieMaxBram,Coeurs
    clr.w Vague
    move.w #1,Secteur
    clr.w CycleRaid
    clr.w TourSurvie
    clr.w TotalVagues
    clr.l InfoPage
    clr.l InfoPage+4
    clr.w Protection
    clr.w Bilan
    clr.w Repit
    clr.w AvanceRaid
    move.l #36864,Camera
    lea Vues,a0
    moveq #3,d0
.pages
    move.l #-1,(a0)+
    dbra d0,.pages
    clr.l Scores
    clr.l Scores+4
    ifd CONTINENT
    bsr DepartVague
    ifd BENCH
    ifeq BENCH-29
    tst.w Port
    beq.s .sansPort
    move.w #4,Vague
    rts
.sansPort
    endc
    ifge BENCH-32
    ifle BENCH-36
    tst.w Port
    beq.s .sansQuai
    moveq #0,d0
    move.b .passage+BENCH-32(pc),d0
    move.w d0,Vague
    bra.s .sansQuai
.passage dc.b 3,1,2,2,3,0
.sansQuai
    endc
    endc
    ifge BENCH-22
    ifle BENCH-27
    tst.w Port
    beq.s .sansPort
    ; Marché 4, chantier 4, fonderie 2, grotte 3, écluse 4, phare 5.
    moveq #0,d0
    move.b .precedente+BENCH-22(pc),d0
    move.w d0,Vague
    bra.s .sansPort
.precedente dc.b 3,3,1,2,3,4
.sansPort
    endc
    endc
    endc
    endc
Renforts
    ifd CONTINENT
    lea Artificier,a0
    moveq #(FinPoudre-Artificier)/4-1,d0
.poudre
    clr.l (a0)+
    dbra d0,.poudre
    tst.w Vague
    bne.s .memePiste
    clr.w NbPieges
    clr.w PieceLibre
.memePiste
    jsr DebutExploit
    clr.w SurCoffre
    clr.w PrevoitG
    clr.w PrimesVague
    clr.w GardeBrisee
    clr.w Echappee
    move.w FoudrePrete,FoudreVague
    clr.w PrepareMagie
    move.l Camera,AncienneCamera
    move.l ScoreComplet,ButinVague
    move.w Mana,ManaVague
    clr.w Distribue
    ; La potion non ramassée reste sur le chemin, dans son chapitre.
    tst.w Vague
    bne.s .memeLieu
    clr.w Flacon
.memeLieu
    endc
    clr.w PierreUse
    clr.w RepitParade
    clr.w DureeBond
    clr.w FenetreEcu
    clr.w Assauts
    move.w #300,TempsVague
    addq.w #1,TotalVagues
    move.w Coeurs,Integrite
    addq.w #1,Vague
    ; À la frontière, même une page à caméra identique change de fond.
    bsr ChoisitEtape
    jsr OuvreChapitre
    lea Bande,a5
    moveq #(4*TailleG)/4-1,d0
.vide
    clr.l (a5)+
    dbra d0,.vide
    lea Bande,a5
    clr.w TirMine
    clr.w TirsArcher
    ifd CONTINENT
    moveq #RegleUnique,d0
    jsr Regle
    beq.s .horsArene
    bra PlaceArene
.horsArene
    endc
    ifnd CONTINENT
    cmp.w #2,Port
    beq ReleveMine
    endc
    moveq #RegleTenaille,d0
    jsr Regle
    beq.s .normale
    jmp Tenaille
.normale
    tst.w Port
    ifd CONTINENT
    bne.s .port
    jmp PatrouillePiece
.port
    else
    beq Patrouille
    endc
    ifd CONTINENT
    bra PatrouilleQuai
    else
    move.w #278,(a5)
    move.w #-1,DirG(a5)
    move.w Vague,d0
    addq.w #1,d0
    cmp.w #5,d0
    bls.s .vie
    moveq #5,d0
.vie
    move.w d0,VieG(a5)
    cmp.w #1,Vague
    beq Cible
    lea TailleG(a5),a5
    move.w #40,(a5)
    move.w #1,DirG(a5)
    subq.w #1,d0
    move.w d0,VieG(a5)
    ; Le second adversaire laisse le temps de finir le premier combo.
    move.w #60,TempsG(a5)
    endc
; La garde se verrouille sur l'adversaire vivant le plus proche.
Cible
    tst.w Couronne
    beq.s .sansRoi
    jmp GardeRoi
.sansRoi
    st Solo
    clr.w VieCible
    move.w #320,d5
    lea Bande,a5
    bsr.s Examine
    lea Bande+TailleG,a5
    bsr.s Examine
    lea Eclaireur,a5
    bsr.s Examine
    lea Archer,a5
Examine
    tst.w VieG(a5)
    ble.s .fin
    cmp.w #5,ModeG(a5)
    beq.s .fin
    ifd CONTINENT
    cmp.w #FuiteG,ModeG(a5)
    bhs.s .fin
    endc
    bsr DistanceG
    cmp.w d5,d1
    bhs.s .fin
    move.w d1,d5
    move.w (a5),GX
    move.w d2,Face
    move.w VieG(a5),VieCible
    ifd CONTINENT
    ; La jauge n'a que cinq gemmes. Au-delà, elle couvrirait le cartel.
    cmp.w #5,VieCible
    bls.s .cinq
    move.w #5,VieCible
.cinq
    endc
    cmp.w #68,d1
    shi Solo
.fin
    rts
DistanceG
    move.w X,d1
    sub.w (a5),d1
    moveq #1,d2
    tst.w d1
    bpl.s .fin
    neg.w d1
    moveq #-1,d2
.fin
    rts

Affrontement
    ifd BENCH
    ifeq BENCH-3
    rts
    endc
    endc
    ifd CONTINENT
    tst.w PieceLibre
    beq.s .potion
    jsr PrendPiece
.potion
    tst.w Flacon
    beq.s .etat
    bsr Ramasse
.etat
    endc
    tst.w Protection
    beq.s .libre
    subq.w #1,Protection
.libre
    ifd CONTINENT
    tst.w NbPieges
    beq.s .piste
    jsr TestPieges
    tst.w Envol
    bne .fin
.piste
    tst.w ObjetPort
    beq.s .combat
    jmp TraversePort
.combat
    endc
    tst.w Couronne
    beq.s .patrouille
    jmp TourRoi
.patrouille
    tst.w RepitParade
    beq.s .bande
    subq.w #1,RepitParade
.bande
    ; Suivi a déjà soustrait la caméra. Garder les quatre abscisses
    ; jusqu’après les corrections de distance et de bord (8 octets).
    move.w Archer,-(sp)
    move.w Eclaireur,-(sp)
    move.w Bande+TailleG,-(sp)
    move.w Bande,-(sp)
    lea Bande,a5
    bsr Rival
    lea Bande+TailleG,a5
    bsr Rival
    lea Eclaireur,a5
    bsr Rival
    lea Archer,a5
    bsr Rival
    tst.w SensFleche
    beq.s .sansFleche
    bsr VolFleche
.sansFleche
    ifd CONTINENT
    bsr VolBombe
.temoin
    ; Attendre la fin de toutes les touches du top, y compris d'un sort.
    tst.l DernierTemoin
    beq.s .espace
    bsr Panique
    else
    tst.w TirMine
    beq.s .espace
    bsr VolMine
    endc
.espace
    bsr EspaceG
    ; Un pas de recul ou de séparation peut suivre une décision de
    ; repos. Conserver les attaques, impacts, entrées et projections.
    lea Bande,a5
    moveq #2,d7
.appuis
    move.w (sp)+,d0
    cmp.w (a5),d0
    beq.s .suivant
    tst.w ModeG(a5)
    bne.s .suivant
    tst.w VieG(a5)
    beq.s .suivant
    ifnd CONTINENT
    cmp.w #2,Port
    beq.s .suivant
    endc
    cmp.w #1,PoseG(a5)
    bhi.s .suivant
    move.w #2,PoseG(a5)
.suivant
    lea TailleG(a5),a5
    dbra d7,.appuis
    move.w (sp)+,d0
    cmp.w (a5),d0
    beq.s .cible
    tst.w ModeG(a5)
    bne.s .cible
    tst.w VieG(a5)
    beq.s .cible
    ; Au bord de l’écran, le suivi peut déplacer le tireur même pendant
    ; son armé. Animer les appuis sans changer l’horloge du tir.
    ifd CONTINENT
    tst.w Artificier
    beq.s .pasTireur
    endc
    tst.w TempsG(a5)
    beq.s .pasTireur
    move.w PoseG(a5),d0
    beq.s .pasTireur
    ifd CONTINENT
    cmp.w #20,d0
    beq.s .pasTireur
    endc
    bra.s .cible
.pasTireur
    bsr PasArcher
.cible
    bsr Cible
    tst.w Coeurs
    bne.s .suite
    bra PerdVie
.suite
    move.w Bande+VieG,d0
    or.w Bande+VieG+TailleG,d0
    or.w Eclaireur+VieG,d0
    or.w Archer+VieG,d0
    or.w SensFleche,d0
    ifd CONTINENT
    or.w MecheBombe,d0
    or.w SouffleBombe,d0
    endc
    bne .fin
    ifd CONTINENT
    cmp.w #DeuxJoueurs,EnArene
    bne.s .repos
    cmp.w #1,RangDuo
    beq ReleveDuo
.repos
    endc
    clr.w TirMine
    tst.w AvanceRaid
    bne .marche
    tst.w Repit
    bne.s .attente
    jsr PrimeSiege
.attente
    addq.w #1,Repit
    ifd CONTINENT
    ; Une seconde entière à compter de la dernière menace, y compris
    ; une mèche abandonnée. Le repos qui suit n'a pas de limite.
    moveq #50,d0
    cmp.w #30*60,SeuilDemo
    bne.s .attend
    moveq #60,d0
    else
    moveq #18,d0
    cmp.w #5,Vague
    blo.s .attend
    moveq #45,d0
    endc
.attend
    cmp.w Repit,d0
    bhi .fin
    clr.w Repit
    ifd CONTINENT
    ; L'arène compte la manche, puis enchaîne ou rend son verdict.
    moveq #RegleUnique,d0
    jsr Regle
    beq.s .lieu
    bra MancheGagnee
.lieu
    ; Compter aussi la dernière vague avant le roi ou l'embarquement.
    tst.w Integrite
    beq.s .etape
    jsr SansBlessure
.etape
    bsr LongueurLieu
    bhi.s .avance
    else
    cmp.w #5,Vague
    blo.s .avance
    endc
    moveq #RegleSansFin,d0
    jsr Regle
    bne.s .avance
    cmp.w #1,Port
    bne.s .dansLesTerres
    ifd CONTINENT
    tst.w Epreuve
    bne.s .bateau
    cmp.w #NbQuartiers,Quartier
    blo.s .avance
.bateau
    endc
    ifd CONTINENT
    jmp VersLaTour
    else
    jmp LargueAmarres
    endc
.dansLesTerres
    tst.w Epreuve
    bne.s .chef
    cmp.w #4,Secteur
    blo.s .avance
.chef
    ifd CONTINENT
    ; Le roi lui aussi attend le départ choisi par le joueur.
    bra.s .signal
    else
    bra EntreeRoi
    endc
.avance
    ifd CONTINENT
    bsr GagneNiveau
    else
    move.w Coeurs,d0
    cmp.w Integrite,d0
    bne.s .aide
    move.w #5,Ruban
    move.w #54,DelaiRuban
    move.w #500,d0
    bsr Renom
.aide
    endc
    ; Aucune, une ou deux gemmes entre les vagues, sans dépasser le plafond de Bram.
    ; Une gemme entre les vagues au premier niveau seulement.
    tst.w Difficulte
    bne.s .aucun
    moveq #RegleSansFin,d0
    jsr Regle
    beq.s .soins
    cmp.w #5,Vague
    bne.s .aucun
.soins
    addq.w #1,Coeurs
    cmp.w #Facile,Difficulte
    bne.s .plafond
    addq.w #1,Coeurs
.plafond
    move.w Coeurs,d0
    cmp.w VieMaxBram,d0
    bls.s .aucun
    move.w VieMaxBram,Coeurs
.aucun
    ifd CONTINENT
.signal
.marche
    bsr DepartDroite
    beq .fin
    else
    move.w #1,AvanceRaid
    move.l Camera,Passage
.marche
    move.l Camera,d0
    sub.l Passage,d0
    cmp.l #-36864,d0
    bge.s .bord
    add.l #73728,d0
.bord
    cmp.l #36864,d0
    bgt.s .fin
    cmp.l #92,d0
    blt.s .fin
    endc
    clr.w AvanceRaid
    ifd CONTINENT
    bsr LongueurLieu
    else
    cmp.w #5,Vague
    endc
    bne Renforts
    moveq #RegleSansFin,d0
    jsr Regle
    beq.s .campagne
    jmp FinTour
.campagne
    ifd CONTINENT
    tst.w Port
    beq.s .route
    jmp SortDuLieu
.route
    tst.w Epreuve
    bne EntreeRoi
    cmp.w #4,Secteur
    bhs EntreeRoi
    jmp SortDuLieu
    else
    addq.w #1,Secteur
    clr.w Vague
    bra Renforts
    endc
.fin
    rts

; Échelonner la poursuite quand le nain saute derrière le premier.
EspaceG
    lea Bande,a5
    lea TailleG(a5),a4
    bsr.s PaireG
    tst.w Eclaireur+VieG
    beq.s .tireur
    lea Eclaireur,a5
    lea Bande,a4
    bsr.s PaireG
    lea Eclaireur,a5
    lea Bande+TailleG,a4
    bsr.s PaireG
.tireur
    tst.w Archer+VieG
    beq.s .fin
    lea Archer,a5
    lea Bande,a4
    bsr.s PaireG
    lea Archer,a5
    lea Bande+TailleG,a4
    bsr.s PaireG
    lea Archer,a5
    lea Eclaireur,a4
    bra.s PaireG
.fin
    rts
PaireG
    ifd CONTINENT
    cmp.w #FuiteG,ModeG(a5)
    bhs.s .fin
    cmp.w #FuiteG,ModeG(a4)
    bhs.s .fin
    endc
    cmp.w #5,ModeG(a5)
    beq.s .fin
    cmp.w #5,ModeG(a4)
    beq.s .fin
    tst.w VieG(a5)
    beq.s .fin
    tst.w VieG(a4)
    beq.s .fin
    move.w (a5),d0
    sub.w (a4),d0
    bpl.s .ecart
    exg a4,a5
    neg.w d0
.ecart
    moveq #38,d3
    cmpa.l #Archer,a5
    beq.s .arc
    cmpa.l #Archer,a4
    bne.s .mesure
.arc
    moveq #44,d3
.mesure
    cmp.w d3,d0
    bhs.s .fin
    ; Rétablir l'écart en marchant, y compris si Bram vient de sauter
    ; derrière un groupe. Ne jamais déplacer un acteur de toute sa largeur.
    sub.w d0,d3
    cmp.w #3,d3
    bls.s .pousse
    moveq #3,d3
.pousse
    move.w (a5),d0
    cmp.w X,d0
    blt.s .gauche
    cmp.w #280,d0
    bge.s .fin
    add.w d3,d0
    move.w d0,(a5)
    bra BorneG
.gauche
    move.w (a4),d0
    sub.w d3,d0
    move.w d0,(a4)
    move.l a4,a5
    bra BorneG
.fin
    rts

Rival
    ifd CONTINENT
    cmp.w #VolG,ModeG(a5)
    blo.s .pied
    jmp AvanceVolG
.pied
    endc
    tst.w VieG(a5)
    bne.s .vivant
    cmp.w #3,ModeG(a5)
    bne .fin
    addq.w #1,TempsG(a5)
    cmp.w #44,TempsG(a5)
    bhs.s .disparu
    bra BorneG
.disparu
    clr.w ModeG(a5)
    rts
.vivant
    cmp.w #5,ModeG(a5)
    beq ArriveG
    ifd CONTINENT
    cmp.w #FuiteG,ModeG(a5)
    beq Detale
    endc
    bsr BorneG
    bsr DistanceG
    tst.w Orbe
    beq.s .marteau
    tst.w Explosion
    bne.s .marteau
    move.w Orbe,d0
    sub.w (a5),d0
    add.w #18,d0
    cmp.w #36,d0
    bhi.s .marteau
    ifnd CONTINENT
    cmp.w #2,Port
    bne.s .impact
    tst.w Couronne
    bne.s .impact
    cmp.w #2,RaceG(a5)
    beq.s .marteau
    cmp.w #1,RaceG(a5)
    bne.s .impact
    cmp.w #10,Energie
    bhs.s .impact
    move.w #8,Explosion
    bra ParadeMine
    endc
.impact
    move.w #8,Explosion
    move.w #2,Gel
    move.w Energie,d0
    lsr.w #4,d0
    cmp.w #3,d0
    blo.s .orbe
    addq.w #1,d0
.orbe
    addq.w #1,d0
    ifd CONTINENT
    ; Un projectile ne consomme jamais la prochaine frappe du marteau.
    bsr ChocEnnemi
    bsr ImpactRaid
    bra CompteTouche
    else
    bra Blessure
    endc
.marteau
    tst.w Charge
    bne .ia
    tst.b Touche
    bne .ia
    cmp.w #48,d1
    bls.s .portee
    ; Six pixels de fente supplémentaires, uniquement pour le poignard.
    cmp.w #27,Etat
    bne .ia
    bsr Allonge
    add.w #54,d0
    cmp.w d0,d1
    bhi .ia
.portee
    cmp.w Sens,d2
    beq .ia
    move.w Pose,d0
    and.w #15,d0
    move.w Etat,d3
    cmp.w #4,d3
    beq.s .test
    cmp.w #18,d3
    blo .ia
    cmp.w #20,d3
    bls.s .test
    cmp.w #23,d3
    beq.s .court
    cmp.w #27,d3
    blo .ia
    cmp.w #31,d3
    bhi .ia
.court
    and.w #7,d0
    add.w d0,d0
.test
    move.w d0,PhaseCoup
    ifnd CONTINENT
    ; La pince reste près du sol. Le coup rasant et la charge
    ; traversent la carapace, les coups hauts passent au-dessus.
    cmp.w #2,Port
    bne.s .port
    tst.w Couronne
    bne.s .contact
    bra MarteauMine
    endc
.port
    tst.w Port
    beq.s .contact
    lea Bande+TailleG,a0
    cmpa.l a0,a5
    bne.s .contact
    cmp.w #19,Etat
    beq .ia
    cmp.w #18,Etat
    bne.s .contact
    cmp.w #8,PhaseCoup
    blo .ia
    cmp.w #11,PhaseCoup
    bhi .ia
    st Touche
    move.w #3,Gel
    move.w #36,PointY
    move.w #5,Eclat
    moveq #4,d0
    bra Blessure
.contact
    bsr Contact
    tst.b Touche
    beq.s .ia
    clr.w Poussee
    move.w Puissance,d0
    ifd CONTINENT
    cmp.w #48,d0
    blo.s .partiel
    cmp.w #20,Etat
    bne.s .partiel
    moveq #8,d0
    bra Blessure
.partiel
    endc
    lsr.w #4,d0
    addq.w #1,d0
    cmp.w #27,Etat
    beq Blessure
    cmp.w #28,Etat
    beq Blessure
    addq.w #1,d0
    bra Blessure
.ia
    tst.w Couronne
    bne .fin
    lea Archer,a0
    cmpa.l a0,a5
    beq PenseArcher
    ifnd CONTINENT
    cmp.w #2,Port
    beq PenseMine
    endc
    cmp.w #2,ModeG(a5)
    beq .blesse
    cmp.w #6,ModeG(a5)
    beq .blesse
    ifd CONTINENT
    cmp.w #RondacheG,ModeG(a5)
    bne.s .repli
    jmp AttendVeteran
.repli
    endc
    cmp.w #4,ModeG(a5)
    bne.s .sansRetrait
    jmp RetraitRaid
.sansRetrait
    tst.w ModeG(a5)
    bne .lame
    move.w d2,DirG(a5)
    ifd CONTINENT
    cmp.w #DeuxJoueurs,EnArene
    beq PiloteDuo
    endc
    move.w HorlogeRoute+2,d0
    lsr.w #4,d0
    and.w #1,d0
    move.w d0,PoseG(a5)
    tst.w TempsG(a5)
    beq.s .approche
    subq.w #1,TempsG(a5)
    rts
.approche
    ; L'éclaireur de gauche arme à distance puis se jette en avant.
    jsr EstLancier
    beq.s .normal
    cmp.w #50,d1
    bls.s .arme
.normal
    cmp.w #36,d1
    bls.s .arme
    add.w d2,(a5)
    cmp.w #76,d1
    blo.s .pas
    ifd CONTINENT
    ; Appui lourd du vétéran. Trois pixels puis un au lieu de deux
    ; pas égaux. Le dernier mètre conserve la cadence commune.
    cmpa.l #Bande,a5
    bne.s .rapide
    cmp.w #5,Vague
    bne.s .rapide
    tst.w Epreuve
    bne.s .rapide
    tst.w Port
    bne.s .rapide
    tst.w PrevoitG
    bne.s .rapide
    btst #0,HorlogeJeu+1
    beq.s .pas
    add.w d2,(a5)
.rapide
    endc
    add.w d2,(a5)
.pas
    move.w #2,PoseG(a5)
    bra BorneG
.arme
    cmp.w #22,d1
    bhs.s .pret
    ; Acculé au bord, il ne peut plus reculer : il frappe.
    move.w (a5),d0
    sub.w d2,(a5)
    bsr BorneG
    cmp.w (a5),d0
    bne.s .recule
    bra.s .pret
.recule
    rts
.pret
    ifd CONTINENT
    ; Les deux exercices de projection. Le premier gobelin hésite
    ; devant la charge, puis arme son attaque même si Feu reste tenu.
    tst.w Charge
    beq.s .frappe
    cmp.w #48,Charge
    bhs.s .frappe
    tst.w Port
    bne.s .frappe
    tst.w Epreuve
    bne.s .frappe
    cmp.w #1,Secteur
    bne.s .frappe
    cmp.w #3,Vague
    beq.s .alignes
    cmp.w #4,Vague
    bne.s .frappe
.alignes
    cmpa.l #Bande,a5
    bne.s .frappe
    rts
.frappe
    endc
    move.w #1,ModeG(a5)
    move.w #4,PoseG(a5)
    tst.b Feintes
    beq.s .choix
    jsr FeinteRaid
    cmp.w #4,ModeG(a5)
    beq .fin
.choix
    ifd CONTINENT
    bra ArmeG
.lame
    bra EscrimeG
    else
    tst.w Port
    beq ArmeG
    rts
.lame
    tst.w Port
    beq EscrimeG
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #32,d0
    bhs .retour
    lsr.w #2,d0
    addq.w #4,d0
    move.w d0,PoseG(a5)
    bsr EstLancier
    beq.s .frappe
    cmp.w #8,TempsG(a5)
    blo .fin
    cmp.w #16,TempsG(a5)
    bhi .fin
    cmp.w #34,d1
    blo.s .frappe
    cmp.w DirG(a5),d2
    bne.s .frappe
    add.w d2,(a5)
    add.w d2,(a5)
    add.w d2,(a5)
    subq.w #3,d1
.frappe
    cmp.w #16,TempsG(a5)
    bne .fin
    cmp.w DirG(a5),d2
    bne .fin
    cmp.w #43,d1
    bhi .fin
    tst.w Protection
    bne .fin
    tst.w Hauteur
    bne .fin
    cmp.w #24,Action
    beq .fin
    cmp.w #25,Action
    beq .fin
    ; La pince du crabe frappe les jambes.
    cmp.w #1,Port
    bne.s .torse
    lea Bande+TailleG,a0
    cmpa.l a0,a5
    bne.s .torse
    bsr PareBas
    bra.s .bloque
.torse
    bsr PareDeFace
.bloque
    beq .fin
    tst.b Contre
    beq BlesseNain
    tst.b Bas
    beq BlesseNain
    tst.w Action
    bne BlesseNain
    bra PareLame
.retour
    clr.w ModeG(a5)
    move.w #20,TempsG(a5)
    move.w Vague,d0
    sub.w d0,TempsG(a5)
    endc
.fin
    rts
.blesse
    bra RepliG
BlesseNain
    ifd CONTINENT
    ; Un soin ultérieur, même complet, ne rend pas la vague parfaite.
    clr.w Integrite
    endc
    bsr ChocBram
    ifd CONTINENT
    clr.w ReversPossible
    clr.w ArriereReserve
    endc
    clr.w Plonge
    clr.w Rebond
    clr.w DureeBond
    clr.w FenetreEcu
    clr.b MemoSaut
    move.w #6,Bruit
    clr.w Serie
    clr.w Ruban
    subq.w #1,Coeurs
    move.w Difficulte,d0
    add.w d0,d0
    lea Repits(pc),a0
    move.w (a0,d0.w),Protection
    move.w #3,Gel
    clr.w Canal
    clr.w Charge
    clr.w Puissance
    clr.w Fenetre
    clr.b Suivant
    clr.b Finale
    clr.w DureeReserve
    neg.w d2
    move.w d2,Sens
    moveq #24,d1
    bra Lance
Repits dc.w 42,30,24
RepliG
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #4,d0
    bhi.s .soin
    ifd CONTINENT
    ; Le choc suit le sens de la frappe, même si Bram saute par-dessus.
    ; Les pinces s'ancrent, le mousse glisse, le reste de la troupe
    ; encaisse le recul initial de quatre, deux, un puis un pixel.
    move.w DirG(a5),d2
    tst.w Port
    beq.s .impulsion
    cmpa.l #Bande+TailleG,a5
    bne.s .mobile
    sub.w d2,(a5)
    bra.s .soin
.mobile
    cmpa.l #Eclaireur,a5
    bne.s .impulsion
    sub.w d2,(a5)
    sub.w d2,(a5)
.impulsion
    sub.w d2,(a5)
    cmp.w #2,d0
    bhi.s .soin
    beq.s .second
    sub.w d2,(a5)
    sub.w d2,(a5)
.second
    else
    sub.w d2,(a5)
    endc
    sub.w d2,(a5)
.soin
    cmp.w #6,ModeG(a5)
    bne.s .normal
    lsr.w #1,d0
.normal
    lsr.w #2,d0
    cmp.w #3,d0
    blo.s .recule
    clr.w ModeG(a5)
    clr.w TempsG(a5)
    moveq #0,d0
    bra.s .image
.recule
    add.w #12,d0
.image
    move.w d0,PoseG(a5)
    bra BorneG
Blessure
    ifd CONTINENT
    jsr PareVeteran
    beq.s .confirme
    rts
.confirme
    bsr CoupPorte
    tst.w FoudrePrete
    beq.s .impact
    move.w #2,Serie
.impact
    endc
    bsr ChocEnnemi
    bsr ImpactRaid
    ifd CONTINENT
    jsr PrimeTechnique
    cmp.w #20,Etat
    bne.s .haut
    cmp.w #48,Puissance
    blo.s CompteTouche
    jmp Enclume
.haut
    cmp.w #19,Etat
    bne.s CompteTouche
    jmp ProjetteG
CompteTouche
.points
    ; Après la série et son éventuel éclair, payer les dégâts réels.
    ; Le roi conserve le barème de série. Les sorts et les bombes
    ; passent directement à Degats, sans prime de contact.
    tst.w Couronne
    bne.s Degats
    move.w d0,-(sp)
    cmp.w VieG(a5),d0
    bls.s .paie
    move.w VieG(a5),d0
.paie
    mulu #100,d0
    bsr Renom
    move.w (sp)+,d0
Degats
    cmp.w #2,Capitaine
    bne.s .suite
    clr.l Scores
    clr.l Scores+4
.suite
    endc
    tst.w Couronne
    bne BlesseRoi
    move.w d2,DirG(a5)
    clr.w TempsG(a5)
    move.w #2,ModeG(a5)
    move.w #12,PoseG(a5)
    ifd CONTINENT
    ; La seconde garde du capitaine tient au moins deux coups, le temps
    ; que son artificier entre en jeu.
    cmp.w #2,Capitaine
    bne.s .entier
    cmpa.l #Bande,a5
    bne.s .entier
    cmp.w #2,d0
    bls.s .entier
    moveq #2,d0
.entier
    endc
    sub.w d0,VieG(a5)
    ifd CONTINENT
    ble.s .mort
    cmp.w #DeuxJoueurs,EnArene
    beq.s BorneG
    jsr ObserveBram
    bra.s BorneG
.mort
    cmp.w #1,Capitaine
    bne.s .vaincu
    jmp SecondeGarde
.vaincu
    else
    bgt.s BorneG
    endc
    move.w #7,Bruit
    move.w #250,d0
    bsr Renom
    clr.w VieG(a5)
    move.w #3,ModeG(a5)
    clr.w PoseG(a5)
    ifd CONTINENT
    bsr TemoinMort
    bsr DeposeFlacon
    endc
BorneG
    cmp.w #40,(a5)
    bge.s .droite
    move.w #40,(a5)
.droite
    cmp.w #280,(a5)
    ble.s .fin
    move.w #280,(a5)
.fin
    rts

    include "raid/asm/escrime.i"
    include "raid/asm/archer.i"
    ifnd CONTINENT
    include "raid/asm/bestiaire.i"
    endc
    include "raid/asm/dessin.i"

    include "raid/asm/impacts.i"
