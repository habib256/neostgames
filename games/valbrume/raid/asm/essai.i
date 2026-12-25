    ifd BENCH
    ifd CONTINENT
    ifeq BENCH-28
    ; Dernier adversaire des champs vaincu. Attendre la droite.
    move.w #5,Vague
    clr.w Bande+VieG
    clr.w PieceLibre
    endc
    ifeq BENCH-29
    move.w #6,NiveauDepart
    move.w #1,Transition
    bra Fin
    endc
    ifeq BENCH-30
    move.w #1,Bilan
    clr.w Bande+VieG
    clr.w PieceLibre
    endc
    ifge BENCH-22
    ifle BENCH-27
    move.w #BENCH-16,NiveauDepart
    move.w #1,Transition
    bra Fin
    endc
    endc
    ifge BENCH-32
    ifle BENCH-36
    move.w #BENCH-25,NiveauDepart
    move.w #1,Transition
    bra Fin
    endc
    endc
    ifeq BENCH-38
    ; Reprendre les vrais champs.
    move.w #2,Vague
    bsr Renforts
    endc
    ifeq BENCH-39
    move.w #1,Vague
    bsr Renforts
    endc
    ifeq BENCH-41
    move.w #3,Vague
    bsr Renforts
    endc
    ifeq BENCH-40
    ; Un sabreur léger à portée du parapet.
    move.w #3,Secteur
    move.w #189,X
    move.w #1,Sens
    move.w #232,Bande
    move.w #3,Bande+VieG
    clr.l Bande+ModeG
    move.w #100,Bande+TempsG
    clr.w Assauts
    endc
    ifeq BENCH-42
    ; Bram sous une pièce, une flèche en vol au ras du sol.
    move.w #196,X
    move.w #1,PieceLibre
    move.w #200,ObstacleX
    move.w #40,Bande
    move.w #3,Bande+VieG
    clr.l Bande+ModeG
    move.w #200,Bande+TempsG
    clr.w Archer+VieG
    clr.w Eclaireur+VieG
    clr.w Bande+TailleG+VieG
    move.w #1,SensFleche
    move.w #60,FlecheX
    move.w #182,FlecheY
    endc
    ifge BENCH-43
    ifle BENCH-44
    ; Le remontant suffit à vaincre le premier sabreur. Le placer
    ; entre Bram et sa cible, sabreur à droite ou archer à gauche.
    move.w #Arene,Epreuve
    move.w #1,EnArene
    ifeq BENCH-43
    move.w #130,X
    move.w #1,Sens
    move.w #166,Bande
    else
    move.w #189,X
    move.w #-1,Sens
    move.w #153,Bande
    endc
    move.w #2,Bande+VieG
    clr.l Bande+ModeG
    move.w #276,Bande+TailleG
    move.w #3,Bande+TailleG+VieG
    clr.w Bande+TailleG+ModeG
    move.w #180,Bande+TailleG+TempsG
    move.w #1,Archer+VieG
    move.w #1,Archer+DirG
    move.w #5,Archer+ModeG
    move.w #8,Archer+TempsG
    clr.w Assauts
    endc
    endc
    ifeq BENCH-37
    ; Une flamme entre le premier adversaire et Bram.
    move.w #160,X
    move.w #1,NbPieges
    move.w #232,Pieges
    move.w #7,Pieges+2
    move.w #270,Bande
    move.w #3,Bande+VieG
    clr.l Bande+ModeG
    endc
    ifeq BENCH-31
    ; Trois cibles légères alignées pour vérifier le relais de charge.
    move.w #140,X
    move.w #1,Sens
    lea Bande,a0
    move.w #176,d0
    moveq #2,d1
.relais
    move.w d0,(a0)
    move.w #3,VieG(a0)
    clr.w ModeG(a0)
    move.w #220,TempsG(a0)
    add.w #44,d0
    lea TailleG(a0),a0
    dbra d1,.relais
    clr.w Assauts
    endc
    ifeq BENCH-21
    ; Deux fantassins au repos pendant la montée de charge.
    move.w #160,X
    move.w #1,Sens
    move.w #203,Bande
    move.w #3,Bande+VieG
    clr.w Bande+ModeG
    move.w #220,Bande+TempsG
    move.w #270,Bande+TailleG
    move.w #3,Bande+TailleG+VieG
    clr.w Bande+TailleG+ModeG
    move.w #220,Bande+TailleG+TempsG
    clr.w Assauts
    endc
    ifeq BENCH-20
    move.w #160,X
    move.w #1,Sens
    move.w #203,Bande
    move.w #8,Bande+VieG
    clr.w Bande+ModeG
    move.w #220,Bande+TempsG
    clr.w Assauts
    endc
    ifeq BENCH-19
    ; Lire aussi les quais pour disposer du reflet du bracelet.
    move.w #1,Transition
    bra Fin
    endc
    ifeq BENCH-18
    ; Fiole à portée, à un cœur du plafond.
    move.w #5,Coeurs
    move.w X,FlaconX
    move.w #1,Flacon
    endc
    ifeq BENCH-15
    ; Deux fantassins alignés à portée de projection.
    move.w #160,X
    move.w #1,Sens
    move.w #1,Secteur
    move.w #1,Vague
    move.w #196,Bande
    move.w #3,Bande+VieG
    move.w #234,Bande+TailleG
    move.w #3,Bande+TailleG+VieG
    move.w #60,Bande+TailleG+TempsG
    clr.w Assauts
    endc
    endc
    ifeq BENCH-1
    move.w #3,Vague
    bsr Renforts
    move.w #204,Bande
    move.w #116,Bande+TailleG
    clr.w Bande+ModeG
    clr.w Bande+TailleG+ModeG
    clr.w Bande+TailleG+TempsG
    endc
    ifeq BENCH-2
    jsr EntreeRoi
    endc
    ifge BENCH-4
    iflt BENCH-8
    move.w #4,Secteur
    move.w #4,Vague
    ifeq BENCH-6
    ; Le premier tir venu de gauche se trouve dans la clairière.
    move.w #2,Secteur
    move.w #1,Vague
    endc
    bsr Renforts
    ifgt BENCH-4
    ; Rejouer le même tir sans l'invulnérabilité d'un coup de sabre.
    clr.w Bande+VieG
    clr.w Bande+TailleG+VieG
    clr.w Eclaireur+VieG
    ifeq BENCH-7
    ; Le vétéran garde sa fiche et son entrée de la cinquième vague.
    move.w #5,Bande+VieG
    clr.w Archer+VieG
    endc
    endc
    endc
    endc
    ifge BENCH-16
    ifle BENCH-17
    move.w #BENCH-15,Mana
    move.w #1,Secteur
    clr.w Vague
    bsr Renforts
    endc
    endc
    ifeq BENCH-8
    ; Première vague et réserve pleine pour tester un sort de rang trois
    ; puis la première frappe de la vague suivante.
    move.w #3,Mana
    move.w #1,Secteur
    clr.w Vague
    bsr Renforts
    endc
    ifd CONTINENT
    ifge BENCH-9
    ifle BENCH-14
    ; Même première rencontre en forêt. Le banc 10 change le bord
    ; et le geste, les bancs 13 et 14 changent la difficulté.
    ifeq BENCH-12
    ; Sur les ponts, le deuxième artificier est couvert sur les deux flancs.
    move.w #3,Secteur
    move.w #3,Vague
    move.w #1,Mana
    bsr Renforts
    else
    move.w #2,Secteur
    move.w #2,Vague
    ifeq BENCH-11
    move.w #1,Mana
    bsr Renforts
    else
    ; Un lanceur isolé, sans toucher à son délai ni à sa position.
    ifeq BENCH-10
    move.w #4,Secteur
    move.w #1,Vague
    endc
    ifeq BENCH-13
    move.w #Difficile,Difficulte
    endc
    ifeq BENCH-14
    move.w #Facile,Difficulte
    endc
    bsr Renforts
    clr.w Bande+VieG
    clr.w Bande+TailleG+VieG
    clr.w Eclaireur+VieG
    endc
    endc
    endc
    endc
    endc
    ifeq BENCH-3
    clr.w Bande+VieG
    st Touches+$4d
    move.w #189,X
    move.w #1,MancheAvant
    move.w #1,Elan
    endc
    else
    ifd CONTINENT
    ; Un chapitre débloqué présélectionne le menu. Son dialogue ne
    ; doit pas couvrir le titre avant que le joueur ne l'ait choisi.
    clr.w PauseRecit
    move.w #1,Secteur
    jsr ChoisitEtape
    clr.w PieceLibre
    endc
    move.w #3,Bilan
    clr.w Bande+VieG
    move.w #192,Pose
    endc
