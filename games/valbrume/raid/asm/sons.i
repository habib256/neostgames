; Après les onze registres de Ballade, emprunter le chant (C).
; La VBL suivante rétablit automatiquement la musique. La percussion B
; garde la priorité sur la période du générateur de bruit commun.
JoueBruit
    move.w Bruit,d0
    beq.s .lecture
    clr.w Bruit
    ifd CONTINENT
    cmp.w #37,d0
    else
    cmp.w #21,d0
    endc
    bhi.s .lecture
    lea PrioriteSon(pc),a2
    move.w SonActif,d1
    move.b (a2,d0.w),d2
    cmp.b (a2,d1.w),d2
    blo.s .lecture
    move.w d0,SonActif
    add.w d0,d0
    lea IndexSon(pc),a2
    move.w -2(a2,d0.w),SonPas
.lecture
    tst.w SonActif
    beq .fin
    lea IndexSon(pc),a2
    adda.w SonPas,a2
    move.w (a2)+,d1
    bmi .termine
    move.b (a2)+,d2
    addq.w #4,SonPas
    move.b -4(a0),d0
    or.b Ports,d0
    and.b #$db,d0
    tst.w d1
    beq.s .souffle
    move.b #4,(a1)
    move.b d1,2(a1)
    move.b #5,(a1)
    lsr.w #8,d1
    move.b d1,2(a1)
    bra.s .bruit
.souffle
    or.b #4,d0
.bruit
    tst.b d2
    beq.s .pur
    move.b d0,d3
    and.b #$18,d3
    cmp.b #$18,d3
    bne.s .mix
    move.b #6,(a1)
    move.b d2,2(a1)
    bra.s .mix
.pur
    or.b #$20,d0
.mix
    move.b #7,(a1)
    move.b d0,2(a1)
    move.b #10,(a1)
    move.b (a2),d0
    ifd CONTINENT
    cmp.w #26,SonActif
    bne.s .volume
    moveq #0,d1
    move.w AppelEira,d1
    subq.w #1,d1
    divu #3,d1
    add.w d1,d1
    ; La soustraction sur un volume déjà faible ne doit pas
    ; réactiver le bit d’enveloppe du YM pendant les silences.
    sub.b d1,d0
    bcc.s .volume
    moveq #0,d0
.volume
    endc
    move.b d0,2(a1)
    rts
.termine
    clr.w SonActif
.fin
    rts

PrioriteSon
    dc.b 0,1,1,3,4,2,4,5,6,4,7,7,5,7,2,3,4,7,1,7,3,7
    ifd CONTINENT
    dc.b 6,2,7,7,7,7,5,5,5,6,6,6,6,4,7,7
    endc
    even
IndexSon
    dc.w SonBond-IndexSon,SonVent-IndexSon,SonAcier-IndexSon
    dc.w SonForge-IndexSon,SonOrbe-IndexSon,SonAie-IndexSon
    dc.w SonPlouf-IndexSon,SonTrone-IndexSon,SonSeisme-IndexSon
    dc.w SonTriomphe-IndexSon,SonRevers-IndexSon,SonSerie-IndexSon,SonDepart-IndexSon,SonPlein-IndexSon

    dc.w SonMeche-IndexSon,SonRicochet-IndexSon,SonCreuset-IndexSon,SonLame-IndexSon
    dc.w SonEira-IndexSon,SonCorde-IndexSon
    dc.w SonTonnerre-IndexSon
    ifd CONTINENT
    dc.w SonPanique-IndexSon,SonPique-IndexSon
    dc.w SonMaximum-IndexSon,SonBeffroi-IndexSon,SonSignal-IndexSon,SonEnclume-IndexSon
    dc.w SonRune1-IndexSon,SonRune2-IndexSon,SonRune3-IndexSon
    dc.w SonRangC-IndexSon,SonRangB-IndexSon,SonRangA-IndexSon,SonRangS-IndexSon
    dc.w SonSol-IndexSon,SonRetour-IndexSon
    dc.w SonCoffre-IndexSon
    endc

; Une ligne par top. Période tonale (zéro pour bruit seul),
; période de bruit (zéro pour ton pur), volume et durée en trames.
NoteRaid macro
    rept \4
    dc.w \1
    dc.b \2,\3
    endr
    endm

    ifd CONTINENT
; Coffre ouvert : quatre notes qui montent, la dernière tenue.
SonCoffre
    NoteRaid 159,0,13,2
    NoteRaid 119,0,13,2
    NoteRaid 95,0,13,2
    NoteRaid 79,0,14,5
    NoteRaid 79,0,10,3
    NoteRaid 79,0,6,3
    dc.w -1
; Un degré de plus à chaque rang. La basse et le bruit restent à la musique.
SonRangS
    NoteRaid 239,0,12,4
SonRangA
    NoteRaid 190,0,12,4
SonRangB
    NoteRaid 159,0,12,4
SonRangC
    NoteRaid 119,0,13,4
    NoteRaid 119,0,10,3
    NoteRaid 119,0,7,3
    dc.w -1
; Même accord sur les trois prises, avec une résolution à l’octave.
SonRune1
    NoteRaid 239,0,13,3
    NoteRaid 179,0,11,4
    NoteRaid 179,0,7,3
    dc.w -1
SonRune2
    NoteRaid 190,0,13,3
    NoteRaid 142,0,11,4
    NoteRaid 142,0,7,3
    dc.w -1
SonRune3
    NoteRaid 159,0,13,3
    NoteRaid 119,0,14,3
    NoteRaid 80,0,12,4
    NoteRaid 80,0,8,4
    dc.w -1
; Un balayage ascendant se résout en octave au seuil de puissance.
SonMaximum
    NoteRaid 284,0,13,2
    NoteRaid 213,0,13,2
    NoteRaid 142,0,14,2
    NoteRaid 106,0,14,2
    NoteRaid 71,0,15,3
    NoteRaid 71,0,11,3
    NoteRaid 71,0,7,3
    dc.w -1
; Attaque sèche, chute de la fondamentale et retour du métal.
SonEnclume
    NoteRaid 0,3,15,1
    NoteRaid 88,6,15,1
    NoteRaid 542,18,15,1
    NoteRaid 916,25,15,2
    NoteRaid 1320,30,14,2
    NoteRaid 1780,0,13,3
    NoteRaid 1840,0,11,2
    NoteRaid 142,0,8,2
    NoteRaid 144,0,6,3
    dc.w -1
SonSignal
    NoteRaid 106,2,15,1
    NoteRaid 213,0,14,3
    NoteRaid 213,0,12,3
    NoteRaid 213,0,10,3
    NoteRaid 213,0,8,4
    NoteRaid 213,0,6,3
    NoteRaid 214,0,4,3
    NoteRaid 214,0,2,3
    dc.w -1
SonBeffroi
    NoteRaid 142,2,15,1
    NoteRaid 426,0,15,4
    NoteRaid 213,0,13,2
    NoteRaid 426,0,12,5
    NoteRaid 427,0,10,5
    NoteRaid 426,0,8,6
    NoteRaid 427,0,6,6
    NoteRaid 426,0,4,8
    dc.w -1

; Le fer siffle en descendant. L'impact garde la priorité.
SonPique
    NoteRaid 108,3,14,2
    NoteRaid 162,6,14,2
    NoteRaid 258,10,13,2
    NoteRaid 420,16,11,2
    NoteRaid 670,22,8,2
    dc.w -1
; Deux hoquets aigus, le second part en glissade.
SonPanique
    NoteRaid 178,3,12,2
    NoteRaid 123,0,13,2
    NoteRaid 82,0,11,2
    NoteRaid 0,0,0,2
    NoteRaid 132,2,13,2
    NoteRaid 89,0,14,2
    NoteRaid 76,0,12,2
    NoteRaid 105,0,11,2
    NoteRaid 168,0,9,2
    NoteRaid 237,0,7,2
    dc.w -1
    endc
SonTonnerre
    NoteRaid 89,2,15,1
    NoteRaid 193,6,15,2
    NoteRaid 680,11,15,2
    NoteRaid 1130,16,14,2
    NoteRaid 1560,22,12,3
    NoteRaid 0,30,11,3
    NoteRaid 1300,21,13,2
    NoteRaid 1750,25,11,3
    NoteRaid 1970,29,9,4
    NoteRaid 0,30,7,4
    NoteRaid 0,31,5,5
    dc.w -1
; Claquement de la corde puis sifflement de l'empennage.
SonCorde
    NoteRaid 182,3,13,1
    NoteRaid 253,0,11,1
    NoteRaid 258,0,9,1
    NoteRaid 88,2,9,1
    NoteRaid 67,1,8,1
    NoteRaid 58,1,7,1
    NoteRaid 52,1,5,1
    dc.w -1
SonBond
    NoteRaid 550,6,11,1
    NoteRaid 440,0,12,1
    NoteRaid 342,0,11,1
    NoteRaid 260,0,11,1
    NoteRaid 213,0,10,1
    NoteRaid 176,0,9,1
    NoteRaid 155,0,8,1
    NoteRaid 142,0,6,1
    dc.w -1
; Sifflement court de la lame, sans la traîne grave de la masse.
SonLame
    NoteRaid 0,7,7,1
    NoteRaid 0,4,10,1
    NoteRaid 92,2,11,1
    NoteRaid 68,1,8,1
    NoteRaid 55,0,5,1
    dc.w -1
SonVent
    NoteRaid 0,16,8,1
    NoteRaid 0,10,10,1
    NoteRaid 0,5,12,1
    NoteRaid 0,3,11,1
    NoteRaid 0,6,9,1
    NoteRaid 0,9,6,1
    dc.w -1
SonAcier
    NoteRaid 0,2,15,1
    NoteRaid 73,4,14,1
    NoteRaid 712,18,14,1
    NoteRaid 1210,24,13,1
    NoteRaid 1800,0,12,1
    NoteRaid 106,0,9,1
    NoteRaid 107,0,7,1
    dc.w -1
SonForge
    NoteRaid 0,1,15,1
    NoteRaid 69,3,15,1
    NoteRaid 480,11,15,1
    NoteRaid 860,21,15,1
    NoteRaid 1320,27,15,1
    NoteRaid 1790,30,14,2
    NoteRaid 2120,0,13,2
    NoteRaid 2260,0,12,1
    NoteRaid 106,0,10,1
    NoteRaid 142,0,9,1
    NoteRaid 106,0,8,1
    NoteRaid 142,0,6,1
    dc.w -1
SonOrbe
    NoteRaid 380,0,12,1
    NoteRaid 156,0,13,1
    NoteRaid 89,0,12,1
    NoteRaid 108,3,14,1
    NoteRaid 135,4,14,1
    NoteRaid 168,6,13,1
    NoteRaid 213,8,13,1
    NoteRaid 267,10,12,1
    NoteRaid 330,12,11,1
    NoteRaid 412,14,10,1
    NoteRaid 515,16,9,1
    NoteRaid 640,22,8,1
    dc.w -1
SonAie
    NoteRaid 0,7,14,1
    NoteRaid 509,11,14,1
    NoteRaid 425,0,13,2
    NoteRaid 469,0,13,1
    NoteRaid 590,0,12,1
    NoteRaid 670,0,11,1
    NoteRaid 793,21,10,1
    NoteRaid 946,24,8,1
    dc.w -1
SonPlouf
    NoteRaid 0,2,15,1
    NoteRaid 550,12,15,1
    NoteRaid 290,0,12,1
    NoteRaid 195,0,12,1
    NoteRaid 147,0,12,1
    NoteRaid 116,0,11,1
    NoteRaid 103,0,10,3
    NoteRaid 110,0,10,3
    NoteRaid 122,0,11,2
    NoteRaid 142,0,11,2
    NoteRaid 165,0,11,2
    NoteRaid 196,0,11,2
    NoteRaid 234,0,11,2
    NoteRaid 282,0,11,2
    NoteRaid 345,0,11,2
    NoteRaid 426,0,11,2
    NoteRaid 545,0,10,2
    NoteRaid 695,0,10,2
    NoteRaid 864,0,9,2
    NoteRaid 1100,0,8,2
    NoteRaid 1480,0,7,2
    NoteRaid 1990,0,6,2
    NoteRaid 0,24,11,1
    NoteRaid 0,12,10,1
    NoteRaid 0,6,8,1
    NoteRaid 0,3,6,1
    dc.w -1
SonTrone
    NoteRaid 852,18,15,2
    NoteRaid 852,0,13,4
    NoteRaid 568,0,13,3
    NoteRaid 852,0,13,3
    NoteRaid 804,7,14,2
    NoteRaid 804,0,13,4
    NoteRaid 852,0,14,4
    NoteRaid 1703,30,14,3
    NoteRaid 1703,0,12,4
    NoteRaid 1703,0,9,3
    dc.w -1
SonSeisme
    NoteRaid 0,2,15,1
    NoteRaid 645,17,15,1
    NoteRaid 914,23,15,2
    NoteRaid 1410,26,15,2
    NoteRaid 1790,30,15,2
    NoteRaid 2040,31,14,2
    NoteRaid 1710,26,14,2
    NoteRaid 1890,31,13,2
    NoteRaid 2130,29,12,2
    NoteRaid 2570,31,11,2
    NoteRaid 0,31,9,2
    NoteRaid 0,30,7,2
    dc.w -1
SonTriomphe
    NoteRaid 426,0,13,4
    NoteRaid 338,0,12,4
    NoteRaid 284,0,12,4
    NoteRaid 213,0,13,6
    NoteRaid 213,0,6,2
    NoteRaid 284,0,12,3
    NoteRaid 213,0,13,4
    NoteRaid 169,0,12,4
    NoteRaid 142,0,12,4
    NoteRaid 106,0,11,6
    NoteRaid 106,0,9,4
    NoteRaid 106,0,6,4
    dc.w -1
SonRevers
    NoteRaid 426,0,13,6
    NoteRaid 478,0,12,6
    NoteRaid 568,0,13,6
    NoteRaid 676,0,12,6
    NoteRaid 852,8,13,2
    NoteRaid 852,0,12,7
    NoteRaid 852,0,10,6
    NoteRaid 852,0,7,5
    dc.w -1
SonSerie
    NoteRaid 0,4,15,1
    NoteRaid 710,15,15,2
    NoteRaid 1500,29,14,2
    NoteRaid 213,0,13,2
    NoteRaid 179,0,12,2
    NoteRaid 142,0,12,2
    NoteRaid 106,0,12,2
    NoteRaid 89,0,10,2
    NoteRaid 71,0,8,2
    dc.w -1
SonDepart
    NoteRaid 426,0,13,2
    NoteRaid 338,0,12,2
    NoteRaid 284,0,12,2
    NoteRaid 213,0,12,3
    NoteRaid 213,0,9,2
    NoteRaid 213,0,6,2
    dc.w -1
SonPlein
    NoteRaid 142,0,12,2
    NoteRaid 95,0,12,3
    NoteRaid 95,0,8,2
    dc.w -1

; Souffle bref de la mèche, coup de métal et rupture de la chaudière.
SonMeche
    NoteRaid 0,3,11,2
    NoteRaid 0,7,9,1
    NoteRaid 0,4,10,2
    NoteRaid 0,8,7,2
    dc.w -1
SonRicochet
    NoteRaid 94,2,15,1
    NoteRaid 113,0,14,2
    NoteRaid 75,0,13,2
    NoteRaid 56,0,10,3
    NoteRaid 57,0,7,3
    dc.w -1
SonCreuset
    NoteRaid 0,8,15,3
    NoteRaid 720,18,14,2
    NoteRaid 1250,25,15,3
    NoteRaid 1770,31,14,4
    NoteRaid 0,12,15,2
    NoteRaid 2200,28,14,5
    NoteRaid 2900,31,13,7
    NoteRaid 0,26,10,7
    NoteRaid 0,22,8,6
    NoteRaid 0,18,5,6
    dc.w -1

; Huit poses entre les coups de bracelet. Le dernier tintement
; s'éteint tout de suite pour rendre sa voix à la mélodie.
SonEira
    rept 2
    NoteRaid 106,2,14,1
    NoteRaid 213,0,13,3
    NoteRaid 213,0,10,3
    NoteRaid 213,0,7,3
    NoteRaid 213,0,4,3
    NoteRaid 213,0,2,6
    NoteRaid 213,0,0,13
    endr
    NoteRaid 106,2,14,1
    NoteRaid 213,0,13,3
    NoteRaid 213,0,10,3
    NoteRaid 213,0,7,3
    NoteRaid 213,0,4,3
    NoteRaid 213,0,2,6
    dc.w -1

    ifd CONTINENT
SonSol
    NoteRaid 310,3,14,2
    NoteRaid 155,0,12,3
    dc.w -1
SonRetour
    NoteRaid 0,12,15,4
    NoteRaid 240,4,14,3
    NoteRaid 160,0,14,4
    NoteRaid 120,0,12,6
    dc.w -1
    endc
