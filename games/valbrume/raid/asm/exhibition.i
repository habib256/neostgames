; Démo de dix minutes, sans accès disquette : huit séquences dans les
; quatre décors de la vallée. Chacune commence par une course dans le
; décor, puis deux adversaires entrent et un pilote automatique conduit
; Bram. Les techniques permises au pilote montent d'une séquence à
; l'autre, de l'estoc simple à l'orage. La mise en place est celle de
; l'arène. Aucun déblocage, aucune écriture du record.
Exhibition dc.w 0           ; 0, ou numéro de la séquence, 1 à 16
GesteDemo dc.w 0
PhaseDemo dc.w 0            ; 0 course, 1 combat
TempsDemo dc.w 0            ; tops dans la phase
EcuDemo dc.w 0              ; l'écu se lève en deux temps : Feu, puis le côté
VagueDemo dc.w 0            ; vagues gagnées dans la séquence
NbSequences equ 16
VaguesDemo equ 3
PaniqueDemo equ 300
CourseDemo equ 380
; Techniques d'une fiche. Les bits 2 et 3 choisissent le coup porté :
; estoc, enchaînement au neutre, remontant ou coup de pied bas.
TSaut equ 0
TCharge equ 1
TSerie equ 4
TOrage equ 5
TContre equ 6
TRevers equ 7
CEnchaine equ 4
CRemontant equ 8
CPied equ 12
; Les fiches des séquences sont dans la banque du bandeau
; (raid/asm/donnees.i), à la place des cœurs doubles. Les noms des
; techniques servent aussi à l'arène des quais : voir raid/asm/arene.i.

DebutDemo
    clr.w LettreTitre
    ifd LANCEUR
    tst.w VisiteUsee
    bne.s .pret
    bsr ProchaineVue
.pret
    endc
    st VisiteUsee
    moveq #1,d0
; D0 = séquence, 1 à 8. Installe son décor sans adversaire.
LanceSequence
    move.w d0,Exhibition
    clr.l PhaseDemo
    clr.w GesteDemo
    clr.w VagueDemo
    bsr FicheDemo
    st PageArene
    moveq #15,d0
    and.b (a0),d0
    move.b d0,LieuArene
    btst #4,(a0)
    sne d0
    and.b #1,d0
    move.b d0,VieArene
    move.w #PersonneArene*257,TirageArene
    move.b #1,MancheArene
    move.w #Arene,Epreuve
    clr.w Mana
    clr.w FoudrePrete
    jsr NouvellePartie
    ; Un rideau de pavés mène du combat précédent à la nouvelle course.
    move.w #-1,EffetDemo
    clr.l SourceCourse
    clr.l MilieuxManquants
    clr.w LigneCourse
    move.l #$fefeffff,PontManquant
    st Verrou
    clr.w PauseRecit
    rts
; A0 = fiche de la séquence en cours. Détruit D0.
FicheDemo
    move.w Exhibition,d0
    subq.w #1,d0
    mulu #5,d0
    lea SequencesDemo,a0
    adda.w d0,a0
    rts
; Fin d'une vague de démo. D1 = 0 gagnée, 1 perdue. Trois vagues par
; séquence, seize séquences, puis le générique. Dix minutes au plus.
SuiteDemo
    tst.w PhaseDemo
    beq.s .fin
    tst.w d1
    bne.s .suivante
    addq.w #1,VagueDemo
    cmp.w #VaguesDemo,VagueDemo
    bhs.s .suivante
    clr.w TempsDemo
    ; Comme entre deux manches d'arène, Bram reprend toute sa vie.
    move.w VieMaxBram,Coeurs
    jmp Renforts
.suivante
    move.w Exhibition,d0
    addq.w #1,d0
    cmp.w #NbSequences,d0
    bls LanceSequence
.rideau
    bsr FinCombatDemo
    jsr RetourTitre
    bra MerciDemo
.fin
    rts

JoueCombat
    move.b MancheZero,d0
    and.b #$80,d0
    or.b Manche,d0
    or.b Touches+1,d0
    or.b Touches+$1d,d0
    or.b Touches+$1c,d0
    or.b Touches+$32,d0
    or.b Touches+$2a,d0
    or.b Touches+$48,d0
    or.b Touches+$4d,d0
    or.b Touches+$50,d0
    or.b Touches+$4b,d0
    bne .menu
    movem.l d1-d7/a0-a5,-(sp)
    bsr.s .pas
    movem.l (sp)+,d1-d7/a0-a5
.fin
    rts
.menu
    bsr FinCombatDemo
    jmp OuvreMenu
.pas
    addq.w #1,TempsDemo
    clr.w GesteDemo
    ; Chaque coup reçu se voit et se compte. À son dernier point, Bram
    ; reste protégé et clignote : il ne tombe pas, sans rien cacher.
    cmp.w #1,Coeurs
    bhi.s .debout
    move.w #50,Protection
.debout
    tst.w PhaseDemo
    beq.s .course
    ; Une vague qui s'éternise ne retient pas la démo : séquence suivante.
    cmp.w #1500,TempsDemo
    blo PiloteDemo
    moveq #1,d1
    bra SuiteDemo
.course
    ; Course : six secondes comme sur l'écran titre, Bram à sa place et
    ; le sol qui avance d'un pixel par top. Puis les deux coureurs
    ; s'affolent, détalent vers la droite, et le combat peut commencer.
    move.w TempsDemo,d0
    cmp.w #CourseDemo,d0
    bhs.s .entree
    move.w #109,X
    addq.l #1,Camera
    cmp.l #73728,Camera
    blo.s .sol
    clr.l Camera
.sol
    cmp.w #PaniqueDemo,d0
    bne.s .relache
    lea Bande,a0
    move.w #208,d0
.fuyard
    move.w d0,(a0)
    move.w #1,VieG(a0)
    move.w #FuiteG,ModeG(a0)
    clr.w TempsG(a0)
    lea TailleG(a0),a0
    add.w #64,d0
    cmp.w #272,d0
    bls.s .fuyard
.relache
    rts
.entree
    bsr FicheDemo
    move.b 1(a0),TirageArene
    move.b 2(a0),TirageArene+1
    btst #TOrage,3(a0)
    beq.s .sec
    move.w #3,Mana
.sec
    move.w #1,PhaseDemo
    clr.w TempsDemo
    jmp Renforts

; Le pilote choisit un geste par top. Il surveille d'abord tout coup armé
; à portée et lui oppose l'écu à la bonne hauteur, au dernier instant,
; puis vise l'adversaire le plus proche avec les techniques de la fiche.
PiloteDemo
    bsr FicheDemo
    move.b 3(a0),d7
    btst #TOrage,d7
    beq.s .cible
    cmp.w #70,TempsDemo
    bne.s .cible
    move.w #3,OrageDemande
.cible
    ; Bombe posée à portée : la renvoyer du pied, avant toute autre chose.
    tst.w MecheBombe
    beq.s .ronde
    cmp.w #40,AgeBombe
    blo.s .ronde
    move.w BombeX,d0
    sub.w X,d0
    add.w #26,d0
    cmp.w #52,d0
    bhi.s .ronde
    btst #1,TempsDemo+1
    beq .repos
    move.w #130,GesteDemo
    rts
.ronde
    ; Flèche parée au dernier instant : pousser vers le tireur sans Feu
    ; pour bondir, puis frapper en vol.
    tst.w Rebond
    beq.s .ausol
    tst.w Hauteur
    beq.s .ausol
    btst #1,TempsDemo+1
    beq .repos
    move.w #128,GesteDemo
    rts
.ausol
    tst.w DureeBond
    beq.s .veille
    moveq #8,d0
    tst.w SensBond
    bpl.s .bondit
    moveq #4,d0
.bondit
    move.w d0,GesteDemo
    rts
.veille
    lea Bande,a5
    moveq #3,d6
    move.w #999,d5
    suba.l a4,a4
    suba.l a3,a3
.cherche
    tst.w VieG(a5)
    ble.s .suivant
    cmp.w #5,ModeG(a5)
    beq.s .suivant
    move.w (a5),d0
    sub.w X,d0
    move.w d0,d1
    bpl.s .ecart
    neg.w d1
.ecart
    ; Coup armé dont le contact arrive dans sept tops au plus.
    cmp.w #1,ModeG(a5)
    bne.s .proche
    cmpa.l #Archer,a5
    beq.s .proche
    cmp.w #70,d1
    bhi.s .proche
    move.w BotteG(a5),d2
    mulu #6,d2
    lea Bottes+1,a0
    moveq #0,d3
    move.b (a0,d2.w),d3
    sub.w TempsG(a5),d3
    subq.w #7,d3
    bgt.s .proche
    move.l a5,a3
    movea.w d0,a2
    movea.w d3,a1
.proche
    cmp.w d5,d1
    bhs.s .suivant
    move.w d1,d5
    move.w d0,d4
    move.l a5,a4
.suivant
    lea TailleG(a5),a5
    dbra d6,.cherche
    ; Garde : côté de la menace, hauteur de son coup. Une charge en
    ; cours va d'abord à son terme : la séquence est là pour la montrer.
    move.l a3,d0
    beq.s .fleche
    btst #TCharge,d7
    beq.s .pare
    tst.w Charge
    bne .libre
.pare
    moveq #8,d3
    move.w a2,d0
    bpl.s .hauteur
    moveq #4,d3
.hauteur
    ; Le contre : un appui sur Bas, trois tops avant le contact.
    btst #TContre,d7
    beq.s .ecu
    move.w a1,d0
    addq.w #4,d0
    bgt .repos
    move.w #2,GesteDemo
    rts
.ecu
    move.w BotteG(a3),d0
    or.b .gardes(pc,d0.w),d3
    bra.s .abri
.gardes dc.b 0,2,1,1
.fleche
    ; Flèche en vol : lui présenter l'écu.
    move.w SensFleche,d0
    beq.s .libre
    ; Sauf quand la séquence montre le saut par-dessus le trait.
    btst #TSaut,d7
    bne.s .libre
    ; Lever l'écu quand le trait arrive, pour la parade parfaite.
    move.w FlecheX,d1
    sub.w X,d1
    bpl.s .trait
    neg.w d1
.trait
    cmp.w #44,d1
    bhi.s .libre
    moveq #8,d3
    tst.w d0
    bmi.s .abri
    moveq #4,d3
.abri
    move.w #128,d0
    tst.w EcuDemo
    beq.s .leve
    or.w d3,d0
.leve
    move.w d0,GesteDemo
    st EcuDemo
    rts
.libre
    clr.w EcuDemo
    move.l a4,d0
    beq .repos
    ; D4 = écart signé, D5 = distance, D3 = côté de la cible.
    moveq #8,d3
    tst.w d4
    bpl.s .cote
    moveq #4,d3
.cote
.garde
    ; Garde levée : le coup de pied bas la brise.
    cmp.w #RondacheG,ModeG(a4)
    bne.s .ouvert
    cmp.w #40,d5
    bhi .marche
    bra .pied
.ouvert
    ; Adversaire déséquilibré par la parade : riposter sans attendre.
    cmp.w #6,ModeG(a4)
    bne.s .tireur
    cmp.w #46,d5
    bhi .marche
    moveq #7,d0
    bra .cadence
.tireur
    ; Archer : sauter vers lui, frapper en retombant.
    btst #TSaut,d7
    beq.s .charge
    cmpa.l #Archer,a4
    bne.s .charge
    tst.w Hauteur
    beq.s .appel
    cmp.w #22,Hauteur
    blo.s .vol
    cmp.w #56,d5
    bhi.s .vol
    move.w #128,GesteDemo
    rts
.vol
    ; Tenir Haut pendant la montée : le saut court ne porte pas.
    addq.w #1,d3
    move.w d3,GesteDemo
    rts
.appel
    cmp.w #84,d5
    bhi .marche
    cmp.w #40,d5
    blo.s .estoc
    cmp.w #2,Etat
    bhi .marche
    addq.w #1,d3
    move.w d3,GesteDemo
    rts
.charge
    ; Hache chargée : tenir Feu tant que l'adversaire est loin.
    btst #TCharge,d7
    beq.s .estoc
    cmp.w #48,Charge
    bhs.s .lache
    ; Une charge commencée va jusqu'au bout.
    tst.w Charge
    bne.s .tient
    cmp.w #58,d5
    bls.s .estoc
    ; Feu doit être pressé de neuf : un top de relâche sur seize.
    moveq #15,d0
    and.w TempsDemo,d0
    beq.s .repos
.tient
    move.w #128,GesteDemo
    rts
.lache
    cmp.w #58,d5
    bls.s .repos
    move.w #128,GesteDemo
    rts
.estoc
    cmp.w #46,d5
    bhi.s .marche
    ; Le coup de la fiche, trois tops sur seize.
    moveq #15,d0
.cadence
    and.w TempsDemo,d0
    cmp.w #3,d0
    bhs.s .repos
    ; Le coup de la fiche. Le revers part d'une impulsion vers l'arrière.
    btst #TRevers,d7
    beq.s .coup
    ; Un revers sur deux : l'estoc achève ce que le revers entame.
    btst #5,TempsDemo+1
    beq.s .coup
    eor.w #12,d3
.coup
    moveq #12,d0
    and.b d7,d0
    lsr.w #2,d0
    move.b .coups(pc,d0.w),d1
    tst.w d0
    bne.s .porte
    or.b d3,d1
.porte
    move.w d1,d3
    and.w #255,d3
.marche
    move.w d3,GesteDemo
.repos
    rts
.coups dc.b 128,128,129,130
.pied
    moveq #15,d0
    and.w TempsDemo,d0
    cmp.w #3,d0
    bhs.s .repos
    move.w #130,GesteDemo
    rts

FinCombatDemo
    clr.w Exhibition
    clr.w Mana
    clr.l ScoreComplet
    clr.w FoudrePrete
    clr.b PageArene
    clr.w Epreuve
    rts
