; École de glisse. Choix reste au menu, Exercice pointe sur la fiche
; uniquement pendant l'essai et son bilan. Ni graine ni record partagés.
LONGUEUR_ECOLE equ 400
; D1 = directions au titre. Une seule fiche par poussée horizontale.
; Le départ a déjà été traité.
Choisit
    tst.w Choix
    bne.s .ecole
    btst #1,d1
    bne.s BasculeLibre
    tst.w DepartLibre
    bne ChoisitNiveau
    move.b Touches+$23,d2
    cmp.b AideMenu,d2
    bne PanneauTitre
.ecole
    and.w #12,d1
    cmp.w DirMenu,d1
    beq.s .fin
    move.w d1,DirMenu
    beq.s .fin
    move.w Choix,d2
    btst #3,d1
    bne.s .suivant
    subq.w #1,d2
    bpl.s .page
    moveq #NbExercices,d2
    bra.s .page
.suivant
    addq.w #1,d2
    cmp.w #NbExercices,d2
    bls.s .page
    moveq #0,d2
.page
    move.w d2,Choix
    bra PanneauTitre
.fin
    rts

; Bas au titre ouvre ou ferme le choix des 50 niveaux une fois par
; pression, même si le manche reste incliné pendant le dessin.
BasculeLibre
    cmp.w #2,DirMenu
    beq.s .fin
    move.w #2,DirMenu
    tst.w DepartLibre
    beq.s .ouvre
    clr.w DepartLibre
    bra PanneauTitre
.ouvre
    move.w DernierNiveau,DepartLibre
    bne PanneauTitre
    move.w #1,DepartLibre
    bra PanneauTitre
.fin
    rts

; Une poussée brève saute un seul cran. Un appui long parcourt la liste.
ChoisitNiveau
    and.w #12,d1
    cmp.w DirMenu,d1
    bne.s .change
    tst.w d1
    beq.s .fin
    subq.w #1,RepeteMenu
    bne.s .fin
    move.w #2,RepeteMenu
    bra.s .avance
.change
    move.w #8,RepeteMenu
    move.w d1,DirMenu
    beq.s .fin
.avance
    move.w DepartLibre,d2
    btst #3,d1
    bne.s .droite
    subq.w #1,d2
    bne.s .choisi
    moveq #NbNiveaux,d2
    bra.s .choisi
.droite
    addq.w #1,d2
    cmp.w #NbNiveaux,d2
    bls.s .choisi
    moveq #1,d2
.choisi
    move.w d2,DepartLibre
    bra PanneauTitre
.fin
    rts

; A5 reçoit le couple score, distance de la campagne ou du départ libre.
; D0 libre. Le niveau courant peut avoir changé depuis le départ.
Meilleurs
    lea Record,a5
    move.w DepartLibre,d0
    beq.s .fin
    subq.w #1,d0
    lsl.w #3,d0
    lea RecordsLibres,a5
    adda.w d0,a5
.fin
    rts

; Quatre lignes au bas du titre pour choisir une piste.
PanLibre
    bsr.s PanDepartLibre
    move.w DepartLibre,d0
    subq.w #1,d0
    mulu #28,d0
    lea NomsPistes,a0
    adda.w d0,a0
    st d5
    bsr LigneEcole
    lea ModChoisitNiveau,a0
    bsr LigneEcole
    lea ModLanceLibre,a0
    bra LigneEcole
PanDepartLibre
    lea ModDepartLibre,a0
    bsr Modele
    moveq #0,d0
    move.w DepartLibre,d0
    moveq #1,d1
    lea Ligne+22,a1
    bsr Chiffre
    moveq #0,d5
    bra PanLigne

; La pause seule situe le skieur sur le versant réellement affiché.
PanPauseBalade
    move.w DecorActif,d0
    mulu #28,d0
    lea NomsBalade,a0
    adda.w d0,a0
    bsr Modele
    moveq #0,d0
    move.w Etage,d0
    addq.w #1,d0
    moveq #1,d1
    lea Ligne+22,a1
    bsr Chiffre
    bsr PanLigne
    lea ModRetourLibre,a0
    bra LigneEcole

BilanExercice
    btst #2,d1
    bne.s RetourMenu
    btst #3,d1
    beq.s LanceExercice
    addq.w #1,Choix
    cmp.w #NbExercices,Choix
    bls.s LanceExercice
    move.w #1,Choix
LanceExercice
    clr.w EnPause
    moveq #1,d6
    bsr Initialise
    move.w #1,Joue
    rts
RetourMenu
    clr.w EnPause
    clr.w DepartLibre
    and.w #14,d1
    move.w d1,DirMenu
    clr.w Choix
    moveq #0,d6
    bsr Initialise
    bra PanneauTitre

; Choix de 1 à NbExercices. Renvoie en A4 la fiche produite par pistes.rb
; et en A5 l'adresse du meilleur score de cet exercice. Détruit D0-D1.
Fiche
    move.w Choix,d0
    subq.w #1,d0
    move.w d0,d1
    mulu #TailleExercice,d0
    lea Exercices,a4
    adda.w d0,a4
    lsl.w #2,d1
    lea RecordsEcole,a5
    adda.w d1,a5
    rts

; À la place des trois défis de la descente. Le résultat est acquis une
; seule fois. On peut continuer à marquer des points jusqu'à la ligne.
SuitExercice
    move.l Exercice,a4
    tst.w Reussis
    bne.s .distance
    cmp.w #C_CORDES*2,(a4)
    bne.s .compte
    bsr AppelCorde
.compte
    lea Compteurs,a0
    move.w (a4),d0
    move.w (a0,d0.w),d0
    move.w d0,Progres
    cmp.w 2(a4),d0
    blo.s .distance
    move.w 2(a4),Progres
    move.w #1,Reussis
    lea BanMission,a0
    bsr Message
    moveq #S_BUT,d0
    bsr Son
.distance
    cmp.l #LONGUEUR_ECOLE,Metres
    blo.s .fin
    clr.w Repit
    clr.w Dir
    clr.w Joue
    move.w #2,Etat
    move.w #12,Attente
    bsr Fiche
    tst.w Reussis
    beq.s .affiche
    move.l Score,d0
    cmp.l (a5),d0
    bls.s .affiche
    move.l d0,(a5)
.affiche
    bsr PanVide
    bsr PanExercice
    lea ModRejoue,a0
    bsr LigneEcole
    lea ModSuivant,a0
    bsr LigneEcole
    bra LigneMenu
.fin
    rts

; Au câble, compter le temps de réaction et la montée du saut. Sur le
; loup, appeler le premier bond dès la prise de la monture. D0-D1 libres.
AppelCorde
    tst.w CordeN
    beq.s .fin
    tst.w Appui
    beq.s .fin
    tst.w Chute
    bne.s .fin
    move.l PivotX,d0
    lsr.l #8,d0
    move.l CordeX,d1
    lsl.l #4,d1
    sub.l d0,d1
    ble.s .fin
    move.w Allure,d0
    cmp.w #3,CordeType
    bne.s .fil
    cmp.w #4,Monture
    bne.s .fin
    mulu #80,d0
    bra.s .delai
.fil
    ; À vitesse normale, laisser environ 60 pas avant le piquet.
    ; À l'approche du premier fil, la sonde réussit après 9 à 18 pas.
    mulu #60,d0
.delai
    cmp.l d0,d1
    bhi.s .fin
    move.w #3,SignalSaut
.fin
    rts

; Les mêmes indications sont visibles avant de partir, en pause et à
; l'arrivée. La coche du menu signale les parcours déjà réussis.
PanPauseEcole
    lea ModPause,a0
    moveq #0,d5
    bsr LigneEcole
    bsr PanExercice
    lea ModPauseEcole,a0
    bra LigneEcole
LigneMenu
    lea ModMenu,a0
LigneEcole
    bsr Modele
    bra PanLigne

PanExercice
    bsr Fiche
    lea ModEcole,a0
    bsr Modele
    moveq #0,d0
    move.w Choix,d0
    moveq #1,d1
    lea Ligne+14,a1
    bsr Chiffre
    moveq #NbExercices,d0
    moveq #1,d1
    lea Ligne+17,a1
    bsr Chiffre
    tst.l Exercice
    bne.s .entete
    tst.l (a5)
    beq.s .entete
    move.b #'+',Ligne+1
.entete
    moveq #0,d5
    bsr PanLigne
    lea 12(a4),a0
    bsr LigneEcole
    st d5
    lea 40(a4),a0
    bsr LigneEcole
    lea 68(a4),a0
    bsr LigneEcole
    tst.l Exercice
    beq.s .menu
    lea ModProgres,a0
    bsr Modele
    bsr RemplitJauge
    bsr PanLigne
    lea ModScore,a0
    move.l Score,d0
    bsr PanNombre
    tst.w EnPause
    bne.s .fin
    moveq #0,d5
    move.l (a5),d0
    beq.s .vierge
    lea ModRecord,a0
    bsr PanNombre
    bra.s .menu
.vierge
    lea ModVierge,a0
    bsr LigneEcole
.menu
    tst.l Exercice
    bne.s .fin
    lea ModParcours,a0
    bra LigneEcole
.fin
    rts

; 14 caractères à droite de la barre remplacent le casque et les cœurs.
; A4 = fiche, D0-D2, D4 et A1 libres. Même champ sur le panneau.
RemplitJauge
    move.b Progres+1,d0
    add.b #'0',d0
    move.b d0,Ligne+11
    move.b 3(a4),d0
    add.b #'0',d0
    move.b d0,Ligne+13
    move.l #LONGUEUR_ECOLE,d0
    sub.w Metres+2,d0
    lea Ligne+18,a1
    moveq #2,d1
    bra Chiffre
JaugeEcole
    move.l Exercice,a4
    lea ModProgres,a0
    bsr Modele
    bsr RemplitJauge
    lea Ligne+5,a0
    move.l Dos,a1
    lea 2*160+104(a1),a1
    move.w #160,d3
    tst.w Reussis
    seq d5
    moveq #13,d7
    bra EcritTexte

ModEcole dc.b '   PRACTICE 00/00   400 M   '
ModProgres dc.b '      GOAL 0/0 000M LEFT    '
ModVierge dc.b '     CLEAR TO SET A BEST    '
ModParcours dc.b ' L/R CHANGE       FIRE START'
ModEcoleTitre dc.b 'L/R LESSONS   DOWN FREE SKI '
ModChoisitNiveau dc.b ' LEFT/RIGHT LEVEL  DOWN BACK'
ModLanceLibre dc.b ' FIRE START        UP SCENIC'
ModRetourLibre dc.b ' LEFT & FIRE  BACK TO TITLE '
ModRejoue dc.b '        FIRE  RETRY         '
ModSuivant dc.b '     RIGHT & FIRE  NEXT     '
ModMenu dc.b '     LEFT & FIRE  MENU      '
ModPauseEcole dc.b ' L&FIRE MENU   R&FIRE RETRY '
    even
