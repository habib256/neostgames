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
    rts

ObjetSuivant
    move.w GestesVus,d0
    move.w ObjetPort,d1
    bset d1,d0
    move.w d0,GestesVus
ObjetManque
    move.l ProchainObjet,a0
    subq.w #1,RestePiste
    bne.s LitObstacle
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
    move.w #200,d0
    jsr Renom
    move.w #10,Ruban
    move.w #40,DelaiRuban
.sauve
    ; Une reprise en combat ne remet pas les bijoux sur le chemin.
    move.l ScoreComplet,ButinVague
    move.w Mana,ManaVague
    move.w FoudrePrete,FoudreVague
    move.l Camera,AncienneCamera
OuvrePatrouille
    clr.w Capitaine
    cmp.w #NbQuartiers,Quartier
    bne.s .ordinaire
    cmp.w #5,Vague
    bne.s .ordinaire
    move.w #1,Capitaine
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
    bsr EffetBreche
    clr.l Scores
    clr.l Scores+4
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
    bhs .bijou
    cmp.w #6,d0
    bhi PiegeNeuf
    bne.s .fixe
    ; Un tonneau ne roule qu'une fois à l'écran.
    cmp.w #319,ObstacleX
    bgt .fin
    btst #0,AgeObjet+1
    bne.s .roule
    subq.w #1,ObstacleX
    subq.w #1,d1
.roule
    ; Bord arrondi : la largeur exposée diminue près du sommet.
    cmp.w #-19,d1
    blt ObjetSuivant
    cmp.w #19,d1
    bgt .fin
    cmp.w #31,Hauteur
    bhs .fin
    cmp.w #23,Hauteur
    blo.s .heurte
.fixe
    cmp.w #13,d1
    bgt.s .fin
    cmp.w #-13,d1
    blt ObjetSuivant
    cmp.w #6,d0
    beq.s .heurte
    cmp.w #5,Etat
    beq.s .fin
.heurte
    tst.w Protection
    bne ObjetManque
    moveq #1,d2
    jsr BlesseNain
    tst.w Coeurs
    bne ObjetManque
    jmp PerdVie
.bijou
    cmp.w #-15,d1
    blt ObjetManque
    cmp.w #9,d0
    beq.s .bas
    cmp.w #15,d1
    bgt.s .fin
    cmp.w #19,Hauteur
    bhs.s .haut
.fin
    rts
.haut
    move.w #121,ChocY
    bra.s .or
.bas
    cmp.w #15,d1
    bgt.s .fin
    cmp.w #12,Hauteur
    bhi.s .fin
    move.w #160,ChocY
    cmp.w #8,Coeurs
    bhs.s .or
    addq.w #1,Coeurs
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
    bhs ObjetManque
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
    blt ObjetSuivant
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
    mulu #18,d0
    lea ObstaclesPort-18,a2
    adda.w d0,a2
    rts
GuidePiste
    bsr OffreBreche
    cmp.w #Facile,Difficulte
    beq.s .indique
    cmp.w #210,AgeObjet
    bhs.s .indique
    cmp.w #Difficile,Difficulte
    beq.s .discret
    move.w GestesVus,d0
    move.w ObjetPort,d1
    btst d1,d0
    bne.s .discret
.indique
    bsr FicheObjet
    addq.l #8,a2
    move.l Dos,a0
    lea 1*160+112(a0),a0
    moveq #9,d7
    jmp TexteVoyage
.discret
    rts
; Une pièce au début du chapitre ou à la quatrième vague sans tireur.
; La zone 7 est alors libre, même si une fiole attend au sol.
PieceLibre dc.w 0
PatrouillePiece
    jsr Patrouille
    tst.w Epreuve
    bne.s .fin
    tst.w Archer+VieG
    bne.s .fin
    cmp.w #1,Vague
    beq.s .place
    cmp.w #4,Vague
    bne.s .fin
.place
    move.w X,ObstacleX
    add.w #62,ObstacleX
    move.w #1,PieceLibre
.fin
    rts
PrendPiece
    cmp.w #19,Hauteur
    blo.s .fin
    move.w X,d0
    sub.w ObstacleX,d0
    add.w #15,d0
    cmp.w #30,d0
    bhi.s .fin
    clr.w PieceLibre
    move.w #14,Bruit
    moveq #50,d0
    jmp Renom
.fin
    rts
DessinePiece
    lea FichePiece(pc),a2
    moveq #10,d0
    bra.s TraceObjet
DessineObstacle
    move.w ObjetPort,d0
    subq.w #4,d0
    cmp.w #1,d0
    bhi.s .simple
    bsr SuspendObjet
.simple
    bsr FicheObjet
    move.w ObjetPort,d0
TraceObjet
    move.w ObstacleX,d3
    add.w #15,d3
    cmp.w #350,d3
    bhi .fin
    lea PiecesOr(pc),a1
    tst.w PieceLibre
    bne.s .source
    lea ObstaclesPort+10*18,a1
.source
    adda.w (a2)+,a1
    move.w (a2)+,d1
    move.w (a2)+,d7
    cmp.w #10,d0
    bne.s .autre
    move.w HorlogeJeu,d3
    lsr.w #2,d3
    and.w #3,d3
    mulu (a2),d3
    adda.w d3,a1
    bra.s .pose
.autre
    btst #3,AgeObjet+1
    beq.s .pose
    adda.w (a2),a1
.pose
    move.w ObstacleX,d5
    subq.w #8,d5
    move.w #256,d4
    move.w #288,d3
    cmp.w #31,d7
    bne.s .court
    subq.w #8,d5
    move.w #320,d4
    move.w #272,d3
.court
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
    or.w d7,d4
    move.w d4,2(a2,d2.w)
    move.l Dos,a0
    adda.w d1,a0
    move.w d5,d0
    cmp.w #31,d7
    bne PeintObjet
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
FichePiece dc.w 0,109*160,15,160
PiecesOr incbin "out/piece.dat"
    even
    include "raid/asm/terrain.i"
    include "raid/asm/defi.i"
    include "raid/asm/embuscade.i"
    include "raid/asm/breche.i"
