; Une fiole bleue à la première étape, une rouge aux étapes deux et
; quatre. Aux étapes trois et cinq, laisser en place tout soin non pris.
Flacon dc.w 0
FlaconX dc.w 0
PriseFlacon dc.w 0
Distribue dc.w 0
ReserveVue dcb.w 4,0
PrepareMagie dc.w 0
ToucheMagie dc.b 0
MancheZero dc.b 0
OrageDemande dc.w 0
Tempete dc.w 0
ForceSort dc.w 0
FinSort dc.w 0
TeinteSort dc.l 0
; Encres publiées avec la prochaine page présentée.
TeintePrete dc.l 0
TeinteSuivante dc.l 0
NoirDepart dcb.w 16,0

DeposeFlacon
    tst.w Distribue
    bne.s .fin
    move.w #1,Distribue
    moveq #1,d0
    cmp.w Vague,d0
    bne.s .soin
    addq.w #1,d0
    bra.s .depose
.soin
    btst #0,Vague+1
    bne.s .fin
.depose
    move.w d0,Flacon
    clr.w PriseFlacon
    move.w (a5),FlaconX
    ; La potion d'une vague précédente peut être encore au sol.
    bsr.s EffaceFlacon
.fin
    rts
EffaceFlacon
    move.l #-1,Vues
    move.l #-1,Vues+4
    move.l #-1,Vues+8
    move.l #-1,Vues+12
    rts

Ramasse
    ; Bas seul, immobile. Relâcher, ramper ou subir un coup annule la prise.
    cmp.w #5,Etat
    bne.s .annule
    tst.b Bas
    beq.s .annule
    move.b Gauche,d0
    or.b Droite,d0
    or.b Feu,d0
    or.b Haut,d0
    bne.s .annule
    tst.w Hauteur
    bne.s .annule
    move.w X,d0
    sub.w FlaconX,d0
    add.w #12,d0
    cmp.w #24,d0
    bhi.s .annule
    addq.w #1,PriseFlacon
    cmp.w #10,PriseFlacon
    bhs.s .prend
    rts
.annule
    clr.w PriseFlacon
    rts
.prend
    clr.w PriseFlacon
    cmp.w #1,Flacon
    beq.s .rouge
    cmp.w #3,Mana
    bhs .fin
    addq.w #1,Mana
    move.w #6,TeinteChoc
    move.w Mana,d0
    add.w #27,d0
    move.w d0,Bruit
    bra.s .cueille
.rouge
    move.w Coeurs,d0
    cmp.w VieMaxBram,d0
    bhs.s .fin
    addq.w #1,Coeurs
    tst.w Difficulte
    beq.s .soin
    ; Deux points aux deux niveaux sans soin entre les vagues.
    addq.w #1,Coeurs
    move.w Coeurs,d0
    cmp.w VieMaxBram,d0
    bls.s .soin
    move.w VieMaxBram,Coeurs
.soin
    move.w #13,TeinteChoc
    move.w #13,Bruit
.cueille
    clr.w Flacon
    move.w X,ChocX
    move.w #149,ChocY
    bsr NoteChoc
    bra EffaceFlacon
.fin
    rts

; Poser la dernière ligne de la fiole juste au-dessus des dalles (y=183).
; Repeindre après la restauration des pieds et des chutes sur chaque page.
HautFlacon equ 183-16
DessineFlacon
    ; Pendant le premier répit, un chevron invite à se baisser. Il reste
    ; solidaire de la fiole et partage son effacement sur les trois pages.
    cmp.w #1,Secteur
    bne.s .objet
    tst.w Port
    bne.s .objet
    tst.w Epreuve
    bne.s .objet
    cmp.w #1,Vague
    bne.s .objet
    move.w FlaconX,d0
    subq.w #8,d0
    move.l Dos,a0
    lea (HautFlacon-7)*160(a0),a0
    lea .bas(pc),a1
    moveq #5,d7
    bsr PeintObjet
    bra.s .objet
.bas
    dc.w $e007,0,0,0,0
    dc.w $e007,0,$1998,$1998,$1998, $f00f,0,$0db0,$0db0,$0db0
    dc.w $f81f,0,$0660,$0660,$0660, $fc3f,0,$03c0,$03c0,$03c0
    dc.w $fe7f,0,0,0,0
.objet
    move.w FlaconX,d0
    subq.w #8,d0
    move.l Dos,a0
    lea HautFlacon*160(a0),a0
    lea Objets,a1
    cmp.w #1,Flacon
    beq.s .premier
    lea 160(a1),a1
.premier
    moveq #15,d7
; D0 abscisse signée du bord gauche, D7 hauteur - 1, A0 début de la
; ligne, A1 masque de transparence puis quatre plans de seize pixels.
PeintObjet
    move.w d0,d6
    and.w #15,d6
    tst.w d0
    bmi .gauche
    cmp.w #303,d0
    bhi .droite
    lsr.w #4,d0
    lsl.w #3,d0
    adda.w d0,a0
.ligne
    moveq #0,d1
    move.w (a1)+,d1
    not.w d1
    beq.s .vide
    swap d1
    lsr.l d6,d1
    not.l d1
    move.l d1,d2
    swap d2
    rept 4
    moveq #0,d0
    move.w (a1)+,d0
    swap d0
    lsr.l d6,d0
    and.w d1,8(a0)
    or.w d0,8(a0)
    swap d0
    and.w d2,(a0)
    or.w d0,(a0)+
    endr
    lea 152(a0),a0
    dbra d7,.ligne
.fin
    rts
.vide
    addq.l #8,a1
    lea 160(a0),a0
    dbra d7,.ligne
    rts
; Ne jamais toucher au mot voisin, même avec un masque transparent.
.gauche
    cmp.w #-16,d0
    ble.s .fin
    neg.w d0
    move.w d0,d6
.debut
    move.w (a1)+,d1
    not.w d1
    lsl.w d6,d1
    not.w d1
    rept 4
    move.w (a1)+,d0
    lsl.w d6,d0
    and.w d1,(a0)
    or.w d0,(a0)+
    endr
    lea 152(a0),a0
    dbra d7,.debut
    rts
.droite
    cmp.w #319,d0
    bgt.s .fin
    lea 152(a0),a0
.bout
    move.w (a1)+,d1
    not.w d1
    lsr.w d6,d1
    not.w d1
    rept 4
    move.w (a1)+,d0
    lsr.w d6,d0
    and.w d1,(a0)
    or.w d0,(a0)+
    endr
    lea 152(a0),a0
    dbra d7,.bout
    rts

; Une reprise vaut un cœur doré. Les trois marteaux ne scintillent
; ensemble qu’à pleine réserve. Le défi conserve ses 32 pixels centraux.
AfficheReserve
    move.w Reprises,d0
    lsl.w #2,d0
    or.w Mana,d0
    addq.w #1,d0
    cmp.w #3,Mana
    bne.s .cle
    btst #4,HorlogeJeu+1
    beq.s .cle
    bset #15,d0
.cle
    lea ReserveVue,a1
    adda.w Page,a1
    cmp.w (a1),d0
    beq .finReserve
    move.w (a1),d1
    move.w d0,(a1)
    eor.w d0,d1
    cmp.w #$8000,d1
    beq .magie
    move.l Dos,a0
    lea 2*160+56(a0),a0
    lea Objets+320,a1
    moveq #11,d7
.vie
    move.l (a1)+,(a0)
    move.l (a1)+,4(a0)
    lea 160(a0),a0
    dbra d7,.vie
    lea -12*160+8(a0),a0
    ; Le plafond de neuf reprises tient sur un seul chiffre.
    move.w Reprises,d0
    add.b #'0',d0
    move.b d0,.nombre+1
    lea .nombre(pc),a2
    moveq #1,d7
    bsr TexteVoyage
.magie
    move.l Dos,a0
    lea 2*160+72(a0),a0
    lea Objets+416,a1
    lea ReserveVue,a2
    adda.w Page,a2
    tst.w (a2)
    bpl.s .normal
    lea 96(a1),a1
.normal
    move.w Mana,d5
    bra.s .trois
.finReserve
    rts
.nombre dc.b 'X0'
.trois
    moveq #2,d4
.case
    move.l a1,a2
    move.l a0,a3
    moveq #11,d7
    subq.w #1,d5
    bmi.s .vide
.plein
    move.l (a2)+,(a3)
    move.l (a2)+,4(a3)
    lea 160(a3),a3
    dbra d7,.plein
    bra.s .suite
.vide
    ; La silhouette éteinte rend aussi la capacité visible.
    move.w (a2)+,d1
    or.w (a2)+,d1
    or.w (a2)+,d1
    or.w (a2)+,d1
    clr.w (a3)
    move.w d1,2(a3)
    clr.l 4(a3)
    lea 160(a3),a3
    dbra d7,.vide
.suite
    addq.l #8,a0
    dbra d4,.case
    rts

; D3/D5 : Feu précédent et courant. Conserver les registres d'Armer.
; Z = laisser le geste normal suivre son cours. Bas + Feu immédiat
; reste le coup de pied. Bas seul puis arrière + Feu appelle l'orage.
EssaieMagie
    ; En duo, le port souris et Espace appartiennent à J2.
    ; Bram garde la commande au manche, quel que soit son pilote.
    cmp.w #DeuxJoueurs,EnArene
    beq.s .attente
    move.b ToucheMagie,d0
    move.b MancheZero,d1
    and.b #$80,d1
    or.b Touches+$32,d1
    move.b d1,ToucheMagie
    beq.s .attente
    tst.b d0
    bne.s .attente
    move.w Mana,OrageDemande
.attente
    tst.w Mana
    beq .libre
    ; Garder l'appui pendant un saut ou une frappe. Au sol, la magie
    ; directe prend la priorité sur la garde et la charge, même sans cible.
    tst.w OrageDemande
    beq.s .geste
    tst.w Gel
    bne .libre
    tst.w Hauteur
    bne .libre
    tst.w Echelle
    bne .libre
    tst.w Action
    beq.s .direct
    cmp.w #6,Action
    bne .libre
.direct
    clr.w Action
    clr.w Charge
    bra LanceTempete
.geste
    tst.w VieCible
    beq .libre
    tst.w Action
    bne .annule
    tst.w Charge
    bne.s .annule
    tst.w Gel
    bne.s .annule
    tst.w Canal
    bne.s .annule
    tst.w Hauteur
    bne.s .annule
    tst.b Haut
    bne.s .annule
    tst.w PrepareMagie
    beq.s .bas
    subq.w #1,PrepareMagie
.bas
    tst.b Bas
    beq.s .retour
    tst.b d5
    bne.s .annule
    tst.w MancheAvant
    bne.s .libre
    move.w #16,PrepareMagie
    bra.s .libre
.retour
    tst.b d5
    beq.s .libre
    tst.b d3
    bne.s .annule
    tst.w PrepareMagie
    beq.s .libre
    move.w Sens,d0
    neg.w d0
    cmp.w MancheAvant,d0
    beq.s LanceTempete
.annule
    clr.w PrepareMagie
.libre
    moveq #0,d0
    rts

LanceTempete
    clr.w OrageDemande
    clr.w ArriereReserve
    move.w Mana,ForceSort
    jsr ViseSort
    moveq #13,d0
    bsr NommeCoup
    move.w Mana,d0
    lsl.w #3,d0
    add.w #44,d0
    move.w d0,FinSort
    clr.w Mana
    clr.w PrepareMagie
    clr.w Etape
    clr.w Fenetre
    clr.w DureeReserve
    clr.b Suivant
    clr.b Finale
    clr.b MemoSaut
    clr.w Elan
    clr.w Temps
    clr.w Protection
    clr.w Eclat
    clr.w Foudre
    clr.w DureeChoc
    move.w #42,Etat
    move.w #512,Pose
    clr.w Ruban
    move.w #15,Bruit
    move.l #Crepuscule,TeinteSort
    move.w #1,Tempete
    rts

; Le monde est suspendu du premier geste jusqu'au retour de la lumière.
; Les dégâts ne dépendent pas du nombre de pages effectivement publiées.
TourTempete
    addq.w #1,Tempete
    move.w Tempete,d0
    cmp.w #16,d0
    bhs.s .arme
    lsr.w #1,d0
    add.w #512,d0
    move.w d0,Pose
    rts
.arme
    cmp.w #16,d0
    bne.s .impact
    move.l #NuitSort,TeinteSort
    move.w #14,Bruit
.impact
    cmp.w #24,d0
    bne.s .suite
    move.w #523,Pose
    move.l #EclairSort,TeinteSort
    bsr FrappeTempete
    move.w #21,Bruit
    rts
.suite
    cmp.w #28,d0
    bne.s .chute
    move.l #NuitSort,TeinteSort
.chute
    move.w FinSort,d1
    sub.w d0,d1
    beq.s .fin
    cmp.w #12,d1
    bhi.s .attend
    move.l #Crepuscule,TeinteSort
    lsr.w #2,d1
    move.w #527,d0
    sub.w d1,d0
    move.w d0,Pose
.attend
    rts
.fin
    move.l #Palette,TeinteSort
    clr.w Tempete
    clr.w Pose
    clr.w Etat
    clr.b FrontFeu
    st Feu
    move.w #18,Protection
.reserve
    cmp.w #3,ForceSort
    bne.s .attend
    move.w #1,FoudrePrete
    rts

FrappeTempete
    lea Bande,a5
    tst.w Couronne
    beq.s .foule
    tst.w RoiVie
    beq.s .fin
    bsr ChocEnnemi
    bra BlesseRoi
.foule
    lea CiblesSort,a4
    moveq #3,d7
.adversaire
    cmp.w #SansCible,(a4)+
    beq.s .suite
    movem.l d7/a4-a5,-(sp)
    bsr DistanceG
    bsr ChocEnnemi
    lea .puissance(pc),a0
    move.w ForceSort,d0
    move.b (a0,d0.w),d0
    bsr Degats
    movem.l (sp)+,d7/a4-a5
.suite
    lea TailleG(a5),a5
    dbra d7,.adversaire
.fin
    rts
.puissance dc.b 0,2,4,6
