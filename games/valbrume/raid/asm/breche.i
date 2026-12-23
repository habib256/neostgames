; Un ouvrage par quartier ouvre un raccourci facultatif. Le numéro
; du quartier suffit pour reconstruire son effet après un KO.
Breche dc.w 0
Ouvrages dc.b 1,1,1,8,1,8
OuvrageLocal
    move.w Quartier,d4
    lea Ouvrages-1(pc),a0
    move.b (a0,d4.w),d4
    cmp.w ObjetPort,d4
    rts

; D0 et D1 contiennent encore l'objet et sa distance. La plongée
; doit atteindre la glace avant le contact ordinaire.
TestPlongeon
    bsr.s OuvrageLocal
    bne SuiteObstacle
    cmp.w #3,d0
    blo SuiteObstacle
    cmp.w #28,d1
    bgt SuiteObstacle
    cmp.w #-12,d1
    blt SuiteObstacle
    tst.w Hauteur
    beq SuiteObstacle
    move.w #165,ChocY
    bra.s ForcePassage

TestCharge
    bsr.s OuvrageLocal
    bne RetourOuvrage
    subq.w #8,d3
    cmp.w #3,d3
    bhi FinOuvrage
    move.w #169,ChocY
ForcePassage
    cmp.w #1,ObjetPort
    bne.s .suite
    bsr VieCoffre
.suite
    move.w Quartier,Breche
    move.w #1,RestePiste
    cmp.w #1,Quartier
    beq.s .foudre
    cmp.w #6,Quartier
    bne.s .choc
.foudre
    move.w #1,FoudrePrete
.choc
    move.w #6,Gel
    move.w #12,Bruit
    bra EclatPort

; Le centre du bandeau annonce l'alternative. La consigne normale
; garde sa place à droite. Le rappel revient après une hésitation.
OffreBreche
    bsr OuvrageLocal
    bne.s .fin
    lea .force(pc),a2
    cmp.w #3,d4
    blo.s .texte
    lea .air(pc),a2
.texte
    move.l Dos,a0
    lea 17*160+72(a0),a0
    moveq #9,d7
    bra TexteVoyage
.fin
    rts
.force dc.b 'HOLD FIRE '
.air dc.b ' AIR FIRE '

; Après PlaceEntree, avant la première IA. Les postes supprimés
; ne donnent ni points ni potion. Ne jamais retirer le chef du phare.
EffetBreche
    move.w Breche,d0
    beq.s .fin
    move.w HorlogeJeu,InstantBreche
    addq.w #2,d0
    move.w d0,AlertePort
    cmp.w #4,d0
    beq.s .chantier
    cmp.w #5,d0
    beq.s .four
    cmp.w #6,d0
    beq.s .grotte
    cmp.w #7,d0
    beq.s .grille
.fin
    rts
.chantier
    ; Retenir le crabe et le mousse derrière les caisses.
    add.w #100,Bande+TailleG+TempsG
    add.w #100,Eclaireur+TempsG
    rts
.four
    clr.l Archer+VieG
    clr.w Artificier
    rts
.grotte
    lea Bande,a5
    moveq #2,d7
.roc
    cmp.w #2,VieG(a5)
    blo.s .suite
    subq.w #1,VieG(a5)
.suite
    lea TailleG(a5),a5
    dbra d7,.roc
    rts
.grille
    tst.w Bande+TailleG+VieG
    beq.s .mousse
    clr.l Bande+TailleG+VieG
    rts
.mousse
    clr.l Eclaireur+VieG
    rts
