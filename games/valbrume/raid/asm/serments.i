; Les options de la campagne survivent au nettoyage de la BSS entre actes.
RaidClassique equ 0
Siege equ 1
DefiRois equ 2
Survie equ 3
Reprise equ 4
Arene equ 5
RuneFeu equ 1
RuneOrage equ 2
RunePierre equ 3
Epreuve dc.w RaidClassique
; Ce que chaque épreuve change au déroulement, un octet de drapeaux par
; numéro : récit, siège, duel, survie, reprise, arène. Le récit n'en
; porte aucun, et ses propres règles se lisent encore par Epreuve nul.
RegleTenaille equ 0         ; rencontres de Tenaille, à la place des patrouilles
RegleSansFin equ 1          ; tours enchaînés, soins au cinquième combat seulement
RegleUnique equ 2           ; une rencontre choisie, puis retour au menu
RegleDuel equ 3             ; entrée directe chez le roi
ReglesEpreuve
    dc.b 0,1<<RegleTenaille,1<<RegleDuel
    dc.b 1<<RegleTenaille|1<<RegleSansFin,0,1<<RegleUnique
; D0 = numéro de règle. Z si l'épreuve en cours ne la porte pas.
; Détruit A0.
Regle
    lea ReglesEpreuve(pc),a0
    adda.w Epreuve,a0
    btst d0,(a0)
    rts
Serment dc.w 0
ReserveDuel dc.w 0
Raccourci dc.w 0
    ifnd CONTINENT

; Les gestes avec Feu gardent leur sens historique. Sans Feu, valider au
; relâchement pour ne pas modifier la sélection juste avant un raccourci.
ChoixTitre
    move.b Manche,d0
    and.b #$0d,d0
    tst.b Touches+$4d
    beq.s .gauche
    bset #3,d0
.gauche
    tst.b Touches+$4b
    beq.s .haut
    bset #2,d0
.haut
    tst.b Touches+$48
    beq.s .clavier
    bset #0,d0
.clavier
    tst.b Touches+$3b
    beq.s .rune
    bset #3,d0
.rune
    tst.b Touches+$3c
    beq.s .valide
    bset #0,d0
.valide
    move.b ChoixAvant,d1
    move.b d0,ChoixAvant
    bne .fin
    tst.b d1
    beq .fin
    tst.b FrontFeu
    bne .fin
    tst.b Manche
    bmi .fin
    tst.b Touches+$1d
    bne .fin
    btst #0,d1
    beq .mode
    cmp.w #Reprise,Epreuve
    beq.s .fin
    addq.w #1,Serment
    and.w #3,Serment
    bra.s .son
.mode
    moveq #Survie,d2
    tst.w EtapeSauvee
    beq.s .limite
    addq.w #1,d2
.limite
    btst #3,d1
    beq.s .moins
    addq.w #1,Epreuve
    cmp.w Epreuve,d2
    bhs.s .son
    clr.w Epreuve
    bra.s .son
.moins
    subq.w #1,Epreuve
    bpl.s .son
    move.w d2,Epreuve
.son
    move.w #13,Bruit
    clr.l ConseilVu
    clr.l ConseilVu+4
.fin
    rts

; Les deux cartouches centraux gardent leur place pendant les conseils.
OptionsTitre
    move.w Epreuve,d0
    cmp.w #Reprise,d0
    bne.s .nom
    add.w EtapeSauvee,d0
    subq.w #1,d0
.nom
    mulu #160,d0
    lea ChoixJeu,a1
    adda.w d0,a1
    move.l Dos,a0
    lea 40(a0),a0
    bsr Cartouche
    move.w Serment,d0
    cmp.w #Reprise,Epreuve
    bne.s .signe
    move.w RuneSauvee,d0
.signe
    mulu #160,d0
    lea ChoixJeu+960,a1
    adda.w d0,a1
    move.l Dos,a0
    lea 80(a0),a0
    bra Cartouche
    endc

; Front de P, sans rattraper les tops consommés en pause. Le son reste
; piloté par la VBL. La prochaine page restaurera les gemmes à la reprise.
PauseRaid
    move.b Touches+$19,d0
    move.b PauseAvant,d1
    move.b d0,PauseAvant
    beq.s .etat
    tst.b d1
    bne.s .etat
    not.w Suspendu
    clr.l Scores
    clr.l Scores+4
    clr.b FrontFeu
.etat
    ifd CONTINENT
    ; La pause ne compte pas dans le temps de la manche.
    tst.w Suspendu
    beq.s .court
    addq.w #1,DebutArene
.court
    endc
    tst.w Suspendu
    rts

PanneauPause
    ifd CONTINENT
    tst.w Epreuve
    bne.s .simple
    bra PauseLieu
.simple
    endc
    move.l Dos,a0
    lea 40(a0),a0
    lea PauseJeu,a1
    bsr Cartouche
    move.l Dos,a0
    lea 80(a0),a0
    bra Cartouche

; La rune de braise accélère seulement une charge déjà engagée.
; Ne pas sauter le signal de pleine charge à 48.
ForgeCharge
    cmp.w #RuneFeu,Serment
    bne.s .fin
    cmp.w #10,Charge
    blo.s .fin
    ; Jusqu'à 32 seulement : la pleine charge vient en 37 tops, plus
    ; longue que la préparation d'un coup lourd.
    cmp.w #32,Charge
    bhs.s .fin
    addq.w #1,Charge
.fin
    rts

; Une seule réparation par vague ou par boss.
PierreParade
    cmp.w #RunePierre,Serment
    bne.s .fin
    tst.w PierreUse
    bne.s .fin
    move.w Coeurs,d0
    cmp.w VieMaxBram,d0
    bhs.s .fin
    addq.w #1,Coeurs
    st PierreUse
.fin
    rts
; Cinq mots consécutifs du profil V2, sans pointeurs.
EtapeSauvee dc.w 0
RuneSauvee dc.w 0
ModeSauve dc.w 0
ButinSauve dc.w 0
NiveauSauve dc.w 0

; L'accès direct à un autre acte ne remplace jamais une progression gagnée.
ReprendActe
    move.w RuneSauvee,Serment
    move.w ModeSauve,Epreuve
    move.w NiveauSauve,Difficulte
    ifd ILES
    ; MINES.PAK est déjà résident à l'écran titre du second disque.
    ; Repartir du port insulaire en conservant le score de la sauvegarde.
    jsr NouvellePartie
    move.w ButinSauve,Points
    else
    move.w ButinSauve,Points
    move.w EtapeSauvee,Transition
    endc
    rts

ValideActe
    tst.w Raccourci
    bne.s .fin
    cmp.w #Siege,Epreuve
    bhi.s .fin
    cmp.w #2,Port
    beq.s .fin
    ifd CONTINENT
    tst.w Epreuve
    bne.s .fin
    cmp.w #5,NiveauMax
    bhs.s .deja
    move.w #5,NiveauMax
.deja
    move.w #5,NiveauDepart
    endc
    move.w Port,EtapeSauvee
    addq.w #1,EtapeSauvee
    move.w Points,ButinSauve
    move.w Difficulte,NiveauSauve
    move.w Epreuve,ModeSauve
    move.w Serment,RuneSauvee
.fin
    rts

; Enchaîner les trois duels avec les gemmes restantes. Le voyage donne
; quatre gemmes en facile, deux en normal, aucune en difficile.
RelaisDuel
    cmp.w #DefiRois,Epreuve
    bne.s .fin
    move.w Coeurs,d0
    tst.w Difficulte
    bne.s .garde
    addq.w #2,d0
.garde
    move.w d0,ReserveDuel
.fin
    rts

DebutDuel
    clr.w PierreUse
    move.w #900,TempsVague
    tst.w ReserveDuel
    beq.s .rythme
    move.w ReserveDuel,d0
    clr.w ReserveDuel
    cmp.w Coeurs,d0
    bhs.s .rythme
    move.w d0,Coeurs
.rythme
    cmp.w #Siege,Epreuve
    bne.s .fin
    ; Le roi ouvre sur la hache. Au port et dans les mines, les ondes
    ; commencent dès le premier coup, avec une fenêtre de riposte intacte.
    move.w #2,RoiChoix
    tst.w Port
    beq.s .fin
    move.w #1,RoiFurie
.fin
    rts

; Le chef et son second changent de flanc, de résistance et de délai.
; X1, vie1, attente1, X2, vie2, attente2, assaut, feinte (bits par place).
Couples
    dc.b 236,3,0, 52,2,34, 1,0
    dc.b  50,4,0, 90,3,26, 2,1
    dc.b 212,3,8,248,4, 0, 3,2
    dc.b  48,5,0,232,3, 0, 1,2
    dc.b 244,5,0, 62,5,14, 3,3
    ifnd CONTINENT
Quais
    dc.b  62,2,26,232,4,0, 2,0
    dc.b 198,4,0,242,3,24, 1,2
    dc.b  84,4,0, 42,4, 0, 3,0
    dc.b 244,5,0, 54,4,12, 2,1
    dc.b  58,5,0,236,5, 0, 3,3

; Cinq nouvelles associations dans les mines, mêmes clés d'espèce.
Galeries
    dc.b 3,3,0,3, 5,3,2,2, 1,5,0,4, 4,5,3,3, 5,4,1,5

    endc

; D0 = indice de formation. En survie, décaler les rencontres d'un
; cran par tour, dans les limites des cinq cases du bandeau.
Formation
    move.w Vague,d0
    subq.w #1,d0
    add.w CycleRaid,d0
    cmp.w #5,d0
    blo.s .fin
    subq.w #5,d0
.fin
    rts

Tenaille
    bsr.s Formation
    lsl.w #3,d0
    lea Couples(pc),a0
    ifnd CONTINENT
    tst.w Port
    beq.s .lieu
    lea Quais(pc),a0
.lieu
    endc
    adda.w d0,a0
    moveq #1,d3
.place
    move.b (a0)+,1(a5)
    move.w #1,DirG(a5)
    move.w (a5),d0
    cmp.w X,d0
    blo.s .vie
    neg.w DirG(a5)
.vie
    move.b (a0)+,VieG+1(a5)
    move.b (a0)+,TempsG+1(a5)
    tst.w TourSurvie
    beq.s .suite
    move.w #7,d0
    sub.w VieG(a5),d0
    cmp.w TourSurvie,d0
    bls.s .dur
    move.w TourSurvie,d0
.dur
    add.w d0,VieG(a5)
    lsr.w TempsG(a5)
.suite
    lea TailleG(a5),a5
    dbra d3,.place
    move.b (a0)+,Assauts
    move.b (a0),Feintes
    tst.w Port
    bne.s .quai
    jmp PlacePatrouille
.quai
    jmp Cible

; Drapeau Z nul si ce combattant charge à la lance.
EstLancier
    lea Bande+TailleG,a0
    tst.b Assauts
    bne.s .masque
    cmpa.l a0,a5
    bne.s .non
    cmp.w #3,Vague
    blo.s .non
    moveq #1,d0
    rts
.non
    moveq #0,d0
    rts
.masque
    move.l a5,d0
    sub.l #Bande,d0
    lsr.w #4,d0
    btst d0,Assauts
    rts

; Un seul retrait par adversaire. Une garde haute annonce la feinte,
; puis deux pas en arrière avant de relancer l'attaque.
FeinteRaid
    move.l a5,d0
    sub.l #Bande,d0
    lsr.w #4,d0
    bclr d0,Feintes
    beq.s .fin
    move.w #14,TempsG(a5)
    move.w #4,ModeG(a5)
    move.w #4,PoseG(a5)
.fin
    rts
RetraitRaid
    subq.w #1,TempsG(a5)
    beq.s .fin
    cmp.w #7,TempsG(a5)
    bhi.s .attend
    move.w #2,PoseG(a5)
    ifd CONTINENT
    cmpa.l #Eclaireur,a5
    beq.s .long
    cmp.w #DeuxJoueurs,EnArene
    bne.s .court
.long
    sub.w d2,(a5)
    sub.w d2,(a5)
.court
    endc
    sub.w d2,(a5)
    sub.w d2,(a5)
    jmp BorneG
.fin
    clr.w ModeG(a5)
.attend
    rts

FinTour
    addq.w #1,CycleRaid
    cmp.w #5,CycleRaid
    blo.s .pression
    clr.w CycleRaid
.pression
    cmp.w #5,TourSurvie
    bhs.s .bonus
    addq.w #1,TourSurvie
.bonus
    move.w #1000,d0
    bsr Renom
    clr.w Vague
    jmp Renforts

; L'épreuve de vitesse n'interrompt jamais un combat. Une valeur négative
; signifie que la prime est acquise, zéro que le temps est écoulé.
TempsSiege
    cmp.w #Siege,Epreuve
    bne.s .fin
    tst.w TempsVague
    ble.s .fin
    subq.w #1,TempsVague
.fin
    rts
PrimeSiege
    cmp.w #Siege,Epreuve
    bne.s .fin
    tst.w TempsVague
    ble.s .fin
    move.w #-1,TempsVague
    move.w #500,d0
    bra Renom
.fin
    rts

; Entre les deux plaques de score, une ligne de 16 glyphes. Une signature
; par page suffit, car seule la valeur numérique évolue en cours de jeu.
CartelDefi
    cmp.w #3,Bilan
    beq .fin
    ifd CONTINENT
    tst.w Bilan
    bne .fin
    cmp.w #DeuxJoueurs,EnArene
    beq .fin
    endc
    move.w Epreuve,d1
    or.w Serment,d1
    beq .fin
    move.w Vague,d0
    move.w Epreuve,d1
    beq.s .valeur
    cmp.w #Survie,d1
    bne.s .boss
    move.w TotalVagues,d0
    bra.s .valeur
.boss
    ifd CONTINENT
    cmp.w #Arene,d1
    bne.s .duel
    ; L'arène affiche la manche en cours.
    moveq #0,d0
    move.b MancheArene,d0
    bra.s .valeur
.duel
    endc
    cmp.w #DefiRois,d1
    bne.s .chrono
    move.w Port,d0
    addq.w #1,d0
    bra.s .valeur
.chrono
    move.w TempsVague,d0
    bmi.s .prime
    add.w #49,d0
    and.l #$ffff,d0
    divu #50,d0
    bra.s .valeur
.prime
    moveq #4,d1
    move.w #500,d0
.valeur
    lea InfoPage,a0
    adda.w Page,a0
    move.w d0,d2
    addq.w #1,d2
    cmp.w (a0),d2
    beq .fin
    move.w d2,(a0)
    lea LigneDefi,a2
    lea NomsDefi(pc),a1
    lsl.w #3,d1
    adda.w d1,a1
    move.l (a1)+,(a2)
    move.l (a1),4(a2)
    move.w #'  ',8(a2)
    lea NomsRune(pc),a1
    move.w Serment,d1
    mulu #6,d1
    adda.w d1,a1
    move.l (a1)+,10(a2)
    move.w (a1),14(a2)
    lea 9(a2),a1
    moveq #2,d2
.dec
    and.l #$ffff,d0
    divu #10,d0
    swap d0
    add.b #'0',d0
    move.b d0,-(a1)
    swap d0
    tst.w d0
    dbeq d2,.dec
    move.l Dos,a0
    ifd CONTINENT
    move.b 1(a2),5(a2)
    addq.l #5,a2
    lea 17*160+48(a0),a0
    moveq #3,d7
    else
    lea 16*160+48(a0),a0
    moveq #15,d7
    endc
    bra TexteVoyage
.fin
    rts
TexteVoyage
.lettre
    moveq #0,d1
    move.b (a2)+,d1
    sub.w #' ',d1
    lsl.w #3,d1
    lea AlphabetRaid,a1
    adda.w d1,a1
    move.l a0,a3
    moveq #11,d6
.rangee
    moveq #0,d0
    cmp.w #9,d6
    bhi.s .vide
    cmp.w #2,d6
    blo.s .vide
    move.b (a1)+,d0
.vide
    clr.b (a3)
    move.b d0,2(a3)
    move.b d0,4(a3)
    move.b d0,6(a3)
    lea 160(a3),a3
    dbra d6,.rangee
    addq.l #1,a0
    btst #0,d7
    bne.s .suite
    addq.l #6,a0
.suite
    dbra d7,.lettre
.fin
    rts
NomsDefi dc.b ' RAID   ',' TIME   ',' BOSS   ',' WAVE   ',' FAST   ',' ARENA  '
NomsRune dc.b '  IRON',' EMBER',' STORM',' STONE'

; Une traînée dans chaque groupe de 16 pixels du ciel fixe. Les quatre
; pages gardent uniquement les offsets des anciennes gouttes. Les Mines
; disposent déjà de leur propre animation de cendres.
Grain
    move.w Epreuve,d0
    cmp.w #Siege,d0
    beq.s .pluie
    cmp.w #Survie,d0
    bne .fin
.pluie
    lea PluiePage,a2
    move.w Page,d0
    mulu #20,d0
    adda.w d0,a2
    lea Horizon,a0
    move.l Dos,a1
    lea Nuages(pc),a3
    moveq #0,d4
    moveq #19,d7
.goutte
    move.w (a2),d0
    beq.s .tombe
    move.l (a0,d0.w),(a1,d0.w)
    move.l 4(a0,d0.w),4(a1,d0.w)
    add.w #160,d0
    move.l (a0,d0.w),(a1,d0.w)
    move.l 4(a0,d0.w),4(a1,d0.w)
.tombe
    move.w HorlogeJeu,d0
    btst #0,d7
    beq.s .loin
    lsr.w #1,d0
.loin
    add.w (a3)+,d0
    move.w d0,d1
    and.w #31,d0
    mulu #160,d0
    add.w #30*160,d0
    add.w d4,d0
    move.w d0,(a2)+
    lsr.w #1,d1
    and.w #7,d1
    moveq #8,d2
    lsl.w d1,d2
    lea (a1,d0.w),a4
    or.w d2,2(a4)
    or.w d2,4(a4)
    add.w d2,d2
    or.w d2,162(a4)
    or.w d2,164(a4)
    addq.w #8,d4
    dbra d7,.goutte
.fin
    rts
Nuages dc.w 3,24,17,5,12,30,18,8,7,22,27,10,16,2,11,26,14,30,7,19

; Couleurs de ciel uniquement. Les plans de l'interface et du héros
; gardent leurs contrastes. Appel dans la VBL avec D0-D7/A0-A2 libres.
CielEpreuve
    cmp.w #3,Bilan
    beq.s .fin
    cmp.w #2,Port
    beq.s .fin
    cmp.w #Siege,Epreuve
    beq.s .grain
    cmp.w #DefiRois,Epreuve
    beq.s .feu
    cmp.w #Survie,Epreuve
    bne.s .fin
    btst #0,CycleRaid+1
    bne.s .feu
    move.w #$214,$ffff8246.w
    move.l #$04360657,$ffff8248.w
    rts
.feu
    move.w #$323,$ffff8246.w
    move.l #$06230752,$ffff8248.w
    rts
.grain
    move.w #$124,$ffff8246.w
    move.l #$02350567,$ffff8248.w
.fin
    rts
