; Le compteur indépendant de la musique avance une fois par VBL à 50 ou 60 Hz.
; On consomme exactement les tops reçus, même pendant un arrêt sur coup.
    move.w SignalVbl,d0
    cmp.w HorlogeJeu,d0
    bne.s TickRaid
    ; Utiliser la fin de trame disponible après publication. Revenir
    ; lire la manette dès le prochain top, même si le cache est incomplet.
    move.l MilieuxManquants,d1
    beq.s .pont
    jsr AnticipeCourse
    bra.s Boucle
.pont
    move.l PontManquant,d1
    beq.s Boucle
    jsr AnticipePont
    bra.s Boucle
TickRaid
    addq.w #1,HorlogeJeu
    move.w Hauteur,HauteurPrecedente
    ifd CONTINENT
    tst.w Panneau
    beq.s .echap
    jsr PiloteMenu
    tst.w Transition
    bne Fin
    tst.w SortieMenu
    bne Fin
    bra FinPas
.echap
    tst.w Generique
    beq.s .clavier
    jsr TourMerci
    tst.w Transition
    bne Fin
    bra FinPas
.clavier
    tst.w Exhibition
    beq.s .manuel
    jsr JoueCombat
    tst.w Exhibition
    beq FinPas
    ; Le clavier et la manette restent actifs pendant la présentation.
    tst.w AttentePasse
    beq.s .manuel
    subq.w #1,AttentePasse
    bra FinPas
.manuel
    tst.b Touches+1
    beq.s .bilan
    cmp.w #3,Bilan
    beq.s .bilan
    jsr OuvreMenu
    bra FinPas
.bilan
    cmp.w #3,PasScene
    beq .raccord
    endc
    tst.w Bilan
    beq.s .actif
    cmp.w #3,Bilan
    bne.s .fin
    jsr Accueil
.fin
    tst.w Traversee
    beq.s .relance
    jsr TempsMer
    bra.s .transition
.relance
    bsr Relance
.transition
    tst.w Transition
    bne Fin
    ifnd CONTINENT
    tst.b Touches+1
    bne Fin
    endc
    bra FinPas
.actif
    tst.w PauseRecit
    beq.s .actes
    ifnd CONTINENT
    tst.b Touches+1
    bne Fin
    endc
    move.b Feu,d1
    move.b Manche,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    move.b d0,Feu
    beq.s .attend
    tst.b d1
    beq.s .finRecit
.attend
    subq.w #1,PauseRecit
    bne FinPas
.finRecit
    clr.w PauseRecit
    clr.b FrontFeu
    clr.l Ciels
    clr.l Ciels+4
    clr.l Scores
    clr.l Scores+4
    move.l #-1,AncienScore
    move.l #-1,AncienScore+4
    bra FinPas

.actes
    ifd CONTINENT
    tst.w PasScene
    beq.s .ordinaire
.raccord
    jsr PasDeScene
    tst.w Transition
    bne Fin
    bra FinPas
.ordinaire
    endc
    jsr PauseRaid
    beq.s .rythme
    ifnd CONTINENT
    tst.b Touches+1
    bne Fin
    endc
    bra FinPas
.rythme
    ifd CONTINENT
    tst.w Tempete
    beq.s .choc
    jsr TourTempete
    bra FinPas
.choc
    endc
    tst.w DureeChoc
    beq.s .suiteChoc
    subq.w #1,DureeChoc
.suiteChoc
    jsr TempsSiege
    jsr Rythme
    tst.w Envol
    beq.s .combat
    ifnd CONTINENT
    tst.b Touches+1
    bne Fin
    endc
    jsr FinEnvol
    bra FinPas
.combat
    bsr Cible
