; Le chenal est gradué dans le repère des vagues. Onde est l'abscisse
; en pixels sous le bateau. Un arc commence huit pixels après la crête.
; Les cinq bits de Prises sont réservés à l'or. Les obstacles ont
; leur propre repère dans le monde, en unités de Distance.
; A2/A3 restent les tables d'eau, A6 la page de dessin.
NouvelleMer
    clr.b DemiManche
    lea DebutMer,a0
    moveq #(FinMer-DebutMer)/2-1,d2
.raz
    clr.w (a0)+
    dbra d2,.raz
    move.b Phase,Onde+1
    add.b #144,Onde+1
    rts

; Les récifs, les épaves et les requins restent sous les sauts. Un tonneau
; sur le plat après la troisième réception récompense une bonne relance.
; 0 = passage libre, 1 = tonneau, 2 = récif, 3 = épave, 4 = requin.
Dangers dc.b 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0   ; 0, eau libre
        dc.b 0,0,0,0,1,0,0,1,0,0,0,0,0,0,1,0   ; 1, tonneaux
        dc.b 0,0,2,0,1,0,0,0,0,0,2,0,0,0,1,0   ; 2, premiers récifs
        dc.b 0,0,2,0,1,0,3,1,0,0,2,0,3,0,1,0   ; 3, récifs et épaves
        dc.b 0,0,4,0,0,0,0,0,0,0,4,0,0,0,0,0   ; 4, un requin de temps en temps
        dc.b 0,0,4,0,1,0,4,0,0,0,4,0,4,0,1,0   ; 5, requins et tonneaux
        dc.b 0,0,4,0,1,0,3,1,0,0,4,0,2,0,1,0   ; 6, tout à la fois
; Une leçon toutes les 2 048 unités de route, sept par plan. Dangers posés,
; puis conseil affiché pendant la première moitié (numéro dans Avis).
Lecons  dc.b 0,16, 0,17, 0,18, 1,19, 2,20, 3,0, 3,0
        dc.b 0,0, 0,21, 0,22, 0,23, 0,0, 0,22, 0,0
        dc.b 0,0, 4,24, 5,0, 6,25, 6,0, 3,0, 0,26
ArcOr   dc.b 102,86,80,86,102,84,66,59,68,92
SonsOr  dc.w 213,169,142,106,84
SonsSurf dc.w 106,95,84,71,53

; D6 = rang de la vague. A4 = octet des prises, A5 = hauteurs.
; Détruit D0, conserve D1-D7.
Visee
    lea Prises,a4
    move.w d6,d0
    and.w #63,d0
    adda.w d0,a4
    lea ArcOr(pc),a5
    and.w #3,d0
    cmp.w #2,d0
    bne.s .fin
    addq.l #5,a5
.fin
    rts

; Test à chaque pas de 20 ms, avant l'intégration. L'écart horizontal
; à l'arc est borné, deux pièces peuvent se trouver contre la même voile.
Traverse
    tst.w Scintille
    beq.s .son
    subq.w #1,Scintille
.son
    tst.w SonMer
    beq.s .avis
    subq.w #1,SonMer
.avis
    tst.w DureeMer
    beq.s .route
    subq.w #1,DureeMer
.route
    ; Effacer les prises à l'opposé dans l'anneau de 64 lames.
    ; Seuls les 48 pixels de débattement permettent de remonter la houle.
    ; Une pièce revue en reculant reste donc marquée comme prise.
    moveq #32,d0
    add.b Onde,d0
    and.w #63,d0
    lea Prises,a0
    clr.b (a0,d0.w)
    cmp.w #2,PlanMer
    beq .fin
    tst.w Etat
    beq .fin
    cmp.w #2,Etat
    beq .fin
    bsr AvanceBalises
    cmp.l #Approche*256,Distance
    bhs .fin
    move.w Onde,d5
    cmp.w #256+200-24,d5
    blo .fin
    sub.w #200-24,d5
    move.w d5,d6
    lsr.w #8,d6
    and.w #255,d5
    sub.w #24,d5
    bsr Visee
    move.w d5,d4
    moveq #0,d7
.piece
    cmp.w #24,d4
    bgt.s .autre
    cmp.w #-24,d4
    blt.s .fin
    btst d7,(a4)
    bne.s .autre
    moveq #0,d1
    move.b (a5,d7.w),d1
    sub.w #140,d1
    lsl.w #8,d1
    sub.w Hauteur,d1
    cmp.w #4*256,d1
    bgt.s .autre
    cmp.w #-38*256,d1
    blt.s .autre
    bset d7,(a4)
    addq.w #1,Pieces
    move.b (a5,d7.w),Reflet+1
    move.w #10,Scintille
    move.w d7,d0
    add.w d0,d0
    lea SonsOr(pc),a0
    move.w (a0,d0.w),Timbre
    move.w #9,SonMer
.autre
    sub.w #40,d4
    addq.w #1,d7
    cmp.w #5,d7
    blo.s .piece
.fin
    rts

; Une lame annonce le danger avant son entrée à droite. Une fois posé,
; un obstacle ne recule que de la distance parcourue par la nef. Les
; deux emplacements permettent de voir un tonneau derrière une épave.
; Même position pour le dessin et la collision, recalculée à 50 Hz.
AvanceBalises
    move.l Distance,d6
    lsr.l #8,d6
    tst.w Allure
    ble .avance
    move.b Onde+1,d0
    sub.b #50,d0
    cmp.b #7,d0
    bhi .avance
    cmp.w #Grain-384,d6
    blo.s .entre
    cmp.w #RetourCote,d6
    blo.s .avance
    cmp.w #Approche-384,d6
    bhs.s .avance
.entre
    moveq #0,d0
    move.b Onde,d0
    and.w #15,d0
    bsr Lecon
    move.b (a0),d1
    lsl.w #4,d1
    and.w #$f0,d1
    add.w d1,d0
    lea Dangers(pc),a0
    move.b (a0,d0.w),d0
    beq.s .avance
    lea Balises,a4
    cmp.w #1,d0
    beq.s .libre
    lea 10(a4),a4
.libre
    tst.w (a4)
    bne.s .avance
    move.w d0,(a4)
    move.w d6,d0
    add.w #344,d0
    cmp.w #4,(a4)
    bne.s .ancre
    ; Le requin nage vers la nef d'un pixel par pas. Il part plus loin et
    ; croise le creux sous le saut, comme un récif, à toutes les allures.
    add.w #44,d0
    move.w #13,MessageMer
    move.w #40,DureeMer
    move.w #1900,Timbre
    move.w #14,SonMer
.ancre
    move.w d0,2(a4)
    clr.w 8(a4)
.avance
    lea Balises,a4
    bsr.s Balise
    lea Balises+10,a4
Balise
    move.w (a4),d3
    beq .fin
    cmp.w #4,d3
    bne.s .fixe
    subq.w #1,2(a4)
.fixe
    move.w 2(a4),d5
    sub.w d6,d5
    cmp.w #-24,d5
    bge.s .visible
    clr.w (a4)
    rts
.visible
    move.w d5,4(a4)
    ; Récifs et épaves sont ancrés au fond, le flot passe devant eux.
    ; Seul le tonneau suit le niveau local de la mer.
    moveq #124,d1
    cmp.w #2,d3
    beq.s .place
    moveq #110,d1
    cmp.w #3,d3
    beq.s .place
    move.w d5,d0
    bpl.s .droite
    moveq #0,d0
.droite
    cmp.w #319,d0
    ble.s .eau
    move.w #319,d0
.eau
    add.w d0,d0
    bsr Niveau
    add.w #128,d1
    asr.w #8,d1
    add.w #123,d1
.place
    move.w d1,6(a4)
    tst.w 8(a4)
    bne .fin
    sub.w #144,d5
    cmp.w #-24,d5
    blt .passe
    cmp.w #24,d5
    bgt .fin
    sub.w #138,d1
    lsl.w #8,d1
    ; Deux pixels de marge au sommet. Si la lame couvre la pointe
    ; du rocher, la quille peut passer sans choc.
    move.w d1,d4
    move.w d5,d0
    add.w #144,d0
    add.w d0,d0
    bsr Niveau
    cmp.w d4,d0
    blt .fin
    move.w Hauteur,d2
    cmp.w #10,d5
    ble.s .milieu
    move.w Proue,d2
.milieu
    cmp.w #-10,d5
    bge.s .compare
    move.w Poupe,d2
.compare
    add.w #3*256,d2
    cmp.w d4,d2
    blt .fin
    st 8(a4)
    move.w #20,Gerbe
    move.w #390,Choc
    move.w #32,DureeMer
    move.w #14,SonMer
    cmp.w #1,d3
    bne.s .brisant
    clr.w (a4)
    addq.w #1,Bris
    cmp.w #Planage,Allure
    blt.s .lent
    ; Le tonneau sert de relance au ras de la lame.
    addq.w #3,Pieces
    move.w #1408,Allure
    move.w #52,Survent
    move.w #4,MessageMer
    move.w #71,Timbre
    rts
.lent
    move.w #6,d3
.brisant
    cmp.w #4,d3
    bne.s .cogne
    ; Une morsure coûte cinq pièces, sans descendre sous zéro.
    subq.w #5,Pieces
    bcc.s .mordu
    clr.w Pieces
.mordu
    moveq #14,d3
.cogne
    move.w d3,MessageMer
    addq.w #1,Heurts
    clr.w Serie
    clr.w Chaine
    clr.w RafaleSurf
    clr.w Survent
    move.w #1500,Timbre
    move.w Allure,d0
    asr.w #1,d0
    cmp.w #6,d3
    bne.s .freine
    asr.w #1,d0
.freine
    sub.w d0,Allure
    ; La résistance sur la proue fait basculer le bateau vers l'avant.
    sub.w #96,Proue+2
    add.w #96,Poupe+2
    rts
.passe
    ; Un requin passé sous la quille sans la toucher vaut trois pièces.
    cmp.w #4,d3
    bne.s .fin
    st 8(a4)
    addq.w #1,Esquives
    addq.w #3,Pieces
    move.w #15,MessageMer
    move.w #40,DureeMer
    move.w #71,Timbre
    move.w #14,SonMer
.fin
    rts

; A0 = leçon en cours : dangers.b, conseil.b. Détruit D1.
Lecon
    move.l Distance,d1
    swap d1
    lsr.w #3,d1
    add.w d1,d1
    lea Lecons(pc),a0
    adda.w d1,a0
    rts

; D1-D2 portent encore la vitesse et le défaut d'assiette.
ReceptionNette
    cmp.l #Approche*256,Distance
    bhs .fin
    addq.w #1,Parfaits
    move.w #42,Survent
    cmp.w #36,DureeMer
    bne.s .parfait
    cmp.w #28,MessageMer
    bhs.s .son
.parfait
    move.w #1,MessageMer
    move.w #34,DureeMer
.son
    move.w #95,Timbre
    move.w #14,SonMer
    ; Une crête franchie en vol et un contact sur le dos de la suivante.
    ; L'abscisse déroulée distingue une vague sautée d'un simple rebond.
    move.w DepartVol,d3
    sub.b #160,d3
    cmp.b #52,d3
    bhi .prime
    move.w DepartVol,d3
    clr.b d3
    neg.w d3
    add.w Onde,d3
    ; Chaque paire possède sa propre distance jusqu'au prochain sommet.
    moveq #0,d4
    move.b DepartVol,d4
    addq.w #1,d4
    and.w #7,d4
    add.w d4,d4
    lea Caps,a0
    sub.w (a0,d4.w),d3
    sub.w #256+192+16,d3
    cmp.w #80,d3
    bhi .prime
    move.w EauAvant,d3
    sub.w EauArriere,d3
    cmp.w #2*256,d3
    blt .prime
    ; Un tremplin sur deux. Une paire manquée ou un choc casse
    ; la série. Au changement de plan le premier appel porte le n° 0.
    addq.w #1,Surfs
    moveq #0,d3
    move.b DepartVol,d3
    cmp.w ProchainSurf,d3
    beq.s .suivi
    clr.w Serie
    clr.w Chaine
.suivi
    addq.w #1,Chaine
    move.w Chaine,d4
    cmp.w #10,d4
    bne.s .record
    move.w #24,RafaleSurf
.record
    cmp.w RecordRoute,d4
    bls.s .session
    move.w d4,RecordRoute
.session
    cmp.w RecordSurf,d4
    bls.s .suite
    move.w d4,RecordSurf
.suite
    addq.w #2,d3
    move.w d3,ProchainSurf
    cmp.w #5,Serie
    bhs.s .bonus
    addq.w #1,Serie
.bonus
    move.w Serie,d3
    addq.w #1,Pieces
    add.w d3,Pieces
    move.w #7,MessageMer
    add.w d3,d3
    lea SonsSurf(pc),a0
    move.w -2(a0,d3.w),Timbre
.prime
    ; Une réception pilotée prolonge la poussée. Au neutre on
    ; garde les pièces, mais la relance est courte.
    cmp.w #-10,Assiette
    ble.s .barre
    move.w #8,Survent
    add.w #80,Allure
    bra.s .limite
.barre
    add.w #240,Allure
.limite
    cmp.w #1408,Allure
    bls.s .fin
    move.w #1408,Allure
.fin
    rts

; Les deux arcs qui peuvent traverser la fenêtre de 320 pixels. La mer
; masque ensuite la base de l'épave et du récif comme celle de la coque.
DessineChenal
    tst.w Etat
    beq.s .fin
    cmp.l #Approche*256,Distance
    bhs.s .fin
    move.w Onde,d6
    lsr.w #8,d6
    bne.s .debut
.fin
    rts
.debut
    subq.w #1,d6
    beq .suivant
.arc
    move.w d6,d5
    lsl.w #8,d5
    add.w #344,d5
    sub.w Onde,d5
    bsr Visee
    moveq #0,d4
.piece
    ; Les pièces manquées quittent la piste quand la voile les recouvre.
    cmp.w #99,d5
    blt.s .autre
    move.w d5,d0
    add.w DecalageVue,d0
    cmp.w #328,d0
    bgt.s .suivant
    btst d4,(a4)
    bne.s .autre
    move.w Temps,d2
    lsr.w #2,d2
    add.w d4,d2
    and.w #3,d2
    lsl.w #6,d2
    moveq #0,d1
    move.b (a5,d4.w),d1
    subq.w #5,d1
    bsr MotifMer
.autre
    add.w #40,d5
    addq.w #1,d4
    cmp.w #5,d4
    blo.s .piece
.suivant
    addq.w #1,d6
    tst.b d6                 ; après la lame 255, ne jamais boucler
    beq.s .balises
    cmp.b Onde,d6
    bls .arc
.balises
    ; Le nombre de pièces dans le champ ne déplace jamais une balise.
    lea Balises,a4
    move.l a2,-(sp)
    bsr DessineBalise
    lea Balises+10,a4
    bsr DessineBalise
    move.l (sp)+,a2
    rts

; Deux colonnes pour un tonneau, trois pour un récif, quatre
; pour l'épave. Le requin montre son aileron, puis bondit gueule ouverte
; près de la nef. La table de chaque type compte huit phases de deux pixels.
DebutsBalises dc.w 0,2*8*2,(2+3)*8*2,(2+3+4)*8*2,(2+3+4+3)*8*2
GroupesBalises dc.b 1,2,3,2,3,0
DessineBalise
    move.w (a4),d3
    beq .fin
    move.w 6(a4),d6
    move.w 4(a4),d4
    cmp.w #4,d3
    bne.s .pose
    cmp.w #236,d4
    bgt.s .pose
    moveq #5,d3
    subq.w #6,d6
.pose
    add.w DecalageVue,d4
    mulu #160,d6
    move.w d3,d2
    lea GroupesBalises-1(pc),a0
    moveq #0,d7
    move.b (a0,d3.w),d7
    move.w d7,d3
    lsl.w #3,d3
    sub.w d3,d4
    move.w d4,d0
    and.w #14,d0
    asr.w #4,d4
    lsl.w #3,d4
    move.w d7,d1
    addq.w #1,d1
    mulu d1,d0
    move.w d2,d1
    add.w d1,d1
    lea DebutsBalises-2(pc),a0
    add.w (a0,d1.w),d0
    lea Piliers,a3
    lea (a3,d0.w),a5
    lea Roches+32768,a0
.colonne
    move.w (a5)+,d0
    cmp.w #160,d4
    bhs.s .suite
    lea (a3,d0.w),a1
    move.w (a1)+,d1
    move.w (a1)+,d3
    beq.s .suite
    subq.w #1,d3
    add.w d6,d1
    add.w d4,d1
    ; Restaurer les lignes de ciel touchées par le mât ou le tonneau.
    cmp.w #112*160,d1
    bhs.s .place
    move.l Traces,a2
    bset #15,d1
    move.w d1,(a2)+
    cmp.w #$8000+100*160,d1
    bhs.s .note
    move.w d1,d0
    add.w #12*160,d0
    move.w d0,(a2)+
.note
    move.l a2,Traces
    bclr #15,d1
.place
    lea (a6,d1.w),a2
.ligne
    move.w (a1)+,d0
    lea (a0,d0.w),a4
    move.w (a4)+,d0
    swap d0
    move.w -2(a4),d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a4)+,d1
    move.l d1,(a2)+
    endr
    lea 152(a2),a2
    dbra d3,.ligne
.suite
    addq.w #8,d4
    dbra d7,.colonne
.fin
    rts

; D0 = centre en X, D1 = bord haut, D2 = première colonne de la pièce.
; Les colonnes hors écran sont ignorées, y compris au défilement lent.
; Préserve D4-D7/A2-A6.
MotifMer
    movem.l d4-d5/a3-a5,-(sp)
    moveq #1,d4
    subq.w #8,d0
    move.w d0,d5
    and.w #15,d0
    lsl.w #2,d0
    add.w d0,d2
    lea ObjetsMer,a3
    lea (a3,d2.w),a4
    asr.w #4,d5
    lsl.w #3,d5
    mulu #160,d1
    lea (a6,d1.w),a5
.colonne
    cmp.w #160,d5
    bhs.s .hors
    lea (a5,d5.w),a0
    move.w d5,d0
    sub.w #32,d0
    sub.w BlocNef,d0
    cmp.w #80,d0
    blo.s .dessine
    move.l a0,d0
    sub.l a6,d0
    cmp.w #112*160,d0
    bhs.s .dessine
    bset #15,d0
    move.l Traces,a1
    move.w d0,(a1)+
    move.l a1,Traces
.dessine
    move.l a3,a1
    adda.w (a4),a1
    bsr Calque
.hors
    addq.l #2,a4
    addq.w #8,d5
    dbra d4,.colonne
    movem.l (sp)+,d4-d5/a3-a5
    rts

; Lumière unique en deux paliers, suivie d'un roulement de tonnerre.
; L'écart entre deux impacts est imposé en pixels du trajet, pas en VBL.
CielBlanc dc.w $223,$234,$345,$456,$567,$667,$777,$777
          dc.w $235,$346,$457,$567,$677,$523,$743,$765
CielBleu  dc.w $112,$123,$234,$345,$456,$567,$677,$777
          dc.w $114,$225,$346,$457,$577,$412,$732,$753
Eclairs   dc.w Grain,Grain+1792,Grain+3584,Grain+5376,Grain+9472,Grain+10816,Grain+12032,Accalmie,65535
Orage
    tst.b Sec
    bne .eteint
    tst.w Etat
    beq .eteint
    cmp.w #2,Etat
    beq .eteint
    move.l Distance,d0
    lsr.l #8,d0
    move.w Orages,d1
    add.w d1,d1
    lea Eclairs(pc),a0
    cmp.w (a0,d1.w),d0
    blo.s .suite
    ; La première image de foudre attend la réception au phare. Les
    ; éclairs de pleine mer peuvent toujours passer derrière la voile.
    tst.w d1
    bne.s .impact
    tst.w Vol
    bne.s .suite
.impact
    addq.w #1,Orages
    cmp.w #48,Pluie
    blo.s .suite
    move.w #10,Eclair
    move.w #29,Tonnerre
.suite
    tst.w Tonnerre
    beq.s .lumiere
    subq.w #1,Tonnerre
.lumiere
    tst.w Eclair
    beq.s .fin
    subq.w #1,Eclair
    cmp.w #7,Eclair
    blo.s .fin
    move.w Orages,d1
    and.w #1,d1
    add.w d1,d1
    lea Foudre,a0
    move.w (a0,d1.w),d1
    move.l Traces,a1
    move.w d1,-2(a1)
    adda.w d1,a0
.trait
    move.w (a0)+,d0
    bmi.s .fin
    lea (a6,d0.w),a1
    move.w (a0)+,d1
    or.w d1,(a1)+
    or.w d1,(a1)+
    or.w d1,(a1)+
    not.w d1
    and.w d1,(a1)
    bra.s .trait
.eteint
    clr.w Eclair
    clr.w Tonnerre
.fin
    rts

; À la rame, conseiller sans armer de saut. D0 = numéro dans Avis
; ou zéro. D1-D3 libres. Les deux abscisses sont celles du solveur,
; avant le décalage d'écran. Même critère en marche arrière.
MomentSaut
    moveq #0,d0
    cmp.w #1,Etat
    bne .fin
    tst.w SurfAuto
    bne .fin
    cmp.w #8,Vol
    bhi .fin
    tst.w Crete
    bne .fin
    move.w Allure,d1
    cmp.w #2,PlanMer
    beq .rampe
    move.w Balises+10,d2
    beq.s .or
    tst.w Balises+18
    bne .fin
    cmp.w #4,d2
    bne.s .fixe
    add.w #256,d1           ; le requin nage d'un pixel par pas
.fixe
    move.w Balises+14,d2
    sub.w #144,d2
    tst.w d1
    bpl.s .avance
    neg.w d1
    neg.w d2
.avance
    ; Charger 56 pas avant le centre et lâcher à partir de 36 pas.
    ; Garder douze pas avant la zone de contact de 24 pixels.
    cmp.w #2*256,d1
    blt .fin
    lsr.w #3,d1             ; 32 fois la vitesse relative
    move.w d1,d3
    lsr.w #3,d3             ; quatre fois
    add.w d3,d1             ; 36 fois
    cmp.w d1,d2
    ble.s .lache
    mulu #5,d3
    add.w d3,d1             ; 56 fois
    cmp.w d1,d2
    bgt.s .fin
    bra.s .tient
.lache
    mulu #3,d3              ; douze fois
    add.w #24,d3
    cmp.w d3,d2
    blt.s .fin
    bra.s .pret
.or
    ; Montrer l'arc haut de chaque groupe de quatre lames
    ; pendant les trois leçons du phare, à bonne allure.
    cmp.l #3*2048*256,Distance
    bhs.s .rampe
    cmp.w #3*256,d1
    blt.s .fin
    move.w Onde,d2
    and.w #1023,d2
    sub.w #452,d2
    cmp.w #220,d2
    bhi.s .rampe
    cmp.w #568-452,d2       ; première pièce au bord droit de l'écran
    blo.s .tient
.pret
    cmp.w #4,ChargeNef
    blo.s .tient
    moveq #32,d0
    rts
.rampe
    ; Au-dessus de la barre de charge, un repère de lâcher anticipe
    ; le sommet blanc. Le joueur reste libre de garder sa charge.
    cmp.w #12,ChargeNef
    blo.s .fin
    cmp.w #640,d1
    blt.s .fin
    move.w Onde,d2
    and.w #511,d2
    sub.w #88,d2
    cmp.w #100,d2
    bhi.s .fin
    moveq #35,d0
    rts
.tient
    moveq #31,d0
.fin
    rts

; Couvrir le souffle de la mer sur C, sans couper les pièces sur A ni
; les chocs sur B. La palette du bandeau suit celle de la scène.
SignauxMer
    tst.w Etat
    beq .fin
    adda.w BlocNef,a6
    bsr Eclats
    bsr GuideVol
    jsr FileOr
    suba.w BlocNef,a6
    lea $ffff8800.w,a0
    move.w Tonnerre,d0
    beq.s .piece
    cmp.w #21,d0
    bhi.s .piece
    lsr.w #1,d0
    addq.w #5,d0
    move.b #6,(a0)
    move.b #31,2(a0)
    move.b #10,(a0)
    move.b d0,2(a0)
.piece
    move.w SonMer,d0
    beq.s .avis
    st BruitA
    move.w Timbre,d1
    clr.b (a0)
    move.b d1,2(a0)
    lsr.w #8,d1
    move.b #1,(a0)
    move.b d1,2(a0)
    lsr.w #1,d0
    addq.w #7,d0
    move.b #8,(a0)
    move.b d0,2(a0)
.avis
    cmp.w #2,Etat
    beq .fin
    clr.w AlerteSaut
    moveq #12,d0
    tst.w Plongee
    bne .mot
    bsr MomentSaut
    move.w d0,AlerteSaut
    bne .mot
    tst.w Vol
    bne.s .message
    cmp.w #ChargeMax,ChargeNef
    bne.s .message
    moveq #33,d0
    bra .mot
.message
    move.w MessageMer,d0
    tst.w RafaleSurf
    beq.s .bonus
    cmp.w #7,d0
    bne.s .bonus
    moveq #30,d0
    bra .mot
.bonus
    cmp.w #7,d0
    bne.s .duree
    add.w Serie,d0
    subq.w #1,d0
.duree
    tst.w DureeMer
    bne .mot
    ; En vol laisser le champ libre. Les indications de marche
    ; concernent seulement le départ et le freinage en direct.
    tst.w Vol
    bne .fin
    ; Le conseil de la leçon pendant sa première moitié. Plus on va
    ; lentement, plus il reste affiché.
    bsr Lecon
    ; Pendant les trois premières leçons, dire quand appeler le saut.
    cmp.l #3*2048*256,Distance
    bhs.s .conseil
    tst.b SousVoile
    beq.s .conseil
    tst.w Appel
    bne.s .conseil
    tst.w Vol
    bne.s .conseil
    move.w Onde,d1
    and.w #511,d1
    sub.w #60,d1
    cmp.w #132,d1
    bhi.s .conseil
    moveq #27,d0
    bra .mot
.conseil
    btst #2,Distance+1
    bne.s .vague
    moveq #0,d0
    move.b 1(a0),d0
    beq.s .vague
    cmp.w #16,d0
    bne.s .frein
    tst.l Distance
    bne.s .vague
    bra.s .mot
.frein
    cmp.w #18,d0
    bne.s .appel
    tst.w SurfAuto
    bne.s .vague
    tst.w Allure
    ble.s .vague
    bra.s .mot
.appel
    cmp.w #17,d0
    bne.s .mot
    tst.w SurfAuto
    bne.s .mot
    moveq #31,d0
    bra.s .mot
.vague
    move.w Onde,d0
    and.w #1023,d0
    cmp.w #2,PlanMer
    bne.s .chenal
    and.w #511,d0
    sub.w #340,d0
    bra.s .annonce
.chenal
    sub.w #512,d0
.annonce
    cmp.w #152,d0
    bhi.s .fin
    moveq #5,d0
.mot
    subq.w #1,d0
    mulu #56,d0
    lea Avis,a1
    adda.w d0,a1
    lea 20*160+64(a6),a0
    cmp.w #2,PlanMer
    bne.s .centre
    lea 20*160+8(a6),a0
.centre
    moveq #6,d7
.ligne
    rept 4
    move.w (a1)+,d0
    clr.w (a0)+
    move.w d0,(a0)+
    move.w d0,(a0)+
    clr.w (a0)+
    endr
    lea 128(a0),a0
    dbra d7,.ligne
.fin
    rts

; Double chevron à l'avant de la coque. A6 = page invisible, D0-D3,
; D7 et A0-A1 libres. Le plan rapproché efface déjà les colonnes
; 64 à 207, la vue large renouvelle toute la hauteur du ciel.
GuideVol
    clr.w Conseil
    cmp.w #1,Etat
    bne .fin
    tst.w Voilure
    beq .fin
    cmp.w #Planage,Allure
    blt .fin
    move.w Vol,d0
    move.w Hauteur,d2
    asr.w #8,d2
    lea ChevronAvant(pc),a1
    cmp.w #2,PlanMer
    beq.s .large
    ; Près du phare, laisser la place au décor après deux surfs.
    cmp.w #2,Serie
    bhs .fin
    sub.w #12,d0
    cmp.w #20,d0
    bhi .fin
    add.w #130,d2
    moveq #96,d3
    bra.s .avant
.large
    sub.w #32,d0
    cmp.w #44,d0
    bhi .fin
    add.w #112,d2
    moveq #80,d3
    ; Seule la paire courte appelle un piqué à l'approche du sommet.
    ; Si la voile est déjà rabattue, reprendre le conseil d'assiette.
    cmp.w #24,d0
    bhi.s .avant
    btst #1,BarreVol+1
    bne.s .avant
    moveq #0,d1
    move.b DepartVol,d1
    addq.w #1,d1
    and.w #7,d1
    add.w d1,d1
    lea Caps,a0
    tst.w (a0,d1.w)
    bpl.s .avant
    lea ChevronBas(pc),a1
    move.w #2,Conseil
    bra.s .dessine
.avant
    tst.w Plongee
    bne.s .fin
    btst #3,BarreVol+1
    bne.s .fin
    move.w #8,Conseil
.dessine
    mulu #160,d2
    add.w d3,d2
    lea (a6,d2.w),a0
    moveq #13,d7
.ligne
    move.w (a1)+,d0
    move.w (a1)+,d1
    or.w d0,(a0)
    eor.w d1,(a0)
    not.w d0
    and.w d0,2(a0)
    and.w d0,4(a0)
    and.w d0,6(a0)
    or.w d1,2(a0)
    or.w d1,4(a0)
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts
; Pour chaque ligne, le contour sur l'encre 1 et l'intérieur en or.
ChevronAvant
    dc.w $7df0,$0000,$7ff8,$38e0,$7ffc,$1c70
    dc.w $3ffe,$0e38,$1fff,$071c,$0fff,$038e
    dc.w $1fff,$071c,$3ffe,$0e38,$7ffc,$1c70
    dc.w $7ff8,$38e0,$7df0,$0000,$0000,$0000
    dc.w $0000,$0000,$0000,$0000
ChevronBas
    dc.w $3838,$0000,$3c78,$1010,$3ef8,$1830
    dc.w $3ff8,$1c70,$3ff8,$0ee0,$1ff0,$07c0
    dc.w $3ff8,$0380,$3ff8,$1110,$3ff8,$1830
    dc.w $3ff8,$1c70,$3ff8,$0ee0,$1ff0,$07c0
    dc.w $0fe0,$0380,$07c0,$0100

; Une étoile monte à la prise d'une pièce. Les trois filets de vent
; derrière la poupe restent visibles pendant toute la relance.
LumiereOr macro
    and.w d1,\1(a0)
    or.w d0,\1+2(a0)
    or.w d0,\1+4(a0)
    and.w d1,\1+6(a0)
    endm
Eclats
    move.w Scintille,d0
    beq.s .vent
    move.w Reflet,d1
    add.w d0,d1
    sub.w #10,d1
    mulu #160,d1
    lea 80-4*160(a6),a0
    adda.w d1,a0
    lea Etoile(pc),a1
    moveq #8,d7
.point
    move.w (a1)+,d0
    move.w d0,d1
    not.w d1
    LumiereOr 0
    lea 160(a0),a0
    dbra d7,.point
.vent
    move.w Survent,d0
    or.w Plongee,d0
    beq.s .fin
    move.w Hauteur,d0
    asr.w #8,d0
    cmp.w #2,PlanMer
    bne.s .souffle
    subq.w #8,d0
.souffle
    add.w #121,d0
    mulu #160,d0
    lea 32(a6,d0.w),a0
    cmp.w #2,PlanMer
    bne.s .filets
    lea 16(a0),a0
.filets
    move.w Temps,d2
    and.w #7,d2
    move.w #$01fe,d0
    lsl.w d2,d0
    move.w d0,d1
    not.w d1
    LumiereOr 0
    LumiereOr 11*160+8
    ror.w #6,d0
    ror.w #6,d1
    LumiereOr 6*160
.fin
    rts
Etoile dc.w $0100,$0100,$2548,$0f80,$7ffc,$0f80,$2548,$0100,$0100
