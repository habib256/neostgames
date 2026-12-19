    include "../../sdk/asm/common/ikbd.i"
    include "../../sdk/asm/common/ym.i"
    include "../../sdk/asm/common/pal.i"
    section text
    ifd RAID
Campagne
.acte
    ; Revenir en mode utilisateur pour les lectures GEMDOS entre les actes.
    pea Demarre
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    tst.w Transition
    beq.s .sortie
    bsr Embarque
    tst.l d0
    beq .acte
.sortie
    clr.w -(sp)
    trap #1
    endc
    include "../../sdk/asm/common/systeme.i"
Demarre
    NgEntreePAL Retour
    NgAligneEcran Ecran,Dos
    move.w #160,X
    ifd ROUTE
    st Solo
    move.w #1,Sens
    move.l #36864,Camera
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,Registre
    move.b Registre,d0
    and.b #$c0,d0
    move.b d0,Ports
    bsr Panorama
    ifd RAID
    bsr FabriquePont
    bsr NouvellePartie
    tst.w Port
    beq.s .accueil
    move.w Butin,Points
    move.w Meilleur,Record
    bra.s SuiteDepart
.accueil
    include "raid/asm/essai.i"
SuiteDepart
    endc
    move.w HorlogeRoute+2,DernierPas
    else
    move.w #246,GX
    move.l d0,a0
    moveq #2,d2
.page
    lea Fond,a1
    move.w #7999,d1
.copie
    move.l (a1)+,(a0)+
    dbra d1,.copie
    dbra d2,.page
    endc
    NgPalette Palette
    move.l #Vertical,$70.w
    ifd RAID
NG_IKBD_ETAT equ 1
    endc
    NgBrancheIkbd Vecteur,Masque,Reception
    ifd DISQUETTE
    tst.w Port
    bne.s Boucle
    bsr Prologue
    endc
Boucle
    ifd RAID
    include "raid/asm/cadence.i"
    else
    ifd ROUTE
    ; Deux trames logiques au plus par dessin, y compris pendant
    ; la composition du fond. Les contacts IKBD restent interruptibles.
    move.w HorlogeRoute+2,d0
    move.w d0,d1
    sub.w DernierPas,d0
    move.w d1,DernierPas
    cmp.w #2,d0
    shs PasRoute
.rejoue
    endc
    endc
    tst.w Action
    bne.s .commandes
    tst.w Charge
    bne.s .commandes
    bsr Oriente
.commandes
    bsr Commandes
    ifd RAID
    bsr GardeEclair
    endc
    tst.b Touches+1
    bne Fin
    tst.w Gel
    beq.s .joue
    subq.w #1,Gel
    ifd RAID
    bra FinPas
    else
    bra.s .dessin
    endc
.joue
    bsr Mouvement
    ifd RAID
    bsr ReposNain
    endc
    bsr Plongeon
    bsr Fente
    bsr ReculG
    bsr Trajet
    ifd ROUTE
    bsr Suivi
    ifd RAID
    bsr Affrontement
FinPas
    move.w SignalVbl,d0
    cmp.w HorlogeJeu,d0
    bne TickRaid
    else
    tst.b PasRoute
    beq.s .dessin
    clr.b PasRoute
    bra .rejoue
    endc
    else
    bsr Sentinelle
    endc
.dessin
    bsr Affiche
    ; Le Shifter peut encore lire l'écran précédent. Trois pages permettent
    ; de préparer la suivante sans réécrire celle en cours de balayage.
    move.l Dos,d0
    lsr.l #8,d0
    ifd ROUTE
    ; Pendant que la VBL présente la page terminée, le processeur
    ; peut déjà travailler sur la troisième page.
.attend
    tst.w EnAttente
    bne.s .attend
    move.w d0,EnAttente
    else
    clr.b Pret
.attend
    tst.b Pret
    beq.s .attend
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    endc
    add.l #32000,Dos
    addq.w #2,Page
    ifd ROUTE
    ; La page prête peut attendre une VBL. Garder séparées la page
    ; balayée, celle du prochain balayage, la file et le dessin.
    cmp.w #8,Page
    blo Boucle
    clr.w Page
    sub.l #128000,Dos
    else
    cmp.w #6,Page
    blo Boucle
    clr.w Page
    sub.l #96000,Dos
    endc
    bra Boucle
Vertical
    ifd RAID
    addq.w #1,SignalVbl
    endc
    ifd ROUTE
    tst.w EnAttente
    beq.s .musique
    movem.l d0/a0,-(sp)
    move.w EnAttente,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    clr.w EnAttente
    movem.l (sp)+,d0/a0
.musique
    bsr Ballade
    else
    st Pret
    endc
    rte

    include "salle/pilote.i"
    include "salle/cache.i"
    ifnd ROUTE
    include "salle/sentinelle.i"
    endc
    include "salle/marteau.i"
    include "salle/saut.i"
    include "salle/duelliste.i"
Mouvement
    ifd RAID
    cmp.w #6,Action
    beq PoseEcu
    endc
    tst.w Canal
    bne Incante
    cmp.w #42,Action
    beq Projette
    cmp.w #22,Action
    bhs Technique
    cmp.w #3,Action
    beq Vol
    tst.w Charge
    bne Arme
    moveq #0,d3
    clr.w Hauteur
    cmp.w #15,Duree
    bhs .anime
    tst.w Action
    bne .deplace
    tst.w Echelle
    bne.s .barreaux
    tst.w Duree
    bne .anime
    tst.b MemoSaut
    beq .deplace
    ifd ROUTE
    bra Impulsion
.barreaux
    bra Impulsion
    else
    move.b Gauche,d0
    or.b Droite,d0
    bne Impulsion
    cmp.w #35,X
    blo Impulsion
    cmp.w #53,X
    bhi Impulsion
.barreaux
    tst.b Haut
    beq.s .monte
    move.b Gauche,d0
    or.b Droite,d0
    bne Impulsion
.monte
    clr.b MemoSaut
    move.w #44,X
    move.w #1,Sens
    moveq #14,d3
    tst.b Bas
    bne.s .descend
    tst.b Haut
    beq.s .posefixe
    cmp.w #64,Echelle
    bhs.s .posefixe
    addq.w #1,Echelle
    bra.s .posefixe
.descend
    subq.w #1,Echelle
.posefixe
    move.w Echelle,Hauteur
    move.w Echelle,Temps
    move.w d3,Etat
    bra .anime
    endc

.deplace
    move.w Action,d3
    cmp.w #4,d3
    bhs .anime
    tst.b Bas
    beq.s .direction
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    bne PasBas
    moveq #5,d3
    bra .anime

.direction
    moveq #0,d0
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    beq .anime
    move.w d0,Marche
    moveq #1,d3
    tst.b Solo
    beq.s .duel
    move.w d0,Sens
.duel
    cmp.w Sens,d0
    bne.s .avance
    tst.w Elan
    beq.s .avance
.course
    add.w d0,d0
    moveq #2,d3
.avance
    bsr Limites
    cmp.w d1,d0
    beq.s .bloque
    tst.b Solo
    bne.s .anime
    cmp.w #1,d3
    beq PasGarde
    bra.s .anime
.bloque
    moveq #0,d3
.anime
    ; Le freinage ne bloque jamais une nouvelle commande. Au retour au
    ; sol, terminer le mouvement du marteau avant de reprendre la garde.
    tst.w d3
    bne.s .controle
    tst.b Amorti
    beq.s .freine
    ifd RAID
    ; Deux tops par pose de réception, interrompus dès une commande.
    moveq #8,d0
    sub.b Amorti,d0
    lsr.w #1,d0
    add.w #60,d0
    else
    moveq #64,d0
    sub.b Amorti,d0
    endc
    move.w d0,Pose
    subq.b #1,Amorti
    clr.w Etat
    rts
.freine
    cmp.w #2,Etat
    beq.s .amorti
    cmp.w #17,Etat
    bne.s .controle
    cmp.w #8,Temps
    bhs.s .controle
.amorti
    moveq #17,d3
.controle
    clr.b Amorti
    cmp.w Etat,d3
    beq.s .suite
    move.w d3,Etat
    clr.w Temps
.suite
    bsr Tempo
    move.w Temps,d0
    cmp.w #5,d3
    bne.s .autre
    ; Fléchir en cinq trames puis rester sous les coups médians.
    cmp.w #4,d0
    blo.s .flexion
    moveq #4,d0
.flexion
    add.w d0,d0
    bra.s .indice
.autre
    cmp.w #17,d3
    beq.s .indice
    lsr.w #1,d0
    tst.w d3
    bne.s .pas
    ifd RAID
    ; Respiration sur 128 tops. Le pas reste lié au déplacement.
    lsr.w #2,d0
    else
    lsr.w #1,d0
    endc
.pas
    cmp.w #1,d3
    beq.s .intercale
    cmp.w #2,d3
    bne.s .indice
.intercale
    btst #0,Temps+1
    beq.s .indice
    add.w #14,d3
.indice
    and.w #15,d0
    lsl.w #4,d3
    add.w d3,d0
    cmp.w #20,Etat
    bne.s .pose
    cmp.w #10,Puissance
    blo.s .pose
    add.w #16,d0
.pose
    move.w d0,Pose
    addq.w #1,Temps
    cmp.w #32,Temps
    blo.s .fin
    clr.w Action
    cmp.w #5,Etat
    bne.s .fin
    move.w #16,Temps
.fin
    rts
Limites
    move.w X,d1
    add.w d1,d0
    cmp.w #35,d0
    bge.s .droite
    moveq #35,d0
.droite
    cmp.w #284,d0
    ble.s .limite
    move.w #284,d0
.limite
    ; Au sol, garder un espace entre les corps si le garde est acculé.
    tst.b Solo
    bne.s .valide
    tst.w Plonge
    bne.s .corps
    cmp.w #14,HauteurPrecedente
    bhs.s .valide
.corps
    move.w GX,d2
    sub.w d0,d2
    bpl.s .distance
    neg.w d2
.distance
    cmp.w #24,d2
    bhs.s .valide
    move.w GX,d4
    sub.w d1,d4
    bpl.s .ancienne
    neg.w d4
.ancienne
    cmp.w d4,d2
    bhs.s .valide
    move.w d1,d0
.valide
    move.w d0,X
    rts

; Éviter les quatre décalages et écritures des groupes transparents.
Groupe macro
    move.l \1(a1),d0
    lsr.l d6,d0
    tst.w d0
    bne.s .plein\@
    addq.l #8,a0
    bra.s .apres\@
.plein\@
    not.w d0
plan set 0
    rept 4
    move.l 12+plan*12+\1(a1),d1
    lsr.l d6,d1
    move.w (a0),d2
    and.w d0,d2
    or.w d1,d2
    move.w d2,(a0)+
plan set plan+1
    endr
.apres\@
    endm

    ifd RAID
    include "raid/asm/marque.i"
    endc
    include "salle/orbe.i"
Affiche
    ifd ROUTE
    ifd RAID
    bsr RetireArc
    bsr PrepareFond
    bsr DessineHorde
    lea Ancien,a3
    adda.w Page,a3
    tst.w Envol
    bne .decor
    btst #2,Protection+1
    bne .decor
    else
    move.w Hauteur,HauteurPrecedente
    bsr PublieRoute
    endc
    else
    bsr EffaceOrbe
    move.w Hauteur,HauteurPrecedente
    bsr EffaceG
    ; Restaurer uniquement l'empreinte laissée sur cette page.
    lea Ancien,a3
    adda.w Page,a3
    move.l Dos,a0
    lea Fond,a1
    adda.w (a3),a0
    adda.w (a3),a1
    moveq #47,d7
.efface
    movem.l (a1),d0-d6/a2/a4-a5
    movem.l d0-d6/a2/a4-a5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.efface
    endc
    move.w X,d6
    cmp.w #27,Etat
    bne.s .ancre
    bsr Allonge
    tst.w Sens
    bpl.s .avance
    neg.w d0
.avance
    add.w d0,d6
.ancre
    sub.w #29,d6
    tst.w Sens
    bpl.s .origine
    subq.w #5,d6
.origine
    move.w d6,d0
    and.w #15,d6
    lsr.w #4,d0
    lsl.w #3,d0
    move.w #SolNain,d1
    sub.w Hauteur,d1
    mulu #160,d1
    add.w d1,d0
    move.w d0,(a3)
    ifd RAID
    Marque 0,2
    endc
    move.l Dos,a0
    adda.w d0,a0
    ifd ROUTE
    tst.w d6
    bne.s .decale
    ; Le cache commun sait aussi retourner les blocs rares au décalage zéro.
    tst.w Sens
    bmi.s .decale
    bsr Aligne
    bra .decor
.decale
    endc
    ifd RAID
    bsr NainRapide
    else
    bsr Prepare
    moveq #47,d7
.ligne
    Groupe 0
    Groupe 2
    Groupe 4
    Groupe 6
    Groupe 8
    lea 60(a1),a1
    lea 120(a0),a0
    dbra d7,.ligne
    endc
    ifd ROUTE
.decor
    bsr Brasero
    bsr DessineOrbe
    ifd RAID
    bsr Etincelles
    bsr Sorties
    bsr Statut
    bsr JaugeRoyale
    bsr Palmares
    bsr PoseArc
    endc
    rts
    else
    bsr DessineG
    bsr Etincelles
    bsr DessineOrbe
    move.l Dos,a0
    lea 176*160+48(a0),a0
    lea Fond+176*160+48,a1
    moveq #96,d1
    cmp.w #10,Charge
    blo.s .menu
    move.w Charge,d0
    sub.w #10,d0
    lsr.w #2,d0
    add.w #24,d0
    bra.s .libelle
.menu
    cmp.w #15,Duree
    blo.s .bande
    move.w Choix,d0
.libelle
    lea Libelles,a1
    mulu #1024,d0
    adda.l d0,a1
    moveq #0,d1
.bande
    moveq #15,d7
.texte
    rept 16
    move.l (a1)+,(a0)+
    endr
    adda.w d1,a1
    lea 96(a0),a0
    dbra d7,.texte
    tst.w Canal
    beq.s .fin
    cmp.w #10,Charge
    blo.s .fin
    lea -2560(a0),a0
    lea NomOrbe,a1
    moveq #15,d7
.nom
    movem.l (a1)+,d0-d3
    movem.l d0-d3,(a0)
    lea 160(a0),a0
    dbra d7,.nom
.fin
    rts
    endc

Fin
    move.w #$2700,sr
    NgStopRaster
    NgDebrancheIkbd Vecteur,Masque
    ifd ROUTE
    NgRendMix Registre
    endc
    NgSortiePAL
Retour
    rts
    ifd ROUTE
    include "traversee/route.i"
    ifd RAID
    include "raid/asm/combat.i"
    include "raid/asm/memoire.i"
    include "raid/asm/nain.i"
    include "raid/asm/envol.i"
    include "raid/asm/legende.i"
    include "raid/asm/sons.i"
    include "raid/asm/partition.i"
    include "raid/asm/regne.i"
    include "raid/asm/roi.i"
    include "raid/asm/campagne.i"
    ifd DISQUETTE
    include "raid/asm/prologue.i"
    endc
    include "raid/asm/kraken.i"
    include "../../sdk/asm/common/pack.i"
    endc
SolNain equ 140
    section data
Palette incbin "out/route.pal"
Horizon incbin "out/horizon.dat"
    ifd RAID
    include "raid/asm/donnees.i"
    else
Arches incbin "out/arches-route.dat"
Village incbin "out/village.dat"
Berges incbin "out/berges.dat"
    endc
    ifd DISQUETTE
Muret incbin "out/rempart.dat",0,1632
ListeC incbin "out/scenes.dat",9000,24480
    else
Muret incbin "out/rempart.dat"
    endc
Vasque incbin "out/torche.dat"
    ifd RAID
Musique incbin "out/pont.mus"
    else
Musique incbin "out/ballade.ym"
    endc
Orbes incbin "out/sort.dat"
    else
    section data
SolNain equ 122
NomOrbe incbin "out/orbe-nom.dat"
Orbes incbin "out/orbes.dat"
    endc
FerLourd incbin "out/lourd.dat"
Fers incbin "out/fers.dat"
    ifnd ROUTE
Palette incbin "out/salle.pal"
Fond incbin "out/salle.dat"
    endc
LignesActives incbin "out/actifs.lig"
    ifnd ROUTE
LignesReserve incbin "out/reserve.lig"
    endc
Actifs incbin "out/actifs.dat"
    ifd ROUTE
Inverse incbin "out/inverse.dat"
Reflets incbin "out/reflets.blc"
BlocsActifs incbin "out/route.blc"
    section bss
    ifd RAID
    include "raid/asm/variables.i"
    endc
HorlogeRoute ds.l 1
Camera ds.l 1
PasRoute ds.w 1
DernierPas ds.w 1
EnAttente ds.w 1
Mesure ds.w 1
Registre ds.b 1
Ports ds.b 1
    else
BlocsActifs incbin "out/actifs.blc"
Reserve incbin "out/reserve.dat"
BlocsReserve incbin "out/reserve.blc"
Libelles incbin "out/gestes.dat"
IndexG incbin "out/garde.idx"
ImagesG incbin "out/garde.dat"
BlocsG incbin "out/garde.blc"
    section bss
    endc
TracesOrbe ds.w 4
Etape ds.w 1
    ifd RAID
Inactif ds.w 1
    endc
QuartTemps ds.w 1
Canal ds.w 1
Energie ds.w 1
Orbe ds.w 1
Cap ds.w 1
VitesseOrbe ds.w 1
Explosion ds.w 1
Lueur ds.w 1
ImageG ds.l 1
TraceG ds.l 3
OffsetG ds.l 3
MancheAvant ds.w 1
Appui ds.w 1
Delai ds.w 1
Marche ds.w 1
Traverse ds.w 1
Rebond ds.w 1
Plonge ds.w 1
PhaseCoup ds.w 1
GX ds.w 1
Face ds.w 1
HauteurPrecedente ds.w 1
Repos ds.w 1
Horloge ds.w 1
ToucheG ds.b 1
Solo ds.b 1
Recule ds.w 1
Vibration ds.w 1
Gel ds.w 1
PointY ds.w 1
Poussee ds.w 1
Eclat ds.w 1
Charge ds.w 1
Puissance ds.w 1
Fenetre ds.w 1
Dernier ds.w 1
Feu ds.b 1
Suivant ds.b 1
Finale ds.b 1
Touche ds.b 1
    even
Vecteur ds.l 1
Cles ds.w 2
Valides ds.w 2
Victime ds.w 1
Courante ds.b 2880
    ifnd ROUTE
Cases ds.b 92160
    endc
Elan ds.w 1
Echelle ds.w 1
Duree ds.w 1
Choix ds.w 1
Masque ds.b 1
Paquet ds.b 1
Manche ds.b 1
    even
Haut ds.b 1
Bas ds.b 1
Gauche ds.b 1
Droite ds.b 1
Precedent ds.b 1
    even
EtatSysteme ds.b 64
Dos ds.l 1
Page ds.w 1
Ancien ds.w 4
X ds.w 1
Sens ds.w 1
Hauteur ds.w 1
Action ds.w 1
Etat ds.w 1
Temps ds.w 1
Pose ds.w 1
Pret ds.b 1
Verrou ds.b 1
MemoSaut ds.b 1
Amorti ds.b 1
Altitude ds.w 1
VitesseY ds.w 1
VitesseX ds.w 1
FractionX ds.w 1
Touches ds.b 128
    ifd ROUTE
Ecran ds.b 128256
    else
Ecran ds.b 96256
    endc
    end
