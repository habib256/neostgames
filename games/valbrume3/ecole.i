; École de glisse. Choix reste au menu, Exercice pointe sur la fiche
; uniquement pendant l'essai et son bilan. Ni graine ni record partagés.
LONGUEUR_ECOLE equ 400
; D1 = directions au titre. Une seule fiche par poussée horizontale.
; Le départ a déjà été traité.
Choisit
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
    and.w #12,d1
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
    lea ModRelanceEcole,a0
    bsr LigneEcole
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
    beq.s .record
    lea ModProgres,a0
    bsr Modele
    bsr RemplitJauge
    bsr PanLigne
    lea ModScore,a0
    move.l Score,d0
    bsr PanNombre
.record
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

; 14 caractères à droite de la barre remplacent vie et avalanche.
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
    move.l #$ffff0000,160+120(a1)
    clr.l 160+124(a1)
    lea 2*160+104(a1),a1
    move.w #160,d3
    tst.w Reussis
    seq d5
    moveq #13,d7
    bra EcritTexte

ModEcole dc.b '   PRACTICE 00/00   400 M   '
ModProgres dc.b '      GOAL 0/0 000M LEFT    '
ModVierge dc.b '     CLEAR TO SET A BEST    '
ModParcours dc.b '  LEFT / RIGHT  CHANGE MODE '
ModEcoleTitre dc.b 'LEFT/RIGHT PRACTICE   D DEMO'
ModRejoue dc.b '        FIRE  RETRY         '
ModSuivant dc.b '     RIGHT & FIRE  NEXT     '
ModMenu dc.b '     LEFT & FIRE  MENU      '
ModRelanceEcole dc.b '    RIGHT & FIRE  RETRY     '
    even
