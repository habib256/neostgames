; Aventure du premier disque. L'état de la partie reste hors de la
; plage Vues..Ecran réinitialisée à la lecture des quais.
Trainer dc.w 0
LettreTitre dc.w 0
NiveauMax dc.w 1
NiveauDepart dc.w 1
Reprises dc.w 3
Mana dc.w 0
ManaVague dc.w 0
FoudrePrete dc.w 0
FoudreVague dc.w 0
; Le mot bas reste adressable comme sur les premières disquettes.
; Le record entier survit au changement de banque (Vues..Ecran).
RecordComplet dc.w 0
Record dc.w 0
ButinVague dc.w 0
ScoreVague dc.w 0
ModeMenu dc.w 0
; Le lanceur conserve le mode du combat (0 Play, 1 Arena, 2 duel) et le lieu.
; Même le duel du roi reste hors classement quand il vient de l'arène.
DeuxJoueurs equ 2
EnArene dc.w 0
LieuArene dc.w 1
PageOptions dc.w 0
SortieChoix dc.w 0            ; zéro pour le titre, sinon le bureau
DerniereLigne equ 3           ; Quit à l'accueil, Back dans les réglages
Panneau dc.w 0                ; 1 menu, 2 reprise, 3 fin de partie
ARepeindre dc.w 0
LigneMenu dc.w 0
DernierManche dc.w 0
SortieMenu dc.w 0
TitreDemande dc.w 0           ; 1 titre après les quais, 2 visite après le jeu
VisiteUsee dc.w 0             ; la quatrième page a servi au combat
DelaiFin dc.w 0
Rejoue dc.w 0
AncienSecteur dc.w 0
AncienneVague dc.w 0
AncienTotal dc.w 0
AncienCycle dc.w 0
AncienTour dc.w 0
AncienneCamera dc.l 0

; Les pages de titre, d'entracte et du menu n'ont aucune empreinte de
; jeu réutilisable. Les banques déjà décalées restent, elles, valides.
EffacePanneau
    clr.w Panneau
    clr.w ARepeindre
    clr.l NbAttaches
    clr.l NbAttaches+4
    clr.l Ciels
    clr.l Ciels+4
    clr.l Rideau
    clr.l Rideau+4
    clr.l AnciensArcs
    clr.l AnciensArcs+4
    clr.l TracesOrbe
    clr.l TracesOrbe+4
    clr.l ReserveVue
    clr.l ReserveVue+4
    clr.w DecorCache
    clr.b HautIntact
    move.l #-1,PositionToits
    move.l #-1,PositionToits+4
    rts

OuvreMenu
    clr.w LettreTitre
    clr.w PasScene
    clr.w AlertePort
    clr.w ChronoQuai
    clr.w Salut
    clr.w Breche
    clr.w Capitaine
    clr.w ObjetPort
    clr.w EffetDemo
    clr.w PlanDemo
    clr.w Traversee
    clr.w FilmMer
    clr.w PauseRecit
    clr.w Suspendu
    clr.w Envol
    clr.w Foudre
    clr.w Tempete
    move.l #Palette,TeinteSort
    clr.w Flacon
    clr.w Rejoue
    clr.w Transition
    ; Revenir sur Arena après un match pour changer de lieu ou rejouer.
    clr.w LigneMenu
    tst.w EnArene
    beq.s .solo
    move.w #1,LigneMenu
.solo
    clr.w EnArene
    clr.w ReserveDuel
    move.w #5,Bilan
    move.w #1,Panneau
    move.w #13,Bruit
    bsr ChargeBande
    bra.s AttendRelache

BilanVie
    cmp.w #Arene,Epreuve
    bne.s .recit
    bra MancheePerdue
.recit
    clr.w Envol
    move.l #Palette,TeinteSort
    move.w #11,Bruit
    move.w #2,Bilan
    move.w #3,Panneau
    move.w #190,DelaiFin
    tst.w Reprises
    beq.s AttendRelache
    subq.w #1,Reprises
    move.w #2,Panneau
    move.w #90,DelaiFin
AttendRelache
    move.w #-1,DernierManche
    clr.b FrontFeu
    move.w #1,ARepeindre
    rts

; Résoudre un seul front par geste. Un bouton tenu pendant le dernier
; coup ne saute ni le bilan de la partie ni la sélection qui suit.
ToucheMenu macro
    tst.b Touches+\1
    beq.s .suite\@
    bset #\2,d0
.suite\@
    endm
PiloteMenu
    move.w sr,-(sp)
    ori.w #$0700,sr
    moveq #0,d0
    move.b Manche,d0
    or.b FrontFeu,d0
    clr.b FrontFeu
    move.w (sp)+,sr
    ToucheMenu $48,0
    ToucheMenu $50,1
    ToucheMenu $4b,2
    ToucheMenu $4d,3
    ToucheMenu $1c,7
    ToucheMenu $1d,7
    ToucheMenu $01,6
    ; Le bouton du second manche et la touche 2 ont leur propre front.
    ; Un clic ou une touche maintenue ne valide jamais le récit.
    ToucheMenu $03,5
    cmp.w #DeuxJoueurs,EnArene
    bne.s .manche
    ToucheMenu $39,5
.manche
    tst.b MancheZero
    bpl.s .fronts
    bset #5,d0
.fronts
    move.w DernierManche,d1
    move.w d0,DernierManche
    not.w d1
    and.w d1,d0
    cmp.w #1,Panneau
    beq.s .menu
    btst #6,d0
    bne OuvreMenu
    ; Le verdict de l'arène attend une seconde, puis Feu relance le match.
    cmp.w #Arene,Epreuve
    bne.s .bilanVie
    tst.w DelaiFin
    beq.s .pret
    subq.w #1,DelaiFin
    rts
.pret
    cmp.w #DeuxJoueurs,EnArene
    bne.s .seul
    btst #5,d0
    bne LanceChoix
.seul
    btst #7,d0
    bne LanceChoix
    rts
.bilanVie
    subq.w #1,DelaiFin
    beq.s .suivant
    btst #7,d0
    beq .fin
    ; Toujours montrer le bilan au moins une seconde.
    moveq #40,d1
    cmp.w #2,Panneau
    beq.s .bilan
    move.w #140,d1
.bilan
    cmp.w DelaiFin,d1
    blo .fin
.suivant
    cmp.w #2,Panneau
    beq ReprendVague
    bra OuvreMenu
.menu
    tst.w d0
    beq .fin
    move.w PageOptions(pc),d5
    btst #6,d0
    beq.s .choisit
    ; Esc referme la page ouverte et ne rejoint le titre que de l'accueil.
    tst.w d5
    bne .derniere
    bra RetourTitre
.choisit
    move.w LigneMenu,d1
    moveq #1,d2
    btst #0,d0
    bne.s .monte
    btst #1,d0
    bne.s .descend
    btst #5,d0
    beq.s .feu
    tst.w d5
    bne.s .feu
    cmp.w #1,d1
    bne.s .feu
    move.w #DeuxJoueurs,EnArene
    bra LanceChoix
.feu
    btst #7,d0
    beq.s .option
    cmp.w #DerniereLigne,d1
    beq.s .derniere
    tst.w d5
    bne.s .droite
    cmp.w #2,d1
    beq.s .ouvre
    move.w d1,EnArene
    bra LanceChoix
.ouvre
    move.w #1,PageOptions
.haut
    lea LigneMenu(pc),a0
    clr.w (a0)
    bra .son
.derniere
    tst.w d5
    beq.s .quitte
    ; BACK referme la page.
    clr.w PageOptions
    bra.s .haut
.quitte
    ; Par défaut QUIT rend l'écran titre. Le bureau se choisit.
    ; Enregistrer ici : qui revient au titre éteint souvent la machine
    ; sans jamais repasser par le bureau.
    jsr EcritProfil
    tst.w SortieChoix
    beq RetourTitre
    move.w #1,SortieMenu
    rts
.monte
    moveq #-1,d2
.descend
    lea LigneMenu(pc),a0
    moveq #DerniereLigne,d3
    bra.s .boucle
.option
    btst #2,d0
    beq.s .droite
    moveq #-1,d2
.droite
    and.w #$8c,d0
    beq.s .fin
    cmp.w #DerniereLigne,d1
    bne.s .regle
    ; QUIT choisit entre le bureau et l'écran titre.
    tst.w d5
    bne.s .fin
    not.w SortieChoix
    bra.s .son
.regle
    tst.w d5
    bne.s .reglages
    ; Arena a accès aux onze lieux sans changer le départ du récit.
    lea LieuArene(pc),a0
    moveq #11,d3
    cmp.w #1,d1
    beq.s .limiteNiveau
    tst.w d1
    bne.s .fin
    ; Changer de chapitre sélectionne toujours la campagne.
    clr.w ModeMenu
    lea NiveauDepart(pc),a0
    move.w NiveauMax,d3
    tst.w Trainer
    beq.s .limiteNiveau
    moveq #11,d3
.limiteNiveau
    subq.w #1,d3
    subq.w #1,(a0)
    bsr.s .cycle
    addq.w #1,(a0)
    bra.s .son
.reglages
    lea ModeMenu(pc),a0
    moveq #Survie,d3
    tst.w d1
    beq.s .boucle
    lea Difficulte,a0
    moveq #Facile,d3
    cmp.w #1,d1
    beq.s .boucle
    lea Serment,a0
    moveq #RunePierre,d3
.boucle
    bsr.s .cycle
.son
    move.w #1,ARepeindre
    move.w #1,Bruit
.fin
    rts
.cycle
    add.w d2,(a0)
    bpl.s .dernier
    move.w d3,(a0)
    rts
.dernier
    cmp.w (a0),d3
    bhs.s .fin
    clr.w (a0)
    rts

LanceChoix
    jsr DebutBilan
    clr.w GestesVus
    st VisiteUsee
    move.w ModeMenu,Epreuve
    move.w #3,Reprises
    move.w #13,Bruit
    clr.w Raccourci
    clr.w Mana
    clr.w FoudrePrete
    clr.l ScoreComplet
    clr.w Panneau
    clr.w Rejoue
    tst.w EnArene
    beq.s .mode
    ; Arène : un match en deux manches gagnantes, sans reprise.
    ; Le roi garde son duel dans la vallée.
    clr.w Reprises
    bsr OuvreMatch
    move.w d0,Epreuve
    move.w LieuArene(pc),d0
    subq.w #5,d0
    blo .terre
    tst.w Port
    beq.s .relit
    tst.w FinChargee
    bne.s .relit
    ; Zéro pour les quais, puis un quartier par numéro. Revenir aux
    ; quais depuis un quartier demande de relire la côte.
    cmp.w Quartier,d0
    beq NouvellePartie
    subq.w #1,d0
    bmi.s .relit
    jsr InstalleQuartier
    bne OuvreMenu
    bra NouvellePartie
.mode
    tst.w Epreuve
    bne.s .terre
    cmp.w #5,NiveauDepart
    blo.s .terre
    ; La réserve de reprises appartient à la partie qui vient de
    ; commencer. Le trajet normal ville -> port ne repasse pas ici.
    tst.w Port
    beq.s .relit
    tst.w FinChargee
    bne.s .relit
    cmp.w #5,NiveauDepart
    bhi.s .quartier
    ; Après le marché, les quatre plans de la rade ont été remplacés.
    tst.w Quartier
    beq.s .quais
.relit
    move.w #1,Transition
    rts
.quais
    bsr NouvellePartie
    moveq #1,d0
    bra FilmPort
.quartier
    jsr ReprendQuartier
    bne OuvreMenu
    bra NouvellePartie
.terre
    tst.w Port
    beq.s .pret
    ; Les quais ont remplacé la banque de la campagne.
    move.w #5,Transition
    rts
.pret
    bsr NouvellePartie
    ; Les phases du pont occupent les mêmes blocs que les frises de combat.
    ; Invalider aussi leur source si le menu relance le même lieu. Sinon
    ; la préparation du pont écrase des phases encore marquées valides.
    clr.l SourceCourse
    clr.l MilieuxManquants
    clr.w LigneCourse
    move.l #$fefeffff,PontManquant
    st Verrou
    moveq #RegleDuel,d0
    bsr Regle
    bne EntreeRoi
    rts

; Après la lecture du val, distinguer la demande explicite de titre
; de la visite déclenchée par V.
TitreRecharge
    clr.w RetourDirect
    clr.w VisiteUsee
    bsr.s RetourTitre
    cmp.w #2,TitreDemande
    bne.s .pret
    rts
.pret
    clr.w TitreDemande
    rts

; Le menu partage les trois pages du titre jusqu'au premier combat.
; Une fois les arches réutilisées, retrouver le blason sur l'écran TOS.
; Les quartiers de la visite sont relus à la demande.
RetourTitre
    tst.w Port
    bne.s .relit
    tst.w VisiteUsee
    beq.s .pret
    ifd LANCEUR
    jsr RecopieTitre
    ; Les frises du combat ont pu emprunter les décalages du pont.
    move.l SourceCourse,d0
    or.l PontManquant,d0
    beq.s .pret
    bsr ReprendRive
    bra.s .pret
    endc
.relit
    move.w #1,TitreDemande
    move.w #5,Transition
    rts
.pret
    clr.w Epreuve
    clr.w EnArene
    clr.w PageOptions
    bsr FabriquePont
    bsr NouvellePartie
    ; Recouvrir toute la zone du menu dès le premier balayage.
    move.w #32,Intro
    clr.l CielDemo
    clr.l CielDemo+4
    clr.l ConseilVu
    clr.l ConseilVu+4
    clr.l TexteDemo
    clr.l TexteDemo+4
    clr.w DelaiDemo
    clr.w PlanDemo
    clr.w EffetDemo
    clr.w LigneMenu
    move.w #1,Secteur
    clr.w PauseRecit
    bsr ChoisitEtape
    clr.w PieceLibre
    move.w #3,Bilan
    clr.w Bande+VieG
    move.w #192,Pose
    move.w #13,Bruit
    clr.b FrontFeu
    st Feu
    rts

GagneNiveau
    tst.w Epreuve
    bne.s .fin
    bsr LongueurLieu
    bne.s .fin
    tst.w Port
    beq.s .terre
    move.w Quartier,d0
    cmp.w #NbQuartiers,d0
    bhs.s .fin
    addq.w #6,d0
    bra.s .ouvre
.terre
    move.w Secteur,d0
    addq.w #1,d0
    cmp.w #4,d0
    bhi.s .fin
.ouvre
    move.w d0,NiveauDepart
    cmp.w NiveauMax,d0
    bls.s .fin
    move.w d0,NiveauMax
.fin
    rts

; Refaire la rencontre entière. Ne conserver ni points ni fioles
; acquis lors de l'essai perdu. La caméra repart au début de la vague.
ReprendVague
    move.w #1,Rejoue
    move.w Secteur,AncienSecteur
    move.w Vague,AncienneVague
    move.w TotalVagues,AncienTotal
    move.w CycleRaid,AncienCycle
    move.w TourSurvie,AncienTour
    move.w ManaVague,Mana
    move.w FoudreVague,FoudrePrete
    tst.w Couronne
    beq.s .vague
    move.w #2,Rejoue
    move.w ScoreDuel,ScoreVague
.vague
    bsr NouvellePartie
    clr.w PauseRecit
    move.w #13,Bruit
    st Verrou
    move.w Rejoue,d0
    clr.w Rejoue
    cmp.w #2,d0
    beq EntreeRoi
    rts

DepartVague
    tst.w Rejoue
    beq.s .depart
    move.l ButinVague,ScoreComplet
    move.w AncienSecteur,Secteur
    move.w AncienTotal,TotalVagues
    subq.w #1,TotalVagues
    move.w AncienCycle,CycleRaid
    move.w AncienTour,TourSurvie
    move.l AncienneCamera,Camera
    cmp.w #2,Rejoue
    beq.s .fin
    move.w AncienneVague,Vague
    subq.w #1,Vague
    rts
.depart
    tst.w Port
    bne.s .fin
    move.w NiveauDepart,d0
    tst.w Epreuve
    beq.s .lieu
    ; La démo utilise ses propres lieux sans changer le choix de l'arène.
    tst.w Exhibition
    beq.s .arene
    moveq #0,d0
    move.b LieuDemo,d0
    bra.s .lieu
.arene
    tst.w EnArene
    beq.s .fin
    move.w LieuArene(pc),d0
.lieu
    cmp.w #5,d0
    bhs.s .fin
    move.w d0,Secteur
.fin
    rts

; Une direction conservée depuis le combat ne vaut pas un départ
; immédiat : elle demande 96 pixels de marche continue au lieu de 32.
; Sans ce second seuil, un joueur qui ne relâche jamais la droite
; marchait sans fin dans un décor vide.
; 0 = fin du répit, 2 = droite déjà tenue, 1 = droite relâchée depuis.
; La distance est celle des bottes dans le monde, même si la caméra
; est fixe ou repasse de zéro à la dernière colonne du décor.
; Sortie Z tant que Bram reste dans la clairière. Détruit D0-D1.
DepartDroite
    moveq #0,d1
    move.w X,d1
    add.l Camera,d1
    tst.b Droite
    beq.s .pret
    tst.w AvanceRaid
    beq.s .relache
    ; Ni recul, ni coup porté, ni saut, ni changement de garde.
    move.w Etat,d0
    subq.w #1,d0
    cmp.w #1,d0
    bhi.s .relache
    move.l d1,d0
    sub.l Passage,d0
    cmp.l #-36864,d0
    bge.s .mesure
    add.l #73728,d0
.mesure
    tst.l d0
    bmi.s .recul
    cmp.w #2,AvanceRaid
    bne.s .seuil
    ; Le trait doré garde ses 32 pixels, trois fois plus lents à remplir.
    divu #3,d0
    and.l #$ffff,d0
.seuil
    cmp.l #32,d0
    bhs.s .part
    move.w d0,PasDroite
    moveq #0,d0
    rts
.recul
    ; Un recul du décor ne vaut pas un relâchement.
    cmp.w #2,AvanceRaid
    beq.s .ancre
    bra.s .pret
.relache
    move.w #2,AvanceRaid
    bra.s .ancre
.pret
    move.w #1,AvanceRaid
.ancre
    move.l d1,Passage
    clr.w PasDroite
    rts
.part
    clr.w PasDroite
    moveq #1,d0
    rts

; Une ligne d'or sous les chevrons, remplie depuis la gauche. Le fond est
; l'encre 2 du bandeau, les deux plans hauts la font passer à 14.
JaugeDepart
    moveq #32,d1
    sub.w PasDroite,d1
    moveq #-1,d0
    lsl.l d1,d0
    ; Au repos, une étincelle court vers la droite. Dès le premier pas
    ; elle cède la place au trait de progression. Rien si la droite est tenue.
    cmp.w #32,d1
    bne.s .ligne
    cmp.w #1,AvanceRaid
    bne.s .ligne
    move.w HorlogeJeu,d1
    lsr.w #1,d1
    and.w #31,d1
    move.l #$e0000000,d0
    lsr.l d1,d0
.ligne
    move.l Dos,a0
    lea 13*160+128(a0),a0
    move.w d0,12(a0)
    move.w d0,14(a0)
    swap d0
    move.w d0,4(a0)
    move.w d0,6(a0)
    rts

    include "raid/asm/menu.i"
    include "raid/asm/arene.i"
