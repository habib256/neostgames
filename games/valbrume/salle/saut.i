; Un front sur Haut vaut une seule demande. Les six dernières trames
; avant la réception acceptent déjà la prochaine impulsion.
DemandeSaut
    tst.b MemoSaut
    beq.s .haut
    subq.b #1,MemoSaut
.haut
    tst.b Haut
    bne.s .appui
    clr.b Verrou
    rts
.appui
    tst.b Verrou
    bne.s .fin
    st Verrou
    tst.w Duree
    bne.s .fin
    tst.w Charge
    bne.s .fin
    move.b #6,MemoSaut
.fin
    rts

; Positions et vitesses en seizièmes de pixel. Deux trames de flexion
; avant le décollage, avec conservation du déplacement de la course.
Impulsion
    ifd RAID
    move.w #1,Bruit
    endc
    move.w Sens,Traverse
    clr.w Rebond
    ifd CONTINENT
    clr.w RiposteArc
    endc
    clr.b MemoSaut
    clr.b Amorti
    clr.w Temps
    clr.w FractionX
    clr.w VitesseX
    move.w Echelle,d0
    lsl.w #4,d0
    move.w d0,Altitude
    clr.w Echelle
    move.w #80,VitesseY
    ifd CONTINENT
    tst.w SurCoffre
    beq.s .sol
    ; Depuis le couvercle, 24 pixels de poussée avant la limite du décor.
    clr.w SurCoffre
    move.w #32*16,Altitude
    move.w #60,VitesseY
.sol
    endc
    ifd RAID
    ; La poussée de l'écu couvre 108 pixels en 27 tops. Le saut
    ; garde son arc sans maintenir Haut. L'inversion permet de freiner.
    tst.w DureeBond
    beq.s .normal
    clr.w DureeBond
    move.w #-1,Rebond
    move.w #60,VitesseY
    move.w Sens,d0
    lsl.w #6,d0
    move.w d0,VitesseX
    bra.s .depart
.normal
    endc
    move.w Etat,d0
    cmp.w #1,d0
    beq.s .elan
    cmp.w #2,d0
    bne.s .depart
.elan
    lsl.w #4,d0
    tst.w Marche
    bpl.s .garde
    neg.w d0
.garde
    move.w d0,VitesseX
.depart
    move.w #3,Action
    move.w #3,Etat

Vol
    ; Relâcher freine progressivement. Inverser le manche freine plus
    ; fort, puis le nain repart dans l'autre sens.
    move.w VitesseX,d1
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    beq.s .neutre
    ifd RAID
    tst.w Rebond
    bpl.s .libre
    cmp.w SensBond,d0
    beq.s .integre
    clr.w Rebond
.libre
    endc
    tst.w Rebond
    bne.s .integre
    tst.w d1
    bne.s .pousse
    tst.w Temps
    bne.s .pousse
    move.w d0,d1
    lsl.w #4,d1
.pousse
    move.w d0,d2
    eor.w d1,d2
    bpl.s .accelere
    lsl.w #1,d0
.accelere
    lsl.w #2,d0
    add.w d0,d1
    cmp.w #36,d1
    ble.s .negatif
    moveq #36,d1
.negatif
    cmp.w #-36,d1
    bge.s .sens
    moveq #-36,d1
.sens
    tst.w Plonge
    bne.s .integre
    tst.w d1
    beq.s .integre
    tst.b Solo
    beq.s .integre
    move.w d1,Sens
    bra.s .integre
.neutre
    tst.w Rebond
    bne.s .integre
    tst.w d1
    beq.s .integre
    bmi.s .ralentit
    subq.w #2,d1
    bra.s .integre
.ralentit
    addq.w #2,d1
.integre
    move.w d1,VitesseX
    add.w FractionX,d1
    move.w d1,d0
    asr.w #4,d0
    and.w #15,d1
    move.w d1,FractionX
    tst.w d0
    beq.s .vertical
    bsr Limites
    cmp.w X,d1
    bne.s .vertical
    clr.w VitesseX
    clr.w FractionX
.vertical
    tst.w Plonge
    bne.s .fixe
    ifd RAID
    tst.w Rebond
    bmi.s .fixe
    endc
    bsr Oriente
.fixe
    move.w Temps,d0
    addq.w #1,Temps
    cmp.w #2,d0
    bhs.s .balistique
    addq.w #1,d0
    bra .dessine
.balistique
    move.w VitesseY,d1
    add.w d1,Altitude
    ble .sol
    bsr Casque
    moveq #5,d2
    tst.w Rebond
    bne.s .gravite
    tst.w d1
    ble.s .gravite
    tst.b Haut
    bne.s .gravite
    moveq #15,d2
.gravite
    tst.b Bas
    beq.s .chute
    moveq #20,d2
.chute
    sub.w d2,d1
    cmp.w #-96,d1
    bge.s .vitesse
    moveq #-96,d1
.vitesse
    move.w d1,VitesseY
    ; Les poses suivent la vitesse verticale, même pour un saut court.
    moveq #80,d0
    sub.w d1,d0
    ; Réserver la flexion de réception au contact avec le sol.
    move.w d0,d2
    lsr.w #2,d2
    sub.w d2,d0
    lsr.w #4,d0
    addq.w #3,d0
    cmp.w #11,d0
    bls.s .dessine
    moveq #11,d0
    bra.s .dessine
.sol
    clr.w Rebond
    clr.w Altitude
    clr.w Action
    clr.w Temps
    ifd RAID
    move.b #7,Amorti
    else
    move.b #3,Amorti
    endc
    moveq #12,d0
.dessine
    move.w Altitude,d1
    lsr.w #4,d1
    move.w d1,Hauteur
    add.w #48,d0
    move.w d0,Pose
    rts

; Tester le franchissement du casque par les bottes, en descente seule.
; Le côté de départ reste connu même si le nain a dépassé le centre.
Casque
    tst.b Solo
    bne .fin
    tst.w Rebond
    bne .fin
    tst.w Plonge
    bne .fin
    tst.w d1
    bpl .fin
    cmp.w #34,HauteurPrecedente
    blo .fin
    cmp.w #544,Altitude
    bhi .fin
    move.w X,d0
    sub.w GX,d0
    cmp.w #-16,d0
    blt .fin
    cmp.w #16,d0
    bgt .fin
    move.w #544,Altitude
    move.w #1,Rebond
    ; Environ trente trames de vol. Viser le revers du garde à
    ; quarante pixels de son axe, même après un contact décentré.
    muls #8,d0
    asr.w #4,d0
    move.w Traverse,d2
    muls #21,d2
    sub.w d0,d2
    move.w d2,d0
    move.w d0,VitesseX
    clr.w FractionX
    moveq #65,d1
    move.w #30,Repos
    clr.b Recule
    move.w #2,Gel
.fin
    rts
