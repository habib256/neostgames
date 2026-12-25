    include "../../sdk/asm/common/ikbd.i"
    include "../../sdk/asm/common/ym.i"
    include "../../sdk/asm/common/pal.i"
    ; Fixer l'ordre texte, données, réserve avant les variables que les
    ; fichiers inclus déclarent eux-mêmes. Les sondes des tests s'y fient.
    section text
    section data
    section bss
    section text
    include "../../sdk/asm/common/systeme.i"

Rayon equ 22
CielBas equ 46              ; première ligne possible d’un éclat de pièce
ChargeMax equ 20            ; 400 ms au rythme PAL
Planage equ 832              ; 3,25 pixels par pas, au-delà de l'allure normale
Troncon equ 7*2048            ; mêmes unités de route aux deux échelles
Grain equ Troncon            ; éclair de passage au large
RetourCote equ 2*Troncon
Accalmie equ RetourCote-1024
Etendue equ 3*Troncon
Approche equ Etendue-320
    include "out/pleins.i"
    include "out/large.i"
    include "out/archers.i"
TailleRelief equ 2368*2
TailleMasques equ 256*4
ReserveVallee equ Relief+TailleRelief+TailleMasques
BaseArc equ 187*160+16*(24+32)
TableArc equ 10*43*4*2

Demarre
    NgEntreePAL Sortie
    NgSauveMix Mix,Ports
    bsr YmMuet
    move.b #7,$ffff8800.w
    move.b Ports,d0
    or.b #$1c,d0            ; A pas de Bram, B choc de la coque, C pluie et ressac
    move.b d0,$ffff8802.w
    NgAligneEcran Pixels,Dos
    move.l d0,a0
    ; La seconde page est l'écran du TOS, déjà réservé hors du programme
    ; et aligné sur 256 octets. Le bureau le redessine à la sortie.
    move.l $44e.w,Face
    moveq #1,d2
.page
    ; Le titre occupe les seize premières lignes. Peint reconstruit tout
    ; le reste avant la première présentation de chacune des deux pages.
    lea Decor+122*160,a1
    move.w #16*40-1,d1
.copie
    move.l (a1)+,(a0)+
    dbra d1,.copie
    move.l Face,a0
    dbra d2,.page
    bsr RechargeEau
    jsr CherchePartage
    move.l Partage,a0
    move.l 2(a0),RangTotal   ; total, puis meilleur total
    move.w 6(a0),Reprise
    move.w 8(a0),Maximum
    clr.w Trames
    move.w #Rayon*256,Demi
    move.w #Rayon*256,AncienDemi
    move.w #20,Pluie
    move.w #-1,Tableau
    NgPalette Palette
    move.l #Vertical,$70.w
NG_IKBD_ETAT equ 1
NG_IKBD_COMPACT equ 1
    NgBrancheIkbd Vecteur,Masque,Reception
Boucle
    tst.b Touches+$19
    beq.s .escape
    cmp.w #1,Etat
    beq.s .pause
    cmp.w #4,Etat
    bne.s .escape
    tst.w Suite
    bne.s .escape
.pause
    jsr PauseJeu
    tst.w d0
    beq.s .escape
    cmp.w #4,Etat
    bne.s .escape
    clr.w RangMontre
    move.w Etape,Suite
    bne.s .escape
    move.w #1,DepartCrique
.escape
    tst.b Touches+1
    beq.s .relache
    tst.b Echap
    bne.s .action
    st Echap
    tst.w Etat
    beq Fin
    bsr Accueil
    bra.s .action
.relache
    clr.b Echap
.action
    tst.w Suite
    bne .charge
    tst.w DepartCrique
    bne .accoste
    tst.w Etat
    beq.s .chapitre
    cmp.w #3,Etat
    beq.s .chapitre
    cmp.w #5,Etat
    blo .normal
.chapitre
    tst.w Etat
    bne.s .codes
    tst.b Touches+$32
    bne.s .modes
    btst #1,Manche
    beq.s .codes
.modes
    jsr TableauDefis
    st Echap
    bra Boucle
.codes
    tst.b Touches+$2e
    beq.s .raccourci
    cmp.w #5,Etat
    beq.s .raccourci
    jsr EntreCode
    st Echap
    bra Boucle
.raccourci
    tst.b Touches+$03
    bne .accoste
    ; La touche 4 mène au pied de la montée.
    tst.b Touches+$05
    beq.s .trois
    cmp.w #5,Etat
    beq.s .quatre
    jsr RangNeuf
    move.w #3000,Maximum
    bra.s .grimpe
.quatre
    sub.w #2500,Maximum
.grimpe
    move.w #21,Suite
    bra .charge
.trois
    tst.b Touches+$04
    beq.s .normal
    ; Au col la touche 3 poursuit la partie, ailleurs elle en ouvre une.
    cmp.w #5,Etat
    beq.s .mines
    jsr RangNeuf
    move.w #5500,Maximum
.mines
    move.w #10,Suite
.charge
    ; Après Deep Throne, la montée est un autre programme.
    cmp.w #22,Suite
    bne.s .tour
    jmp BilanDefi
.tour
    cmp.w #21,Suite
    beq VersMontee
    bsr ChargeEtape
    jsr MusiqueJeu
    cmp.w #4,Etat
    bne.s .plage
    bsr PrepareSalle
    bra.s .plage
.normal
    cmp.w #4,Etat
    bhs.s .plage
    cmp.w #2,Etat
    bne.s .mer
    move.w Temps,d0
    sub.w Arrivee,d0
    cmp.w #180,d0
    blo.s .mer
.accoste
    jsr RangRivage
    bsr Debarque
.plage
    bsr PasPlage
    bsr PasPlage
    tst.w Etat
    beq.s .retour
    bsr DessinePlage
    bra.s .montre
.retour
    ; Accueil a été demandé depuis le col.
    subq.w #2,Temps
.mer
    bsr ChangementDePlan
    tst.w d0
    bne.s .montre
    bsr Pas
    bsr Pas
    bsr CadreNef
    cmp.w #2,PlanMer
    bne.s .proche
    bsr DessineLarge
    bra.s .montre
.proche
    bsr Peint
.montre
    bsr Presente
    jsr Musique
    bra Boucle

Presente
    ; La pluie refroidit la lumière du large. Appliquer la palette
    ; entière pendant le retour vertical pour éviter une coupure.
    move.l EncresTerre,a0
    cmp.w #4,Etat
    bhs.s .palette
    lea Teintes,a0
    cmp.w #1,PlanMer
    beq.s .palette
    lea CielBlanc(pc),a0
    cmp.w #7,Eclair
    bhs.s .palette
    lea CielBleu(pc),a0
    tst.w Eclair
    bne.s .palette
    cmp.w #2,PlanMer
    bne.s .fjord
    lea Teintes+32,a0
    cmp.l #(Accalmie+352)*256,Distance
    blo.s .palette
    lea 32(a0),a0
    cmp.l #(RetourCote-352)*256,Distance
    blo.s .palette
    lea 32(a0),a0
    bra.s .palette
.fjord
    move.w Pluie,d0
    lsr.w #3,d0
    lsl.w #5,d0
    lea Palette,a0
    adda.w d0,a0
.palette
    ; La base est verrouillée à la VBL. Armer la page terminée AVANT
    ; la deuxième VBL évite d'attendre un balayage de plus. Si une petite
    ; scène finit dès la première trame, laisser passer celle-ci d'abord.
    move.w #$2700,sr
    tst.w Trames
    bne.s .prete
.intermediaire
    stop #$2300
    move.w #$2700,sr
    tst.w Trames
    beq.s .intermediaire
.prete
    move.l a0,Couleurs
    move.l Dos,d0
    NgAfficheEcran
    ; Aucune rotation des pages tant que la VBL n'a pas appliqué
    ; la palette correspondante. Une IRQ clavier ne suffit pas.
.attend
    stop #$2300
    move.w #$2700,sr
    tst.l Couleurs
    bne.s .attend
    clr.w Trames
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    move.w #$2300,sr
    rts
Vertical
    addq.w #1,Trames
    bsr Echantillonne
    jsr MusiqueVbl
    tst.l Couleurs
    beq.s .fin
    movem.l d0-d7/a0,-(sp)
    move.l Couleurs,a0
    NgPalette (a0)
    clr.l Couleurs
    movem.l (sp)+,d0-d7/a0
.fin
    rte

VersMontee
    move.l Partage,a0
    move.w #1,(a0)+
    move.l RangTotal,(a0)+
    move.w #22,(a0)+
    move.w Maximum,(a0)
Fin
    move.w #$2700,sr
    NgDebrancheIkbd Vecteur,Masque
    NgRendMix Mix
    NgSortiePAL
Sortie
    rts

Reception
    NgReceptionIkbd Touches,Paquet,Manche,Appui

; Le 68000 exécute deux pas avant chaque dessin. À la VBL intermédiaire,
; garder l'état du port 1 pour le premier pas. Le second relit le port.
; Le bit 6 est libre sur le joystick. Il distingue le neutre de l'absence
; de lecture (menu, démo, changement de banque). Préserve D6.
Echantillonne
    cmp.w #1,Trames
    bne.s .fin
    clr.b DemiManche
    cmp.w #4,Etat
    beq.s .prend
    cmp.w #1,Etat
    bne.s .fin
    cmp.w #1,PlanMer
    beq.s .fin
.prend
    move.l d6,-(sp)
    NgLisManche Manche,Appui
    cmp.w #1,Etat
    bne.s .note
    bsr ClavierMer
.note
    bset #6,d6
    move.b d6,DemiManche
    move.l (sp)+,d6
.fin
    rts

; D6.B = port 1, feu compris. Aucune réutilisation au pas suivant.
LisManche
    move.b DemiManche,d6
    beq.s .direct
    clr.b DemiManche
    bclr #6,d6
    rts
.direct
    NgLisManche Manche,Appui
    rts

; Ajouter les touches au port 1. D6.B contient les directions et le bouton.
; Appelé aussi à la VBL intermédiaire, ne touche à aucun autre registre.
ClavierMer
    tst.b Touches+$4b
    beq.s .est
    bset #2,d6
.est
    tst.b Touches+$4d
    beq.s .haut
    bset #3,d6
.haut
    tst.b Touches+$48
    beq.s .bas
    bset #0,d6
.bas
    tst.b Touches+$50
    beq.s .bouton
    bset #1,d6
.bouton
    tst.b Touches+$39
    bne.s .feu
    tst.b Touches+$1d
    bne.s .feu
    tst.b Touches+$1c
    bne.s .feu
    tst.b Touches+$10
    bne.s .feu
    tst.w SurfAuto
    bne.s .fin
    tst.b Touches+$48
    beq.s .fin
.feu
    bset #7,d6
.fin
    rts

Commandes
    cmp.w #1,Etat
    bne.s .menu
    tst.b DemiManche
    beq.s .entree
    bsr LisManche
    bra.s .etat
.entree
    bsr LisManche
    bsr ClavierMer
.etat
    move.b d6,d0
    and.b #$80,d0
    move.b d0,Feu
    bra .route
.menu
    bsr LisManche
    move.b d6,d0
    or.b Touches+$39,d0
    or.b Touches+$1c,d0
    or.b Touches+$10,d0
    or.b Touches+$1d,d0
    and.b #$80,d0
    move.b Feu,d1
    move.b d0,Feu
    cmp.w #3,Etat
    beq .demo
    tst.w Etat
    bne .neutre
    ; Un seul déplacement par appui, même en tenant le manche incliné.
    moveq #0,d2
    btst #2,d6
    bne.s .gauche
    tst.b Touches+$4b
    beq.s .droiteMenu
.gauche
    subq.w #1,d2
.droiteMenu
    btst #3,d6
    bne.s .droiteChoix
    tst.b Touches+$4d
    beq.s .axe
.droiteChoix
    addq.w #1,d2
.axe
    tst.w d2
    beq.s .patiente
    clr.w Attente
    tst.b AxeMenu
    bne.s .valide
    st AxeMenu
    add.w Choix,d2
    cmp.w #-1,d2
    beq.s .retient
    cmp.w #4,d2
    bls.s .retient
    cmp.w #5,d2
    bne.s .valide
    tst.w Reprise
    beq.s .valide
.retient
    move.w d2,Choix
    bra.s .valide
.patiente
    clr.b AxeMenu
    addq.w #1,Attente
    cmp.w #600,Attente
    bhs .lanceDemo
.valide
    tst.b d0
    beq .neutre
    tst.b d1
    bne .neutre
    tst.w Choix
    ble .lance
    cmp.w #2,Choix
    blo.s .crique
    beq.s .puits
    cmp.w #3,Choix
    beq.s .montee
    cmp.w #4,Choix
    beq.s .lanceDemo
    ; Continuer. La crique a son propre chargement.
    move.w Reprise,d0
    subq.w #1,d0
    move.w d0,Suite
    cmp.w #21,d0
    bne.s .reprise
    move.l Partage,a0
    st 22(a0)
.reprise
    tst.w d0
    bne .neutre
    move.w #1,DepartCrique
    bra .neutre
.puits
    jsr RangNeuf
    move.w #5500,Maximum
    move.w #10,Suite
    bra .neutre
.montee
    jsr RangNeuf
    move.w #3000,Maximum
    move.w #21,Suite
    bra .neutre
.crique
    ; Finir la paire de pas en mer avant de changer de rendu.
    st DepartCrique
    bra .neutre
.lanceDemo
    bsr NouvelleMer
    move.w #3,Etat
    clr.w Choix
    clr.w Chrono
    bra.s .pilote
.demo
    tst.b d0
    beq.s .pilote
    tst.b d1
    beq.s .lance
.pilote
    cmp.l #(Etendue-192)*256,Distance
    bhs Accueil
    moveq #-1,d0
    ; Après la prise de vitesse, la démo borde la voile comme le joueur.
    cmp.w #140,Chrono
    blo.s .route
    ; La démo donne les mêmes impulsions que le joueur.
    and.b #$f0,d6
    move.w Onde,d1
    and.w #255,d1
    sub.w #100,d1
    cmp.w #80,d1
    bhi.s .route
    bset #0,d6
    bra.s .route
.lance
    tst.w EauEcrasee
    beq.s .net
    movem.l d0/d6,-(sp)
    bsr RetourNef
    movem.l (sp)+,d0/d6
.net
    bsr NouvelleMer
    move.w #1,Etat
    clr.w Chrono
    ; Le choix du menu détermine les commandes pour toute la traversée.
    ; Une diagonale en jeu ne doit jamais changer la fonction de Feu.
    tst.w Choix
    bmi.s .surf
    st VerrouFeu
    bra.s .lis
.surf
    move.w #1,SurfAuto
.lis
    bsr ClavierMer
.route
    ; On peut rester sur place. Borner l'affichage à 999,9 secondes.
    cmp.w #49999,Chrono
    bhs.s .temps
    addq.w #1,Chrono
.temps
    moveq #0,d1
    cmp.w #3,Etat
    beq.s .assiste
    tst.w SurfAuto
    bne.s .assiste
    ; Pilotage direct. Le bouton du départ ne charge jamais un saut.
    tst.b d0
    beq.s .arme
    tst.w VerrouFeu
    bne.s .direct
    st d1
    bra.s .direct
.arme
    clr.w VerrouFeu
.direct
    moveq #0,d0
    bra.s .mode
.assiste
    btst #0,d6
    sne d1
.mode
    move.b d0,SousVoile
    move.w #192,d2
    tst.b d0
    beq.s .glisse
    move.w #768,d2
.glisse
    ; En mode Surf, une impulsion haut + feu borde la voile. Tant que le bouton reste
    ; enfoncé, le manche est libre pour l'assiette et le piqué. La même
    ; impulsion appelle un saut : la crête suivante le déclenche si elle
    ; arrive dans les 45 pas. Garder haut enfoncé ne sert qu'une fois.
    tst.w Appel
    beq.s .geste
    subq.w #1,Appel
.geste
    tst.b d0
    beq.s .largue
    clr.w SautLibre
    clr.w ChargeNef
    tst.b d1
    beq .hautLu
    move.w #1,VoileTenue
    tst.b HautMer
    bne .hautLu
    move.w #45,Appel
    bra .hautLu
.largue
    clr.w VoileTenue
    clr.w Appel
    tst.w SurfAuto
    bne.s .hautLu
    ; Une pression en l'air prépare le prochain bond. Seul le lâcher
    ; demande le saut, une fois, avec huit pas de tolérance à la réception.
    tst.w SautLibre
    beq.s .appui
    subq.w #1,SautLibre
.appui
    tst.b d1
    beq.s .lache
    cmp.w #ChargeMax,ChargeNef
    bhs.s .hautLu
    addq.w #1,ChargeNef
    bra.s .hautLu
.lache
    tst.w ChargeNef
    beq.s .hautLu
    move.w ChargeNef,ForceSaut
    clr.w ChargeNef
    move.w #9,SautLibre
.hautLu
    move.b d1,HautMer

.vol
    ; En vol, bas réduit la portance. Avec feu, convertir la chute
    ; en vitesse. Le même geste à quai ou sur l'eau n'a aucun effet.
    clr.w Plongee
    cmp.w #4,Vol
    blo.s .bond
    btst #1,d6
    beq.s .bond
    st Plongee
    tst.b d0
    beq.s .etrave
    move.w #1408,d2
    bra.s .etrave
.bond
    ; Haut et feu ouvrent la voile pour franchir le creux d'un bond.
    ; Rabattre la voile assez tôt pour l'approche du ponton.
    tst.b d0
    beq.s .etrave
    cmp.l #Approche*256,Distance
    bhs.s .etrave
    tst.w VoileTenue
    bne.s .voile
    btst #0,d6
    beq.s .etrave
.voile
    move.w #1152,d2
.etrave
    tst.w Survent
    beq.s .nez
    subq.w #1,Survent
    tst.b d0
    beq.s .nez
    add.w #160,d2
    tst.w RafaleSurf
    beq.s .nez
    subq.w #1,RafaleSurf
    add.w #256,d2
.nez
    bsr Glisse
    move.w Allure,d1
    ext.l d1
    add.l d1,Distance
    tst.w d1
    bpl.s .avance
    ; On peut revenir jusqu'au début du plan chargé. Le précédent a
    ; déjà cédé sa mémoire à la vue courante et à ses tables de houle.
    moveq #0,d2
    tst.w PlanMer
    beq.s .depart
    move.l #Grain*256,d2
    cmp.w #2,PlanMer
    beq.s .depart
    move.l #RetourCote*256,d2
.depart
    cmp.l Distance,d2
    blt.s .navigation
    move.l d2,Distance
    clr.w Allure
    bra.s .navigation
.avance
    ; Chaque plan se termine exactement à sa borne, même si la dernière
    ; enjambée la dépasse. Garder l'allure pendant le changement de caméra.
    move.l #Grain*256,d2
    tst.w PlanMer
    beq.s .borne
    move.l #RetourCote*256,d2
    cmp.w #2,PlanMer
    beq.s .borne
    move.l #Etendue*256,d2
.borne
    cmp.l Distance,d2
    bhi.s .navigation
    move.l d2,Distance
    cmp.w #3,PlanMer
    bne.s .navigation
    move.w #2,Etat
    move.w Temps,Arrivee
    clr.w Allure
    bra.s .neutre
.navigation
    cmp.w #3,Etat
    bne.s .manuel
    cmp.w #Planage,Allure
    bhs.s .neutre
    ; En vol, viser l'horizontale. L'écart à la mer ne donne plus
    ; d'indication d'assiette quand toute la coque a quitté la vague.
    move.w Pente,d2
    tst.w Vol
    bne.s .piloteVol
    move.w Proue,d2
    sub.w EauAvant,d2
.piloteVol
    asr.w #6,d2
    cmp.w #16,d2
    bgt.s .autoPoupe
    cmp.w #-16,d2
    bge.s .poids
    moveq #-16,d2
    bra.s .poids
.autoPoupe
    moveq #16,d2
    bra.s .poids
.neutre
    moveq #0,d2
    bra.s .poids
.manuel
    moveq #0,d2
    btst #2,d6
    beq.s .droite
    moveq #16,d2
.droite
    btst #3,d6
    beq.s .barre
    moveq #-16,d2
.barre
    ; À pleine barre en huit pas. Au lâcher ou en contre-braquage,
    ; revenir au milieu en quatre pas au plus, sans dépasser le neutre.
    move.w Assiette,d1
    beq.s .pousse
    tst.w d2
    beq.s .recentre
    move.w d1,d0
    eor.w d2,d0
    bpl.s .pousse
.recentre
    tst.w d1
    bmi.s .remonte
    subq.w #4,d1
    bpl.s .note
    bra.s .centre
.remonte
    addq.w #4,d1
    ble.s .note
.centre
    moveq #0,d1
    bra.s .note
.pousse
    sub.w d1,d2
    cmp.w #2,d2
    ble.s .inverse
    moveq #2,d2
.inverse
    cmp.w #-2,d2
    bge.s .ajuste
    moveq #-2,d2
.ajuste
    add.w d2,d1
.note
    move.w d1,Assiette
    rts
.poids
    sub.w Assiette,d2
    beq.s .retour
    bmi.s .baisse
    addq.w #1,Assiette
    rts
.baisse
    subq.w #1,Assiette
.retour
    rts

Accueil
    jsr QuitteDefi
    cmp.w #4,Etat
    blo.s .verifie
    ; Le même appui qui ferme le col ne doit pas valider le menu.
    st Feu
    move.w #2,RetourPlage
.verifie
    tst.w EauEcrasee
    beq.s .mer
    bsr RetourNef
.mer
    bsr NouvelleMer
    clr.w Etat
    clr.w DepartCrique
    clr.w Etape
    clr.w Suite
    ; Une direction gardée en quittant la mer ne choisit ni Surf ni Beach.
    st AxeMenu
    clr.w Choix
    clr.w Attente
    clr.w Chrono
    clr.w Allure
    rts

    include "flottaison.i"
    include "large.i"
    include "chenal.i"
    include "grain.i"
    include "dessin.i"
    include "signal.i"
TaillePage equ 32
    include "plage.i"
    include "bram.i"
    include "gestes.i"
    include "campagne.i"
    include "archers.i"
    include "contre.i"
    include "impact.i"
    include "reaction.i"
    include "rang.i"
    include "mecanismes.i"
    include "rouages.i"
    include "vagues.i"
    include "gardiens.i"
    include "magma.i"
    include "salles.i"
    include "retour.i"
    include "musique.i"
    include "scarabee.i"
    include "eira.i"
    include "cap.i"
    include "enigmes.i"
    include "partage.i"
    include "pause.i"
    include "defis.i"
    include "pilotage.i"
    section data
    include "out/cartes.i"
Atlas   incbin "out/cartes.bin"
Mine    incbin "out/mines.bin"
Coeurs  incbin "out/coeurs.bin"
Guetteurs incbin "out/archers.bin"
Traits  incbin "out/fleches.bin"
Palette incbin "out/palette.bin"
Gouttes incbin "out/pluie.bin"
Filets  incbin "out/filets.bin"
Houle   incbin "out/houle.bin"
Caps    incbin "out/cretes.bin"
Levres  incbin "out/levres.bin"
CoteMer incbin "out/cote.bin"
Ocean   incbin "out/ocean.bin"
Decor   incbin "out/decor.bin"
Teintes incbin "out/teintes.bin"
Furie   incbin "out/furie.bin"
CielDense incbin "out/large.bin"
IconeCle incbin "out/cle.bin"
Vagues  incbin "out/vagues.bin"
Mousse  incbin "out/mousse.bin"
ObjetsMer incbin "out/chenal.bin"
Piliers incbin "out/balises.bin"
Roches  incbin "out/roches.bin"
Foudre  incbin "out/foudre.bin"
Avis    incbin "out/avis.bin"
EauDense incbin "out/eau.bin"
Quai    incbin "out/quai.bin"
Ombres incbin "out/ombre.bin"
Ressac incbin "out/ressac.bin"
Angles incbin "out/angles.bin"
Impact incbin "out/gerbe.bin"
Feux    incbin "out/feu.bin"
Chiffres incbin "out/temps.bin"
Nef     incbin "out/nef.bin"
Rivage  incbin "out/rivage.bin"
Crique  incbin "out/crique.dense"
Pinces  incbin "out/pinces.bin"
Carapace incbin "out/crabe.bin"
Cascade incbin "out/cascade.bin"
Bord    incbin "out/bord.bin"
Vasques incbin "out/braseros.bin"
Terrain incbin "out/terrain.bin"
Cadre   incbin "out/cadre.bin"
Conseils incbin "out/aide.bin"
Coffres incbin "out/coffres.bin"
Herse   incbin "out/herse.bin"
NomsGestes incbin "out/gestes.bin"
Petites incbin "out/petites.bin"
    even
Nacres  incbin "out/coquilles.bin"
Icones incbin "out/butin.bin"
    even
; Toujours en dernier : colis.rb retire ces banques du paquet et le
; lanceur les remet en place, pour ce programme comme pour la montée.
Images  incbin "out/bram.bin"
Lignes  incbin "out/lignes.bin"
Motifs  incbin "out/motifs.bin"
Masques incbin "out/masques.bin"
    even

    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Vecteur ds.l 1
Masque ds.b 1
Mix ds.b 1
Ports ds.b 1
Paquet ds.b 1
Manche ds.b 1
Appui ds.b 1
DemiManche ds.b 1
Touches ds.b 128
Feu ds.b 1
Echap ds.b 1
MemeSalle ds.b 1
    even
Trames ds.w 1
Temps ds.w 1
Couleurs ds.l 1
Dos ds.l 1
Face ds.l 1
Pluie ds.w 1
Vent ds.w 1
ToucheR ds.b 1
Sec ds.b 1
Cretes ds.w 21
Bandeau ds.l 1
VueMer ds.l 1
Tableau ds.w 1
Reste ds.w 1
Etat ds.w 1             ; 0 menu, 1 jeu, 2 quai, 3 démo, 4 à pied, 5 col
Choix ds.w 1            ; -1 surf, 0 mer, 1 crique, 2 mines, 3 montée, 4 démo, 5 continuer
AxeMenu ds.b 1              ; non nul jusqu'au retour de l'axe au neutre
    even
DepartCrique ds.w 1
Attente ds.w 1
Courant ds.l 1
PageBord ds.l 1             ; adresse de la première page au changement de plan
CacheBord ds.w 2*7          ; sept valeurs déjà dessinées sur chaque page
PageCiel ds.w 1
Traces ds.l 1
Ciels ds.b 2*512
DebutMer
PlanMer ds.w 1              ; 0 phare, 1 illustration, 2 large, 3 île
PauseMer ds.w 1
Ampleur ds.w 1
AppuiMer ds.w 1
Appel ds.w 1                ; pas restants pour prendre la prochaine crête
HautMer ds.b 1
SousVoile ds.b 1            ; voile effectivement tendue
SurfAuto ds.w 1             ; choix explicite au menu
VerrouFeu ds.w 1            ; ignorer le bouton de validation jusqu'au neutre
VueFine ds.w 1              ; zone de débattement de la nef en Q8.8
Planeur ds.w 1              ; envol depuis la lèvre, jusqu'au premier contact
DecalageVue ds.w 1          ; vue commune aux vagues et objets, au pixel
EcumeVue ds.w 1             ; premier plan après parallaxe, en Q8.8
DecalageNef ds.w 1          ; arrondi du sprite seul, en pixels
BlocNef ds.w 1              ; décalage arrondi en octets pour les effets
SautLibre ds.w 1            ; pas restants pour le saut direct
ChargeNef ds.w 1            ; appui maintenu, en pas de 20 ms
ForceSaut ds.w 1            ; charge au lâcher, y compris au saut tamponné
DetenteNef ds.w 1           ; frein réduit pendant la sortie de l'eau
AlerteSaut ds.w 1           ; conseil de saut direct, zéro hors de la fenêtre
Accord ds.w 1
Voilure ds.w 1
VoileTenue ds.w 1
Immersion ds.w 1
Calage ds.w 1
Distance ds.l 1
Onde ds.w 1
Survent ds.w 1
Pieces ds.w 1
Parfaits ds.w 1
Surfs ds.w 1
Serie ds.w 1
Chaine ds.w 1
ProchainSurf ds.w 1
RecordRoute ds.w 1
RafaleSurf ds.w 1
EssaisSurf ds.w 1
Plongee ds.w 1
DepartVol ds.w 1
BarreVol ds.w 1              ; gestes de ce vol, bits 1 et 3 du manche
Conseil ds.w 1               ; 0 libre, 2 piqué, 8 vers l'avant
Bris ds.w 1
Esquives ds.w 1             ; requins passés sous la quille
Heurts ds.w 1
Eclair ds.w 1
Tonnerre ds.w 1
Orages ds.w 1
MessageMer ds.w 1
DureeMer ds.w 1
Timbre ds.w 1
SonMer ds.w 1
Reflet ds.w 1
Scintille ds.w 1
Balises ds.w 2*5            ; type, borne, x, y, contact pour le bois et la roche
Prises ds.b 64
FinMer
RecordSurf ds.w 1
Chrono ds.w 1
Arrivee ds.w 1
Allure ds.w 1               ; déplacement signé par pas en Q8.8
Assiette ds.w 1
Phase ds.w 1
RetourMer ds.w 1
Ecume ds.w 1
Demi ds.w 1
AncienDemi ds.w 1
Poupe ds.w 2
EauArriere ds.w 1
Proue ds.w 2
EauAvant ds.w 1
Hauteur ds.w 1
AncienY ds.w 1
EauMilieu ds.w 1
Pente ds.w 1
PenteVue ds.w 1
Quille ds.w 1
Vol ds.w 1
Gerbe ds.w 1
Choc ds.w 1
Crete ds.w 1
RetourPlage ds.w 1
Escaliers ds.l 1
Tresors ds.l 1
Etape ds.w 1
Suite ds.w 1
EncresTerre ds.l 1
Solides ds.l 1
PorteX ds.w 1
PorteY ds.w 1
CoffreX ds.w 1
CoffreY ds.w 1
PlaceCoffre ds.w 1
PlaceGrille ds.w 1
EauEcrasee ds.w 1
Vallee
Clapot ds.b TailleClapot
Menu ds.b 10560
Cap ds.b 6720
Embruns ds.b Relief-(Embruns-Vallee)
    ; 2 048 hauteurs, 320 points de garde puis les masques de huit pixels.
    ds.b TailleRelief
DemiMasques ds.b TailleMasques
TempsPlage ds.w 1
ManetteAide ds.w 1
TempsAide ds.w 1               ; jauge de combat de la frise, hors simulation
TempsPiege ds.w 1
PontCasse ds.l 1
VanneBasse ds.w 1
VerrouVanne ds.w 1
TempsLave ds.w 1
Lave ds.w 1
LigneLave ds.w 2
RoiVie ds.w 1
RoiTemps ds.w 1
RoiPose ds.w 1
RoiOnde ds.w 1
RoiHaut ds.w 1
RoiType ds.w 1
RoiSuite ds.w 1
RoiChute ds.w 1
RoiRetour ds.w 1
RoiOuvert ds.w 1
AvisParade ds.w 1
BramX ds.w 1
BramY ds.w 1
RaccordX ds.w 1
Elan ds.w 1
Chute ds.w 1
Sol ds.w 1
Echelle ds.l 1
SauveX ds.w 1
SauveY ds.w 1
Regard ds.w 1
MarchePas ds.w 1
BordSaut ds.w 1
Demande ds.w 1
Protection ds.w 1
Blessures ds.w 1
Abri ds.w 1
Accoste ds.w 1
Butin ds.w 1
CoffreOuvert ds.w 1
Levee ds.w 1
Verrou ds.w 1              ; non nul : la herse attend la fin d'une vague
Crabes ds.w 12
Archer ds.w 6                ; même fiche que Patrouille, vitesse nulle
SensArc ds.w 1
Tension ds.w 1
Recharge ds.w 1
FlecheX ds.w 1
FlecheY ds.w 1
VitesseTrait ds.w 1
Note ds.w 1
Duree ds.w 1
FinPlage ds.w 1
Camera ds.w 1
Pose ds.w 1
DepartBram ds.w 1
LignesBram ds.w 1
Direction ds.w 1
Front ds.w 1
Course ds.w 1
Freinage ds.w 1
DoublePas ds.w 1
DernierPas ds.w 1
Accroupi ds.w 1
Amorti ds.w 1
Repos ds.w 1
Charge ds.w 1
Puissance ds.w 1
Tintement ds.w 1
Garde ds.w 1
ReversBref ds.w 1            ; pas pendant lesquels lâcher l'écu frappe
Combo ds.w 1                 ; rang du prochain coup, fois quatre
DelaiCombo ds.w 1
FeuRetenu ds.w 1             ; feu et direction au moment de la commande
Geste ds.w 1
TempsGeste ds.w 1
FinGeste ds.w 1
ChoixGeste ds.w 1
Catalogue ds.w 1
Combat ds.w 1
SautArme ds.w 1
RestaureAide ds.w 1
LibellesPage ds.l 2          ; adresse de la consigne fixe de chaque page
EtatIcones ds.w 2            ; cœurs, trésors et clé de chaque page
PagePlage ds.w 1
Efface ds.l 1
CopieFond ds.w 1
; Caméra, Bram, trésors, ennemis, projectiles, pièges, fin.
Empreintes ds.b 2*TaillePage
Pixels ds.b 32256
