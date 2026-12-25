; Tout ce qui vit sur la tour : marteau, scarabées, clés, leviers, gemmes,
; monte-charges et rafales. Les fiches viennent de tour.rb. Angles en
; 65 536 par tour, cotes en seizièmes de pixel. Un pas dure 20 ms.
Poing equ 4200               ; portée du marteau, 40 pixels
Garde0 equ 1000              ; et dix pixels dans le dos

PrepareObjets
    lea Seuils,a0
    lea Portail,a1
    move.w #(FinObjets-Portail)/2-1,d0
.mot
    move.w (a0)+,(a1)+
    dbra d0,.mot
    rts

; Avant Bram : un plateau chargé monte, un plateau vide redescend.
MonteCharges
    lea Lifts,a0
    moveq #1,d1
.un
    move.w 4(a0),d0
    cmp.w SurLift,d1
    bne.s .vide
    add.w #10,d0
    cmp.w 8(a0),d0
    ble.s .porte
    move.w 8(a0),d0
.porte
    move.w d0,4(a0)
    move.w d0,Cote
    move.w d0,Appui0
    bra.s .suite
.vide
    sub.w #10,d0
    cmp.w 6(a0),d0
    bge.s .bas
    move.w 6(a0),d0
.bas
    move.w d0,4(a0)
.suite
    lea 10(a0),a0
    addq.w #1,d1
    cmp.w #NbLifts,d1
    bls.s .un
    rts

; D5 = cote avant la chute. Si un plateau est franchi : Z=0, D3 = sa cote,
; SurLift = son rang. Conserve D4-D7.
PoseLift
    lea Lifts,a0
    moveq #1,d2
.un
    move.w 4(a0),d3
    cmp.w d3,d5
    blt.s .suite
    cmp.w Cote,d3
    blt.s .suite
    move.w Angle,d0
    sub.w #417,d0
    bsr.s .dessus
    blo.s .oui
    move.w Angle,d0
    add.w #417,d0
    bsr.s .dessus
    blo.s .oui
.suite
    lea 10(a0),a0
    addq.w #1,d2
    cmp.w #NbLifts,d2
    bls.s .un
    moveq #0,d0
    rts
.oui
    move.w d2,SurLift
    rts
.dessus
    lsr.w #7,d0
    sub.w (a0),d0
    and.w #511,d0
    cmp.w 2(a0),d0
    rts

ObjetsPas
    tst.w Protection
    beq.s .avis
    subq.w #1,Protection
.avis
    tst.w DureeAvis
    beq.s .rafale
    subq.w #1,DureeAvis
.rafale
    bsr Rafale
    bsr ClesPas
    bsr Marteau
    bsr RondesPas
    bra Ramasse

; Au-dessus de la glace : calme, annonce, rafale, puis l'autre sens.
Rafale
    clr.w Vent
    cmp.w #28*384,Cote
    bhs.s .calme
    cmp.w #CoteVent,Cote
    bhs.s .haut
.calme
    clr.w PhaseVent
    rts
.haut
    addq.w #1,PhaseVent
    move.w PhaseVent,d0
    moveq #0,d1
    cmp.w #170,d0
    blo.s .fin
    moveq #1,d1
    cmp.w #220,d0
    blo.s .souffle
    moveq #5,d1
    move.w #55,d2
    tst.w SensVent
    beq.s .pousse
    neg.w d2
.pousse
    move.w d2,Vent
    cmp.w #310,d0
    blo.s .souffle
    clr.w PhaseVent
    not.w SensVent
.souffle
    tst.w SensVent
    beq.s .droite
    neg.w d1
.droite
    ; Le décor glisse à gauche quand Bram est poussé à droite : les
    ; flocons, eux, filent dans le sens du vent.
    add.w d1,Souffle
.fin
    rts

; Mêmes commandes que dans les salles et le premier épisode. Un feu bref
; frappe, trois de suite s'enchaînent, avant et feu donnent l'estoc, haut
; le remontant, bas la botte. Feu tenu arme le marteau ; pousser alors une
; direction sort l'écu, qui arrête tout ce qui vient de face.
FenetreEcu equ 12            ; pas de la parade précise
PauseEcu equ 24
DelaiRevers equ 6
Marteau
    tst.w EcuPrecis
    beq.s .repit
    subq.w #1,EcuPrecis
.repit
    tst.w ReposEcu
    beq.s .suite
    subq.w #1,ReposEcu
.suite
    tst.w DelaiCombo
    beq.s .geste
    subq.w #1,DelaiCombo
.geste
    tst.w Geste
    beq .repos
    ; Bram se retourne même pendant un coup, et le feu suivant attend.
    btst #2,Direction+1
    beq.s .droite
    st Regard
.droite
    btst #3,Direction+1
    beq.s .tampon
    clr.w Regard
.tampon
    btst #7,Front+1
    beq.s .tempo
    ; Garder la direction du coup demandé, même après retour au neutre.
    move.w Direction,d0
    and.w #$8f,d0
    move.w d0,FeuRetenu
    clr.w Demande
.tempo
    ; La botte se prépare et se retire deux fois plus vite.
    cmp.w #288,Geste
    bne.s .avance
    cmp.w #14,TempsGeste
    blo.s .vite
    cmp.w #22,TempsGeste
    blo.s .avance
.vite
    addq.w #1,TempsGeste
.avance
    addq.w #1,TempsGeste
    move.w TempsGeste,d0
    cmp.w FinGeste,d0
    blo .leviers
    clr.w Geste
.fin
    rts
.repos
    tst.l CleTenue
    bne .vide
    move.w Direction,d6
    move.w Front,d7
    tst.w Sol
    beq .air
    btst #4,d6
    bne .ecu
    tst.w Garde
    beq.s .arme
    btst #7,d6
    bne .ecu
    clr.w Garde
    ; Arrière et feu relâchés aussitôt donnent le revers.
    tst.w ReversBref
    beq.s .arme
    clr.w ReversBref
    bra .revers
.arme
    move.w FeuRetenu,d0
    beq.s .charge
    clr.w FeuRetenu
    bset #7,d7
    and.w #15,d0
    beq.s .simple
    move.w d0,d6
    bra .neuf
.simple
    btst #7,d6
    beq .coup
.charge
    tst.w Charge
    beq .neuf
    btst #7,d6
    beq .lache
    move.w d6,d0
    and.w #15,d0
    beq.s .monte
    cmp.w #10,Charge
    bhs.s .sort
    btst #1,d6
    bne .botte
    cmp.w #5,Charge
    bhs.s .sort
    btst #0,d6
    bne .remontant
.sort
    bsr TourneEcu
    bra .ecu
.monte
    cmp.w #50,Charge
    bhs .fin
    addq.w #1,Charge
    cmp.w #48,Charge
    bne .fin
    move.w #142,d0
    bra Note
.recule
    move.w RegardAvant,Regard
    move.w #DelaiRevers,ReversBref
.ecu
    tst.w Garde
    bne.s .oriente
    tst.w ReposEcu
    bne.s .leve
    move.w #FenetreEcu,EcuPrecis
    move.w #PauseEcu,ReposEcu
    bra.s .leve
.oriente
    btst #7,d7
    bne .revers
    move.w d7,d0
    and.w #12,d0
    beq.s .compte
    bsr TourneEcu
    clr.w ReversBref
.compte
    tst.w ReversBref
    beq.s .leve
    subq.w #1,ReversBref
.leve
    st Garde
    clr.w Charge
    clr.w Course
    clr.w FeuRetenu
    btst #4,d6
    beq .fin
    btst #7,d7
    beq .fin
.revers
    move.w #424,d0
    moveq #16,d1
    bra Frappe
.lache
    cmp.w #10,Charge
    blo.s .coup
    move.w Charge,-(sp)
    move.w #336,d0
    moveq #32,d1
    bsr Frappe
    move.w #12,TempsGeste
    move.w (sp)+,Puissance
    rts
.coup
    ; Trois feux de suite : marteau, revers, puis abattement.
    moveq #0,d0
    tst.w DelaiCombo
    beq.s .premier
    move.w Combo,d0
.premier
    lea Enchaine(pc),a0
    adda.w d0,a0
    addq.w #4,d0
    cmp.w #12,d0
    blo.s .rang
    moveq #0,d0
.rang
    move.w d0,Combo
    move.w (a0)+,d0
    move.w (a0),d1
    move.w d1,DelaiCombo
    add.w #20,DelaiCombo
    bra Frappe
.neuf
    btst #7,d7
    beq .fin
    btst #0,d6
    bne.s .remontant
    btst #1,d6
    bne.s .botte
    move.w d6,d0
    and.w #12,d0
    beq.s .prepare
    ; Arrière et feu simultanés : l'écu, sans se retourner.
    tst.w RegardAvant
    sne d1
    btst #2,d6
    sne d2
    cmp.b d1,d2
    bne .recule
    move.w #392,d0
    moveq #16,d1
    bra Frappe
.prepare
    move.w #1,Charge
    clr.w Demande
    rts
.remontant
    move.w #304,d0
    moveq #32,d1
    bra Frappe
.botte
    move.w #288,d0
    moveq #32,d1
    bra Frappe
.air
    clr.w Garde
    clr.w Charge
    move.w d7,d0
    or.w FeuRetenu,d0
    clr.w FeuRetenu
    btst #7,d0
    beq .fin
    move.w #416,d0
    moveq #16,d1
    bra.s Frappe
.vide
    clr.w Garde
    clr.w Charge
    clr.w FeuRetenu
    rts
.leviers
    bsr FrappeActive
    beq .fin
    lea Leviers,a1
    moveq #NbLeviers-1,d3
.levier
    move.w (a1)+,d0
    move.w (a1)+,d1
    bsr ALaPortee
    bne.s .autre
    st CoupUtile
    bchg #0,Couleur+1
    move.w #300,d0
    bra Note
.autre
    dbra d3,.levier
    rts

Enchaine dc.w 64,32,424,16,320,32

; Lancer le geste D0 en D1 pas.
Frappe
    move.w d0,Geste
    move.w d1,FinGeste
    clr.w TempsGeste
    clr.w CoupUtile
    clr.w Puissance
    clr.w Garde
    clr.w Charge
    clr.w Course
    clr.w Demande
    move.w #1100,d0
    bra Note

; Tourner Bram vers la direction D6. Au neutre, rien ne change.
TourneEcu
    btst #2,d6
    beq.s .droite
    st Regard
    rts
.droite
    btst #3,d6
    beq.s .fin
    clr.w Regard
.fin
    rts

; Z=0 pendant la partie utile d'un coup qui n'a encore rien touché : du
; quart aux trois quarts du geste, pas 16 à 23 pour la botte et la masse.
FrappeActive
    tst.w CoupUtile
    bne.s .non
    move.w Geste,d1
    beq.s .non
    move.w TempsGeste,d0
    cmp.w #288,d1
    beq.s .contact
    cmp.w #336,d1
    beq.s .contact
    move.w FinGeste,d1
    lsr.w #2,d1
    sub.w d1,d0
    add.w d1,d1
    cmp.w d1,d0
    bhi.s .non
    moveq #1,d0
    rts
.contact
    sub.w #16,d0
    cmp.w #8,d0
    bhs.s .non
    moveq #1,d0
    rts
.non
    moveq #0,d0
    rts

; Z=0 si le coup passe la carapace de face : botte, plongeon, troisième
; coup du combo et pleine charge, comme dans les mines. Détruit D0.
CoupPerce
    move.w Geste,d0
    cmp.w #288,d0
    beq.s .oui
    cmp.w #320,d0
    beq.s .oui
    cmp.w #416,d0
    beq.s .oui
    cmp.w #336,d0
    bne.s .non
    cmp.w #48,Puissance
    bhs.s .oui
.non
    moveq #0,d0
    rts
.oui
    moveq #1,d0
    rts

; Objet à l'angle D0, cote D1. Z=1 s'il est sous le marteau. Rend D0 =
; écart signé, positif devant Bram. Détruit D1.
ALaPortee
    sub.w Cote,d1
    add.w #16*16,d1
    cmp.w #32*16,d1
    bhi.s .non
    sub.w Angle,d0
    tst.w Regard
    beq.s .sens
    neg.w d0
.sens
    move.w d0,d1
    add.w #Garde0,d1
    cmp.w #Garde0+Poing,d1
    bhi.s .non
    moveq #0,d1
    rts
.non
    moveq #1,d1
    rts

; Le vent sur la voix C, avant la frappe de la musique.
Souffler
    moveq #0,d1
    move.w PhaseVent,d0
    cmp.w #170,d0
    blo.s .calme
    moveq #6,d1
    cmp.w #220,d0
    blo.s .calme
    moveq #11,d1
.calme
    lea $ffff8800.w,a0
    move.b #6,(a0)
    move.b #22,2(a0)
    move.b #10,(a0)
    move.b d1,2(a0)
    rts

; Fiche : début, amplitude, cote, position, vitesse, état. État positif :
; il tombe. Négatif : il n'est plus là. Au-dessus de Sonne : sur le dos.
Sonne equ 1000
RondesPas
    lea Rondes,a2
    moveq #NbRondes-1,d7
.un
    move.w 10(a2),d0
    bmi .suite
    beq.s .vif
    cmp.w #Sonne,d0
    blo.s .chute
    ; Sur le dos : inoffensif, et n'importe quel coup l'achève.
    subq.w #1,d0
    cmp.w #Sonne,d0
    bhi.s .dos
    moveq #0,d0
.dos
    move.w d0,10(a2)
    bsr FrappeActive
    beq .suite
    move.w (a2),d0
    add.w 6(a2),d0
    move.w 4(a2),d1
    bsr ALaPortee
    bne .suite
    st CoupUtile
    bra .cede
.chute
    addq.w #4,d0
    sub.w d0,4(a2)
    cmp.w #110,d0
    blo.s .tombe
    moveq #-1,d0
.tombe
    move.w d0,10(a2)
    bra .suite
.vif
    move.w 6(a2),d0
    add.w 8(a2),d0
    bmi.s .demi
    cmp.w 2(a2),d0
    bls.s .avance
.demi
    neg.w 8(a2)
    move.w 6(a2),d0
.avance
    move.w d0,6(a2)
    bsr FrappeActive
    beq.s .contact
    move.w (a2),d0
    add.w 6(a2),d0
    move.w 4(a2),d1
    bsr ALaPortee
    bne.s .contact
    st CoupUtile
    ; De face, il marche vers Bram : la carapace tient, mais il bascule sur
    ; le dos pour trois secondes, puis repart à l'opposé.
    move.w 8(a2),d1
    tst.w Regard
    beq.s .vers
    neg.w d1
.vers
    tst.w d1
    bpl.s .cede
    bsr CoupPerce
    bne.s .cede
.retourne
    neg.w 8(a2)
    move.w #Sonne+150,10(a2)
    move.w #DitCarapace,d0
    bsr Previent
    move.w #58,d0
    bsr Note
    bra .suite
.cede
    move.w #1,10(a2)
    move.w #170,d0
    bsr Note
    bra .suite
.contact
    move.w 4(a2),d1
    sub.w Cote,d1
    add.w #20*16,d1
    cmp.w #26*16,d1
    bhi .suite
    move.w (a2),d0
    add.w 6(a2),d0
    sub.w Angle,d0
    tst.w Garde
    beq.s .peau
    ; L'écu tient le scarabée à vingt-deux pixels, s'il vient de face.
    move.w d0,d1
    move.w 8(a2),d2
    tst.w Regard
    beq.s .face
    neg.w d1
    neg.w d2
.face
    cmp.w #2300,d1
    bhi.s .peau
    tst.w d2
    bpl.s .suite
    ; Levé au dernier instant, il renverse. Sinon, demi-tour.
    move.w #40,d0
    tst.w EcuPrecis
    bne.s .precis
    neg.w 8(a2)
    move.w #71,d0
    bsr Note
    bra .suite
.precis
    bra .retourne
.peau
    move.w d0,d1
    add.w #1250,d1
    cmp.w #2500,d1
    bhi .suite
    ; En retombant sur la carapace, haut relance le saut.
    tst.w Chute
    bpl.s .blesse
    move.w Cote,d1
    sub.w 4(a2),d1
    cmp.w #8*16,d1
    blt.s .blesse
    move.w Direction,d1
    and.w #$41,d1
    or.w Demande,d1
    beq.s .blesse
    move.w #60,Chute
    clr.w Demande
    clr.w Grace
    bra .retourne
.blesse
    bsr Blesse
.suite
    lea 12(a2),a2
    dbra d7,.un
    rts

; D0 = côté du choc. Bram est repoussé et perd la clé, rien de plus : la
; tour se charge du reste. Conserve D7/A2.
Blesse
    tst.w Protection
    bne.s .fin
    move.w #90,Protection
    move.w #14,Choc
    move.w #-44,Elan
    tst.w d0
    bpl.s .recule
    neg.w Elan
.recule
    move.w #34,Chute
    clr.w Sol
    clr.w SurLift
    clr.w Grace
    clr.w Demande
    clr.w Course
    clr.w Geste
    clr.w Garde
    clr.w Charge
    clr.w FeuRetenu
    clr.w DelaiCombo
    clr.w ReversBref
    bsr RendCle
    move.w #800,d0
    bra Note
.fin
    rts

; La clé tenue rentre à sa place. Détruit D0/A0.
RendCle
    move.l CleTenue,d0
    beq.s .rien
    move.l d0,a0
    clr.l CleTenue
    bra.s RentreCle
.rien
    rts
RentreCle
    move.w (a0),6(a0)
    move.w 2(a0),8(a0)
    clr.w 10(a0)
    clr.w 12(a0)
    rts

; Fiche : angle et cote d'origine, serrure, angle et cote, état, délai.
; État 0 chez elle, 1 en main, 2 posée, 3 utilisée.
ClesPas
    move.l CleTenue,d0
    beq.s .libres
    move.l d0,a0
    btst #7,Front+1
    beq .fin
    btst #0,Direction+1
    bne LanceCle
    tst.w Sol
    beq.s .fin
    ; Rien ne se pose sur un plateau qui bouge.
    tst.w SurLift
    bne.s .fin
    move.w Angle,6(a0)
    move.w Cote,8(a0)
    move.w #2,10(a0)
    move.w #600,12(a0)
    clr.l CleTenue
    move.w #500,d0
    bsr Note
    ; Ce feu ne vaut pas un coup de marteau.
    bclr #7,Front+1
.fin
    rts
.libres
    lea Cles,a0
    moveq #NbCles-1,d7
ClesUne
    move.w 10(a0),d2
    cmp.w #3,d2
    beq .suite
    cmp.w #5,d2
    beq CleVole
    move.w 6(a0),d0
    sub.w Angle,d0
    add.w #1100,d0
    move.w 8(a0),d1
    sub.w Cote,d1
    add.w #10*16,d1
    tst.w d2
    beq.s .prend
    subq.w #1,12(a0)
    bne.s .posee
    bsr RentreCle
    bra.s .suite
.posee
    ; Clé posée : s'écarter d'elle avant de pouvoir la reprendre.
    cmp.w #2,d2
    bne.s .prend
    cmp.w #2200,d0
    bls.s .suite
    move.w #4,10(a0)
    bra.s .suite
.prend
    cmp.w #2200,d0
    bhi.s .suite
    cmp.w #20*16,d1
    bhi.s .suite
    move.w #1,10(a0)
    move.l a0,CleTenue
    move.w #240,d0
    bra Note
.suite
    lea 14(a0),a0
    dbra d7,ClesUne
    rts

; Haut et feu : la clé A0 part vers l'étage du dessus, droit au-dessus de
; Bram ou un peu devant, à 0, 8, 16 jusqu'à 48 pixels. Sans dalle, elle
; retombe aux pieds de Bram. Une dalle fragile ne la retient pas.
DureeVol equ 24
LanceCle
    move.l a0,a3
    moveq #0,d4
    move.w Appui0,d4
    divu #Marche*16,d4
    addq.w #1,d4
    cmp.w #Etages-1,d4
    bhi.s .rate
    move.w Angle,d5
    moveq #6,d6
.essai
    move.w d5,d0
    movem.l d5-d6,-(sp)
    bsr Dalle
    movem.l (sp)+,d5-d6
    beq.s .loin
    cmp.w #2,d1
    beq.s .loin
    cmp.w #3,d1
    bne.s .part
.loin
    move.w #834,d0
    tst.w Regard
    beq.s .sens
    neg.w d0
.sens
    add.w d0,d5
    dbra d6,.essai
.rate
    ; Au-dessus du vide ou d'un plateau, elle rentre à sa place.
    subq.w #1,d4
    move.w Angle,d5
    move.w d5,d0
    bsr Dalle
    bne.s .part
    bra RendCle
.part
    clr.l CleTenue
    move.w d5,VolAngle1
    move.w Angle,6(a3)
    move.w Angle,VolAngle0
    move.w d4,VolEtage
    move.w Cote,d0
    add.w #44*16,d0
    move.w d0,VolCote0
    move.w d0,8(a3)
    move.w #5,10(a3)
    move.w #DureeVol,12(a3)
    bclr #7,Front+1
    move.w #304,d0
    moveq #32,d1
    bsr Frappe
    st CoupUtile             ; ce geste ne touche ni levier ni scarabée
    move.w #240,d0
    bra Note

; Un pas de vol. A0 = fiche, D7 = rang, comme ClesPas.
CleVole
    subq.w #1,12(a0)
    beq.s .arrive
    moveq #DureeVol,d2
    sub.w 12(a0),d2
    move.w VolAngle1,d0
    sub.w VolAngle0,d0
    muls d2,d0
    divs #DureeVol,d0
    add.w VolAngle0,d0
    move.w d0,6(a0)
    move.w VolEtage,d1
    mulu #Marche*16,d1
    sub.w VolCote0,d1
    muls d2,d1
    divs #DureeVol,d1
    add.w VolCote0,d1
    mulu 12(a0),d2           ; flèche de quatorze pixels
    lsl.w #4,d2
    divu #10,d2
    add.w d2,d1
    move.w d1,8(a0)
    bra .retour
.arrive
    move.l a0,-(sp)
    move.w VolEtage,d4
    move.w VolAngle1,d0
    bsr Dalle
    move.l (sp)+,a0
    beq.s .perdue
    move.w VolAngle1,6(a0)
    move.w VolEtage,d0
    mulu #Marche*16,d0
    move.w d0,8(a0)
    move.w #2,10(a0)
    move.w #600,12(a0)
    move.w #500,d0
    bsr Note
    bra.s .retour
.perdue
    bsr RentreCle
.retour
    lea 14(a0),a0
    dbra d7,ClesUne
    rts

; D0 = genre et A0 = fiche de la porte devant Bram. Rend D0 = 3 ou 4 si
; elle s'ouvre, 0 si elle reste fermée.
OuvreSerrure
    cmp.w #5,d0
    blo.s .fin
    move.l CleTenue,d1
    beq.s .ferme
    move.l d1,a1
    move.l a0,d1
    sub.l #Portail,d1
    cmp.w 4(a1),d1
    bne.s .ferme
    move.w #3,10(a1)
    clr.l CleTenue
    subq.w #2,4(a0)
    move.w 4(a0),d0
.fin
    rts
.ferme
    move.w #DitSerrure,d0
    bsr.s Previent
    move.w #1300,d0
    bsr Note
    moveq #0,d0
    rts

; Montrer la consigne D0 pendant deux secondes.
Previent
    move.w d0,Avis
    move.w #100,DureeAvis
    rts

Ramasse
    lea Gemmes,a0
    moveq #NbGemmes-1,d7
.une
    tst.w 4(a0)
    bne.s .suite
    move.w (a0),d0
    sub.w Angle,d0
    add.w #1250,d0
    cmp.w #2500,d0
    bhi.s .suite
    move.w 2(a0),d1
    sub.w Cote,d1
    add.w #40*16,d1
    cmp.w #48*16,d1
    bhi.s .suite
    st 4(a0)
    addq.w #1,Butin
    move.w #142,d0
    bsr Note
.suite
    addq.l #6,a0
    dbra d7,.une
    rts

; Les plateaux passent par la même routine que les étages.
Plateaux
    lea Lifts,a3
    moveq #NbLifts-1,d7
.un
    move.w 4(a3),d2
    asr.w #4,d2
    sub.w Camera,d2
    neg.w d2
    add.w #Base,d2
    cmp.w #Haut-Epaisseur,d2
    ble.s .suite
    cmp.w #Haut+Lignes_,d2
    bge.s .suite
    lea RangLift,a5
    move.l (a3),(a5)
    move.w #7,4(a5)
    movem.l d7/a3,-(sp)
    bsr Rangee
    movem.l (sp)+,d7/a3
.suite
    lea 10(a3),a3
    dbra d7,.un
    rts

; Petits objets de la face avant.
Objets
    lea Portail,a2
.porte
    tst.w (a2)
    bmi.s .leviers
    cmp.w #5,4(a2)
    blo.s .ouverte
    move.w (a2),d1
    mulu #Marche*16,d1
    add.w #14*16,d1
    move.w 2(a2),d0
    lsl.w #7,d0
    lea Lutins+7*TailleLutin,a1
    lea SinusFut,a0
    bsr Pose16
.ouverte
    addq.l #6,a2
    bra.s .porte
.leviers
    lea Leviers,a2
    moveq #NbLeviers-1,d7
.levier
    lea Lutins+4*TailleLutin,a1
    tst.w Couleur
    beq.s .braise
    lea TailleLutin(a1),a1
.braise
    move.w (a2)+,d0
    move.w (a2)+,d1
    lea SinusNez,a0
    bsr Pose16
    dbra d7,.levier
    lea Gemmes,a2
    moveq #NbGemmes-1,d7
.gemme
    tst.w 4(a2)
    bne.s .prise
    lea Lutins+2*TailleLutin,a1
    btst #4,Temps+1
    beq.s .mate
    lea TailleLutin(a1),a1
.mate
    move.w (a2),d0
    move.w 2(a2),d1
    add.w #3*16,d1
    lea SinusNez,a0
    bsr Pose16
.prise
    addq.l #6,a2
    dbra d7,.gemme
    lea Cles,a2
    moveq #NbCles-1,d7
.cle
    move.w 10(a2),d0
    cmp.w #1,d0
    beq.s .cachee
    cmp.w #3,d0
    beq.s .cachee
    ; Elle clignote pendant ses trois dernières secondes.
    tst.w d0
    beq.s .montre
    cmp.w #5,d0
    beq.s .montre
    cmp.w #150,12(a2)
    bhs.s .montre
    btst #2,Temps+1
    bne.s .cachee
.montre
    lea Lutins+6*TailleLutin,a1
    move.w 6(a2),d0
    move.w 8(a2),d1
    add.w #2*16,d1
    lea SinusNez,a0
    bsr Pose16
.cachee
    lea 14(a2),a2
    dbra d7,.cle
    lea Rondes,a2
    moveq #NbRondes-1,d7
.ronde
    tst.w 10(a2)
    bmi.s .parti
    lea Lutins,a1
    beq.s .debout
    lea Lutins+8*TailleLutin,a1     ; les pattes en l'air
.debout
    btst #3,Temps+1
    beq.s .pas
    lea TailleLutin(a1),a1
.pas
    move.w (a2),d0
    add.w 6(a2),d0
    move.w 4(a2),d1
    lea SinusNez,a0
    bsr Pose16
.parti
    lea 12(a2),a2
    dbra d7,.ronde
    rts

; La clé portée, au-dessus du bonnet. D2 vient d'être détruit.
CleEnMain
    tst.l CleTenue
    beq.s .fin
    move.w Cote,d1
    asr.w #4,d1
    sub.w Camera,d1
    neg.w d1
    add.w #Base-56,d1
    move.w #152,d0
    lea Lutins+6*TailleLutin,a1
    bra Lutin
.fin
    rts

; Objet A1 à l'angle D0, base à la cote D1, sur le rayon de la table A0.
; Rien derrière le fût. Conserve D7/A2.
Pose16
    asr.w #4,d1
    sub.w Camera,d1
    neg.w d1
    add.w #Base-12+Dessus,d1
    cmp.w #Haut-12,d1
    ble.s .fin
    cmp.w #Haut+Lignes_,d1
    bge.s .fin
    sub.w Angle,d0
    lsr.w #7,d0
    cmp.w #118,d0
    bls.s .devant
    cmp.w #512-118,d0
    blo.s .fin
.devant
    add.w d0,d0
    move.w (a0,d0.w),d0
    add.w #152,d0
    bra.s Lutin
.fin
    rts

; Seize pixels sur douze lignes, D0 = gauche, D1 = haut, A1 = huit images
; décalées de deux pixels. Une ligne : deux groupes {masque, quatre plans}.
; Découpe verticale seulement. Conserve D7/A2.
TailleLutin equ 8*12*20
Lutin
    move.w d0,d2
    and.w #14,d2
    mulu #120,d2
    adda.w d2,a1
    moveq #11,d5
    cmp.w #Haut,d1
    bge.s .bas
    move.w #Haut,d2
    sub.w d1,d2
    sub.w d2,d5
    mulu #20,d2
    adda.w d2,a1
    move.w #Haut,d1
.bas
    move.w #Haut+Lignes_-1,d2
    sub.w d1,d2
    cmp.w d5,d2
    bge.s .place
    move.w d2,d5
.place
    tst.w d5
    bmi.s .fin
    mulu #160,d1
    move.l Dos,a0
    adda.l d1,a0
    asr.w #4,d0
    lsl.w #3,d0
    adda.w d0,a0
    move.w #144,d6
.ligne
    rept 2
    move.w (a1),d2
    swap d2
    move.w (a1)+,d2
    move.l (a0),d3
    and.l d2,d3
    or.l (a1)+,d3
    move.l d3,(a0)+
    move.l (a0),d3
    and.l d2,d3
    or.l (a1)+,d3
    move.l d3,(a0)+
    endr
    adda.w d6,a0
    dbra d5,.ligne
.fin
    rts

; Deux lignes libres entre la tour et la consigne. Lire les délais du
; jeu, sans minuterie parallèle. Le dernier appui prime sur le vent.
JaugeTour
    clr.w AlerteTour
    move.w Porte,d0
    or.w Rappel,d0
    bne .efface
    tst.w Sol
    beq.s .vent
    tst.w SurLift
    bne.s .vent
    move.l Support,d0
    beq.s .vent
    move.l d0,a0
    cmp.w #3,4(a0)
    bne.s .vent
    ; Le deuxième conseil indique le sens de sortie de chaque dalle
    ; fissurée, y compris au retour avec la clé de la couronne.
    sub.l #Plan,d0
    lsr.w #1,d0
    lea Pistes,a1
    move.w #DitFissureG,AlerteTour
    cmp.b #DitSautG,2(a1,d0.w)
    beq.s .delai
    move.w #DitFissureD,AlerteTour
.delai
    move.w 6(a0),d0
    sub.w #150,d0
    moveq #40,d1
    bra.s .danger
.vent
    cmp.w #170,PhaseVent
    blo.s .marteau
    move.w #DitVentD,AlerteTour
    tst.w SensVent
    beq.s .dir
    move.w #DitVentG,AlerteTour
.dir
    move.w #220,d0
    sub.w PhaseVent,d0
    moveq #50,d1
    tst.w d0
    bgt.s .or
    add.w #90,d0
    moveq #90,d1
.danger
    moveq #-1,d4             ; encre 15, dalle ou vent actif
    bra.s .trace
.marteau
    move.w Charge,d0
    cmp.w #10,d0
    blo.s .efface
    move.w #DitArme,AlerteTour
    moveq #48,d1
    cmp.w d1,d0
    blo.s .or
    moveq #-1,d4
    moveq #0,d5              ; encre 7, pleine charge
    bra.s .largeur
.or
    moveq #0,d4              ; encre 5, préavis ou charge
.trace
    move.w d4,d5
.largeur
    move.w #2,EffaceJauge
    mulu #64,d0
    divu d1,d0
    move.w #$fffe,d6
    bra.s .barre
.efface
    tst.w EffaceJauge
    beq.s .fin
    subq.w #1,EffaceJauge
    moveq #0,d6
    moveq #0,d0
.barre
    move.l Dos,a0
    lea 187*160+64(a0),a0
    moveq #3,d3
.mot
    moveq #-1,d1
    sub.w #16,d0
    bpl.s .plein
    move.w d0,d2
    neg.w d2
    cmp.w #16,d2
    blo.s .decale
    moveq #16,d2
.decale
    lsl.w d2,d1
.plein
    and.w d6,d1
    move.w d1,(a0)
    move.w d1,4(a0)
    move.w d1,d2
    and.w d5,d2
    move.w d2,6(a0)
    ; Le creux reste lisible en bleu sombre (encre 2).
    move.w d1,d2
    and.w d4,d2
    not.w d1
    and.w d6,d1
    or.w d2,d1
    move.w d1,2(a0)
    move.l (a0),160(a0)
    move.l 4(a0),164(a0)
    addq.l #8,a0
    dbra d3,.mot
.fin
    rts

; Une seule ligne de texte par image : le titre d'abord, sinon la consigne.
; Chacune est écrite une fois sur les deux pages, quand elle change.
Textes
    move.w Direction,d0
    or.w Elan,d0
    or.w Geste,d0
    or.w Rappel,d0
    or.w Porte,d0
    bne.s .bouge
    tst.w Sol
    beq.s .bouge
    cmp.w #50,ReposTour
    bhs.s .titre
    addq.w #1,ReposTour
    bra.s .titre
.bouge
    clr.w ReposTour
.titre
    moveq #0,d0
    move.w Cote,d0
    divu #Marche*16,d0
    and.l #$ffff,d0
    move.w Butin,d1
    lsl.w #8,d1
    or.w d0,d1
    cmp.w Temoin,d1
    beq.s .memeTitre
    move.w d1,Temoin
    ; Composer sur cette image, écrire sur les huit suivantes : l'étage
    ; change à l'atterrissage, quand le reste coûte le plus.
    move.w #8,AEcrire
    bra ComposeTitre
.memeTitre
    bsr ChoisitConsigne
    cmp.w Annonce,d0
    beq.s .memeConsigne
    move.w d0,Annonce
    move.w #2,AAnnoncer
.memeConsigne
    tst.w AAnnoncer
    bne.s .consigne
    tst.w AEcrire
    beq.s .fin
    subq.w #1,AEcrire
    lea Entete,a1
    move.l Dos,a0
    lea 3*160+8(a0),a0
    move.w AEcrire,d3
    ; Le titre variable se compose toujours par quarts de ligne.
    btst #2,d3
    bne.s .gauche
    lea 18(a1),a1
    lea 72(a0),a0
.gauche
    and.w #2,d3
    eor.w #2,d3
    add.w d3,d3
    moveq #17,d2
    bra EcritLettres
.fin
    rts
.consigne
    subq.w #1,AAnnoncer
    move.l Dos,a0
    lea 190*160+8(a0),a0
    move.w Annonce,d0
; D0 = numéro, A0 = début de ligne. Deux lettres par mot, encre 6.
TraceConsigne
    mulu #36*7,d0
    lea Bandeaux,a1
    adda.w d0,a1
    moveq #6,d2
.ligne
colonne set 0
    rept 18
    move.w (a1)+,d1
    move.w d1,colonne+2(a0)
    move.w d1,colonne+4(a0)
colonne set colonne+8
    endr
    lea 160(a0),a0
    dbra d2,.ligne
    rts

; D0 = consigne utile à cet endroit. Détruit D1-D2/D4/A0-A1.
ChoisitConsigne
    move.w AlerteTour,d0
    bne .fin
    tst.b Touches+$23
    bne.s .aide
    cmp.w #50,ReposTour
    blo.s .avis
.aide
    tst.w Sol
    beq.s .avis
    move.l Support,d0
    bne PisteTour
.avis
    move.w Avis,d0
    tst.w DureeAvis
    bne .fin
    ; Un levier tout proche.
    lea Leviers,a0
    moveq #NbLeviers-1,d2
.levier
    move.w (a0)+,d0
    sub.w Angle,d0
    add.w #4000,d0
    move.w (a0)+,d1
    cmp.w Cote,d1
    bne.s .autre
    cmp.w #8000,d0
    bhi.s .autre
    moveq #DitLevier,d0
    tst.l CleTenue
    beq .fin
    moveq #DitMains,d0
    bra .fin
.autre
    dbra d2,.levier
    moveq #DitMonte,d0
    tst.w SurLift
    bne .fin
    moveq #DitPortee,d0
    tst.l CleTenue
    bne .fin
    tst.w Sol
    beq.s .ailleurs
    bsr CherchePorte
    move.w d0,d1
    beq.s .ailleurs
    moveq #DitSerrure,d0
    cmp.w #5,d1
    bhs .fin
    moveq #DitPassage,d0
    rts
.ailleurs
    moveq #DitIntro,d0
    cmp.w #2*384,Cote
    bls .fin
    moveq #DitEcu,d0
    cmp.w #4*384,Cote
    bls .fin
    moveq #DitCalme,d0
    cmp.w #28*384,Cote
    bhs .fin

    move.w Niveau,d0
    subq.w #1,d0            ; DitNiveau1 à DitNiveau5
.fin
    rts

; H ou deux secondes immobile. Partir du tronçon sous les pieds,
; jamais de l'angle le plus court vers une clé de l'autre côté du mur.
PisteTour
    move.l d0,a0
    tst.w SurLift
    beq.s .pierre
    moveq #DitMonte,d0
    move.w 4(a0),d1
    cmp.w 8(a0),d1
    blo.s .fin
    moveq #DitSautG,d0
.fin
    rts
.pierre
    ; Huit octets par tronçon de Plan, quatre par piste.
    sub.l #Plan,d0
    lsr.w #1,d0
    lea Pistes,a0
    adda.w d0,a0
    moveq #0,d1
    move.b (a0)+,d1
    bne.s .associe
    moveq #0,d0
    move.b (a0),d0
    bra .passage
.associe
    lea Cles,a1
    adda.w d1,a1             ; état de la clé associée à ce tronçon
    move.w (a1),d2
    moveq #0,d0
    move.b (a0),d0
    cmp.w #3,d2
    beq.s .ouverte
    cmp.w #1,d2
    beq.s .porte
    tst.w d2
    beq.s .libre
    ; Clé posée ou lancée. Sur le balcon, actionner le levier avant
    ; de la reprendre pour ne pas repartir les mains pleines.
    move.w -2(a1),d1
    sub.w Cote,d1
    bgt.s .dessus
    blt.s .dessous
    cmp.w #DitBraise,d0
    bne.s .ramasse
    tst.w Couleur
    bne.s .ramasse
    moveq #DitInverse,d0
    rts
.ramasse
    cmp.w #2,d2
    bne.s .sens
    moveq #DitReprends,d0
    rts
.dessus
    moveq #DitPlusHaut,d0
    rts
.dessous
    moveq #DitDessous,d0
    rts
.ouverte
    move.b 2(a0),d0
    bra.s .passage
.porte
    move.b 1(a0),d0
    cmp.w #DitQuartz,d0
    bne.s .passage
    tst.w Couleur
    bne.s .rend
    moveq #DitDepose,d0
    rts
.libre
    cmp.w #DitDroite,d0
    beq.s .sens
    cmp.w #DitBraise,d0
    bne.s .passage
    tst.w Couleur
    beq.s .rend
    moveq #DitChange,d0
    rts
.sens
    moveq #DitDroite,d0
    move.w -4(a1),d1
    sub.w Angle,d1
    bpl.s .rend
    moveq #DitGauche,d0
.rend
    rts
.passage
    cmp.w #DitPassageG,d0
    beq.s .aligne
    cmp.w #DitPassageD,d0
    bne.s .rend
.aligne
    bsr CherchePorte
    tst.w d0
    beq.s .cherche
    moveq #DitPassage,d0
    rts
.cherche
    move.w d2,d0
    rts

ComposeTitre
    lea Entete,a1
    lea Gabarit(pc),a0
.copie
    move.b (a0)+,(a1)+
    bne.s .copie
    lea Entete,a1
    move.w Butin,d0
    add.b #'0',d0
    move.b d0,27(a1)
    moveq #0,d0
    move.w Cote,d0
    divu #Marche*16,d0
    lea 31(a1),a1
DeuxChiffres
    and.l #$ffff,d0
    divu #10,d0
    add.b #'0',d0
    move.b d0,(a1)
    swap d0
    add.b #'0',d0
    move.b d0,1(a1)
    rts
Gabarit dc.b "HEART OF THE MOUNTAIN GEMS 0/9 00/30",0
    even
    include "out/consignes.i"
