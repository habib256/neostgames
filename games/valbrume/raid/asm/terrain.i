; Portée et phases du coup de pied identiques à celles du renvoi de bombe.
; D1 = distance signée. Z si le pied touche.
PiedSol
    cmp.w #18,Etat
    bne.s .fin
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
.fin
    rts

PiegeNeuf
    bsr.s PiedSol
    beq.s .brise
    cmp.w #13,d1
    bgt.s .fin
    cmp.w #-13,d1
    blt.s .garde
    cmp.w #16,Hauteur
    bhs.s .fin
    tst.w Protection
    bne ObjetManque
    moveq #1,d2
    jsr BlesseNain
    tst.w Coeurs
    bne ObjetManque
    jmp PerdVie
.garde
    ; Sauter avance le parcours mais laisse le danger dans le monde.
    move.w NbPieges,d2
    cmp.w #10,d2
    bhs ObjetSuivant
    lsl.w #2,d2
    lea Pieges,a0
    move.w ObstacleX,(a0,d2.w)
    move.w d0,2(a0,d2.w)
    addq.w #1,NbPieges
    bra ObjetSuivant
.brise
    move.w #4,Bruit
    move.w #169,ChocY
    bra EclatPort
.fin
    rts

TestPieges
    lea Pieges,a3
    move.w NbPieges,d7
    subq.w #1,d7
.suite
    tst.w 2(a3)
    beq.s .suivant
    move.w (a3),d1
    sub.w X,d1
    bsr PiedSol
    beq.s .brise
    cmp.w #16,Hauteur
    bhs.s .suivant
    tst.w Protection
    bne.s .suivant
    add.w #13,d1
    cmp.w #26,d1
    bhi.s .suivant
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
    addq.l #4,a3
    dbra d7,.suite
    rts
.brise
    clr.w 2(a3)
    move.w (a3),ChocX
    move.w #169,ChocY
    move.w #4,Bruit
    move.w #13,TeinteChoc
    jsr NoteChoc
    jmp EffaceFlacon

; Même principe que les fioles : immobiles dans le monde, les pièges
; précédents sont repeints après les restaurations, avant les acteurs.
DessinePieges
    lea Pieges,a3
    move.w NbPieges,d4
    subq.w #1,d4
.suite
    move.w 2(a3),d0
    beq.s .suivant
    move.w (a3),d1
    addq.w #7,d1
    cmp.w #334,d1
    bhi.s .suivant
    mulu #18,d0
    lea ObstaclesPort-18,a2
    adda.w d0,a2
    lea ObstaclesPort+180,a1
    adda.w (a2)+,a1
    move.l Dos,a0
    adda.w (a2)+,a0
    move.w (a2),d7
    move.w (a3),d0
    subq.w #8,d0
    jsr PeintObjet
.suivant
    addq.l #4,a3
    dbra d4,.suite
    rts

; Les chaînes et la roche remontent jusqu'au bord inférieur du bandeau.
; Les quatre pages n'ont pas la même abscisse lors d'un défilement.
SuspendObjet
    move.w ObstacleX,d5
    addq.w #7,d5
    cmp.w #334,d5
    bhi.s .fin
    sub.w #15,d5
    move.w d5,d0
    bpl.s .droite
    moveq #0,d0
.droite
    cmp.w #288,d0
    ble.s .borne
    move.w #288,d0
.borne
    and.w #-16,d0
    lsr.w #1,d0
    addq.w #1,d0
    lea Attaches,a2
    adda.w Page,a2
    move.w d0,(a2)
    bsr FicheObjet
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

RetireAttache
    lea Attaches,a2
    adda.w Page,a2
    move.w (a2),d0
    beq.s .fin
    clr.w (a2)
    subq.w #1,d0
    move.l Dos,a0
    adda.w d0,a0
    lea 28*160(a0),a0
    lea Horizon+28*160,a1
    adda.w d0,a1
    moveq #55,d7
    bsr.s .lignes
    lea Intact,a1
    adda.w d0,a1
    moveq #20,d7
.lignes
    movem.l (a1),d1-d4
    movem.l d1-d4,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.lignes
.fin
    rts
