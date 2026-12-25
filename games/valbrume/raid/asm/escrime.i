; Dans la banque du continent seulement, les deux derniers mots
; mémorisent la prochaine attaque et la botte en cours.
ChoixG equ RaceG
BotteG equ AltitudeG
; Départ, vie, délai, entrée dans le cycle pour les deux combattants,
; puis deux masques de charge et de feinte. Une ligne par vague.
    ifnd CONTINENT
Patrouilles
    dc.w 278,2, 0,0, 40,0, 0,0, 0,0
    dc.w  52,3, 0,1,266,2,64,3, 0,0
    dc.w 240,3, 0,2,280,3,40,0, 2,0
    dc.w  48,3,12,3,262,4, 0,1, 1,2
    dc.w 258,5, 0,2, 44,4,18,0, 3,1
    endc
    ifd CONTINENT
    include "raid/asm/escarmouches.i"
    include "raid/asm/vallee.i"
    endc
Patrouille
    ifd CONTINENT
    tst.w Epreuve
    bne.s .standard
    cmp.w #2,Secteur
    bhs PatrouilleVallee
.standard
    endc
    move.w Vague,d0
    subq.w #1,d0
    mulu #20,d0
    lea Patrouilles(pc),a0
    ifd CONTINENT
    tst.w Epreuve
    bne.s .ligne
    lea Champs(pc),a0
.ligne
    endc
    adda.w d0,a0
    moveq #1,d1
.place
    move.w (a0)+,(a5)
    move.w #1,DirG(a5)
    move.w (a5),d0
    cmp.w X,d0
    blo.s .vie
    neg.w DirG(a5)
.vie
    move.w (a0)+,VieG(a5)
    move.w (a0)+,TempsG(a5)
    move.w (a0)+,d0
    add.w Secteur,d0
    subq.w #1,d0
    move.w d0,ChoixG(a5)
    lea TailleG(a5),a5
    dbra d1,.place
    move.w (a0)+,d0
    move.b d0,Assauts
    move.w (a0),d0
    move.b d0,Feintes
    bra PlacePatrouille

    ifd CONTINENT
; Chaque groupe passe par les deux bords. Le marin et la pince
; arrivent dans un ordre différent, puis l'arc prend un flanc.
PatrouilleQuai
    tst.w Quartier
    beq.s .rade
    jmp PistePort
.rade
    move.w Vague,d0
    subq.w #1,d0
    mulu #9,d0
    ; Le premier marin feint dès le premier croisement.
    tst.w d0
    bne.s .equipage
    move.b #1,Feintes
.equipage
    lea .quais(pc),a0
    adda.w d0,a0
    lea Bande,a5
    bsr.s .entre
    lea Bande+TailleG,a5
    bsr.s .entre
    lea Archer,a5
    bsr.s .entre
    jsr SemePiece
    bra Cible
.entre
    moveq #0,d0
    move.b (a0)+,d0
    move.w d0,VieG(a5)
    move.b (a0)+,d0
    ext.w d0
    move.w d0,DirG(a5)
    moveq #0,d0
    move.b (a0)+,d0
    move.w d0,TempsG(a5)
    bra PlaceEntree
;      Marin       Crabe       Archer      (vie, direction, délai)
.quais
    dc.b 2,-1, 0,   0, 0, 0,    0, 0, 0
    dc.b 3,-1, 0,   2, 1,50,    0, 0, 0
    dc.b 4, 1,30,   3,-1, 0,    0, 0, 0
    dc.b 4,-1,52,   3, 1,106,    1, 1, 0
    dc.b 5, 1,22,   4,-1,62,    1,-1, 0
    even
    endc

; Temps PAL en tops depuis l'armé. Préparation, contact, fin du geste,
; fin de la récupération, allonge, attente avant la prochaine décision.
; Chaque ligne correspond à quatre poses de mouvements/assauts.rb.
Bottes
    dc.b  6,16,20,28,43,14
    dc.b 10,24,29,43,45,13
    dc.b 14,34,40,62,46,16
    dc.b  5,12,16,26,41,12
EnchaineG
    dc.b 0,1,2,3,1,3,0,2
IntervalleG equ 12

; D3 = délai jusqu'au contact prévu. Z si une place est libre.
; A5 est le candidat, D1/D2 conservent sa distance et sa direction.
; Les fiches sont visitées de gauche à droite en mémoire une fois par
; top. Les suivantes doivent encore avancer leur horloge ce même top.
; Détruit D0/D4-D7/A0-A1. La récupération ne monopolise aucune place.
CreneauG
    lea Bande,a0
    lea Bottes(pc),a1
    moveq #2,d7
    moveq #0,d6
.sabre
    cmpa.l a5,a0
    beq.s .suite
    cmp.w #1,ModeG(a0)
    bne.s .suite
    move.w BotteG(a0),d0
    mulu #6,d0
    moveq #0,d4
    move.b 1(a1,d0.w),d4
    sub.w TempsG(a0),d4
    ble.s .suite
    cmpa.l a5,a0
    blo.s .compte
    subq.w #1,d4
.compte
    tst.w d6
    bne .refus
    addq.w #1,d6
    bsr .ecart
    blo .refus
.suite
    lea TailleG(a0),a0
    dbra d7,.sabre
    cmpa.l a5,a0
    beq .libre
    ifd CONTINENT
    tst.w Artificier
    beq.s .trait
    ; La détonation est fixée au lâcher et survit au lanceur.
    move.w MecheBombe,d4
    beq.s .poudre
    tst.w d6
    bne .refus
    subq.w #1,d4
    bra.s .test
.poudre
    tst.w VieG(a0)
    beq.s .libre
    tst.w ModeG(a0)
    bne.s .libre
    move.w TempsG(a0),d0
    beq.s .libre
    cmp.w #32,d0
    bhs.s .libre
    tst.w d6
    bne.s .refus
    bra.s .libre
.trait
    endc
    ; Même une flèche dont l'archer est tombé occupe une place.
    tst.w SensFleche
    beq.s .arc
    tst.w ChuteFleche
    bne.s .libre
    moveq #0,d4
    move.w FlecheX,d5
    bra.s .trajet
.arc
    tst.w VieG(a0)
    beq.s .libre
    tst.w ModeG(a0)
    bne.s .libre
    move.w TempsG(a0),d0
    beq.s .libre
    cmp.w #36,d0
    bhs.s .libre
    moveq #35,d4
    sub.w d0,d4
    move.w (a0),d5
    sub.w X,d5
    bpl.s .main
    neg.w d5
.main
    sub.w #10,d5
    bra.s .vol
.trajet
    sub.w X,d5
    bpl.s .vol
    neg.w d5
.vol
    tst.w d6
    bne.s .refus
    ; 30 pixels jusqu'à l'écu. Les quatre premiers sont parcourus
    ; dès le lâcher. Ajouter les tops de vol restants.
    sub.w #31,d5
    ble.s .test
    lsr.w #2,d5
    add.w d5,d4
.test
    bsr.s .ecart
    blo.s .refus
.libre
    moveq #0,d0
    rts
.refus
    moveq #1,d0
    rts
.ecart
    sub.w d3,d4
    add.w #IntervalleG-1,d4
    cmp.w #2*IntervalleG-1,d4
    rts

ArmeG
    ifd CONTINENT
    tst.w Port
    beq.s .terre
    ; Même calendrier que les gobelins. La pince alterne deux tempos
    ; au ras du sol. Le capitaine arme un lourd toutes les deux passes.
    move.w ChoixG(a5),d0
    add.w Vague,d0
    and.w #1,d0
    add.w d0,d0
    cmpa.l #Eclaireur,a5
    bne.s .duo
    ; Le mousse vient du chantier. Il alterne estoc et balayage,
    ; le capitaine reste le seul à lever le sabre pour un lourd.
    move.w ChoixG(a5),d0
    and.w #1,d0
    bra.s .normal
.duo
    cmpa.l #Bande,a5
    beq.s .capitaine
    addq.w #1,d0
    bra.s .normal
.capitaine
    ; Après la rupture du signal, le capitaine ne temporise plus.
    cmp.w #2,Capitaine
    bne.s .cycle
    tst.w FaitLieu
    beq.s .cycle
    moveq #2,d0
    bra.s .normal
.cycle
    ; L'arène reste à la vague 1 : y garder le coup lourd de la campagne.
    cmp.w #Arene,Epreuve
    beq.s .normal
    cmp.w #3,Vague
    bhs.s .normal
    moveq #0,d0
    bra.s .normal
.terre
    endc
    move.w ChoixG(a5),d0
    and.w #7,d0
    lea EnchaineG(pc),a0
    move.b (a0,d0.w),d0
    ifd CONTINENT
.normal
    endc
    move.w d0,BotteG(a5)
    mulu #6,d0
    lea Bottes(pc),a0
    moveq #0,d3
    move.b 1(a0,d0.w),d3
    bsr CreneauG
    beq.s .pret
    ; Revoir la position dans trois tops, sans consommer la botte.
    clr.w ModeG(a5)
    clr.w PoseG(a5)
    move.w #2,TempsG(a5)
    rts
.pret
    addq.w #1,ChoixG(a5)
    ifd CONTINENT
    tst.w Port
    bne.s .fin
    endc
    move.w BotteG(a5),d0
    lsl.w #2,d0
    add.w #16,d0
    move.w d0,PoseG(a5)
.fin
    rts

EscrimeG
    move.w TempsG(a5),d0
    addq.w #1,d0
    move.w BotteG(a5),d3
    move.w d3,d4
    mulu #6,d4
    lea Bottes(pc),a1
    adda.w d4,a1
    ; La distance peut changer après l'armé. Si la flèche arrive
    ; plus tôt, transformer le coup en retrait au lieu de figer la pose.
    cmp.b 1(a1),d0
    bne.s .avance
    tst.w RepitParade
    bne.s .cede
    tst.w SensFleche
    beq.s .avance
    tst.w ChuteFleche
    bne.s .avance
    move.w X,d4
    sub.w FlecheX,d4
    bpl.s .mesure
    neg.w d4
.mesure
    ; Au plus 4 pixels de déplacement par top plus 4 du projectile.
    cmp.w #34+(IntervalleG-1)*8,d4
    bhi.s .avance
.cede
    move.w #4,ModeG(a5)
    move.w #8,TempsG(a5)
    move.w #4,PoseG(a5)
    rts
.avance
    move.w d0,TempsG(a5)
    cmp.b 3(a1),d0
    bhs .repos
    move.w d3,d4
    lsl.w #2,d4
    add.w #16,d4
    cmp.b (a1),d0
    blo.s .pose
    addq.w #1,d4
    cmp.b 1(a1),d0
    blo.s .pose
    addq.w #1,d4
    cmp.b 2(a1),d0
    blo.s .pose
    addq.w #1,d4
.pose
    ifd CONTINENT
    tst.w Port
    beq.s .image
    ; La table des quais possède deux images au contact du sabre.
    and.w #3,d4
    add.w d4,d4
    addq.w #4,d4
    cmp.w #8,d4
    bne.s .image
    moveq #2,d5
    add.b 1(a1),d5
    cmp.w d5,d0
    blo.s .image
    addq.w #1,d4
.image
    endc
    move.w d4,PoseG(a5)
    ; Une charge déjà engagée conserve sa direction. Les cinq derniers
    ; tops de l'armé déplacent aussi les pieds, de deux pixels par top.
    cmp.w DirG(a5),d2
    bne .fin
    moveq #0,d4
    move.b 1(a1),d4
    sub.w d0,d4
    cmp.w #4,d4
    bhi .fin
    ifd CONTINENT
    ; En duel, seul avant + Feu engage une charge. Deux pas de
    ; plus par top donnent vingt pixels sur les cinq derniers tops.
    cmp.w #DeuxJoueurs,EnArene
    bne.s .lancier
    tst.w ChoixG(a5)
    beq.s .portee
    cmp.w #36,d1
    blo.s .portee
    add.w d2,(a5)
    add.w d2,(a5)
    bra.s .avancee
.lancier
    endc
    jsr EstLancier
    beq.s .portee
    cmp.w #34,d1
    blo.s .portee
.avancee
    add.w d2,(a5)
    add.w d2,(a5)
    bsr BorneG
    bsr DistanceG
.portee
    tst.w d4
    bne .fin
    moveq #0,d0
    move.b 4(a1),d0
    cmp.w d0,d1
    bhi .fin
    move.w #IntervalleG,RepitParade
    tst.w Protection
    bne .fin
    cmp.w #24,Action
    beq .fin
    cmp.w #25,Action
    beq .fin
    cmp.w #1,d3
    beq.s .bas
    cmp.w #2,d3
    beq.s .haut
    cmp.w #3,d3
    bne.s .centre
    ifd CONTINENT
    tst.w Port
    bne.s .bas
    endc
    ; Un revers passe au-dessus de la roulade ou du coup de pied bas.
    cmp.w #5,Etat
    beq .fin
    cmp.w #18,Etat
    beq .fin
.haut
    cmp.w #32,Hauteur
    bhs .fin
    bsr PareHaut
    bra.s .pare
.centre
    cmp.w #18,Hauteur
    bhs .fin
    bsr PareDeFace
    bra.s .pare
.bas
    cmp.w #7,Hauteur
    bhs .fin
    bsr PareBas
.pare
    bne.s .passe
    tst.w FenetreEcu
    beq .fin
    ; Trois poses de déséquilibre de huit tops. Le joueur choisit
    ; de riposter ou de garder l'écu pour le deuxième adversaire.
    move.w #6,ModeG(a5)
    clr.w TempsG(a5)
    move.w #12,PoseG(a5)
    ifd CONTINENT
    ; La deuxième rencontre des champs enseigne la parade haute. Le choc
    ; charge la riposte même si les fioles ont déjà servi.
    move.w Port,d0
    or.w Epreuve,d0
    bne.s .pareFin
    cmp.w #1,Secteur
    bne.s .pareFin
    cmp.w #2,Vague
    bne.s .pareFin
    cmp.w #2,BotteG(a5)
    bne.s .pareFin
    move.w #1,FoudrePrete
.pareFin
    endc
    bra ParadeJuste
.passe
    tst.b Contre
    beq.s .dommage
    tst.b Bas
    beq.s .dommage
    tst.w Action
    bne.s .dommage
    ; Le contre ne dévie pas une lame venue de dos.
    cmp.w Sens,d2
    bne PareLame
.dommage
    cmp.w #2,d3
    bne BlesseNain
    cmp.w #2,Coeurs
    blo BlesseNain
    subq.w #1,Coeurs
    bra BlesseNain
.repos
    clr.w ModeG(a5)
    clr.w PoseG(a5)
    ifd CONTINENT
    ; La récupération de la botte suffit. Aucun délai ni repli de l'IA.
    cmp.w #DeuxJoueurs,EnArene
    bne.s .patrouille
    clr.w TempsG(a5)
    rts
.patrouille
    endc
    moveq #0,d0
    move.b 5(a1),d0
    move.w d0,TempsG(a5)
    ifd CONTINENT
    ; Après la récupération, le mousse décroche. Le marin prépare
    ; une seule fausse attaque s'il a pu finir sa première passe.
    tst.w Port
    beq.s .terreFerme
    cmpa.l #Eclaireur,a5
    bne.s .marin
    move.w #4,ModeG(a5)
    move.w #7,TempsG(a5)
    rts
.marin
    cmpa.l #Bande,a5
    bne .fin
    tst.w Capitaine
    bne.s .fin
    ; Sur les quais, après sa première passe le marin feinte
    ; encore si Bram reste en garde au lieu de prendre l'initiative.
    cmp.w #1,ChoixG(a5)
    beq.s .feinte
    tst.w Quartier
    bne.s .fin
    cmp.w #6,Action
    bne.s .fin
.feinte
    bset #0,Feintes
    rts
.terreFerme
    jsr EstLancier
    beq.s .leger
    ; Une charge esquivée laisse le lancier exposé à la riposte.
    ; Sur le pont, la lance engagée au-dessus du vide ne peut
    ; être ramenée tout de suite, même après une parade ordinaire.
    cmp.w #3,Secteur
    beq.s .ouvert
    cmp.w #43,d1
    bhi.s .ouvert
    cmp.w DirG(a5),d2
    beq.s .fin
.ouvert
    move.w #6,ModeG(a5)
    clr.w TempsG(a5)
    move.w #12,PoseG(a5)
    rts
.leger
    ; Les petits gobelins raccourcissent leur repos dans le dos de Bram.
    cmp.w #4,Secteur
    bhs.s .fin
    cmp.w Sens,d2
    bne.s .fin
    move.w #5,TempsG(a5)
    ; Le gobelin qui a pris le dos repart en revers rapide.
    move.w #3,ChoixG(a5)
    endc
.fin
    rts
