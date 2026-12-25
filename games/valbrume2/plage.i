; La crique. Coordonnées signées au seizième de pixel, origine aux
; semelles de Bram. Un pas par VBL, comme en mer. Aucun accès disque.
; Terrain contient des triplets {gauche,droite,y}, puis {x,bas,haut},
; chaque liste terminée par un zéro, puis trois coquillages en pixels.
Debarque
    clr.w DepartCrique
    bsr PlanResident
    bne.s .prete
    lea Crique,a0
    bsr OuvrePlan
.prete
    bsr MusiqueJeu
    clr.w Trames
    move.w #4,Etat
    bsr RazTerre
    clr.w Etape
    lea Rivage,a0
    move.l a0,EncresTerre
    move.w #282*16,PorteX
    move.w #22*16,PorteY
    move.w #48*16,CoffreX
    move.w #74*16,CoffreY
    move.w #32*16,BramX
    move.w #147*16,BramY
    move.w #24,Elan
    move.w #-38,Chute
    move.w #1,Accoste
    move.w #84*16,SauveX
    move.w #178*16,SauveY
    lea Bestioles(pc),a0
    lea Crabes,a1
    moveq #5,d0
.copie
    move.l (a0)+,(a1)+
    dbra d0,.copie
    ; Deux pointeurs découverts à partir des sentinelles du plan.
    lea Terrain,a0
    bsr Pointeurs
    bsr DebutSalle
    move.w #680,Note
    move.w #10,Duree
    rts
Pointeurs
    move.l a0,Solides
    bsr.s Suivant
    move.l a0,Escaliers
    bsr.s Suivant
    move.l a0,Tresors
    rts
Suivant
    tst.w (a0)
    beq.s .fin
    lea 6(a0),a0
    bra.s Suivant
.fin
    addq.l #2,a0
    rts

; X, vitesse, butées, pied, durée de retrait.
Bestioles
    dc.w 199*16,-9,131*16,224*16,178*16,0
    dc.w 108*16,8,98*16,137*16,126*16,0

PasPlage
    addq.w #1,Temps
    tst.w Etat
    beq .fin
    tst.w Suite
    bne .fin
    bsr PasImpact
    bne .fin
    addq.w #1,TempsPlage
    bsr EntreesTerre
    bsr RendAppuis
.etat
    cmp.w #5,Etat
    blo.s .marche
    addq.w #1,FinPlage
    cmp.w #50,FinPlage
    blo .fin
    move.w Front,d0
    and.w #$c0,d0
    beq .fin
    move.w #10,Suite
    rts
.marche
    tst.w Protection
    beq.s .pas
    subq.w #1,Protection
.pas
    tst.w Abri
    beq.s .meca
    move.w Direction,d0
    and.w #$ce,d0
    beq.s .abri
    clr.w Abri
    bra.s .meca
.abri
    subq.w #1,Abri
.meca
    bsr MecaPas
    bsr RouagesPas
    bsr EnigmePas
    tst.w Accoste
    bne .vol
    tst.l Echelle
    bne .grimpe
    bsr CommandesBram
    move.w Direction,d6
    ; Tolérance de six pas après avoir quitté une planche.
    tst.w Sol
    beq .bord
    move.w #6,BordSaut
    ; Espace permet de sauter même si haut est encore enfoncé.
    btst #6,d6
    bne .course
.echelles
    tst.w Catalogue
    bne .course
    tst.w Geste
    bne .course
    tst.w Garde
    bne .course
    move.b d6,d0
    and.b #15,d0
    cmp.b #3,d0
    bhs .course
    tst.b d0
    beq .course
    tst.w PorteCle
    bne .course
    move.l Escaliers,a0
.cherche
    tst.w (a0)
    beq .course
    move.w BramX,d0
    sub.w (a0),d0
    ; Ne tenir compte de l'élan qu'à l'approche du pied ou du sommet.
    ; En vol ou à l'arrêt, il faut être à portée du barreau.
    move.w d0,d1
    bpl.s .distance
    neg.w d1
.distance
    cmp.w #9*16,d1
    bls.s .hauteur
    cmp.w #14*16,d1
    bhi.s .suite
    tst.w Sol
    beq.s .suite
    move.w Elan,d1
    beq.s .suite
    eor.w d1,d0
    bpl.s .suite
.hauteur
    move.w Sol,d0
    beq.s .attrape
    btst #0,d6
    beq.s .descend
    cmp.w 2(a0),d0
    beq.s .saisit
.descend
    btst #1,d6
    beq.s .suite
    cmp.w 4(a0),d0
    beq.s .saisit
    bra.s .suite
.attrape
    ; Réserver les huit derniers pixels au saut anticipé à la réception.
    move.w BramY,d0
    cmp.w 4(a0),d0
    blt.s .suite
    add.w #8*16,d0
    cmp.w 2(a0),d0
    ble.s .saisit
.suite
    lea 6(a0),a0
    bra .cherche
.saisit
    move.l a0,Echelle
    ; Prendre l'échelle immédiatement. Rattraper l'écart à l'écran
    ; sans déplacer les appuis ni la zone de contact.
    move.w BramX,d0
    sub.w (a0),d0
    move.w d0,RaccordX
    move.w (a0),BramX
    clr.w Elan
    clr.w Chute
    clr.w Sol
    clr.w BordSaut
    clr.w DoublePas
    clr.w Accroupi
    clr.w Course
    clr.w Garde
    clr.w Charge
    bra .grimpe
.bord
    tst.w BordSaut
    beq.s .rattrape
    subq.w #1,BordSaut
    bra.s .course
.rattrape
    ; Un nouvel appui droit vers le haut pendant la descente. Garder
    ; haut pour rebondir, sauter en diagonale ou avec Espace reste libre.
    tst.w Chute
    ble.s .course
    cmp.w #1,d6
    bne.s .course
    btst #0,Front+1
    bne .echelles
.course
    bsr AllureBram
.inertie
    ; Freiner franchement quand le joueur commande le sens opposé.
    ; Au neutre, en garde et pendant une attaque, garder l'inertie
    ; ordinaire. Ne jamais dépasser la vitesse visée par AllureBram.
    moveq #6,d2
    tst.w d0
    beq.s .limitePas
    move.w Elan,d1
    beq.s .limitePas
    eor.w d0,d1
    bpl.s .limitePas
    move.w Geste,d1
    or.w Garde,d1
    bne.s .limitePas
    moveq #16,d2
.limitePas
    bsr MecaAdherence
    sub.w Elan,d0
    cmp.w d2,d0
    ble.s .frein
    move.w d2,d0
.frein
    neg.w d2
    cmp.w d2,d0
    bge.s .appui
    move.w d2,d0
.appui
    add.w d0,Elan
    bsr MecaRebord
    tst.w Elan
    beq.s .saut
    tst.w Sol
    beq.s .saut
    addq.w #1,MarchePas
.saut
    tst.w Demande
    beq.s .vol
    tst.w Geste
    bne.s .vol
    tst.w BordSaut
    beq.s .vol
    clr.w Demande
    clr.w BordSaut
    move.w #-54,Chute
    move.w Sol,d0
    bsr Rebondit
    clr.w Amorti
    clr.w Accroupi
    move.w Combat,SautArme
.bond
    move.w #430,Note
    move.w #10,Duree
.vol
    move.w Elan,d0
    add.w d0,BramX
    cmp.w #32*16,BramX
    bge.s .limite
    move.w #32*16,BramX
.limite
    cmp.w #287*16,BramX
    ble.s .sable
    move.w #287*16,BramX
.sable
    tst.w Etape
    bne.s .gravite
    cmp.w #126*16,BramY
    ble.s .gravite
    tst.w Accoste
    bne.s .gravite
    cmp.w #60*16,BramX
    bge.s .gravite
    ; En tombant du bord gauche des passerelles, laisser Bram descendre
    ; jusqu'à l'eau. Sur le sable, arrêter la course au bord du rivage.
    cmp.w #178*16,Sol
    beq.s .rive
    cmp.w #155*16,BramY
    bge Reprend
    bra.s .gravite
.rive
    move.w #60*16,BramX
.gravite
    move.w BramY,d1
    tst.w Sol
    bne.s .pese
    btst #1,Direction+1
    beq.s .pese
    tst.w Accoste
    bne.s .pese
    addq.w #4,Chute
.pese
    addq.w #3,Chute
    move.w Chute,d0
    add.w d0,BramY
    clr.w Sol
    tst.w d0
    bmi .objets
    ; Balayer la trajectoire verticale des pieds. On traverse les
    ; planches en montant et la première surface en descente arrête Bram.
    move.l Solides,a0
    move.w BramX,d2
.troncon
    tst.w (a0)
    beq .chute
    cmp.w (a0),d2
    blt .autre
    cmp.w 2(a0),d2
    bgt .autre
    move.w 4(a0),d0
    cmpa.l PontCasse,a0
    beq .autre
    cmp.w d0,d1
    bgt .autre
    cmp.w BramY,d0
    bgt .autre
    tst.w Accoste
    beq.s .pose
    cmp.w #178*16,d0
    bne.s .autre
    clr.w Accoste
    clr.w Elan
    move.w #860,Note
    move.w #8,Duree
.pose
    cmp.w #6,Chute
    blt.s .fixe
    btst #1,Direction+1
    bne.s .amortit
    bsr Rebondit
    beq.s .amortit
    move.w d0,BramY
    clr.w BordSaut
    clr.w Demande
    bra .objets
.amortit
    move.w #8,Amorti
    cmp.w #416,Geste
    bne.s .fixe
    clr.w Geste
.fixe
    move.w d0,BramY
    move.w d0,Sol
    clr.w Chute
    bra .objets
.autre
    lea 6(a0),a0
    bra .troncon
.chute
    cmp.w #181*16,BramY
    bgt Reprend
    bra .objets
.grimpe
    move.l Echelle,a0
    clr.w Demande
    move.w Direction,d6
    btst #1,d6
    bne.s .baisse
    ; Saut depuis un barreau. Passer par la même accélération et le
    ; même arc qu'au sol. Seule la montée à son terme valide le palier.
    move.w Front,d0
    and.w #$c0,d0
    beq.s .monte
    clr.l Echelle
    clr.w RaccordX
    clr.w Abri
    move.w #1,Demande
    move.w #1,BordSaut
    bra .course
.monte
    btst #0,d6
    beq.s .objets
    sub.w #16,BramY
    move.w 4(a0),d0
    cmp.w BramY,d0
    blt.s .objets
    move.w BramX,SauveX
    move.w d0,SauveY
    bra.s .sort
.baisse
    ; Bas seul descend à un pixel par pas. Feu permet de glisser,
    ; puis de s'arrêter sur un barreau en relâchant le manche.
    btst #7,d6
    beq.s .lent
    add.w #32,BramY
.lent
    add.w #16,BramY
    move.w 2(a0),d0
    cmp.w BramY,d0
    bgt.s .objets
.sort
    clr.w RaccordX
    clr.l Echelle
    ; Tant que le manche reste neutre à la sortie, le joueur peut
    ; observer la ronde. Le premier mouvement rend les contacts.
    move.w #60,Abri
    bra .pose
.objets
    bsr SuiviBram
    bsr OuvreCoffre
    bsr Recolte
    bsr OublieCharges
    lea Crabes,a2
    bsr Patrouille
    lea Crabes+12,a2
    bsr Patrouille
    tst.w Archer
    beq.s .sortie
    bsr Guette
.sortie
    bsr VaguePas
    bsr RoiPas
    bsr MagmaPas
    bsr PiegesPas
    bsr RangPas
    bsr RetourPas
    bsr EiraPas
    ; La sortie reste barrée tant que la herse n'est pas entièrement
    ; rentrée. Pendant la levée, Bram conserve toutes ses commandes.
    cmp.w #7,Butin
    bne.s .fin
    tst.w Verrou
    bne.s .fin
    cmp.w #32,Levee
    bhs.s .ouverte
    addq.w #1,Levee
    bra.s .fin
.ouverte
    move.w Sol,d0
    cmp.w PorteY,d0
    bne.s .fin
    move.w BramX,d0
    sub.w PorteX,d0
    add.w #8*16,d0
    cmp.w #16*16,d0
    bhi.s .fin
    move.w Etape,d0
    addq.w #1,d0
    cmp.w #10,d0
    bne.s .derniere
    moveq #20,d0
    bra.s .passe
.derniere
    cmp.w #20,d0
    bne.s .passe
    moveq #21,d0
.passe
    move.w d0,Suite
    bsr RetourPorte
    bsr RangSortie
.fin
    rts

; Le verrou répond aux mêmes fenêtres de contact que les crabes.
; Un coup porté depuis le haut de l'échelle touche le coffre à gauche.
OuvreCoffre
    tst.w CoffreOuvert
    bne.s .fin
    move.w CoffreY,d0
    sub.w BramY,d0
    cmp.w #18*16,d0
    bhi.s .fin
    move.w CoffreX,d0
    sub.w BramX,d0
    tst.w Regard
    beq.s .sens
    neg.w d0
.sens
    cmp.w #288,Geste
    bne.s .marteau
    cmp.w #42*16,d0
    bhi.s .fin
    bra.s .contact
.marteau
    add.w #9*16,d0
    cmp.w #43*16,d0
    bhi.s .fin
.contact
    bsr FrappeActive
    beq.s .fin
    cmp.w #4,Etape
    bne.s .ouvre
    btst #0,Butin+1
    beq.s .fin
.ouvre
    st CoffreOuvert
    move.w #220,Note
    move.w #18,Duree
.fin
    rts

Recolte
    move.l Tresors,a1
    move.w BramX,d1
    asr.w #4,d1
    move.w BramY,d2
    asr.w #4,d2
    move.w Butin,d3
    moveq #0,d4
.boucle
    btst d4,d3
    bne.s .suivant
    ; La clé d'une énigme se porte, EnigmePas s'en charge.
    cmp.w #2,d4
    bne.s .coffre
    tst.l Enigme
    bne.s .suivant
.coffre
    cmp.w #1,d4
    bne.s .contact
    tst.w CoffreOuvert
    beq.s .suivant
.contact
    move.w d1,d0
    sub.w (a1),d0
    add.w #10,d0
    cmp.w #20,d0
    bhi.s .suivant
    move.w d2,d0
    sub.w 2(a1),d0
    addq.w #3,d0
    cmp.w #43,d0
    bhi.s .suivant
    bset d4,d3
    move.w d3,Butin
    move.w #142,Note
    move.w #15,Duree
    cmp.w #7,d3
    bne.s .suivant
    move.w #106,Note
    move.w #20,Duree
.suivant
    addq.l #4,a1
    addq.w #1,d4
    cmp.w #3,d4
    blo.s .boucle
    rts

Patrouille
    tst.w 8(a2)
    beq .fin
    tst.w 10(a2)
    beq.s .actif
    bmi.s .dos
    ; Après un étourdissement, laisser Bram finir sa réception et
    ; s'écarter. La garde de Deep Throne suit son propre compte à rebours.
    cmp.w #1,10(a2)
    bne.s .attente
    cmp.w #SalleVagues,Etape
    beq.s .attente
    move.w BramY,d0
    sub.w 8(a2),d0
    add.w #24*16,d0
    cmp.w #36*16,d0
    bhi.s .attente
    move.w BramX,d0
    sub.w (a2),d0
    add.w #24*16,d0
    cmp.w #48*16,d0
    bls .fin
.attente
    subq.w #1,10(a2)
    rts
.dos
    ; Sur le dos après une parade précise, puis de nouveau sur pattes.
    subq.w #1,10(a2)
    cmp.w #$8000,10(a2)
    bne.s .couche
    clr.w 10(a2)
    rts
.couche
    bsr ReculDos
    bsr ContactBram
    bra.s .corps
.actif
    bsr AvanceCrabe
    tst.w Abri
    bne .fin
    tst.w Protection
    bne .fin
    bsr ContactBram
    ; À moins de quinze pixels, le corps et l'écu peuvent toucher
    ; au même pas. Ne pas traiter une seconde fois un contact que
    ; l'écu ou la carapace vient déjà de repousser.
    move.w 10(a2),d0
    or.w Protection,d0
    bne .fin
.corps
    tst.w 8(a2)
    beq .fin
    move.w (a2),d0
    sub.w BramX,d0
    add.w #15*16,d0
    cmp.w #30*16,d0
    bhi.s .fin
    move.w 8(a2),d0
    sub.w BramY,d0
    ; Le sommet du casque est bien plus haut que la carapace.
    ; Laisser passer Bram sur la passerelle située juste au-dessus.
    move.w #4*16,d1
    cmpa.l #Archer,a2
    bne.s .crabe
    cmp.w #36*16,d0
    bhi.s .fin
    move.w #20*16,d1
    bra.s .rebond
.crabe
    cmp.w #11*16,d0
    bhi.s .fin
.rebond
    tst.w Chute
    ble.s .heurte
    cmp.w d1,d0
    blo.s .heurte
    bsr RebondBram
    tst.w 10(a2)
    bmi Elimine
    bsr ImpactFiche
    bsr Assomme
    move.w #280,Note
    move.w #12,Duree
.fin
    rts
.heurte
    tst.w 10(a2)
    bmi.s .fin
    neg.w 2(a2)
Blesse
    ; Un coup interrompu ne doit pas rendre une attaque retardée.
    clr.w FeuRetenu
    clr.w ReversBref
    bsr RangTouche
    ; Après la crique les parcours se resserrent. Deux chocs à encaisser
    ; sur place, au troisième retour au dernier palier.
    tst.w Etape
    beq.s DernierPalier
    addq.w #1,Blessures
    cmp.w #3,Blessures
    bhs.s DernierPalier
    move.w #70,Protection
    move.w #1050,Note
    move.w #16,Duree
    tst.w Sol
    beq.s .fin
    clr.w Elan
    clr.w Charge
    clr.w Garde
    clr.w Course
    clr.w Demande
    move.w #208,Geste
    clr.w TempsGeste
    move.w #16,FinGeste
.fin
    rts
; Une chute compte comme un choc. Blesse a déjà compté le sien.
Reprend
    bsr RangTouche
DernierPalier
    ; Un feu mémorisé avant la chute ne doit pas frapper au réveil.
    clr.w FeuRetenu
    clr.w DelaiCombo
    clr.w ReversBref
    clr.w DoublePas
    clr.w FlecheX
    clr.w Tension
    move.w #70,Recharge
    clr.w Blessures
    clr.w RaccordX
    move.w SauveX,BramX
    move.w SauveY,BramY
    move.w SauveY,Sol
    clr.w Elan
    clr.w Chute
    clr.w Demande
    clr.w Accoste
    clr.l Echelle
    clr.w Charge
    clr.w Garde
    clr.w Course
    clr.w Accroupi
    clr.w Amorti
    move.w #208,Geste
    clr.w TempsGeste
    move.w #32,FinGeste
    move.w #70,Protection
    bsr RecaleCamera
    move.w #1050,Note
    move.w #18,Duree
    rts

; À l'entrée des salles fixes, composer une première vue complète avant
; de lancer l'horloge de jeu. Une fois la page visible, la recopier sans
; redessiner les acteurs. La seconde page hérite des mêmes empreintes.
PrepareSalle
    bsr DessinePlage
    bsr Presente
    move.l Face,a1
    move.l Dos,a0
    move.w #199,d7
    bsr Copie
    lea Empreintes,a0
    lea TaillePage(a0),a1
    rept TaillePage/4
    move.l (a0)+,(a1)+
    endr
    bra CadreMer

; Chaque page garde la cote de sa caméra et les anciennes positions des acteurs.
; Après un défilement, recopier toute la vue. À caméra fixe, ne restaurer
; que les 80 x 48 pixels de Bram et les petits acteurs de cette page.
; A6 reste la page de travail. Aucune opération sur la page balayée.
DessinePlage
    move.l Dos,a6
    move.l a6,a0
    cmp.w #5,Etat
    bhs Panorama
    tst.w Etape
    beq.s .criqueInitiale
    tst.w TempsPlage
    bne.s .installe
    lea Vallee,a1
    move.w #186,d7
    bsr Copie
    bra.s .bande
.criqueInitiale
    cmp.w #4,TempsPlage
    bhi.s .installe
    lea Cadre,a1
    moveq #13,d7
    bsr Copie
.bande
    lea 187*160(a6),a0
    lea Cadre+14*160,a1
    moveq #12,d7
    bsr Copie
.installe
    lea 14*160(a6),a0
    move.w PagePlage,d0
    lea Empreintes,a2
    adda.w d0,a2
    add.w #TaillePage,d0
    cmp.w #2*TaillePage,d0
    blo.s .page
    moveq #0,d0
.page
    move.w d0,PagePlage
    tst.w Etape
    beq.s .crique
    lea Vallee,a1
    moveq #0,d0
    bra.s .position
.crique
    moveq #88,d0
    sub.w Camera,d0
    mulu #160,d0
    lea Vallee,a1
    adda.l d0,a1
.position
    addq.w #1,d0
    move.w (a2),d1
    move.w d0,(a2)+
    move.l a2,Efface
    clr.w CopieFond
    cmp.w d0,d1
    bne .fond
    bsr ImpactEfface
    moveq #47,d7
    move.w (a2)+,d1
    bpl.s .cadreBram
    bclr #15,d1
    addq.w #8,d7
.cadreBram
    lea (a1,d1.w),a3
    lea (a6,d1.w),a0
.bram
    movem.l (a3)+,d0-d6/a4-a5
    movem.l d0-d6/a4-a5,(a0)
    move.l (a3)+,36(a0)
    lea 120(a3),a3
    lea 160(a0),a0
    dbra d7,.bram
.petit
    move.w (a2)+,d1
    beq.s .bas
    ; Bit 0 libre sur une adresse de groupe. Une carapace nécessite
    ; cinq groupes sur 26 lignes, comme le bas de la boîte de Bram.
    bclr #0,d1
    beq.s .petitObjet
    lea (a1,d1.w),a3
    lea (a6,d1.w),a0
    moveq #25,d7
    bra.s .bram
.petitObjet
    moveq #11,d7
    bclr #15,d1
    beq.s .court
    ; Archer à l'échelle de Bram, quatre groupes sur 43 lignes.
    lea (a1,d1.w),a3
    lea (a6,d1.w),a0
    moveq #42,d7
.guetteur
    movem.l (a3),d0-d6/a4
    movem.l d0-d6/a4,(a0)
    lea 160(a3),a3
    lea 160(a0),a0
    dbra d7,.guetteur
    bra.s .petit
.court
    lea (a1,d1.w),a3
    lea (a6,d1.w),a0
.efface
    movem.l (a3),d0-d3
    movem.l d0-d3,(a0)
    lea 160(a3),a3
    lea 160(a0),a0
    dbra d7,.efface
    bra.s .petit
.fond
    st CopieFond
    tst.w Etape
    bne .objets
    lea 14*160(a1),a1
    move.w #172,d7
    bsr Copie
.bas
    tst.w Etape
    bne .objets
    move.w TempsPlage,d6
    lsr.w #1,d6
    and.w #7,d6
    move.w d6,d0
    mulu #352,d0
    lea Cascade,a1
    adda.w d0,a1
    move.w Camera,d0
    mulu #160,d0
    lea 78*160+104(a6),a0
    adda.w d0,a0
    moveq #43,d7
    cmp.w #65,Camera
    bls .chute
    moveq #108,d7
    sub.w Camera,d7
.chute
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)
    lea 156(a0),a0
    dbra d7,.chute
    cmp.w #30,Camera
    bhs .vasques
    move.w TempsPlage,d0
    lsr.w #2,d0
    and.w #15,d0
    mulu #112,d0
    lea Bord,a1
    lea 16*112(a1),a3
    adda.w d0,a1
    move.w Camera,d0
    mulu #160,d0
    lea 157*160(a6),a0
    adda.w d0,a0
    moveq #13,d7
    cmp.w #16,Camera
    bls.s .mer
    moveq #29,d7
    sub.w Camera,d7
.mer
    rept 4
    move.w (a1)+,d4
    movem.l (a3,d4.w),d0-d3
    movem.l d0-d3,(a0)
    lea 16(a0),a0
    endr
    lea 96(a0),a0
    dbra d7,.mer
    cmp.w #19,Camera
    blo.s .objets
.vasques
    ; Deux motifs de seize pixels sur la même ligne. En bas du
    ; parcours, couper le haut des flammes au bord du bandeau.
    move.w TempsPlage,d0
    lsr.w #2,d0
    and.w #7,d0
    lsl.w #8,d0
    lea Vasques,a1
    adda.w d0,a1
    moveq #15,d7
    move.w Camera,d0
    sub.w #34,d0
    bpl.s .entieres
    add.w d0,d7
    lsl.w #4,d0
    suba.w d0,a1
    moveq #0,d0
.entieres
    mulu #160,d0
    lea 14*160+120(a6),a0
    adda.w d0,a0
.flammeches
    move.l (a1)+,(a0)
    move.l (a1)+,4(a0)
    move.l (a1)+,32(a0)
    move.l (a1)+,36(a0)
    lea 160(a0),a0
    dbra d7,.flammeches
.objets
    bsr MagmaEfface
    bsr Lumiere
    bsr DecorsCrique
    bsr MecaDessine
    bsr TapisDessine
    bsr EnigmeSols
    bsr MagmaDessine
    move.w BramY,d0
    asr.w #4,d0
    add.w Camera,d0
    sub.w #44,d0
    mulu #160,d0
    bsr CentreBram
    lsr.w #4,d1
    subq.w #2,d1
    lsl.w #3,d1
    add.w d1,d0
    cmp.w #10,Charge
    blo.s .empreinte
    cmp.w #22*160,d0
    blo.s .empreinte
    sub.w #8*160,d0
    lea 8(a6,d0.w),a0
    bsr JaugeBram
    ; Bit 15 : effacer aussi la jauge sur cette page au tour suivant.
    bset #15,d0
.empreinte
    move.l Efface,a0
    move.w d0,(a0)+
    move.l a0,Efface
    bsr PiegesDessine
    bsr Compteur
    bsr RetourDessine
    move.l Tresors,a2
    moveq #0,d6
.coquille
    move.w Butin,d0
    btst d6,d0
    bne.s .ramassee
    cmp.w #1,d6
    bne.s .visibleObjet
    tst.w CoffreOuvert
    beq.s .ramassee
.visibleObjet
    move.w TempsPlage,d0
    add.w d6,d0
    lea Nacres+120,a1
    cmp.w #10,Etape
    blo.s .lueur
    lea Mine+360,a1
.lueur
    and.w #32,d0
    beq.s .place
    lea 120(a1),a1
.place
    bsr ImageCle
    bne.s .ramassee
    move.w (a2),d0
    move.w 2(a2),d1
    subq.w #6,d1
    bsr PetitActeur
.ramassee
    addq.l #4,a2
    addq.w #1,d6
    cmp.w #3,d6
    bne.s .coquille
    bsr EnigmeLevier
    bsr RessortDessine
    lea Crabes,a2
    bsr DessineCrabe
    lea Crabes+12,a2
    bsr DessineCrabe
    tst.w Archer
    beq.s .heros
    bsr DessineArcher
.heros
    bsr DessineRoi
    bsr ImpactDessine
    move.l Efface,a0
    clr.w (a0)
    bsr AfficheGeste
    cmp.w #38,Protection
    bhs.s .visible
    move.w Protection,d0
    and.w #4,d0
    bne.s .son
.visible
    bsr AnimeBram
    bsr.s CentreBram
    move.w BramY,d2
    asr.w #4,d2
    add.w Camera,d2
    bsr DessineBram
.son
    bsr EclatDessine
    bra SonPlage

; Même pixel pour le masque et pour le rectangle à restaurer sur cette page.
CentreBram
    move.w BramX,d1
    add.w RaccordX,d1
    addq.w #8,d1
    asr.w #4,d1
    rts

; Les trois mots du premier épisode, un pixel par pas. D0 garde
; l'adresse de l'empreinte. Au maximum, alterner ivoire et or.
JaugeBram
    move.w Charge,d3
    moveq #2,d7
.bloc
    moveq #-1,d1
    sub.w #16,d3
    bpl.s .plein
    move.w d3,d2
    neg.w d2
    lsl.w d2,d1
.plein
    move.l a0,a1
    moveq #6,d6
.fond
    clr.l (a1)
    clr.l 4(a1)
    lea 160(a1),a1
    dbra d6,.fond
    move.w #-1,160+4(a0)
    move.w #-1,800+2(a0)
    move.w d1,320+4(a0)
    move.w d1,480+4(a0)
    move.w d1,640+2(a0)
    move.w d1,320(a0)
    move.w d1,480(a0)
    move.w d1,640+4(a0)
    cmp.w #48,Charge
    blo.s .suite
    move.w d1,320+2(a0)
    move.w d1,480+2(a0)
    btst #2,TempsPlage+1
    beq.s .suite
    clr.w 320+2(a0)
    clr.w 480+2(a0)
    move.w d1,640(a0)
.suite
    addq.w #8,a0
    dbra d7,.bloc
    rts

; A6 = page invisible. Restaurer les deux objets après les anciennes
; silhouettes, avant Bram. Détruit D0-D7/A0-A2, aucune zone temporaire.
DecorsCrique
    tst.w CoffreOuvert
    beq.s .portail
    move.w Camera,d0
    mulu #160,d0
    lea 50*160+16(a6),a0
    adda.w d0,a0
    lea Coffres,a1
    tst.w Etape
    beq.s .dessine
    tst.w PlaceCoffre
    beq.s .portail
    move.l a6,a0
    adda.w PlaceCoffre,a0
    lea Vallee+187*160,a1
.dessine
    moveq #23,d7
.coffre
    movem.l (a1)+,d0-d3
    movem.l d0-d3,(a0)
    lea 160(a0),a0
    dbra d7,.coffre
.portail
    tst.w Levee
    beq .fin
    tst.w Etape
    beq.s .crique
    move.l a6,a0
    adda.w PlaceGrille,a0
    lea Vallee+187*160+24*16,a1
    lea Herse,a2
    move.w Levee,d1
    lsl.w #4,d1
    adda.w d1,a2
    moveq #31,d7
    bra.s .ligne
.crique
    ; La herse va de -10 à 21. Sauter les rangées cachées au-dessus
    ; de la ligne 14 et les rangées déjà remontées dans le linteau.
    moveq #24,d0
    sub.w Camera,d0
    bpl.s .coupe
    moveq #0,d0
.coupe
    moveq #31,d7
    sub.w d0,d7
    move.w d0,d1
    add.w Camera,d1
    mulu #160,d1
    lea -10*160+136(a6),a0
    adda.w d1,a0
    lea Herse,a2
    move.w d0,d1
    add.w Levee,d1
    lsl.w #4,d1
    adda.w d1,a2
    lea Herse+32*16,a1
    lsl.w #4,d0
    adda.w d0,a1
.ligne
    movem.l (a1)+,d0-d3
    cmp.w Levee,d7
    blo.s .pierre
    move.l (a2)+,d0
    move.l (a2)+,d1
    and.l #$03ff03ff,d2
    and.l #$03ff03ff,d3
    or.l (a2)+,d2
    or.l (a2)+,d3
.pierre
    movem.l d0-d3,(a0)
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts

DessineCrabe
    tst.w 8(a2)
    beq.s FinPetit
    move.w 10(a2),d0
    ble.s .present            ; négatif : sur le dos, toujours visible
    bsr Clignote
    bne FinPetit
.present
    cmp.w #10,Etape
    blo CrabeDuPort
    lea CrabeDos,a1
    tst.w 10(a2)
    bmi.s .place
    lea Mine,a1
    move.w TempsPlage,d0
    and.w #8,d0
    beq.s .place
    lea 120(a1),a1
.place
    move.w (a2),d0
    lsr.w #4,d0
    move.w 8(a2),d1
    lsr.w #4,d1
    sub.w #12,d1
    tst.w 10(a2)
    bne.s PetitActeur
    bsr PoseScarabee
PetitActeur
    add.w Camera,d1
    cmp.w #14,d1
    blt.s .fin
    cmp.w #175,d1
    bgt.s .fin
    moveq #11,d7
    bra Acteur
.fin
FinPetit
    rts

; La pince d'origine se déploie à portée de Bram. La dernière pose
; accompagne le demi-tour à la butée. Axe de symétrie à x=32, pieds à y=47.
CrabeDuPort
    move.w 8(a2),d2
    lsr.w #4,d2
    add.w Camera,d2
    cmp.w #187,d2
    bhi .fin
    move.w (a2),d1
    lsr.w #4,d1
    move.w d1,d0
    lsr.w #4,d0
    subq.w #2,d0
    lsl.w #3,d0
    move.w d2,d4
    sub.w #26,d4
    mulu #160,d4
    add.w d4,d0
    addq.w #1,d0
    move.l Efface,a0
    move.w d0,(a0)+
    move.l a0,Efface
    move.w 10(a2),d4
    bpl.s .debout
    ; Frétiller d'un pixel pendant la dernière demi-seconde.
    lea CrabeDos,a1
    cmp.w #$8000+24,d4
    bhi .banque
    btst #2,d4
    beq .banque
    eor.w #1,d1
    bra .banque
.debout
    move.w (a2),d4
    sub.w BramX,d4
    moveq #0,d3
    tst.w 2(a2)
    bmi.s .vise
    moveq #1,d3
    neg.w d4
.vise
    tst.w CopieFond
    bne.s .marche
    tst.w Etape
    beq.s .guette
    bsr PoseReaction
    bpl.s .pose
.guette
    moveq #6,d0
    move.w (a2),d5
    cmp.w 4(a2),d5
    ble.s .pose
    cmp.w 6(a2),d5
    bge.s .pose
    ; Après la crique, seule une charge ouvre les pinces.
    tst.w Etape
    bne.s .marche
    cmp.w #54*16,d4
    bhi.s .marche
    move.w BramY,d5
    sub.w 8(a2),d5
    add.w #18*16,d5
    cmp.w #32*16,d5
    bhi.s .marche
    move.w TempsPlage,d0
    lsr.w #2,d0
    and.w #7,d0
    lea PincePort(pc),a0
    move.b (a0,d0.w),d0
    bra.s .pose
.marche
    move.w TempsPlage,d0
    lsr.w #2,d0
    and.w #1,d0
    tst.w CopieFond
    beq.s .pose
    ; Décalages 0, 4, 8 et 12, comme sur les quais du premier Valbrume.
    move.w d1,d4
    and.w #12,d4
    beq.s .aligne
    lsr.w #1,d4
    addq.w #5,d4
    add.w d4,d0
.aligne
    clr.w d1
.pose
    ; Deux profils par pose, décalage d'un pixel à la volée.
    add.w d0,d0
    add.w d3,d0
    add.w d0,d0
    lea Pinces,a1
    adda.w (a1,d0.w),a1
.banque
    lea Carapace,a3
    move.l Efface,a0
    move.w -2(a0),d0
    subq.w #1,d0
    lea (a6,d0.w),a4
    and.w #15,d1
    bne.s .decale
    move.l a4,a0
    movem.l a2-a4,-(sp)
    bra CalqueAligne
.decale
    cmp.w #8,d1
    bhi.s .long
    ; Décalage court : tourner à droite de D1 coûte moins que de tourner
    ; à gauche de 16-D1. Les deux moitiés sortent dans l'ordre inverse.
    move.w d1,d5
.court
    move.w (a1)+,d1
    bmi .fin
    lea (a4,d1.w),a0
    move.w (a1)+,d1
    lea (a3,d1.w),a2
    moveq #-1,d0
    move.w (a2)+,d0
    ror.l d5,d0
    move.l d0,d2
    swap d2
    rept 4
    moveq #0,d1
    move.w (a2)+,d1
    ror.l d5,d1
    and.w d0,(a0)
    or.w d1,(a0)+
    swap d1
    and.w d2,6(a0)
    or.w d1,6(a0)
    endr
    bra .court
.long
    moveq #16,d5
    sub.w d1,d5
.bloc
    move.w (a1)+,d1
    bmi.s .fin
    lea (a4,d1.w),a0
    move.w (a1)+,d1
    lea (a3,d1.w),a2
    moveq #-1,d0
    move.w (a2)+,d0
    rol.l d5,d0
    move.w d0,d2
    swap d0
    rept 4
    moveq #0,d1
    move.w (a2)+,d1
    rol.l d5,d1
    and.w d2,8(a0)
    or.w d1,8(a0)
    swap d1
    and.w d0,(a0)
    or.w d1,(a0)+
    endr
    bra .bloc
.fin
    rts
PincePort dc.b 2,2,3,3,4,4,5,0

; D0 = abscisse centrale (8..311), D1 = ligne haute, D7 = hauteur - 1.
; A1 = lignes masquées de seize pixels. La rotation distribue le masque
; puis chaque plan entre deux groupes voisins. Conserve D6 et A2-A6.
Acteur
    subq.w #8,d0
    move.w d0,d2
    and.w #15,d2
    moveq #16,d5
    sub.w d2,d5
    and.w #$fff0,d0
    lsr.w #1,d0
    mulu #160,d1
    add.w d0,d1
    move.l Efface,a0
    move.w d1,(a0)+
    move.l a0,Efface
    lea (a6,d1.w),a0
.ligne
    moveq #-1,d0
    move.w (a1)+,d0
    rol.l d5,d0
    move.w d0,d2
    swap d0
    rept 4
    moveq #0,d1
    move.w (a1)+,d1
    rol.l d5,d1
    and.w d2,8(a0)
    or.w d1,8(a0)
    swap d1
    and.w d0,(a0)
    or.w d1,(a0)+
    endr
    lea 152(a0),a0
    dbra d7,.ligne
    rts

Compteur
    bsr AfficheRang
    cmp.w #4,Etat
    bne.s .butin
    tst.w Etape
    beq.s .butin
    ; Le haut des salles fixes échappe aux restaurations du décor.
    ; Garder les icônes tant que vie, butin et clé n'ont pas changé
    ; sur cette page. Zéro désigne une page encore vierge.
    move.w Blessures,d0
    lsl.w #4,d0
    or.w Butin,d0
    tst.w PorteCle
    beq.s .etat
    bset #3,d0
.etat
    addq.w #1,d0
    lea EtatIcones,a0
    tst.w PagePlage
    beq.s .page
    addq.l #2,a0
.page
    cmp.w (a0),d0
    beq .fin
    move.w d0,(a0)
    lea Coeurs,a1
    move.w Blessures,d0
    lsl.w #7,d0
    adda.w d0,a1
    lea 3*160+88(a6),a0
    moveq #7,d7
.vie
    movem.l (a1)+,d0-d3
    movem.l d0-d3,(a0)
    lea 160(a0),a0
    dbra d7,.vie
.butin
    move.w Butin,d0
    mulu #384,d0
    lea Icones,a1
    cmp.w #10,Etape
    blo.s .compte
    lea Mine+600,a1
.compte
    adda.w d0,a1
    lea 160+128(a6),a0
    moveq #11,d7
.ligne
    movem.l (a1)+,d0-d6/a4
    movem.l d0-d6/a4,(a0)
    lea 160(a0),a0
    dbra d7,.ligne
    tst.l Enigme
    beq.s .fin
    lea IconeCle,a1
    tst.w PorteCle
    bne.s .cle
    btst #2,Butin+1
    beq.s .place
.cle
    lea 192(a1),a1
.place
    lea 160+144(a6),a0
    moveq #11,d7
.icone
    movem.l (a1)+,d0-d3
    movem.l d0-d3,(a0)
    lea 160(a0),a0
    dbra d7,.icone
.fin
    rts

; Un point de vue au sommet. Les lumières de la mine restent au loin.
Panorama
    lea Vallee,a1
    move.w #199,d7
    bsr Copie
    move.w FinPlage,d0
    lsr.w #1,d0
    and.w #15,d0
    mulu #192,d0
    lea Vallee+32000,a1         ; déplié avec la vue du col
    adda.w d0,a1
    lea 96*160+120(a6),a0
    moveq #23,d7
.feu
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)
    lea 156(a0),a0
    dbra d7,.feu
    bsr Compteur
    move.w FinPlage,d0
    lsr.w #2,d0
    cmp.w #16,d0
    blo.s .victoire
    lsr.w #2,d0
    and.w #7,d0
    add.w #528,d0
    bra.s .vue
.victoire
    add.w #176,d0
.vue
    moveq #72,d1
    move.w #151,d2
    bsr DessineBram

; La voix A ponctue les actions de Bram et la découverte du col.
; Sans bruitage, elle revient à l'accompagnement.
SonPlage
    st BruitA
    clr.b BruitB
    lea $ffff8800.w,a0
    move.b #6,(a0)
    move.b #29,2(a0)
    move.b #10,(a0)
    move.w TempsPlage,d0
    lsr.w #6,d0
    and.w #1,d0
    addq.w #5,d0
    move.b d0,2(a0)
    cmp.w #5,Etat
    bhs.s .fete
    tst.w Tintement
    beq.s .action
    subq.w #1,Tintement
    move.w Tintement,d2
    lsl.w #2,d2
    lea SonMaximum(pc),a1
    move.w (a1,d2.w),d0
    move.w 2(a1,d2.w),d1
    bra.s .frequence
.action
    move.w Duree,d1
    beq .libre
    move.w Note,d0
    move.w d1,d2
    lsl.w #3,d2
    add.w d2,d0
    bra.s .joue
.fete
    move.w FinPlage,d0
    cmp.w #96,d0
    bhs.s .libre
    move.w d0,d2
    and.w #15,d2
    moveq #16,d1
    sub.w d2,d1
    lsr.w #4,d0
    add.w d0,d0
    move.w Air(pc,d0.w),d0
.joue
    clr.b (a0)
    move.b d0,2(a0)
    move.b #1,(a0)
    lsr.w #8,d0
    move.b d0,2(a0)
    tst.w d1
    beq.s .volume
    lsr.w #1,d1
    addq.w #4,d1
    bra.s .volume
.frequence
    clr.b (a0)
    move.b d0,2(a0)
    move.b #1,(a0)
    lsr.w #8,d0
    move.b d0,2(a0)
.volume
    move.b #8,(a0)
    move.b d1,2(a0)
    rts
.libre
    clr.b BruitA
    rts
Air dc.w 213,169,142,126,142,106

; SonMaximum de la première aventure. La voix A joue les mêmes
; périodes à raison de deux tops par dessin, en ordre décroissant.
SonMaximum dc.w 71,7,71,11,71,11,71,15,106,14,142,14,213,13,284,13
