; Le logo s'ouvre en deux volets depuis son axe. Sur les trois pages,
; conserver la hauteur déjà peinte et ne copier que les nouvelles lignes.
Accueil
    bsr AvanceDemo
    ifd CONTINENT
    tst.w Exhibition
    bne TitreFige
    endc
    ifnd CONTINENT
    bsr ChoixTitre
    cmp.w #Reprise,Epreuve
    beq.s .ouvre
    ; Un seul cran par pression, même si Bas reste enfoncé.
    move.b Manche,d0
    and.b #2,d0
    or.b Touches+$50,d0
    beq.s .relache
    tst.b BasTitre
    bne.s .ouvre
    st BasTitre
    addq.w #1,Difficulte
    cmp.w #Facile,Difficulte
    bls.s .affiche
    clr.w Difficulte
.affiche
    clr.l ConseilVu
    clr.l ConseilVu+4
    bra.s .ouvre
.relache
    clr.b BasTitre
    endc
.ouvre
    cmp.w #32,Intro
    bhs.s .defile
    addq.w #1,Intro
.defile
    tst.w EffetDemo
    bgt.s TitreFige
    ; Aligner le bord du nain (X-29) sur un mot du Shifter pour
    ; emprunter le dessin direct pendant tout le générique.
    move.w #109,X
    ; Une seule avance par image, même pendant l'ouverture du blason.
    ; La minuterie de la démo, elle, suit tous les tops PAL.
    move.w HorlogeJeu,d0
    cmp.w SignalVbl,d0
    bne.s TitreFige
    addq.l #1,Camera
    cmp.l #73728,Camera
    blo.s PoseTitre
    clr.l Camera
; La foulée du titre, reprise par la course de la démo. Détruit D0.
PoseTitre
    ; Deux pixels par pose. Les phases paires commencent à 32,
    ; les impaires à 256. Suivre la distance même en sautant un rendu.
    move.w Camera+2,d0
    lsr.w #2,d0
    bcs.s .impaire
    and.w #15,d0
    add.w #32,d0
    bra.s .montre
.impaire
    and.w #15,d0
    add.w #256,d0
.montre
    move.w d0,Pose
TitreFige
    rts

; Le blason occupe les lignes 16 à 79. Le premier paysage de chaque
; épisode défile juste dessous, dans les couleurs du jeu.
ChampsTitre
    tst.w PlanDemo
    bne TourDemo
    moveq #1,d0
    tst.w AccueilIles
    beq.s .choix
    moveq #6,d0
.choix
    ; Le ciel sous le blason reste immobile jusqu'à la ligne 137.
    lea CielDemo,a2
    adda.w Page,a2
    cmp.w #-1,(a2)
    beq FondEtape
    move.w #-1,(a2)
    ; Les images suivantes attendent dans FondEtape, après la préparation
    ; des frises. Ici le premier accès écran intervient dès le ciel fixe.
    bsr AttendPage
    move.w d0,-(sp)
    bsr Lointain
    lea 64*160(a1),a1
    move.l Dos,a0
    lea 80*160(a0),a0
    moveq #57,d7
    suba.l a6,a6
    bsr CopieRoute
    move.w (sp)+,d0
    bra FondEtape

TitreRaid
    tst.w PlanDemo
    bne LegendeDemo
    lea ConseilVu,a2
    adda.w Page,a2
    ifd CONTINENT
    tst.w (a2)
    bne .logo
    move.w #1,(a2)
    lea .titre(pc),a2
    move.l Dos,a0
    moveq #79,d7
.cadre
    clr.l (a0)
    clr.l 14*160(a0)
    addq.l #4,a0
    dbra d7,.cadre
    moveq #39,d7
    bsr TexteVoyage
    bra.s .logo
.titre dc.b '    FIRE / MAIN MENU      D / DEMO      '
    else
    move.w HorlogeJeu,d0
    lsr.w #7,d0
    and.w #7,d0
    addq.w #1,d0
    cmp.w (a2),d0
    beq .logo
    ; Un conseil périodique ne change que le panneau de droite.
    ; Le changement de mode, de rune ou de difficulté remet la clé à zéro.
    move.w (a2),-(sp)
    move.w d0,(a2)
    subq.w #1,d0
    cmp.w #1,d0
    beq.s .demo
    tst.w AccueilIles
    beq.s .normal
    lea NomsEtapes+14*160,a1
    cmp.w #2,d0
    beq.s .dessine
    moveq #0,d0
    bra.s .conseil
.demo
    lea NomsEtapes+13*160,a1
    bra.s .dessine
.normal
    ; À gauche, le niveau choisi. À droite, les raccourcis défilent.
    cmp.w #4,d0
    beq.s .conseilMode
    cmp.w #5,d0
    bne.s .conseil
    move.w Serment,d0
    cmp.w #Reprise,Epreuve
    bne.s .conseilRune
    move.w RuneSauvee,d0
.conseilRune
    add.w #13,d0
    bra.s .conseil
.conseilMode
    move.w Epreuve,d0
    addq.w #8,d0
.conseil
    mulu #160,d0
    lea Conseils+480,a1
    adda.w d0,a1
.dessine
    move.l Dos,a0
    lea 120(a0),a0
    bsr Cartouche
    tst.w (sp)+
    bne.s .logo
    move.w Difficulte,d0
    cmp.w #Reprise,Epreuve
    bne.s .niveau
    move.w NiveauSauve,d0
.niveau
    mulu #160,d0
    lea Conseils,a1
    adda.w d0,a1
    move.l Dos,a0
    bsr Cartouche
    bsr OptionsTitre
    endc
.logo
    lea Rideau,a2
    adda.w Page,a2
    move.w Intro,d6
    move.w d6,d7
    sub.w (a2),d7
    ble.s .fin
    move.w (a2),d4
    move.w d6,(a2)
    subq.w #1,d7
    move.w d7,-(sp)
    moveq #32,d0
    sub.w d6,d0
    mulu #160,d0
    add.w #32,d4
    move.w d4,-(sp)
    bsr.s .lignes
    moveq #0,d0
    move.w (sp)+,d0
    mulu #160,d0
    move.w (sp)+,d7
.lignes
    move.l Dos,a0
    lea 2560(a0),a0
    adda.w d0,a0
    lea Blason,a1
    adda.w d0,a1
    suba.l a6,a6
    bra CopieRoute
.fin
    rts

Cartouche
    moveq #15,d7
.ligne
    moveq #4,d6
.mot
    move.w (a1)+,d0
    clr.w (a0)+
    move.w d0,(a0)+
    move.w d0,(a0)+
    move.w d0,(a0)+
    dbra d6,.mot
    lea 120(a0),a0
    dbra d7,.ligne
    rts

; À la première utilisation après le titre, rétablir l'horizon intact.
Palmares
    cmp.w #3,Bilan
    beq TitreRaid
    cmp.w #1,Bilan
    bne.s .etat
    cmp.w #2,Port
    bne.s .etat
    ; Eira rejoint Bram à sa droite. X est borné à 186 dans l'arène.
    ; Aligner le dessin pour ne stocker qu'une phase de 32 pixels.
    move.l Dos,a0
    lea 132*160(a0),a0
    lea Bandeau+6016,a1
    move.w X,d0
    add.w #32,d0
    and.w #-16,d0
    moveq #2,d1
    moveq #56,d2
    bsr Silhouette
.etat
    lea Rideau,a1
    adda.w Page,a1
    ; Rideau négatif indique que la page porte déjà le récit de victoire.
    cmp.w #1,Bilan
    bne.s .retour
    tst.w (a1)
    bmi.s .score
    move.w #-1,(a1)
    bsr RecitVictoire
    bra.s .score
.retour
    tst.w (a1)
    beq.s .score
    clr.w (a1)
    cmp.w #6,Paysage
    bhs.s .score
    move.l Dos,a0
    lea 2560(a0),a0
    lea Horizon+2560,a1
    moveq #67,d7
    suba.l a6,a6
    jsr CopieRoute
.score
    lea AncienScore,a1
    adda.w Page,a1
    move.w Points,d0
    cmp.w (a1),d0
    beq.s .ruban
    move.w d0,(a1)
    ifd CONTINENT
    ; Six chiffres nus dans la barre, entre les cristaux et l'adversaire.
    move.l Dos,a0
    lea 552(a0),a0
    move.l ScoreComplet,d0
    bsr ChiffresPoints
    else
    lea Arcade,a1
    move.l Dos,a0
    lea 2560(a0),a0
    bsr AffichePoints
    lea AncienRuban,a1
    adda.w Page,a1
    move.w #-1,(a1)
    endc
.ruban
    lea AncienRuban,a1
    adda.w Page,a1
    ifd CONTINENT
    cmp.w #DeuxJoueurs,EnArene
    beq RubanDuo
    endc
    move.w Ruban,d0
    ifd CONTINENT
    ; La lame en travers donne déjà le signal.
    cmp.w #11,d0
    bne.s .conseil
    moveq #0,d0
.conseil
    ; Revenir tout seul au score en rangeant le bouclier. Ces appels
    ; de commande ne prennent pas la place du ruban de points en mémoire.
    tst.w DureeBond
    beq.s .enVol
    moveq #7,d0
    tst.w SensBond
    bmi.s .compare
    addq.w #1,d0
    bra.s .compare
.enVol
    tst.w Rebond
    bpl.s .charge
    tst.w Plonge
    bne.s .compare
    moveq #9,d0
    bra.s .compare
.charge
    tst.w d0
    bne.s .compare
    tst.w FoudrePrete
    beq.s .compare
    moveq #12,d0
.compare
    ; L'octet haut porte le nom du coup montré au centre en arène.
    move.w CoupArene,d1
    lsl.w #8,d1
    or.w d1,d0
    endc
    cmp.w (a1),d0
    beq.s .fin
    move.w d0,(a1)
    ifd CONTINENT
    bsr MontreCoup
    and.w #255,d0
    endc
    move.l Dos,a0
    ifd CONTINENT
    ; Le ruban occupe la gauche de la ligne de texte. Sans ruban, la
    ; place reste vide : le record ne s'affiche plus en jeu.
    lea 2560(a0),a0
    tst.w d0
    bne.s .plaque
    moveq #11,d7
.vide
    rept 12
    clr.l (a0)+
    endr
    lea 112(a0),a0
    dbra d7,.vide
    rts
.plaque
    mulu #576,d0
    lea Arcade+656,a1
    adda.w d0,a1
    bra Plaquette
    else
    lea 2672(a0),a0
    tst.w d0
    beq.s .record
    mulu #576,d0
    lea Arcade+656,a1
    adda.w d0,a1
    bra Plaquette
.record
    lea Arcade+576,a1
    move.w Record,d0
    bra.s AffichePoints
    endc
.fin
    rts
AffichePoints
    ifd CONTINENT
    move.l d0,-(sp)
    else
    move.w d0,-(sp)
    endc
    move.l a0,-(sp)
    bsr Plaquette
    move.l (sp)+,a0
    ifd CONTINENT
    move.l (sp)+,d0
; Les six chiffres seuls, sans plaquette. A0 = base, D0 = valeur.
ChiffresPoints
    lea 201(a0),a0
    moveq #5,d6
    else
    lea 201(a0),a0
    moveq #0,d0
    move.w (sp)+,d0
    moveq #4,d6
    endc
.chiffre
    divu #10,d0
    swap d0
    move.w d0,d1
    clr.w d0
    swap d0
    lsl.w #3,d1
    lea Arcade+1152,a1
    adda.w d1,a1
    move.l a0,a2
    moveq #6,d7
.ligne
    move.b (a1)+,d2
    move.b d2,2(a2)
    move.b d2,4(a2)
    move.b d2,6(a2)
    lea 160(a2),a2
    dbra d7,.ligne
    subq.l #1,a0
    btst #0,d6
    ifd CONTINENT
    bne.s .suite
    else
    beq.s .suite
    endc
    subq.l #6,a0
.suite
    dbra d6,.chiffre
    rts
Plaquette
    moveq #11,d7
.ligne
    movem.l (a1)+,d0-d6/a2-a6
    movem.l d0-d6/a2-a6,(a0)
    lea 160(a0),a0
    dbra d7,.ligne
    rts

; Un arc est son propre masque d'effacement. Le retirer avant toute
; restauration de décor, puis l'appliquer à la toute fin de la page.
BrancheArc macro
    move.w (a1)+,d0
    beq.s .vide\@
    eor.w d0,2+\1(a0)
    eor.w d0,4+\1(a0)
    eor.w d0,6+\1(a0)
.vide\@
    endm
RetireArc
    lea AnciensArcs,a1
    adda.w Page,a1
    move.w (a1),d0
    beq FinArc
    clr.w (a1)
    bra.s TraceArc
PoseArc
    tst.w Foudre
    beq FinArc
    move.w Abscisse,d0
    subq.w #8,d0
    and.w #$fff0,d0
    lsr.w #1,d0
    btst #1,Foudre+1
    beq.s .place
    ori.w #$4000,d0
.place
    lea AnciensArcs,a1
    adda.w Page,a1
    move.w d0,(a1)
TraceArc
    lea Orage,a1
    bclr #14,d0
    beq.s .ligne
    lea 576(a1),a1
.ligne
    move.l Dos,a0
    lea 4480(a0),a0
    adda.w d0,a0
    moveq #35,d7
.rang
    rept 4
    BrancheArc 0
    BrancheArc 8
    lea 160(a0),a0
    endr
    dbra d7,.rang
FinArc
    rts

Renom
    ifd CONTINENT
    ; Six chiffres. Le premier DIVU par dix accepte un dividende
    ; jusqu'à 655359. La campagne et ses primes tiennent sur 20 bits.
    and.l #$ffff,d0
    add.l ScoreComplet,d0
    cmp.l #655350,d0
    bls.s .borne
    move.l #655350,d0
.borne
    move.l d0,ScoreComplet
    tst.w Exhibition
    bne.s .fin
    ; L'arène est un entraînement : elle ne touche pas au record, même
    ; quand le roi y livre son duel sous l'épreuve DefiRois.
    tst.w EnArene
    bne.s .fin
    cmp.l RecordComplet,d0
    bls.s .fin
    move.l d0,RecordComplet
    else
    add.w d0,Points
    bcc.s .borne
    move.w #-1,Points
.borne
    move.w Points,d0
    cmp.w Record,d0
    bls.s .fin
    move.w d0,Record
    endc
.fin
    rts

; Une seconde entre deux impacts. Le troisième impact garde son bonus de dégâts.
ImpactRaid
    movem.l d0-d2,-(sp)
    move.w #3,Bruit
    cmp.w #10,Puissance
    blo.s .serie
    move.w #4,Bruit
    ifd CONTINENT
    ; Le tintement à 48 tops annonce la secousse du marteau.
    ; Elle interrompt les adversaires voisins sans offrir de dégâts
    ; supplémentaires ni dépenser le compteur de série.
    cmp.w #48,Puissance
    blo.s .serie
    cmp.w #20,Etat
    bne.s .serie
    bsr .onde
    endc
.serie
    addq.w #1,Serie
    ifd CONTINENT
    ; La première attaque claque. La deuxième frappe plus bas.
    cmp.w #2,Serie
    bne.s .tempo
    move.w #4,Bruit
.tempo
    endc
    move.w #50,DureeSerie
    move.w Serie,Ruban
    move.w #50,DelaiRuban
    ifd CONTINENT
    tst.w Couronne
    beq.s .compteApres
    endc
    move.w Serie,d0
    mulu #100,d0
    bsr Renom
.compteApres
    movem.l (sp)+,d0-d2
    cmp.w #RuneOrage,Serment
    bne.s .trois
    cmp.w #2,Serie
    bhs.s .eclair
.trois
    cmp.w #3,Serie
    blo .fin
.eclair
    clr.w Serie
    bsr EchoSerie
    move.w #12,Bruit
    ifd CONTINENT
    ; L'éclair est réservé à la rune et au coup chargé par le sort.
    tst.w FoudrePrete
    bne.s .charge
    cmp.w #RuneOrage,Serment
    bne.s .sansArc
.charge
    clr.w FoudrePrete
    endc
    move.w (a5),Abscisse
    move.w #9,Foudre
.sansArc
    move.w #5,Gel
    addq.w #1,d0
    cmp.w #RuneOrage,Serment
    beq.s .onde
    addq.w #1,d0
.onde
    ; L'onde de choc interrompt aussi la lame dans le dos du nain.
    tst.w Couronne
    bne.s .fin
    lea Bande,a0
.autre
    cmpa.l a0,a5
    beq.s .suivant
    tst.w VieG(a0)
    beq.s .suivant
    cmp.w #5,ModeG(a0)
    beq.s .suivant
    ifd CONTINENT
    cmp.w #FuiteG,ModeG(a0)
    bhs.s .suivant
    endc
    move.w X,d1
    sub.w (a0),d1
    add.w #72,d1
    cmp.w #144,d1
    bhi.s .suivant
    cmpa.l #Archer,a0
    bne.s .lame
    clr.w TempsG(a0)
    clr.w PoseG(a0)
    ifd CONTINENT
    tst.w Artificier
    beq.s .fin
    move.w #20,PoseG(a0)
    endc
    rts
.lame
    clr.w ModeG(a0)
    move.w #20,TempsG(a0)
    move.w #12,PoseG(a0)
.suivant
    lea TailleG(a0),a0
    cmpa.l #Archer+TailleG,a0
    blo.s .autre
.fin
    rts

Rythme
    ifd CONTINENT
    bsr AgeCoup
    tst.w PrevoitG
    beq.s .serie
    subq.w #1,PrevoitG
.serie
    endc
    tst.w DureeSerie
    beq.s .info
    subq.w #1,DureeSerie
    bne.s .info
    clr.w Serie
.info
    tst.w DelaiRuban
    beq.s .orage
    subq.w #1,DelaiRuban
    bne.s .orage
    clr.w Ruban
.orage
    tst.w Foudre
    beq.s .fin
    subq.w #1,Foudre
.fin
    rts

; Un nouvel appui sur Bas ouvre la fenêtre du niveau choisi.
GardeEclair
    tst.b Contre
    beq.s .bas
    subq.b #1,Contre
.bas
    tst.b Bas
    bne.s .tentative
    ; Relâcher Bas ferme aussi la parade dans les Mines.
    clr.b TemoinBas
    clr.b Contre
    rts
.tentative
    tst.b TemoinBas
    bne.s .fin
    st TemoinBas
    tst.w Action
    bne.s .fin
    tst.w Charge
    bne.s .fin
    move.w Difficulte,d0
    lea FenetresParade(pc),a0
    move.b (a0,d0.w),Contre
.fin
    rts

FenetresParade dc.b 6,4,3,0
PareLame
    bsr ChocEcu
    bsr EchoParade
    clr.b Contre
    move.w #4,Ruban
    move.w #32,DelaiRuban
    move.w #5,Gel
    move.w #4,Bruit
    move.w #2,ModeG(a5)
    clr.w TempsG(a5)
    move.w #12,PoseG(a5)
    move.w #8,Eclat
    move.w #9,PhaseCoup
    move.w #22,PointY
    move.w #2,Serie
    move.w #45,DureeSerie
    ifd CONTINENT
    moveq #9,d0
    bsr NommeCoup
    ; Une seule prime par adversaire et par vague, comme l'adresse.
    move.l a5,d0
    sub.l #Bande,d0
    lsr.w #4,d0
    bset d0,PrimesVague
    bne.s .payee
    endc
    move.w #250,d0
    bra Renom
.payee
    rts

; Panneau de 288 par 40, entre les scores et le cimier du Gardien.
; Les banques remplacent le portrait et le texte avec le bandeau.
; Détruit d0-d4/d6-d7/a0-a2. Une seule composition par page.
RecitVictoire
    lea Bandeau+8448,a1
    lea 640(a1),a2
    move.l Dos,a0
    lea 28*160+8(a0),a0
    moveq #39,d7
.ligne
    movem.l (a1)+,d0-d3
    movem.l d0-d3,(a0)
    lea 16(a0),a0
    ; Or pour le titre, ivoire pour les deux lignes du récit.
    moveq #-1,d4
    cmp.w #26,d7
    bhs.s .or
    tst.w d7
    beq.s .or
    moveq #0,d4
.or
    moveq #15,d6
.mot
    move.w (a2)+,d0
    clr.w (a0)+
    move.w d0,(a0)+
    move.w d0,(a0)+
    and.w d4,d0
    move.w d0,(a0)+
    dbra d6,.mot
    lea 16(a0),a0
    dbra d7,.ligne
    rts
