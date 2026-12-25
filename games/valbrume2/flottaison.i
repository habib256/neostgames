; Un pas par VBL PAL. Positions en Q8.8 autour des cotes 140 et 120, y vers le
; bas. Dans le repère du bateau le milieu reste en x=144. Demi est donc
; l'abscisse de l'étrave, et -Demi celle de la poupe. La vitesse de
; translation du repère (Allure) est indépendante du tangage.
; Détruit D0-D7/A0-A3. Pas d'allocation dans le solveur.
Pas
    addq.w #1,Temps
    move.l Distance,-(sp)
    bsr Commandes
    tst.w DetenteNef
    beq.s .houle
    subq.w #1,DetenteNef
.houle
    bsr RegleHoule
    move.l Distance,d0
    sub.l (sp)+,d0
    ; Aux bornes, le dernier pas peut être plus court que l'allure.
    ; La démo et la marche sous voile gardent leur train de houle.
    cmp.w #1,Etat
    bne.s .vent
    tst.b SousVoile
    beq.s .distance
.vent
    move.w Allure,d0
    ext.l d0
.distance
    move.w #5*256,Immersion
    move.w #392,d1
    cmp.w #2,PlanMer
    bne.s .marche
    ; Allure et Distance restent en unités du fjord. Diviser seulement
    ; la translation de la caméra, le déferlement a sa propre vitesse.
    divs #3,d0
    move.w #640,Immersion
    move.w #427,d1
.marche
    add.w d0,Phase
    add.w d1,Phase
    add.w d0,RetourMer
    sub.w #128,RetourMer
    ; Le déplacement réel est absorbé sur 48 pixels avant que la
    ; caméra suive. Ne jamais recentrer au neutre ni en changeant de sens.
    cmp.w #1,Etat
    bne.s .ecume
    tst.w SurfAuto
    bne.s .ecume
    move.w VueFine,d2
    add.w d0,d2
    cmp.w #16*256,d2
    ble.s .arriere
    move.w #16*256,d2
.arriere
    cmp.w #-Clairance,d2
    bge.s .vue
    move.w #-Clairance,d2
.vue
    move.w d2,VueFine
.ecume
    ; Même train de vagues, un quart plus rapide au premier plan.
    ; Inclure aussi la propagation propre, sinon le courant proche
    ; s'inverse avant la lame porteuse lors d'un freinage.
    add.w d1,d0
    add.w d0,Ecume
    asr.w #2,d0
    add.w d0,Ecume
    ; Déplier la phase sous la quille sur tout le trajet. Le front de
    ; chaque lame emporte son arc de pièces. Les balises suivent Distance.
    lea Houle,a2
    lea 576*2(a2),a3
    moveq #0,d0
    move.b Phase,d0
    tst.w Etat
    beq.s .mouillage
    add.b #144,d0
    sub.b Onde+1,d0
    ext.w d0                 ; delta négatif en marche arrière
    add.w d0,Onde
    move.w Onde,d0
    sub.w #144,d0
    lea Vallee+Relief,a2
    and.w #2047,d0
    bra.s .avance
.mouillage
    move.w #256,Ampleur
    lea 448*2(a3),a3
.avance
    add.w d0,d0
    adda.w d0,a2
    move.b RetourMer,d0
    and.w #127,d0
    add.w d0,d0
    adda.w d0,a3
    move.l a3,Courant
    bsr Traverse

    move.w #288,d0
    bsr Niveau
    ; Le changement d'échelle n'est pas une chute dans l'eau. Poser
    ; la quille au niveau local et annuler la vitesse verticale initiale.
    tst.w Calage
    beq.s .pret
    clr.w Calage
    lea Poupe,a0
    moveq #8,d1
.cale
    move.w d0,(a0)+
    dbra d1,.cale
.pret
    lea Hauteur,a0
    bsr Poussee
    move.w d0,Quille
    move.w Demi,d7
    add.w #128,d7
    lsr.w #8,d7
    add.w d7,d7
    bsr Tremplin
    lea Poupe,a0
    ; Rappel de la carène et frein de rotation. Appliquer le couple
    ; symétriquement pour ne pas déplacer le centre de masse.
    move.w Pente,d6
    asr.w #7,d6
    tst.w Vol
    beq .appui
    ; En vol manuel, droite règle la portée. La proue accompagne
    ; la trajectoire, se remet à plat au sommet puis suit la descente.
    tst.b SousVoile
    bne.s .levier
    tst.w Crete
    beq.s .levier
    move.w Hauteur,d1
    sub.w AncienY,d1
    move.w #7*256,d3
    cmp.w #2,PlanMer
    bne.s .vise
    asr.w #1,d1
    move.w #3*256,d3
.vise
    move.w Pente,d6
    sub.w d1,d6
    asr.w #4,d6
    move.w Proue,d1
    sub.w Proue+2,d1
    sub.w Poupe,d1
    add.w Poupe+2,d1
    asr.w #4,d1
    add.w d1,d6
    bra .bras
.levier
    ; Moins de rappel en l'air. Laisser à Bram la moitié du levier pour
    ; épouser la pente de la crête suivante. Le nez retombe après l'apogée.
    asr.w #2,d6
    move.w Assiette,d1
    asr.w #1,d1
    add.w d1,d6
    move.w Hauteur,d1
    cmp.w AncienY,d1
    blt.s .couple
    ; En planage, la voile maintient le nez face à la vague suivante.
    cmp.w #Planage,Allure
    bge.s .couple
    subq.w #6,d6
    bra.s .couple
.appui
    add.w Assiette,d6
.couple
    ; Raidissement progressif au-delà de 27 degrés, même si le joueur
    ; maintient le manche à fond pendant toute la descente.
    move.w #10*256,d3
    cmp.w #2,PlanMer
    beq.s .orage
    ; En vol près des côtes, le vent ramène la nef vers une assiette
    ; de surf quand Bram appuie sur la barre. La hauteur de la houle
    ; règle l'angle, sans examiner la prochaine crête. Au neutre on
    ; retrouve le tangage libre.
    tst.w Vol
    beq .bras
    tst.w Voilure
    beq .bras
    move.w Assiette,d1
    beq .bras
    move.w Ampleur,d3
    lsl.w #2,d3
    add.w #240,d3
    tst.w d1
    bpl.s .cible
    neg.w d3
.cible
    ; Couple proportionnel à l'écart, borné à ±8. Amortir le
    ; tangage avec la différence de vitesse des deux flotteurs.
    add.w Pente,d3
    asr.w #6,d3
    cmp.w #8,d3
    ble.s .haut
    moveq #8,d3
.haut
    cmp.w #-8,d3
    bge.s .amortit
    moveq #-8,d3
.amortit
    move.w Proue,d6
    sub.w Proue+2,d6
    sub.w Poupe,d6
    add.w Poupe+2,d6
    asr.w #4,d6
    add.w d3,d6
    move.w #10*256,d3
    bra .bras
.orage
    asr.w #1,d6
    tst.w Vol
    beq.s .rayon
    ; Limiter le cabrage à pleine voile. À l'apogée, une pression vers
    ; l'avant permet de présenter la proue au versant descendant.
    tst.w Voilure
    beq.s .rayon
    addq.w #1,d6
    move.w Assiette,d1
    beq.s .rayon
    ; Renforcer le début de la correction tant que le bateau est
    ; à plat ou encore incliné dans l'autre sens. Près de la butée
    ; la voile tendue s'oppose progressivement au couple de Bram.
    move.w Pente,d3
    tst.w d1
    bmi.s .viseBas
    neg.w d3
.viseBas
    cmp.w #160,d3
    bge.s .bordee
    asr.w #3,d1
    add.w d1,d6
.bordee
    ; À partir de 18 degrés dans le sens demandé, renforcer le
    ; frein de rotation. Le rappel commence plus tôt dans l'accalmie.
    cmp.w #544,d3
    blt.s .limiteBarre
    move.w Proue,d1
    sub.w Proue+2,d1
    sub.w Poupe,d1
    add.w Poupe+2,d1
    asr.w #5,d1
    add.w d1,d6
.limiteBarre
    move.w Ampleur,d3
    add.w d3,d3
    add.w #160,d3
    bra.s .bras
.rayon
    move.w #4*256,d3
.bras
    move.w Pente,d1
    bpl.s .versBas
    add.w d3,d1
    bpl.s .frein
    bra.s .rappel
.versBas
    sub.w d3,d1
    bmi.s .frein
.rappel
    asr.w #4,d1
    add.w d1,d6
.frein
    move.w Proue,d1
    sub.w Proue+2,d1
    sub.w Poupe,d1
    add.w Poupe+2,d1
    asr.w #5,d1
    cmp.w #2,PlanMer
    bne.s .rotation
    add.w d1,d1
.rotation
    add.w d1,d6
    neg.w d7
    bsr Flotteur
    lea Proue,a0
    neg.w d6
    neg.w d7
    bsr Flotteur

    ; Prédire la demi-largeur par Verlet, puis projeter le segment sur
    ; le cercle de rayon 22 ou 7. Les corrections opposées conservent le centre.
    move.w Demi,d0
    move.w d0,d1
    sub.w AncienDemi,d1
    move.w d0,AncienDemi
    add.w d1,d0
    move.w Proue,d1
    move.w d1,d2
    sub.w Poupe,d1
    asr.w #1,d1
    sub.w d1,d2
    bsr Contraint
    bsr Contraint
    move.w d0,Demi
    move.w Hauteur,AncienY
    move.w d2,Hauteur
    move.w d1,Pente
    ; Amortir seulement la pose affichée à chaque pas de 20 ms.
    ; Limiter la rotation à environ 3 degrés par pas, aux deux échelles.
    ; Les trois sondes, la barre et les réceptions gardent la pente réelle.
    move.w d1,d0
    sub.w PenteVue,d0
    asr.w #1,d0
    move.w #288,d3
    cmp.w #2,PlanMer
    bne.s .borneVue
    moveq #92,d3
.borneVue
    cmp.w d3,d0
    ble.s .negatifVue
    move.w d3,d0
.negatifVue
    neg.w d3
    cmp.w d3,d0
    bge.s .tangage
    move.w d3,d0
.tangage
    add.w d0,PenteVue
    sub.w d1,d2
    move.w d2,Poupe
    add.w d1,d1
    add.w d2,d1
    move.w d1,Proue
    ; L'envol exige la sortie complète des trois sondes. À la première
    ; touche, la résistance du choc dépend de la vitesse de chute.
    tst.w Gerbe
    beq.s .sondes
    subq.w #1,Gerbe
.sondes
    move.w Immersion,d0
    neg.w d0
    sub.w EauAvant,d1
    cmp.w d0,d1
    bgt.s .contact
    sub.w EauArriere,d2
    cmp.w d0,d2
    bgt.s .contact
    move.w Hauteur,d2
    sub.w EauMilieu,d2
    cmp.w d0,d2
    bgt.s .contact
    tst.w Vol
    bne.s .plane
    move.w Onde,DepartVol
    clr.w BarreVol
.plane
    ; Une fois le geste fait, éteindre son repère pour le reste du vol.
    tst.w Plongee
    beq.s .assiette
    bset #1,BarreVol+1
.assiette
    cmp.w #-4,Assiette
    bgt.s .dureeVol
    bset #3,BarreVol+1
.dureeVol
    addq.w #1,Vol
    rts
.contact
    clr.w Plongee
    move.w Vol,d1
    beq.s .bilan
    ; Réarmer le saut manuel au premier contact après le vol.
    ; Sous voile le réarmement dépend du passage de la crête.
    cmp.w #1,Etat
    bne.s .bilan
    tst.b SousVoile
    bne.s .bilan
    clr.w Crete
    clr.w Planeur
.bilan
    jsr ConseilPose
    clr.w Vol
    cmp.w #8,d1
    blo .fin
    move.w Hauteur,d1
    sub.w AncienY,d1
    ble .fin
    ; L'écart entre les tirants d'eau mesure le défaut d'alignement
    ; avec la vague. Une réception à plat sur la pente coûte moitié moins.
    move.w Proue,d2
    sub.w EauAvant,d2
    sub.w Poupe,d2
    add.w EauArriere,d2
    bpl.s .ecart
    neg.w d2
.ecart
    cmp.w #2,PlanMer
    bne.s .axe
    muls #3,d2
.axe
    move.w d2,d0
    ; Une réception parallèle rend de la vitesse si la quille revient
    ; d'un vrai vol. D1 et D2 restent disponibles pour la gerbe.
    cmp.w #6*256,d2
    bhi.s .ordinaire
    cmp.w #Planage,Allure
    blt.s .ordinaire
    cmp.w #2,PlanMer
    bne.s .faible
    cmp.w #192,d1
    blo.s .ordinaire
    bra.s .prime
.faible
    cmp.w #320,d1
    blo.s .ordinaire
.prime
    bsr ReceptionNette
.ordinaire
    lsr.w #3,d2
    lsr.w #2,d1
    cmp.w d1,d2
    bls.s .perte
    move.w d1,d2
.perte
    add.w d2,d1
    move.w d1,Choc
    move.w #20,Gerbe
    cmp.w #4*256,d0
    bls.s .fin
    ; L'étrave glisse sur la pente. Conserver le choc pour la gerbe,
    ; seule sa composante qui freine la translation est atténuée.
    cmp.w #Planage,Allure
    blt.s .freine
    lsr.w #2,d1
.freine
    tst.w Allure
    bmi.s .retour
    sub.w d1,Allure
    bpl.s .fin
    clr.w Allure
    rts
.retour
    add.w d1,Allure
    bmi.s .fin
    clr.w Allure
.fin
    rts

; À la rame, donner la vitesse de départ aux deux flotteurs, même
; dans le creux. La poussée de l'eau, le poids et le piqué s'appliquent
; ensuite normalement. D7 reste la demi-largeur pour Flotteur.
BondLibre
    tst.w SautLibre
    beq .fin
    ; Si la houle seule vient de soulever la coque, laisser encore
    ; huit pas pour décoller. Ne jamais relancer un saut déjà commandé.
    tst.w Vol
    beq.s .eau
    cmp.w #8,Vol
    bhi .fin
    tst.w Crete
    bne .fin
.eau
    cmp.l #(Etendue-128)*256,Distance
    bhs .fin
    ; L'impulsion complète la poussée accumulée dans la carène.
    ; Même une brève pression donne un petit bond contrôlable.
    move.w ForceSaut,d1
    mulu #23,d1
    add.w #580,d1
    cmp.w #2,PlanMer
    beq.s .large
    tst.w PlanMer
    bne.s .lance
    cmp.l #Grain*256,Distance
    bhs .fin
    bra.s .lance
.large
    cmp.l #RetourCote*256,Distance
    bhs .fin
    ; La gravité et les distances apparentes sont moindres au large.
    move.w ForceSaut,d1
    mulu #17,d1
    add.w #460,d1
.lance
    ; Sur la rampe marquée d'écume, une charge d'au moins 240 ms
    ; prend le vent. Ne pas décaler le départ pour attendre la crête.
    clr.w Planeur
    cmp.w #12,ForceSaut
    blo.s .bond
    cmp.w #640,Allure
    blt.s .bond
    move.w Onde,d2
    and.w #511,d2
    sub.w #112,d2
    cmp.w #112,d2
    bhi.s .bond
    st Planeur
    move.w #34,MessageMer
    move.w #28,DureeMer
.bond
    move.w #5,DetenteNef
    move.w Poupe,d0
    add.w d1,d0
    move.w d0,Poupe+2
    move.w Proue,d0
    add.w d1,d0
    move.w d0,Proue+2
    st Crete
    clr.w SautLibre
.fin
    rts

; Une poussée par vague, réarmée au passage sous le niveau moyen.
; En allure normale, la pente sous la poupe fait tremplin. En planage,
; la voile permet de relancer sur la grande houle dès la fin du choc.
; Les trois sondes restent actives pendant toute la trajectoire.
Tremplin
    cmp.w #1,Etat
    bne.s .voile
    tst.b SousVoile
    beq BondLibre
.voile
    cmp.w #2,PlanMer
    beq BondLarge
    ; Au seuil de l'orage, terminer le bond engagé avant le changement
    ; d'échelle. La distance y reste bloquée jusqu'au premier éclair.
    cmp.l #Grain*256,Distance
    beq .fin
    move.w EauMilieu,d0
    bmi.s .vague
    clr.w Crete
    rts
.vague
    tst.w Crete
    bne .fin
    tst.w Vol
    bne .fin
    cmp.w #-4*256,d0
    bgt .fin
    move.w Allure,d1
    cmp.w #640,d1
    blt .fin
    ; Attendre que la quille remonte en appui sur la surface.
    move.w Hauteur,d2
    cmp.w AncienY,d2
    bge .fin
    sub.w d0,d2
    cmp.w #-5*256,d2
    ble .fin
    tst.w Voilure
    beq .court
    cmp.w #Planage,d1
    blo .court
    ; La grande houle culmine à la phase 192. La quille doit rester
    ; dans les deux pixels supérieurs de cette houle. Le clapot seul
    ; ne permet pas de prendre un deuxième élan sur la même vague.
    cmp.l #Approche*256,Distance
    bhs .fin
    ; Le grand tremplin porte les obstacles. La crête plus basse qui
    ; suit sert à la réception puis à la reprise de vitesse.
    btst #0,Onde
    bne .fin
    ; Sans impulsion du joueur, la nef passe la crête sans quitter l'eau.
    tst.w Appel
    beq .fin
    cmp.b #174,Onde+1
    blo .fin
    cmp.w #-9*256,288(a2)
    bgt .fin
    ; Le vent augmente d'abord la portée. À pleine vitesse, la
    ; composante verticale sature pour ne pas sauter deux crêtes.
    cmp.w #1152,d1
    bls.s .elan
    sub.w #1152,d1
    lsr.w #2,d1
    neg.w d1
    bra.s .hauteur
.elan
    sub.w #1152,d1
    asr.w #2,d1
.hauteur
    ; Le relief de chaque tremplin donne son élan vertical propre.
    ; Charger cette poussée une seule fois au décollage. La distance
    ; effectivement franchie dépend de la vitesse, du piqué et du vent.
    moveq #0,d2
    move.b Onde,d2
    and.w #6,d2
    lea Elans(pc),a0
    add.w (a0,d2.w),d1
    add.w Hauteur,d1
    sub.w AncienY,d1
    ble .fin
    bra.s .impulsion
.court
    cmp.l #(Etendue-128)*256,Distance
    bhs .fin
    sub.w #544,d1
    move.w #288,d3
    add.w d7,d3
    move.w d1,-(sp)
    move.w d3,d0
    bsr Niveau
    move.w d0,d2
    move.w (sp)+,d1
    move.w EauMilieu,d0
    sub.w d0,d2
    cmp.w #-256,d2
    blt .fin
    move.w #288,d3
    sub.w d7,d3
    move.w d1,-(sp)
    move.w d3,d0
    bsr Niveau
    move.w d0,d2
    move.w (sp)+,d1
    move.w EauMilieu,d0
    sub.w d0,d2
    cmp.w #4*256,d2
    blt.s .fin
    ; Impulsion proportionnelle à la vitesse excédentaire et au
    ; dénivelé. Limiter la vitesse ascendante à 3 pixels par pas.
    muls d2,d1
    asr.l #8,d1
    move.w Hauteur,d2
    sub.w AncienY,d2
    add.w #768,d2
    ble.s .fin
    cmp.w d2,d1
    ble.s .impulsion
    move.w d2,d1
.impulsion
    add.w d1,Poupe+2
    add.w d1,Proue+2
    ; La poussée à la sortie de crête cabre légèrement la nef.
    move.w d1,d2
    lsr.w #4,d2
    add.w d2,Proue+2
    sub.w d2,Poupe+2
    ; Le vent reprend une partie du coût du décollage en planage.
    lsr.w #2,d1
    cmp.w #Planage,Allure
    blt.s .cout
    lsr.w #1,d1
.cout
    tst.w Accord
    bne.s .lance
    sub.w d1,Allure
.lance
    st Crete
    clr.w Appel
.fin
    rts

; Distinguer le troisième bond rasant du quatrième, même si le manche
; est lu un pas plus tard. Le premier envol et le piqué restent inchangés.
Elans dc.w 852,876,820,892

; La voile prend le vent sur la lèvre qui monte. L'impulsion agit
; sur les positions précédentes, jamais sur la hauteur dessinée.
BondLarge
    tst.w Vol
    bne .fin
    cmp.b #128,Onde+1
    bhs.s .monte
    clr.w Crete
    rts
.monte
    tst.w Crete
    bne .fin
    tst.w Voilure
    beq .fin
    tst.w Appel
    beq .fin
    move.w Allure,d1
    cmp.w #700,d1
    blt .fin
    cmp.l #(RetourCote-480)*256,Distance
    bhs .fin
    cmp.b #171,Onde+1
    blo .fin
    cmp.b #201,Onde+1
    bhi.s .fin
    move.w Hauteur,d2
    sub.w EauMilieu,d2
    cmp.w #-640,d2
    ble.s .fin
    move.w Hauteur,d2
    sub.w AncienY,d2
    bgt.s .fin
    lsr.w #3,d1
    ; Avec 256 pixels entre crêtes, viser environ cent pas à pleine
    ; voile. La portée finale dépend de l'allure et de l'assiette.
    add.w #460,d1
    move.w Ampleur,d3
    lsr.w #2,d3
    add.w d3,d1
    add.w d2,d1
    ble.s .fin
    add.w d1,Poupe+2
    add.w d1,Proue+2
    lsr.w #5,d1
    add.w d1,Proue+2
    sub.w d1,Poupe+2
    st Crete
    clr.w Appel
.fin
    rts

; f = (|r|² - R²) / (2 R²), R = 22 ou 7 pixels. r -= r*f.
; Entrée et sortie D0,D1 = demi-segment. Détruit D3-D5.
Contraint
    move.w d0,d3
    muls d3,d3
    move.w d1,d4
    muls d4,d4
    add.l d4,d3
    ; Erreur carrée Q16.16, correction relative Q4.12.
    cmp.w #2,PlanMer
    beq.s .large
    sub.l #Rayon*Rayon*65536,d3
    divs #32*Rayon*Rayon,d3
    bra.s .corrige
.large
    sub.l #7*7*65536,d3
    divs #32*7*7,d3
.corrige
    move.w d3,d5
    muls d0,d5
    asr.l #8,d5
    asr.l #4,d5
    sub.w d5,d0
    muls d1,d3
    asr.l #8,d3
    asr.l #4,d3
    sub.w d3,d1
    rts

; A0 = {y,y précédent,eau précédente}, D7 = abscisse en octets.
; D6 = couple de rappel et poids de Bram (positif vers la poupe).
Flotteur
    move.w d7,d2
    add.w #288,d2
    move.w d2,d0
    bsr Niveau
    bsr Poussee
    ; Chaque extrémité reçoit 3/4 de sa poussée et 1/4 de la quille.
    move.w Quille,d1
    sub.w d0,d1
    asr.w #2,d1
    add.w d1,d0
    add.w d6,d0
    move.w (a0),d1
    sub.w 2(a0),d1
    move.w (a0),2(a0)
    add.w d1,d0
    cmp.w #1024,d0
    ble.s .bas
    move.w #1024,d0
.bas
    cmp.w #-1024,d0
    bge.s .integre
    move.w #-1024,d0
.integre
    add.w d0,(a0)
    rts

; D0 = eau locale -> accélération verticale. Au repos, cinq pixels
; immergés compensent la pesanteur. En vol, la voile peut alléger la chute.
; Le freinage dépend de la vitesse RELATIVE de la carène et de la vague.
Poussee
    move.w (a0),d1
    sub.w 2(a0),d1
    sub.w d0,d1
    add.w 4(a0),d1
    move.w d0,4(a0)
    sub.w (a0),d0
    cmp.w Immersion,d0
    blt .eau
    moveq #40,d0
    tst.w Vol
    beq.s .sec
    ; La poussée choisie au lâcher reste lisible même si le joueur
    ; relâche la direction ou freine en l'air. Bas reste prioritaire.
    tst.w Planeur
    beq.s .ordinaire
    moveq #22,d0
    bra.s .sec
.ordinaire
    tst.w Crete
    beq.s .vitesse
    tst.b SousVoile
    beq.s .porte
.vitesse
    cmp.w #Planage,Allure
    blt.s .sec
.porte
    ; Portance de la voile sur les trois sondes sèches en planage.
    ; Ni déplacement forcé ni correction de trajectoire en plein saut.
    moveq #30,d0
.sec
    ; Bas réduit la durée du vol au lieu de recaler la quille sur
    ; l'eau. Le surcroît de pesanteur cesse dès qu'on relâche le manche.
    tst.w Plongee
    beq.s .voile
    moveq #56,d0
    cmp.w #2,PlanMer
    bne .fin
    moveq #18,d0
    rts
.voile
    cmp.w #2,PlanMer
    beq.s .hauteMer
    tst.w Planeur
    beq.s .vent
    ; Arrondir l'apogée avant que le mât ne bute contre le bandeau.
    ; La poussée de la voile ralentit la descente sans figer la hauteur.
    move.w AncienY,d2
    sub.w Hauteur,d2
    bgt.s .montee
    moveq #16,d0
    rts
.montee
    cmp.w #-39*256,Hauteur
    bge .fin
    asr.w #3,d2
    add.w d2,d0
    rts
.vent
    ; À la côte, le vent faiblit au-dessus des très hautes crêtes.
    ; Freiner la montée sans déplacer la coque ni couper son élan.
    cmp.w #-58*256,Hauteur
    bge .fin
    move.w AncienY,d2
    sub.w Hauteur,d2
    ble .fin
    asr.w #3,d2
    add.w d2,d0
    rts
.hauteMer
    lsr.w #1,d0
    tst.w Planeur
    beq.s .auto
    moveq #7,d0
    bra.s .pesant
.auto
    tst.w Voilure
    beq.s .pesant
    tst.w Crete
    bne.s .plane
    moveq #74,d0
    rts
.plane
    subq.w #7,d0
    ; Au plus fort du grain le vent porte la voile ouverte au-delà
    ; du sommet de la trajectoire, jusqu'au premier contact.
    cmp.w #-54*256,Hauteur
    bge.s .pesant
    cmp.w #232,Ampleur
    blo.s .pesant
    subq.w #3,d0
.pesant
    addq.w #1,d0
    ; Au-dessus de la crête, le vent freine les montées les plus
    ; rapides. La traînée disparaît naturellement au sommet du saut.
    cmp.w #-54*256,Hauteur
    bge.s .libre
    move.w AncienY,d2
    sub.w Hauteur,d2
    ble.s .libre
    cmp.w #-78*256,Hauteur
    bge.s .normal
    lsl.w #2,d2
.normal
    lsr.w #5,d2
    add.w d2,d0
.libre
    rts
.eau
    ; À l'appui, abaisser progressivement la position d'équilibre
    ; des trois sondes. Le poids agit sur la physique, y compris dans
    ; un creux. Au lâcher, laisser l'eau restituer la poussée.
    tst.w DetenteNef
    beq.s .mouille
    tst.w d1
    bpl.s .mouille
    asr.w #2,d1
.mouille
    ; Amortissement progressif pendant les quatre premiers pixels
    ; d'immersion. Éviter un coup de frein brutal à la reprise de contact.
    move.w Immersion,d2
    sub.w d0,d2
    move.w ChargeNef,d3
    beq.s .poids
    cmp.w #2,PlanMer
    bne.s .poidsPres
    mulu #52,d3
    bra.s .charge
.poidsPres
    lsl.w #7,d3
.charge
    add.w d3,d0
.poids
    cmp.w #2,PlanMer
    bne.s .proche
    add.w d2,d2
    asr.w #4,d0
    ; Un creux de deux pixels à cette échelle recouvre déjà la
    ; quille. Renforcer le frein relatif sur les réceptions rapides.
    add.w d1,d1
    bra.s .surface
.proche
    asr.w #5,d0
.surface
    cmp.w #1024,d2
    bge.s .plein
    muls d2,d1
    asr.l #8,d1
    asr.w #2,d1
.plein
    asr.w #2,d1
    sub.w d1,d0
    ; L'eau peut pousser la coque, jamais l'aspirer au décollage.
    moveq #40,d2
    cmp.w #2,PlanMer
    bne.s .borne
    moveq #44,d2
.borne
    cmp.w d2,d0
    ble.s .fin
    move.w d2,d0
.fin
    rts
