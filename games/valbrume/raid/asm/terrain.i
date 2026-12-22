; Portée et phases du coup de pied identiques à celles du renvoi de bombe.
; D1 = distance signée. Z si le pied touche.
PiedSol
    cmp.w #18,Etat
    beq.s PorteeDecor
    rts
PorteeDecor
    move.w Pose,d2
    and.w #15,d2
    subq.w #8,d2
    cmp.w #3,d2
    bhi.s .rate
    move.w d1,d2
    muls Sens,d2
    cmp.w #42,d2
    bhi.s .rate
    moveq #0,d2
    rts
.rate
    moveq #1,d2
    rts

; D3 seul modifié. Un cycle de treuil fait 128 tops. Le crochet
; remonte de 21 pixels, soit trois maillons. Le haut libère le passage.
HauteurTreuil
    moveq #0,d3
    cmp.w #2,Quartier
    bne.s .fin
    move.w HorlogeJeu,d3
    and.w #127,d3
    cmp.w #64,d3
    blo.s .monte
    neg.w d3
    add.w #127,d3
.monte
    lsr.w #1,d3
    cmp.w #21,d3
    bls.s .fin
    moveq #21,d3
.fin
    rts

; La grille refroidit pendant 48 tops, braises comprises. Les
; étincelles reviennent huit tops avant la reprise de la flamme.
; Z si le foyer est éteint. D3 donne la phase pour le dessin.
FoyerFroid
    cmp.w #7,d0
    bne.s .fin
    cmp.w #3,Quartier
    bne.s .fin
    move.w HorlogeJeu,d3
    and.w #127,d3
    cmp.w #80,d3
    blo.s .chaud
    cmp.w d3,d3
.fin
    rts
.chaud
    moveq #-1,d3
    rts

PiegeNeuf
    bsr PiedSol
    beq.s .brise
    cmp.w #13,d1
    bgt .fin
    cmp.w #-13,d1
    blt.s .garde
    ; PiedSol peut employer D0. Le type vient de la piste active.
    move.w ObjetPort,d0
    bsr FoyerFroid
    beq.s .fin
    cmp.w #16,Hauteur
    bhs .fin
    tst.w Protection
    bne ObjetManque
    moveq #1,d2
    jsr BlesseNain
    tst.w Coeurs
    bne ObjetManque
    jmp PerdVie
.garde
    bra GardeSuivant
.brise
    move.w ObjetPort,d0
    bsr ActiveSol
    move.w #4,Bruit
    move.w #169,ChocY
    bra EclatPort
.fin
    rts

GardeObjet
    move.w NbPieges,d2
    cmp.w #24,d2
    bhs.s .fin
    lsl.w #2,d2
    lea Pieges,a0
    move.w ObstacleX,(a0,d2.w)
    move.w ObjetPort,2(a0,d2.w)
    addq.w #1,NbPieges
.fin
    rts

PasDesFuts dc.w 0
TestPieges
    not.w PasDesFuts
    lea Pieges,a3
    move.w NbPieges,d7
    subq.w #1,d7
.suite
    move.w 2(a3),d0
    beq .avance
    move.w (a3),d1
    sub.w X,d1
    cmp.w #7,d0
    blo .ancien
    cmp.w #8,d0
    bhi .bonus
    bsr PiedSol
    beq .brise
    move.w 2(a3),d0
    bsr FoyerFroid
    beq .avance
    cmp.w #16,Hauteur
    bhs.s .suivant
    tst.w Protection
    bne.s .suivant
    add.w #13,d1
    cmp.w #26,d1
    bhi.s .suivant
.impact
    moveq #-1,d2
    cmp.w #13,d1
    blo.s .choc
    moveq #1,d2
.choc
    jsr BlesseNain
    tst.w Coeurs
    beq PerdVie
    rts
.suivant
    ; Pendant le combat, attirer un poursuivant sur une plaque laissée
    ; intacte. La traversée ne contient encore aucune cible.
    tst.w ObjetPort
    bne.s .avance
    move.w (a3),d1
    cmp.w #319,d1
    bhi.s .avance
    lea Bande,a0
    moveq #2,d0
.cible
    tst.w ModeG(a0)
    bne.s .autre
    cmp.w #2,VieG(a0)
    blo.s .autre
    move.w (a0),d2
    sub.w d1,d2
    add.w #12,d2
    cmp.w #24,d2
    bhi.s .autre
    subq.w #1,VieG(a0)
    move.l #$00060000,ModeG(a0)
    clr.w 2(a3)
    move.w d1,ChocX
    move.w #169,ChocY
    bra .bris
.autre
    lea TailleG(a0),a0
    dbra d0,.cible
.avance
    addq.l #4,a3
    dbra d7,.suite
    rts
.ancien
    cmp.w #6,d0
    bne.s .fixe
    ; Le tonneau franchi continue de rouler jusqu'au bord gauche.
    tst.w PasDesFuts
    bne .avance
    subq.w #1,(a3)
    cmp.w #-16,(a3)
    bgt .avance
    clr.w 2(a3)
    bra .avance
.fixe
    cmp.w #2,d0
    beq .avance
    bhi.s .suspendu
    ; Un coffre sauté peut être ouvert en revenant face à lui.
    move.w Pose,d2
    and.w #7,d2
    cmp.w #27,Etat
    blo.s .long
    cmp.w #31,Etat
    bhi .avance
    subq.w #4,d2
    cmp.w #1,d2
    bhi .avance
    bra.s .distance
.long
    cmp.w #4,Etat
    beq.s .ouvre
    cmp.w #20,Etat
    bne .avance
.ouvre
    move.w Pose,d2
    and.w #15,d2
    subq.w #8,d2
    cmp.w #3,d2
    bhi .avance
.distance
    muls Sens,d1
    cmp.w #47,d1
    bhi .avance
    move.w #2,2(a3)
    bsr VieCoffre
    move.w #169,ChocY
    bra .gain
.suspendu
    bsr HauteurTreuil
    sub.w Hauteur,d3
    cmp.w #16,d3
    bge .avance
    cmp.w #5,Etat
    beq .avance
    tst.w Protection
    bne .avance
    add.w #13,d1
    cmp.w #26,d1
    bls .impact
    bra .avance
.bonus
    add.w #15,d1
    cmp.w #30,d1
    bhi .avance
    cmp.w #10,d0
    bne.s .soin
    cmp.w #19,Hauteur
    blo .avance
    move.w #121,ChocY
    bra.s .recolte
.soin
    cmp.w #12,Hauteur
    bhi .avance
    move.w #160,ChocY
    cmp.w #VieMaxBram,Coeurs
    bhs.s .recolte
    addq.w #1,Coeurs
.recolte
    clr.w 2(a3)
    move.l a3,-(sp)
    moveq #50,d0
    jsr Renom
    move.l (sp)+,a3
.gain
    move.w (a3),ChocX
    move.w #14,Bruit
    bra.s .note
.brise
    move.w 2(a3),d0
    clr.w 2(a3)
    move.w (a3),ChocX
    move.w #169,ChocY
    ; Le type est celui de la plaque, même si un autre objet approche.
    cmpa.l PiegesVague,a3
    blo.s .bris
    bsr ActiveSol
.bris
    move.w #4,Bruit
.note
    move.w #13,TeinteChoc
    jsr NoteChoc
    jmp EffaceFlacon

; Même rendu que pour le prochain objet de la piste.
DessinePieges
    lea Pieges,a3
    move.w NbPieges,d4
    subq.w #1,d4
.suite
    move.w 2(a3),d0
    beq.s .suivant
    move.w (a3),d5
    movem.l d4/a3,-(sp)
    bsr ObjetDuPort
    movem.l (sp)+,d4/a3
.suivant
    addq.l #4,a3
    dbra d4,.suite
    rts

; Seuls les crochets ont une chaîne.
; Les quatre pages n'ont pas la même abscisse lors d'un défilement.
SuspendObjet
    addq.w #7,d5
    cmp.w #334,d5
    bhi.s .fin
    sub.w #15,d5
    bsr FicheType
    lea ObstaclesPort+180,a3
    adda.w (a2),a3
    move.l Dos,a2
    lea 28*160(a2),a2
    moveq #10,d4
.maille
    move.w d5,d0
    move.l a2,a0
    move.l a3,a1
    moveq #6,d7
    jsr PeintObjet
    lea 7*160(a2),a2
    dbra d4,.maille
.fin
    rts

; Une entrée par objet et par page. Octet haut = type, bas = décalage
; horizontal en octets, borné pour les trois mots ST du coffre et du fût.
MarquePassage
    move.w d0,d3
    move.w d5,d0
    sub.w #16,d0
    bpl.s .droite
    moveq #0,d0
.droite
    cmp.w #272,d0
    ble.s .borne
    move.w #272,d0
.borne
    and.w #-16,d0
    lsr.w #1,d0
    move.w Page,d1
    lea NbAttaches,a0
    move.w (a0,d1.w),d2
    addq.w #2,(a0,d1.w)
    lsl.w #5,d1
    lea Attaches,a0
    adda.w d1,a0
    move.b d3,(a0,d2.w)
    move.b d0,1(a0,d2.w)
    rts

RetireAttache
    move.w Page,d1
    lea NbAttaches,a0
    move.w (a0,d1.w),d6
    beq .fin
    clr.w (a0,d1.w)
    lsl.w #5,d1
    lea Attaches,a2
    adda.w d1,a2
.suite
    move.b (a2)+,d5
    moveq #0,d0
    move.b (a2)+,d0
    move.l Dos,a0
    adda.w d0,a0
    cmp.b #10,d5
    beq.s .piece
    subq.b #4,d5
    cmp.b #1,d5
    bhi.s .sol
    lea 28*160(a0),a0
    lea Horizon+28*160,a1
    adda.w d0,a1
    moveq #55,d7
    bsr.s .lignes
    lea Intact,a1
    ; La pointe mobile peut descendre jusqu’à la dernière dalle.
    moveq #98,d7
    bra.s .copie
.piece
    lea 109*160(a0),a0
    lea Intact+25*160,a1
    moveq #15,d7
    bra.s .copie
.sol
    lea 151*160(a0),a0
    lea Intact+67*160,a1
    moveq #31,d7
.copie
    adda.w d0,a1
    bsr.s .lignes
    subq.w #2,d6
    bne.s .suite
.fin
    rts
.lignes
    movem.l (a1),d1-d4/a3-a4
    movem.l d1-d4/a3-a4,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.lignes
    rts

; D0 est le type du piège détruit. Les plaques d'une vague précédente
; ne doivent pas compter pour le défi du four.
ActiveSol
    ; Pied bas dans la coulée, la glace ou le dernier foyer du phare.
    cmp.w #3,Quartier
    bne.s .gel
    cmp.w #2,Vague
    bne.s .bris
    addq.w #1,Interactions
    jsr PrimeAdresse
    bra.s .bris
.gel
    cmp.w #4,Quartier
    bne.s .phare
    cmp.w #4,Vague
    bne.s .bris
    move.w #1,FoudrePrete
    bra.s .bris
.phare
    cmp.w #6,Quartier
    bne.s .bris
    cmp.w #4,Vague
    bne.s .bris
    cmp.w #7,d0
    bne.s .bris
    addq.w #1,Interactions
    move.w #1,FoudrePrete
.bris
    rts
