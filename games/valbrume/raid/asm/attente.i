; Le lanceur a déjà présenté le logo et le pied de page dans l'écran
; physique du TOS. Seul le panneau central change entre les lectures.
; Conserver le logo du menu avant d'emprunter les arches pour le jeu.
EcranAttente dc.l 0
MemoriseTitre
    move.w #2,-(sp)
    trap #14
    addq.l #2,sp
    move.l d0,EcranAttente
RecopieTitre
    move.l EcranAttente,a1
    lea Blason,a0
    moveq #63,d7
    suba.l a6,a6
    ifd CONTINENT
    jsr CopieRoute
    ; Sur le bureau le cartouche est devenu le nom de la destination.
    ; Rétablir ces douze lignes sans emporter une seconde fois le logo.
    lea CartoucheTitre(pc),a1
    lea Blason+49*160+48,a0
    moveq #11,d7
.ligne
    rept 16
    move.l (a1)+,(a0)+
    endr
    lea 96(a0),a0
    dbra d7,.ligne
    rts
CartoucheTitre
    incbin "out/cartouche.dat"
    else
    jmp CopieRoute
    endc

; A1 image de 320 x 108, A2 nom de seize lettres. Le Shifter affiche
; encore le jeu. La pile, les vecteurs du TOS et les banques sont intacts.
VueAttente
    move.l a2,-(sp)
    move.l EcranAttente,a0
    lea 67*160(a0),a0
    moveq #107,d7
    suba.l a6,a6
    jsr CopieRoute
    move.l (sp)+,a2
NomAttente
    move.l EcranAttente,a0
    lea 49*160+48(a0),a0
    moveq #15,d7
    ifd CONTINENT
    ; « THE FIELDS » compte un nombre pair de cases. Les deux autres
    ; noms ont une case vide à droite. Partager ses huit pixels.
    cmpa.l #NomChamps,a2
    beq.s .pair
    move.l a0,-(sp)
    bsr TexteVoyage
    move.l (sp)+,a0
    lea 2*160(a0),a0
    moveq #7,d7
.ligne
    moveq #0,d0
    moveq #7,d6
.groupe
    move.w 2(a0),d0
    move.l d0,d1
    lsr.l #4,d1
    move.w d1,2(a0)
    move.w d1,4(a0)
    move.w d1,6(a0)
    swap d0
    addq.l #8,a0
    dbra d6,.groupe
    lea 96(a0),a0
    dbra d7,.ligne
    rts
.pair
    endc
    bra TexteVoyage

ProchaineVue
    ifd ILES
    cmp.w #Reprise,Epreuve
    bne.s .mer
    rts
.mer
    lea Intact,a1
    lea NomLarge(pc),a2
    bra.s VueAttente
    else
    lea Intact,a1
    lea NomQuais(pc),a2
    bra.s VueAttente
    endc

; Mode utilisateur, juste avant le Fopen. Au démarrage du II, laisser
; la peinture de la couverture jusqu'à la fin du chargement du menu.
PaletteAttente
    ifd ILES
    tst.w AccueilIles
    bne.s .fin
    cmp.w #3,Transition
    bne.s .palette
    ; Le pont du navire écrasera la ville. Son panorama reste dans
    ; les phases inutilisées de la rive durant le combat en mer.
    lea Village+40960,a1
    lea Berges+26624,a0
    moveq #107,d7
    suba.l a6,a6
    jsr CopieRoute
.palette
    lea TeintesMer(pc),a0
    cmp.w #3,Transition
    beq.s .applique
    else
    lea TeintesMer(pc),a0
    cmp.w #1,Transition
    beq.s .applique
    endc
    lea Palette,a0
.applique
    move.l a0,-(sp)
    move.w #6,-(sp)
    trap #14
    addq.l #6,sp
.fin
    rts
TeintesMer
    incbin "out/quais.pal"
NomChamps dc.b '   THE FIELDS   '
NomQuais  dc.b 'VALBRUME HARBOR '
NomLarge  dc.b '  THE OPEN SEA  '
NomEscale dc.b '  ISLAND PORT   '
