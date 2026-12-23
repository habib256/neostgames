; Les pistes et leurs patrouilles se succèdent dans le même décor. Le
; bit de direction reste porté par la vie du poste dans le fichier, jamais
; dans la fiche active. Une entrée nulle n'arme aucune attaque.
PistePort
    clr.l DefiPort
    move.w Quartier,d0
    subq.w #1,d0
    mulu #5,d0
    add.w Vague,d0
    subq.w #1,d0
    add.w d0,d0
    lea PistesPort(pc),a0
    adda.w (a0,d0.w),a0
    move.l a0,EquipePort
    tst.w Rejoue
    beq.s .choix
    tst.w ObjetPort
    beq ReformeEquipe
    bra.s .depart
.choix
    clr.w CoffrePris
    clr.w Breche
    ; Le même départ de 32 pixels vers la droite valide les deux chemins.
    ; Courir sur la ligne d'arrivée appelle les renforts sans détour.
    cmp.w #2,Etat
    bne.s .depart
    cmp.w #2,Vague
    blo.s .depart
    cmp.w #4,Vague
    bls RouteDirecte
.depart
    clr.w Breche
    clr.w CoursePort
    st Solo
    clr.w VieCible
    clr.l Scores
    clr.l Scores+4
    moveq #0,d0
    move.b 9(a0),d0
    move.w d0,RestePiste
    ; Zéro objet : même départ à droite, sans lire le poste suivant.
    beq OuvrePatrouille
    lea 10(a0),a0
    jsr DepartPiste
LitObstacle
    clr.l Scores
    clr.l Scores+4
    moveq #0,d0
    move.b (a0)+,d0
    move.l a0,ProchainObjet
    moveq #15,d1
    and.w d0,d1
    move.w d1,ObjetPort
    and.w #$f0,d0
    move.w X,d1
    add.w d0,d1
    move.w d1,ObstacleX
    clr.w AgeObjet
    clr.w TempsGlace
    move.w #28,GlaceY
    move.w d0,DistanceGlace
    ; Le voleur court sur les 32 derniers pixels puis lâche la pièce.
    ; La marche seule trouve donc encore la pièce au repère initial.
    bsr PieceFinale
    bne.s .eclat
    cmp.w #1,Quartier
    bne.s .eclat
    sub.w #32,ObstacleX
.eclat
    ; L'objet de la piste reprend l'abscisse de la pièce libre.
    clr.w PieceLibre
    ; Une pièce née en vue s'annonce par un éclat à sa place. Plus
    ; loin, elle entre avec le décor.
    cmp.w #9,ObjetPort
    blo.s .fin
    cmp.w #320,ObstacleX
    bhs.s .fin
    move.w ObstacleX,ChocX
    move.w #160,ChocY
    cmp.w #9,ObjetPort
    beq.s .sol
    move.w #121,ChocY
.sol
    move.w #13,TeinteChoc
    jmp NoteChoc
.fin
    rts

GardeSuivant
    bsr GardeObjet
ObjetSuivant
    move.w GestesVus,d0
    move.w ObjetPort,d1
    bset d1,d0
    move.w d0,GestesVus
    bra.s ObjetManque
GardeManque
    bsr GardeObjet
ObjetManque
    move.l ProchainObjet,a0
    subq.w #1,RestePiste
    bne LitObstacle
    clr.w ObjetPort
    tst.w Breche
    bne.s .sauve
    ; Traverser le détour sans blessure paie même à réserves pleines.
    tst.w Integrite
    beq.s .sauve
    cmp.w #2,Vague
    blo.s .sauve
    cmp.w #4,Vague
    bhi.s .sauve
    jsr PrimeAdresse
.sauve
    ; Une reprise en combat ne remet pas les pièces sur le chemin.
    jsr BilanPiste
    move.l FaitLieu,SauveFait
    move.w Exploits,PrimesSauvees
    move.l ScoreComplet,ButinVague
    move.w Mana,ManaVague
    move.w FoudrePrete,FoudreVague
    move.l Camera,AncienneCamera
    tst.w Echappee
    beq.s OuvrePatrouille
    ; Les quatre fiches sont encore vides. Le répit, les soins et
    ; la validation du lieu passent par le chemin normal de victoire.
    clr.l Scores
    clr.l Scores+4
    move.w #14,AlertePort
    jmp Cible
OuvrePatrouille
    clr.w Capitaine
    cmp.w #NbQuartiers,Quartier
    bne.s .ordinaire
    cmp.w #5,Vague
    bne.s .ordinaire
    move.w #1,Capitaine
    move.w #43,Salut
    move.w #8,Bruit
.ordinaire
    move.l EquipePort,a0
    move.b 8(a0),Artificier+1
    lea Bande,a5
    moveq #3,d7
.entre
    moveq #0,d0
    move.b (a0)+,d0
    ext.w d0
    moveq #1,d1
    tst.w d0
    bpl.s .gauche
    neg.w d0
    moveq #-1,d1
.gauche
    move.w d0,VieG(a5)
    move.w d1,DirG(a5)
    moveq #0,d0
    move.b (a0)+,d0
    ; Laisser le temps de retomber et de reprendre la garde.
    add.w #24,d0
    move.w d0,TempsG(a5)
    jsr PlaceEntree
    lea TailleG(a5),a5
    dbra d7,.entre
    tst.w Capitaine
    beq.s .ordinaireFin
    clr.w Bande+TempsG
.ordinaireFin
    bsr EffetBreche
    jsr RecoitTonneau
    jsr EffetDecor
    tst.w CoursePort
    bne.s .fin
    ; Au chantier, sortir indemne du train de crochets retarde
    ; le mousse. À l'écluse, le même exploit isole le tireur.
    tst.w Integrite
    beq.s .fin
    tst.w Breche
    bne.s .fin
    cmp.w #4,Vague
    bne.s .ecluse
    ; Au phare, traverser le dernier passage sans blessure
    ; électrise le marteau pour la dernière patrouille avant le duel.
    cmp.w #6,Quartier
    bne.s .chantier
    move.w #1,FoudrePrete
    move.w #1,FoudreVague
    bra.s .fin
.chantier
    cmp.w #2,Quartier
    bne.s .fin
    add.w #92,Eclaireur+TempsG
    bra.s .fin
.ecluse
    cmp.w #5,Quartier
    bne.s .fin
    cmp.w #3,Vague
    bne.s .fin
    add.w #80,Bande+TempsG
    add.w #80,Eclaireur+TempsG
.fin
    clr.l Scores
    clr.l Scores+4
    bsr SemePiece
    jmp Cible

; D0 et D1 : position proposée et position actuelle. D2 libre. Une
; paroi du coffre bloque les pieds, même au bord du décor.
; Borner le retour vers la gauche, y compris au tour de caméra.
LimitePiste
    move.w ObstacleX,d2
    cmp.w #639,d2
    blt.s .verrou
    cmp.w d1,d0
    bge.s .fin
    move.w d1,d0
    rts
.verrou
    cmp.w #1,ObjetPort
    bne.s .fin
    tst.w SurCoffre
    bne.s .fin
    cmp.w #32,Hauteur
    bhs.s .fin
    sub.w #28,d2
    cmp.w d2,d0
    ble.s .fin
    move.w d2,d0
.fin
    rts

; Les entrées des pistes sont des positions du monde. Le temps ne peut
; faire venir une patrouille tout seul, même si un tonneau roule au sol.
TraversePort
    tst.w ChronoQuai
    beq.s .objet
    subq.w #1,ChronoQuai
.objet
    bsr PieceFinale
    bne.s .avance
    cmp.w #1,Quartier
    bne.s .avance
    cmp.w #FinPoursuite,AgeObjet
    bhs.s .avance
    btst #0,AgeObjet+1
    beq.s .avance
    addq.w #1,ObstacleX
    cmp.w #FinPoursuite-1,AgeObjet
    bne.s .avance
    clr.l Scores
    clr.l Scores+4
    ; La pièce retombe à sa place dans un éclat.
    bsr LacheVoleur
    move.w ObstacleX,ChocX
    move.w #160,ChocY
    move.w #13,TeinteChoc
    jsr NoteChoc
.avance
    cmp.w #32767,AgeObjet
    beq.s .mesure
    addq.w #1,AgeObjet
    cmp.w #210,AgeObjet
    bne.s .mesure
    clr.l Scores
    clr.l Scores+4
.mesure
    move.w ObstacleX,d1
    sub.w X,d1
    move.w ObjetPort,d0
    cmp.w #30,Etat
    beq TestPlongeon
SuiteObstacle
    cmp.w #2,d0
    bls Coffre
    cmp.w #9,d0
    bhs .ramassage
    cmp.w #6,d0
    bhi PiegeNeuf
    bne .fixe
    tst.w RetourFut
    beq.s .aller
    addq.w #6,ObstacleX
    cmp.w #336,ObstacleX
    blt .fin
    ; Le fût sorti ne passe jamais dans la liste des pièges persistants.
    ; Si la piste en prévoit un autre, séparer sa venue du bord de sortie.
    clr.w RetourFut
    bsr ObjetSuivant
    cmp.w #6,ObjetPort
    bne .fin
    cmp.w #368,ObstacleX
    bge .fin
    move.w #368,ObstacleX
    rts
.aller
    ; Seul le suivant d'un renvoi roule déjà hors champ.
    cmp.w #319,ObstacleX
    ble.s .tourne
    tst.w Tonneau
    beq .fin
.tourne
    btst #0,AgeObjet+1
    bne.s .roule
    subq.w #1,ObstacleX
    subq.w #1,d1
.roule
    ; Tolérer le contact pendant l’armé, renvoyer à l’extension du pied.
    cmp.w #18,Etat
    bne.s .danger
    tst.w Sens
    bmi.s .danger
    cmp.w #44,d1
    bhi.s .danger
    move.w Pose,d2
    and.w #15,d2
    cmp.w #8,d2
    blo .fin
    cmp.w #12,d2
    bls RenvoieTonneau
.danger
    ; Bord arrondi : la largeur exposée diminue près du sommet.
    cmp.w #-19,d1
    blt GardeSuivant
    cmp.w #19,d1
    bgt .fin
    cmp.w #31,Hauteur
    bhs .fin
    cmp.w #23,Hauteur
    blo.s .heurte
.fixe
    cmp.w #5,d0
    beq ChuteGlace
    cmp.w #13,d1
    bgt.s .fin
    cmp.w #-13,d1
    blt GardeSuivant
    cmp.w #6,d0
    beq.s .heurte
    bsr HauteurTreuil
    sub.w Hauteur,d3
    cmp.w #16,d3
    bge.s .fin
    cmp.w #5,Etat
    beq.s .fin
.heurte
    tst.w Protection
    bne GardeManque
    moveq #1,d2
    jsr BlesseNain
    tst.w Coeurs
    bne GardeManque
    jmp PerdVie
.ramassage
    cmp.w #-15,d1
    blt GardeManque
    cmp.w #9,d0
    beq.s .bas
    cmp.w #15,d1
    bgt .fin
    cmp.w #19,Hauteur
    bhs.s .haut
.fin
    rts
.haut
    tst.w ChronoQuai
    beq.s .marche
    move.w #1,FaitLieu
.marche
    ; Sur la dernière passerelle du marché, le saut au-dessus
    ; des trois tonneaux permet de surprendre l'artificier.
    cmp.w #1,Quartier
    bne.s .piece
    cmp.w #4,Vague
    bne.s .double
    tst.w Integrite
    beq.s .piece
    move.w #1,FoudrePrete
    bra.s .piece
.double
    ; Au marché, attraper la pièce après les deux tonneaux
    ; électrise le marteau pour la patrouille qui les suit.
    cmp.w #2,Vague
    bne.s .piece
    ; La pièce d'entrée vaut seulement ses 50 points.
    cmp.w #1,RestePiste
    bne.s .piece
    move.w #1,FoudrePrete
.piece
    move.w #121,ChocY
    bra.s .or
.bas
    cmp.w #15,d1
    bgt.s .fin
    cmp.w #12,Hauteur
    bhi.s .fin
    move.w #160,ChocY
    bsr PieceFinale
    bne.s .or
    cmp.w #1,Quartier
    bne.s .sprint
    cmp.w #FinPoursuite,AgeObjet
    bhs.s .or
    bsr LacheVoleur
    bra.s .gagne
.sprint
    cmp.w #2,Etat
    bne.s .or
    tst.b Droite
    beq.s .or
.gagne
    move.w #1,Echappee
    jsr PrimeAdresse
.or
    move.w #14,Bruit
    moveq #50,d0
    jsr Renom
    bra EclatPort

; Une seule récompense par coffre, même après un KO sur la piste.
SurCoffre dc.w 0
CoffrePris dc.w 0
VieCoffre
    tst.w CoffrePris
    bne.s .fin
    move.w #1,CoffrePris
    cmp.w #9,Reprises
    bhs.s .fin
    addq.w #1,Reprises
.fin
    rts

Coffre
    cmp.w #2,d0
    bne.s .ferme
    cmp.w #18,AgeObjet
    bhs GardeManque
    rts
.ferme
    tst.w SurCoffre
    beq.s .approche
    cmp.w #18,d1
    bgt.s .descend
    cmp.w #-18,d1
    blt.s .descend
    move.w #32,Hauteur
    rts
.descend
    clr.w SurCoffre
    move.w #32*16,Altitude
    move.w #3,Action
    move.w #3,Etat
    move.w #18,Temps
    clr.w VitesseY
    clr.w VitesseX
    rts
.approche
    cmp.w #-18,d1
    blt GardeSuivant
    cmp.w #3,Action
    bne.s Ouvrage
    cmp.w #18,d1
    bgt.s .fin
    cmp.w #32,Hauteur
    bhi.s .fin
    tst.w VitesseY
    bpl.s .fin
    tst.w Plonge
    beq.s .pose
    ; Le coup plongeant ouvre le coffre, puis Bram finit sa descente.
    bra OuvreCoffre
.pose
    move.w #32,Hauteur
    move.w #1,SurCoffre
    clr.w Action
    clr.w Etat
    clr.w Temps
    clr.w Plonge
    clr.w Pose
    clr.w Rebond
    clr.w Altitude
.fin
    rts

Ouvrage
    cmp.w #47,d1
    bgt FinOuvrage
    tst.w Sens
    bmi FinOuvrage
    move.w Etat,d2
    move.w Pose,d3
    and.w #15,d3
    cmp.w #20,d2
    bne.s RetourOuvrage
    cmp.w #48,Puissance
    bhs TestCharge
RetourOuvrage
    cmp.w #4,d2
    beq.s .teste
    cmp.w #20,d2
    beq.s .teste
    cmp.w #23,d2
    beq.s .bref
    sub.w #27,d2
    cmp.w #4,d2
    bhi.s FinOuvrage
.bref
    and.w #7,d3
    add.w d3,d3
.teste
    subq.w #8,d3
    cmp.w #3,d3
    bhi.s FinOuvrage
OuvreCoffre
    move.w #169,ChocY
    bsr VieCoffre
    ori.w #2,GestesVus
    move.w #14,Bruit
    move.w #3,Gel
    move.w #2,ObjetPort
    clr.w AgeObjet
    clr.l Scores
    clr.l Scores+4
    move.w ObstacleX,ChocX
    move.w #13,TeinteChoc
    jmp NoteChoc
FinOuvrage
    rts

EclatPort
    move.w ObstacleX,ChocX
    move.w #13,TeinteChoc
    jsr NoteChoc
    bra ObjetSuivant

; Les dix lignes de la table partagent les motifs identiques.
; A2 renvoie offset, ligne en octets, hauteur - 1, pas et texte.
FicheObjet
    move.w ObjetPort,d0
FicheType
    mulu #18,d0
    lea ObstaclesPort-18,a2
    adda.w d0,a2
    rts
; Une pièce au bout d'un trajet à obstacles peut clore le passage.
; Exclure les pièces isolées et les objets intermédiaires. Z si éligible.
FinPoursuite equ 64
Echappee dc.w 0
PieceFinale
    cmp.w #9,ObjetPort
    bne.s .fin
    cmp.w #1,RestePiste
    bne.s .fin
    move.l EquipePort,a0
    cmp.b #1,9(a0)
    bhi.s .oui
    moveq #1,d0
.fin
    rts
.oui
    moveq #0,d0
    rts

GuidePiste
    ; Après la première réussite, laisser lire le décor. Le mode facile
    ; conserve les aides et la poursuite garde son signal de départ.
    bsr PieceFinale
    bne.s .normal
    lea .course(pc),a2
    cmp.w #1,Quartier
    bne.s .texte
    lea .voleur(pc),a2
    cmp.w #FinPoursuite,AgeObjet
    blo.s .texte
    bra.s .indique
.course dc.b 'RUN PAST  '
.voleur dc.b 'GET THIEF '
.normal
    cmp.w #Facile,Difficulte
    beq.s .objet
    move.w GestesVus,d0
    move.w ObjetPort,d1
    btst d1,d0
    bne.s .discret
    cmp.w #Difficile,Difficulte
    beq.s .discret
.objet
    cmp.w #5,ObjetPort
    bne.s .indique
    lea .haut(pc),a2
.texte
    move.l Dos,a0
    lea 1*160+72(a0),a0
    moveq #9,d7
    jsr TexteVoyage
    bra.s .indique
.haut dc.b ' UP FIRE  '
.indique
    bsr OffreBreche
    bsr FicheObjet
    addq.l #8,a2
    move.l Dos,a0
    lea 1*160+112(a0),a0
    moveq #9,d7
    jmp TexteVoyage
.discret
    rts
; Pièces libres des combats, dans la vallée comme sur la côte. Trois se
; suivent par patrouille sans tireur, une seule à l'écran : la zone 7 est
; alors libre, même si une fiole attend au sol. Chacune jaillit du sol à
; l'aplomb de sa place puis reste ancrée au décor : le ciel n'appartient
; pas au fond restauré par les zones. Elle survit à la patrouille tant
; qu'elle demeure en vue et que le poste de tir est vide.
PieceLibre dc.w 0
ChuteOr dc.w 0
HauteurChute equ 44
PatrouillePiece
    jsr Patrouille
SemePiece
    tst.w Epreuve
    bne.s .fin
    tst.w Exhibition
    bne.s .fin
    lea PieceLibre(pc),a0
    tst.w Archer+VieG
    bne.s .retire
    tst.w (a0)
    bne.s .fin
    ; Dans les champs, laisser le couloir libre pour la charge.
    tst.w Port
    bne.s .place
    cmp.w #1,Secteur
    bne.s .place
    cmp.w #3,Vague
    beq.s .fin
.place
    moveq #62,d0
    moveq #1,d1
    bra.s LachePiece
.retire
    clr.w (a0)
.fin
    rts
; D0 = distance devant Bram, D1 = rang de la pièce. A0 = PieceLibre.
LachePiece
    add.w X,d0
    move.w d0,ObstacleX
    move.w d1,(a0)
    move.w #HauteurChute,ChuteOr-PieceLibre(a0)
    rts

PrendPiece
    lea PieceLibre(pc),a0
    ; Sortie du champ, la pièce est perdue sans autre effet.
    move.w ObstacleX,d0
    add.w #16,d0
    cmp.w #352,d0
    bhi.s .perdue
    tst.w ChuteOr-PieceLibre(a0)
    beq.s .posee
    subq.w #4,ChuteOr-PieceLibre(a0)
    rts
.posee
    cmp.w #19,Hauteur
    blo.s .fin
    move.w X,d0
    sub.w ObstacleX,d0
    add.w #15,d0
    cmp.w #30,d0
    bhi.s .fin
    move.w (a0),d1
    addq.w #1,d1
    cmp.w #3,d1
    bhi.s .derniere
    moveq #86,d0
    bsr.s LachePiece
    bra.s .prime
.derniere
    clr.w (a0)
.prime
    move.w #14,Bruit
    moveq #50,d0
    jmp Renom
.perdue
    clr.w (a0)
.fin
    rts
DessinePiece
    lea FichePiece(pc),a2
    moveq #109,d0
    add.w ChuteOr(pc),d0
    mulu #160,d0
    move.w d0,2(a2)
    moveq #10,d0
    move.w ObstacleX,d5
    lea PiecesOr(pc),a1
    moveq #0,d6
    bra TraceObjet
DessineObstacle
    ; Le mousse n'est pas encore entré en combat. Son empreinte
    ; est disponible pour le voleur, sans PV ni collision de mêlée.
    bsr PieceFinale
    bne.s .objet
    cmp.w #1,Quartier
    bne.s .objet
    move.w AgeObjet,d0
    cmp.w #FinPoursuite,d0
    bhs.s .objet
    move.w ObstacleX,d1
    add.w #17,d1
    bsr.s PeintVoleur
    ; Il brandit la pièce au-dessus de sa tête pendant la poursuite.
    moveq #10,d0
    move.w ObstacleX,d5
    add.w #17,d5
    bra ObjetDuPort
.objet
    move.w ObjetPort,d0
    move.w ObstacleX,d5
    bra.s ObjetDuPort

; Voleur du marché. D0 = âge en tops, D1 = abscisse. Il emprunte la
; fiche du mousse, vide pendant le trajet et pendant cette patrouille.
PeintVoleur
    cmp.w #339,d1
    bhi.s .fin
    lea Eclaireur,a5
    move.w d1,(a5)
    move.w #1,DirG(a5)
    move.w d0,d2
    lsr.w #2,d2
    and.w #3,d2
    jmp CodeMarin
.fin
    rts
; Rattrapé ou à bout de souffle, il lâche la pièce et file vers la
; droite, quatre pixels par top, jusqu'à sortir du champ.
FuiteVoleur dc.w 0
VoleurMonde dc.w 0
LacheVoleur
    lea FuiteVoleur(pc),a0
    move.w ObstacleX,d0
    add.w #17,d0
    add.w Camera+2,d0
    move.w d0,VoleurMonde-FuiteVoleur(a0)
    move.w HorlogeJeu,d0
    bne.s .depart
    moveq #1,d0
.depart
    move.w d0,(a0)
    rts
DessineVoleur
    lea FuiteVoleur(pc),a0
    tst.w Eclaireur+VieG
    bne.s .parti
    move.w HorlogeJeu,d0
    sub.w (a0),d0
    move.w d0,d1
    lsl.w #2,d1
    add.w VoleurMonde-FuiteVoleur(a0),d1
    sub.w Camera+2,d1
    cmp.w #339,d1
    bls.s PeintVoleur
.parti
    clr.w (a0)
    rts
; D0 type, D5 centre. Aucun échange avec la fiche active pendant le dessin.
ObjetDuPort
    move.w d5,d3
    add.w #15,d3
    cmp.w #350,d3
    bhi .fin
    movem.l d0/d5,-(sp)
    bsr MarquePassage
    movem.l (sp)+,d0/d5
    cmp.w #5,d0
    bne.s .crochet
    move.w TempsGlace,d3
    beq.s .simple
    cmp.w #24,d3
    bhi.s .simple
    btst #1,d3
    beq.s .gauche
    addq.w #2,d5
    bra.s .simple
.gauche
    subq.w #2,d5
    bra.s .simple
.crochet
    cmp.w #4,d0
    bne.s .simple
    movem.l d0/d5,-(sp)
    bsr SuspendObjet
    movem.l (sp)+,d0/d5
.simple
    move.w d0,d6
    bsr FicheType
    move.w d6,d0
    lea ObstaclesPort+10*18,a1
    cmp.w #9,d0
    blo.s .coffre
    lea PiecesOr(pc),a1
    bra TraceObjet
.coffre
    cmp.w #2,d0
    bhi.s TraceObjet
    ; Poser la plaque du quartier sur les deux états du coffre.
    move.w d5,-(sp)
    bsr TraceObjet
    move.w (sp)+,d0
    subq.w #8,d0
    move.w Quartier,d1
    subq.w #1,d1
    mulu #120,d1
    lea ObstaclesPort+180,a1
    adda.w VariantesPort+4,a1
    adda.w d1,a1
    move.l Dos,a0
    lea 166*160(a0),a0
    moveq #11,d7
    jmp PeintObjet
.fin
    rts
TraceObjet
    move.w d5,d3
    add.w #15,d3
    cmp.w #350,d3
    bhi .fin
    ; Le phare conserve les mêmes dimensions et collisions que les
    ; flammes et les pointes du port, même après le passage de Bram.
    move.w (a2)+,d3
    cmp.w #6,Quartier
    bne.s .motif
    cmp.w #7,d0
    bne.s .pierre
    move.w VariantesPort,d3
    bra.s .motif
.pierre
    cmp.w #8,d0
    bne.s .motif
    move.w VariantesPort+2,d3
.motif
    adda.w d3,a1
    move.w (a2)+,d1
    move.w (a2)+,d7
    cmp.w #5,d0
    bne.s .piece
    move.w GlaceY,d1
    mulu #160,d1
    bra.s .pose
.piece
    cmp.w #9,d0
    blo.s .autre
    move.w HorlogeJeu,d3
    lsr.w #2,d3
    and.w #3,d3
    mulu (a2),d3
    adda.w d3,a1
    bra.s .pose
.autre
    cmp.w #6,d0
    bne.s .alterne
    ; Un tour pour 96 pixels au sol. La caméra ne fait pas tourner
    ; le tonneau. Le signe du déplacement inverse le sens au renvoi.
    move.w d5,d3
    ext.l d3
    add.l Camera,d3
    add.l #96,d3
    divu #48,d3
    swap d3
    and.l #$ffff,d3
    lsr.w #4,d3
    mulu #640,d3
    adda.w d3,a1
    bra.s .pose
.alterne
    btst #3,AgeObjet+1
    beq.s .pose
    adda.w (a2),a1
.pose
    cmp.w #4,d0
    bne.s .four
    bsr HauteurTreuil
    mulu #160,d3
    sub.w d3,d1
    bra.s .ancre
.four
    bsr FoyerFroid
    bne.s .ancre
    ; Ne garder que le bas du dessin, toujours à sa hauteur réelle.
    cmp.w #120,d3
    bhs.s .braise
    lea 220(a1),a1
    add.w #22*160,d1
    moveq #3,d7
    bra.s .ancre
.braise
    lea 170(a1),a1
    add.w #17*160,d1
    moveq #8,d7
.ancre
    subq.w #8,d5
    tst.w d6
    beq.s .zone
    cmp.w #31,d7
    bne.s .peint
    subq.w #8,d5
    bra.s .peint
.zone
    ; Seule la pièce libre hors du port partage la zone du tireur.
    move.w #288,d3
    move.w d5,d0
    bpl.s .bord
    moveq #0,d0
.bord
    cmp.w d3,d0
    ble.s .marque
    move.w d3,d0
.marque
    and.w #-16,d0
    lsr.w #1,d0
    add.w d1,d0
    move.w Page,d2
    lsl.w #4,d2
    lea Zones+4*7,a2
    move.w d0,(a2,d2.w)
    move.w #256+15,2(a2,d2.w)
.peint
    move.l Dos,a0
    adda.w d1,a0
    move.w d5,d0
    cmp.w #31,d7
    beq.s .double
    jmp PeintObjet
.double
    movem.l a0-a1,-(sp)
    jsr PeintObjet
    movem.l (sp)+,a0-a1
    lea 320(a1),a1
    moveq #31,d7
    move.w d5,d0
    add.w #16,d0
    jmp PeintObjet
.fin
    rts

PistesPort
    incbin "out/pistes.dat"
    even
ObstaclesPort equ BanqueRoi
VariantesPort equ ObstaclesPort+2*18
FichePiece dc.w 0,109*160,15,160
PiecesOr incbin "out/piece.dat"
    even
    include "raid/asm/terrain.i"
    include "raid/asm/defi.i"
    include "raid/asm/embuscade.i"
    include "raid/asm/breche.i"
