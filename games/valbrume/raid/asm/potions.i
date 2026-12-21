; Chaque patrouille laisse une seule fiole. Dix tops accroupi pour la
; recueillir. Tant que la jauge est pleine, le bonus attend sur la route.
Flacon dc.w 0
FlaconX dc.w 0
PriseFlacon dc.w 0
Distribue dc.w 0
ReserveVue dcb.w 4,0
PrepareMagie dc.w 0
ToucheMagie dc.w 0
Tempete dc.w 0
ForceSort dc.w 0
FinSort dc.w 0
TeinteSort dc.l 0

DeposeFlacon
    tst.w Lecon
    bne.s .fin
    tst.w Distribue
    bne.s .fin
    move.w #1,Distribue
    move.w Vague,d0
    and.w #1,d0
    addq.w #1,d0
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
    bhs.s .fin
    addq.w #1,Mana
    move.w #6,TeinteChoc
    move.w #14,Bruit
    bra.s .cueille
.rouge
    cmp.w #8,Coeurs
    bhs.s .fin
    addq.w #1,Coeurs
    tst.w Difficulte
    beq.s .soin
    addq.w #2,Coeurs
    cmp.w #8,Coeurs
    bls.s .soin
    move.w #8,Coeurs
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

; Trois heaumes à gauche du raccourci, trois cristaux à droite.
; Le compteur du défi éventuel occupe les 32 pixels du milieu.
AfficheReserve
    move.w Reprises,d0
    lsl.w #2,d0
    or.w Mana,d0
    addq.w #1,d0
    lea ReserveVue,a1
    adda.w Page,a1
    cmp.w (a1),d0
    beq.s .fin
    move.w d0,(a1)
    move.l Dos,a0
    lea 16*160+48(a0),a0
    lea Objets+320,a1
    move.w Reprises,d5
    bsr .trois
    cmp.w #3,Reprises
    bls.s .sortilege
    move.w Reprises,d0
    add.b #'0',d0
    move.b d0,.nombre+1
    move.l a0,-(sp)
    lea -16(a0),a0
    lea .nombre(pc),a2
    moveq #3,d7
    jsr TexteVoyage
    move.l (sp)+,a0
.sortilege
    move.w Serment,d0
    or.w Epreuve,d0
    bne.s .defi
    lea .sort(pc),a2
    moveq #3,d7
    jsr TexteVoyage
    bra.s .magie
.defi
    lea 16(a0),a0
.magie
    lea Objets+416,a1
    move.w Mana,d5
    bra.s .trois
.fin
    rts
.nombre dc.b 'X4  '
.sort dc.b '  M '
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
    move.b ToucheMagie,d0
    move.b Touches+$32,ToucheMagie
    tst.w Mana
    beq .libre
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
    tst.b ToucheMagie
    beq.s .joystick
    tst.b d0
    beq.s LanceTempete
.joystick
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
    clr.w ArriereReserve
    move.w Mana,ForceSort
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
    cmp.w #6,Lecon
    bne.s .reserve
    st TemoinLecon
    rts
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
    jmp BlesseRoi
.foule
    moveq #3,d7
.adversaire
    tst.w VieG(a5)
    beq.s .suite
    cmp.w #5,ModeG(a5)
    beq.s .suite
    cmp.w #FuiteG,ModeG(a5)
    beq.s .suite
    movem.l d7/a5,-(sp)
    bsr DistanceG
    bsr ChocEnnemi
    lea .puissance(pc),a0
    move.w ForceSort,d0
    move.b (a0,d0.w),d0
    bsr Degats
    movem.l (sp)+,d7/a5
.suite
    lea TailleG(a5),a5
    dbra d7,.adversaire
.fin
    rts
.puissance dc.b 0,2,4,6
