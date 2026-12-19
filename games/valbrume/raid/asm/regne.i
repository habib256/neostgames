; Le point de contact se situe sur la jambière avant, à gauche du bassin.
EntreeRoi
    move.w Points,ScoreDuel
    move.w #8,Bruit
    bsr ChargeRoi
    ; La caméra se verrouille. Construire une fois la cape et les jambes
    ; sur le fond, avant toute nouvelle empreinte des combattants.
    move.l Dos,-(sp)
    move.l #Intact-84*160,Dos
    bsr PublieRoute
    move.l Dos,a0
    cmp.w #2,Port
    beq.s .gardien
    tst.w Port
    beq.s .roi
    bsr SocleKraken
    bra.s .fond
.gardien
    moveq #2,d4
    moveq #15,d5
    bsr Tranches
    bra.s .fond
.roi
    jsr Couronnebas
.fond
    move.l (sp)+,Dos
    move.l Camera,VueFond
    lea Vues,a1
    moveq #3,d0
.pages
    move.l #-1,(a1)+
    dbra d0,.pages
    move.w #6,Vague
    move.w #8,Coeurs
    cmp.w #Difficile,Difficulte
    bne.s .pret
    subq.w #2,Coeurs
.pret
    clr.w Protection
    clr.w RoiStyle
    clr.w RoiSuite
    clr.w RoiChoix
    clr.w RoiRetard
    clr.w RoiHache
    move.w #6,GardeFer
    clr.w RoiTemps
    clr.w RoiPas
    clr.w RoiPhase
    clr.w RoiFurie
    clr.w OndeRoi
    clr.w RoiChoc
    ; Avant le duel, rendre la main même après une série en cours.
    clr.w Action
    clr.w Hauteur
    clr.w Plonge
    clr.w Charge
    clr.w Canal
    clr.b Suivant
    clr.b Finale
    clr.w Fenetre
    clr.w Etat
    clr.w Temps
    move.w #36,RoiPause
    move.w #20,RoiVie
    move.w #132,X
    move.w #1,Sens
    clr.w Orbe
    clr.w Explosion
    clr.w Bande+TailleG+VieG
    move.w #210,Bande
    cmp.w #2,Port
    bne.s .cible
    move.w #224,Bande
    move.w #68,RoiPause
.cible
    move.w #1,Bande+VieG
    move.w #-1,Bande+DirG
    bra Cible

GardeRoi
    clr.b Solo
    move.w Bande,GX
    move.w #-1,Face
    move.w RoiVie,d0
    addq.w #3,d0
    lsr.w #2,d0
    move.w d0,VieCible
    rts

AreneRoi
    cmp.w #186,X
    ble .fin
    move.w #186,X
.fin
    rts

TourRoi
    addq.w #1,RoiTemps
    tst.w RoiChoc
    beq .suite
    subq.w #1,RoiChoc
.suite
    tst.w RoiVie
    beq .chute
    bsr VagueRoi
    tst.w Coeurs
    beq .perdu
    ; Le volet du foyer se referme dès que les pistons se lèvent.
    cmp.w #2,Port
    bne.s .ouvert
    move.w RoiPhase,d0
    beq.s .ouvert
    cmp.w #3,d0
    beq.s .ouvert
    ; Une boule lancée trop tôt éclate sur le volet blindé.
    cmp.w #206,Orbe
    blo.s .ferme
    tst.w Explosion
    bne.s .ferme
    move.w #8,Explosion
    move.w #3,Bruit
    bra.s .ferme
.ouvert
    lea Bande,a5
    bsr Rival
.ferme
    tst.w Coeurs
    beq .perdu
    tst.w RoiVie
    beq .fin
    bsr GardeRoi
    tst.w Port
    beq DuelRoyal
    tst.w RoiPhase
    beq .repos
    cmp.w #3,RoiPhase
    beq .recule
    cmp.w #1,RoiPhase
    beq .arme
    addq.w #1,RoiPas
    cmp.w #7,RoiPas
    beq .impact
    cmp.w #16,RoiPas
    blo .fin
    cmp.w #2,Port
    bne.s .normal
    move.w #64,RoiPause
    bra.s .retour
.normal
    move.w #32,RoiPause
    tst.w RoiFurie
    beq .retour
    ; En furie, laisser le temps de retomber puis de riposter après la vague.
    move.w #40,RoiPause
.retour
    clr.w RoiPas
    clr.w RoiPhase
    rts
.recule
    addq.w #2,RoiPas
    cmp.w #16,RoiPas
    blo .fin
    bra .retour
.repos
    subq.w #1,RoiPause
    bgt .fin
    move.w #1,RoiPhase
    rts
.arme
    tst.w RoiFurie
    bne .vite
    btst #0,RoiTemps+1
    beq .fin
.vite
    addq.w #1,RoiPas
    cmp.w #16,RoiPas
    blo .fin
    clr.w RoiPas
    move.w #2,RoiPhase
    rts
.impact
    move.w #9,Bruit
    move.w #5,Gel
    move.w #6,RoiChoc
    tst.w RoiFurie
    beq.s .contact
    move.w #156,OndeRoi
.contact
    tst.w Protection
    bne .fin
    cmp.w #10,Hauteur
    bhs .fin
    cmp.w #24,Action
    beq .fin
    cmp.w #25,Action
    beq .fin
    cmp.w #126,X
    blt .fin
    moveq #-1,d2
    bsr PareDeFace
    beq .fin
    bsr BlesseNain
    tst.w Coeurs
    beq .perdu
    subq.w #1,Coeurs
    bne .fin
.perdu
    bra PerdVie
.chute
    cmp.w #2,Port
    bne.s .ordinaire
    addq.w #1,RoiPas
    cmp.w #80,RoiPas
    blo.s .fin
    bra.s .gagne
.ordinaire
    cmp.w #7,RoiPas
    blo.s .armure
    addq.w #1,ChuteRoi
    cmp.w #48,ChuteRoi
    bhs .gagne
.armure
    btst #0,RoiTemps+1
    beq .fin
    cmp.w #15,RoiPas
    beq .fin
    addq.w #1,RoiPas
    cmp.w #7,RoiPas
    bne.s .fin
    move.w #1,ChuteRoi
.fin
    rts
.gagne
    move.w #10,Bruit
    move.w #6,Ruban
    tst.w Port
    beq.s .victoire
    move.w #19,Bruit
    clr.w Ruban
.victoire
    move.w #2000,d0
    bsr Renom
    move.w #1,Bilan
    rts

BlesseRoi
    move.w #4,RoiChoc
    tst.w Port
    bne.s .vie
    bsr HeurteArmure
.vie
    sub.w d0,RoiVie
    ble .mort
    tst.w Port
    bne.s .autres
    cmp.w #5,RoiVie
    bhi.s .fin
    move.w #1,RoiFurie
    bra.s .fin
.autres
    cmp.w #10,RoiVie
    bhi .suite
    move.w #1,RoiFurie
.suite
    ; La masse déjà lancée poursuit sa course.
    tst.w RoiPhase
    bne .fin
    cmp.w #12,RoiPause
    blo .fin
    move.w #3,RoiPhase
    clr.w RoiPas
.fin
    rts
.mort
    move.w #7,Bruit
    clr.w OndeRoi
    clr.w RoiVie
    clr.w VieCible
    move.w #4,RoiPhase
    clr.w RoiPas
    move.w #7,Gel
    cmp.w #2,Port
    bne.s .termine
    move.w #17,Bruit
    ; Effacer le socle fixe avant de redessiner les tranches qui coulent.
    move.l Dos,-(sp)
    move.l #Intact-84*160,Dos
    bsr PublieRoute
    move.l (sp)+,Dos
    move.w #9,Bruit
    move.w #10,RoiChoc
.termine
    rts

; La vague part du marteau. Une esquive ou un saut la laisse passer.
VagueRoi
    tst.w OndeRoi
    beq .fin
    subq.w #4,OndeRoi
    move.w OndeRoi,d0
    sub.w X,d0
    add.w #9,d0
    cmp.w #18,d0
    bhi.s .fin
    tst.w Protection
    bne.s .fin
    tst.w RoiHache
    beq.s .sol
    cmp.w #26,Hauteur
    bhs.s .fin
    bra.s .evite
.sol
    cmp.w #10,Hauteur
    bhs.s .fin
.evite
    cmp.w #24,Action
    beq.s .fin
    cmp.w #25,Action
    beq.s .fin
    clr.w OndeRoi
    moveq #-1,d2
    tst.w Port
    bne.s .simple
    bra DefenseRoyale
.simple
    bsr PareDeFace
    beq.s .fin
    bra BlesseNain
.fin
    rts

TraceOnde
    move.w OndeRoi,d0
    beq .fin
    move.w d0,d1
    and.w #12,d1
    mulu #80,d1
    lsr.w #4,d0
    lsl.w #3,d0
    add.w #169*160,d0
    tst.w RoiHache
    beq.s .onde
    sub.w #32*160,d0
.onde
    Marque 2,1
    move.l Dos,a0
    adda.w d0,a0
    lea BraiseRoi,a1
    tst.w RoiHache
    beq.s .motif
    lea FerVolant,a1
.motif
    adda.w d1,a1
    moveq #0,d0
    moveq #2,d1
    moveq #16,d2
    bra Silhouette
.fin
    rts

    include "raid/asm/duel.i"
