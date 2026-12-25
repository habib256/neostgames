; Le défilement garde le pixel comme unité. Le dessin de la coque
; seul est arrondi au demi-groupe ST. Aucun arrondi ne doit déplacer
; la mer, les pièces ni les obstacles. A2/A3 = nappes après deux pas.
CadreNef
    move.w VueFine,d1
    add.w #128,d1
    asr.w #8,d1
    move.w d1,DecalageVue
    move.w d1,d2
    lsl.w #8,d2
    move.w Ecume,d0
    sub.w d2,d0
    asr.w #2,d2
    sub.w d2,d0
    move.w d0,EcumeVue
    move.w d1,d0
    addq.w #8,d0
    and.w #$fff0,d0
    move.w d0,d2
    asr.w #1,d2
    move.w d2,BlocNef
    ; La pluie et les éclairs ne changent jamais l'abscisse de la nef.
    move.w d1,d0
    addq.w #4,d0
    and.w #$fff8,d0
    move.w d0,DecalageNef
    tst.w d1
    beq.s .fin
    move.w Onde,d0
    sub.w #144,d0
    sub.w d1,d0
    and.w #2047,d0
    add.w d0,d0
    lea Vallee+Relief,a2
    adda.w d0,a2
    move.b RetourMer,d0
    sub.b d1,d0
    and.w #127,d0
    add.w d0,d0
    lea Houle+576*2,a3
    adda.w d0,a3
    move.l a3,Courant
.fin
    rts

; A2/A3 pointent encore sur les deux nappes du dernier pas. La ligne
; d'eau recouvre la partie immergée de la nef. A6 = page invisible.
Peint
    move.l Dos,a6
    move.w Etat,d0
    cmp.w Tableau,d0
    beq.s .fond
    move.w d0,Tableau
    bsr NouveauBord
    cmp.w #3,d0
    bne.s .etat
    moveq #1,d0
.etat
    lea Decor,a1
    cmp.w #3,PlanMer
    bne.s .paysage
    lea Embruns+2352,a1
    moveq #2,d0
.paysage
    move.l a1,VueMer
    mulu #5440,d0
    lea Decor+122*160,a1
    adda.l d0,a1
    move.l a1,Bandeau
.fond
    lea Ciels,a0
    move.w PageCiel,d0
    adda.w d0,a0
    addq.l #2,a0
    move.l a0,Traces
    add.w #512,d0
    cmp.w #1024,d0
    blo.s .page
    moveq #0,d0
.page
    move.w d0,PageCiel
    tst.w RetourPlage
    beq.s .ciel
    subq.w #1,RetourPlage
    ; Restaurer les quatre premières lignes. Les douze suivantes
    ; seront déjà copiées avec les compteurs si Reste est actif.
    move.l a6,a0
    move.l Bandeau,a1
    moveq #3,d7
    tst.w Reste
    bne.s .haut
    ; Un raccourci direct peut laisser Tableau à zéro.
    moveq #15,d7
.haut
    bsr Copie
    bra.s .tout
.ciel
    tst.w Reste
    beq.s .partiel
    ; À l'accostage les deux pages portent déjà le ciel de l'île.
    ; Reste renouvelle les compteurs et le bilan, sans recopier les
    ; 140 lignes du paysage. Restaurer les traces de la dernière passe.
    cmp.w #2,Tableau
    bne.s .tout
.partiel
    bsr RestaureCiel
    bra.s .grain
.tout
    lea 16*160(a6),a0
    move.l Bandeau,a1
    lea 16*160(a1),a1
    moveq #17,d7
    bsr Copie
    ; La mer du plan suit son ciel en mémoire.
    move.l VueMer,a1
    moveq #121,d7
    bsr Copie
.grain
    move.l Traces,a0
    ; Le mât monte au plus 76 lignes au-dessus du pivot. Mémoriser
    ; sur chaque page le début du rectangle à restaurer au prochain tour.
    move.w BlocNef,d0
    cmp.w #(CielBas+76-140)*256,Hauteur
    blt.s .hautMat
    add.w #(CielBas-16)*160,d0
.hautMat
    move.w d0,-2(a0)
    clr.w (a0)+
    move.l a0,Traces
    bsr Meteo
    bsr Orage
    bsr Rideau
    tst.w Reste
    beq .navire
    subq.w #1,Reste
    ; Reprendre aussi l'emplacement du butin et celui du chronomètre.
    lea 4*160(a6),a0
    move.l Bandeau,a1
    lea 4*160(a1),a1
    moveq #11,d7
    bsr Copie
    move.w Etat,d0
    beq.s .navire
    cmp.w #2,d0
    bne.s .cap
    movem.l d0-d7/a0-a5,-(sp)
    jsr PortBilan
    movem.l (sp)+,d0-d7/a0-a5
    bra.s .navire
.cap
    lea 189*160(a6),a0
    subq.w #1,d0
    bne.s .legende
    move.w SurfAuto,d0
.legende
    mulu #2240,d0
    lea Cap+3*160,a1
    adda.w d0,a1
    moveq #8,d7
    bsr Copie
.navire
    bsr Panache
    bsr DessineChenal
    ; Tangage signé, index borné à ±14 pixels par demi-coque.
    move.w PenteVue,d0
    addq.w #8,d0
    asr.w #4,d0
    add.w #224,d0
    bpl.s .positif
    moveq #0,d0
.positif
    cmp.w #448,d0
    ble.s .angle
    move.w #448,d0
.angle
    add.w d0,d0
    lea Angles,a1
    move.w (a1,d0.w),d0
    lea Nef,a1
    adda.l (a1,d0.w),a1
    move.w #140,d2
    bsr DessineNef
    bra EauProche

; A1 = pose et masque, D2 = niveau moyen du plan de jeu.
DessineNef
    move.w Hauteur,d0
    add.w #128,d0
    asr.w #8,d0
    add.w d2,d0
    ; La pose la plus cabrée descend 23 lignes sous le pivot.
    ; Laisser les lignes 186 à 199 au bandeau de navigation.
    cmp.w #162,d0
    ble.s .place
    move.w #162,d0
.place
    mulu #160,d0
    add.w #72,d0
    move.w DecalageNef,d5
    move.w d5,d1
    asr.w #1,d1
    and.w #$fff8,d1
    add.w d1,d0
    ; À l'apogée, seul le premier groupe visible du mât peut toucher
    ; le bandeau. Tenir compte de son angle au lieu de figer la montée.
    move.w (a1),d1
    add.w d0,d1
.sommet
    cmp.w #16*160,d1
    bge.s .visible
    add.w #160,d0
    add.w #160,d1
    bra.s .sommet
.visible
    lea (a6,d0.w),a4
    moveq #-1,d4
    move.w #$55a5,d6
    and.w #15,d5
    bne NefDecalee
.trait
    move.w (a1)+,d0
    cmp.w d4,d0
    beq.s .fin
    lea (a4,d0.w),a0
    move.w (a1)+,d7
.groupe
    move.w (a1)+,d0
    beq.s .plein
    cmp.w d4,d0
    beq.s .vide
    cmp.w d6,d0
    beq.s .noir
    move.w d0,d1
    swap d0
    move.w d1,d0
    rept 2
    move.l (a0),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a0)+
    endr
    dbra d7,.groupe
    bra.s .trait
.plein
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    dbra d7,.groupe
    bra.s .trait
.noir
    move.w (a1)+,d0
    rept 4
    and.w d0,(a0)+
    endr
    dbra d7,.groupe
    bra.s .trait
.vide
    addq.l #8,a0
    dbra d7,.groupe
    bra.s .trait
.fin
    rts

; Un demi-groupe de huit pixels pendant la manœuvre. MOVEP lit un
; octet de chacun des quatre plans. Écrire la moitié gauche dans les
; octets impairs, la droite dans les octets pairs du groupe suivant.
NefDecalee
    lea DemiMasques,a3
.trait
    move.w (a1)+,d0
    cmp.w d4,d0
    beq .fin
    lea (a4,d0.w),a0
    move.w (a1)+,d7
.groupe
    move.w (a1)+,d0
    beq.s .plein
    cmp.w d4,d0
    beq.s .vide
    cmp.w d6,d0
    beq .noir
    ; Même dans un groupe masqué, chaque moitié peut être pleine ou vide.
    moveq #0,d2
    move.b -2(a1),d2
    beq.s .gauchePleine
    cmp.b d4,d2
    beq.s .droite
    lsl.w #2,d2
    movep.l 1(a0),d1
    and.l (a3,d2.w),d1
    movep.l 0(a1),d2
    or.l d1,d2
    movep.l d2,1(a0)
.droite
    moveq #0,d2
    move.b d0,d2
    beq.s .droitePleine
    cmp.b d4,d2
    beq.s .suite
    lsl.w #2,d2
    movep.l 8(a0),d1
    and.l (a3,d2.w),d1
    movep.l 1(a1),d0
    or.l d1,d0
    movep.l d0,8(a0)
.suite
    addq.l #8,a1
.vide
    addq.l #8,a0
    dbra d7,.groupe
    bra .trait
.gauchePleine
    movep.l 0(a1),d1
    movep.l d1,1(a0)
    bra.s .droite
.plein
    movep.l 0(a1),d1
    movep.l d1,1(a0)
.droitePleine
    movep.l 1(a1),d1
    movep.l d1,8(a0)
    bra.s .suite
.noir
    move.w (a1)+,d0
    and.b d0,8(a0)
    and.b d0,10(a0)
    and.b d0,12(a0)
    and.b d0,14(a0)
    lsr.w #8,d0
    and.b d0,1(a0)
    and.b d0,3(a0)
    and.b d0,5(a0)
    and.b d0,7(a0)
    bra.s .vide
.fin
    rts

EauProche
    bsr Ponton
    bsr Surface
    bsr Sillage
    bsr Signal
    bsr PremierPlan
    bsr SignauxMer
    bsr Route
    bsr Averse
    move.l Traces,a0
    clr.w (a0)
    rts

; Restaurer la seule bande de ciel où passe la nef. Les pièces et les
; gouttes qui dépassent ce couloir laissent leur adresse par page.
; Une entrée positive désigne huit lignes d'eau ou de pluie, une entrée
; négative douze lignes de pièce. Ne pas toucher la table de houle A2.
RestaureCiel
    ; La page invisible porte la nef d’il y a deux images.
    move.l Traces,a4
    move.w -2(a4),d0
    lea 16*160+32(a6),a0
    adda.w d0,a0
    move.l Bandeau,a1
    cmp.w #160,d0
    blt.s .mat
    ; En haut, seul le texte des conseils a pu recouvrir les étoiles.
    ; Les gouttes et la foudre gardent leurs propres traces.
    lea 20*160+64(a6),a3
    lea 20*160+64(a1),a1
    moveq #6,d7
.texte
    movem.l (a1)+,d1-d6/a4-a5
    movem.l d1-d6/a4-a5,(a3)
    lea 128(a1),a1
    lea 160(a3),a3
    dbra d7,.texte
    sub.w #(34-16)*160,d0
    moveq #112-CielBas-1,d7
    bra.s .fjord
.mat
    lea 16*160+32(a1),a1
    adda.w d0,a1
    moveq #17,d7
    bsr Milieu
    move.l Traces,a4
    move.w -2(a4),d0
    moveq #77,d7
.fjord
    move.l VueMer,a1
    lea 32(a1,d0.w),a1
    bsr Milieu
    move.l VueMer,a1
    lea -34*160(a1),a1
    move.l Traces,a4
    move.w (a4)+,d1
    beq.s .ponton
    lea Foudre,a3
    adda.w d1,a3
.trait
    move.w (a3)+,d0
    bmi.s .ponton
    addq.l #2,a3
    move.l a1,a0
    cmp.w #34*160,d0
    bhs.s .clair
    move.l Bandeau,a0
.clair
    move.l (a0,d0.w),(a6,d0.w)
    addq.w #4,d0
    move.l (a0,d0.w),(a6,d0.w)
    bra.s .trait
.ponton
    cmp.l #Approche*256,Distance
    blo.s .trace
    lea 76*160+104(a6),a0
    lea 76*160+104(a1),a3
    moveq #35,d7
.quai
    movem.l (a3)+,d0-d6
    movem.l d0-d6,(a0)
    movem.l (a3)+,d0-d6
    movem.l d0-d6,28(a0)
    lea 104(a3),a3
    lea 160(a0),a0
    dbra d7,.quai
.trace
    move.w (a4)+,d0
    beq .mer
    bmi.s .piece
    lea (a1,d0.w),a3
    lea (a6,d0.w),a0
    bra.s .huit
.piece
    bclr #15,d0
    lea (a1,d0.w),a3
    lea (a6,d0.w),a0
    rept 4
    move.l (a3)+,(a0)+
    move.l (a3),(a0)
    lea 156(a0),a0
    lea 156(a3),a3
    endr
.huit
ligne set 0
    rept 8
    move.l ligne(a3),ligne(a0)
    move.l ligne+4(a3),ligne+4(a0)
ligne set ligne+160
    endr
    bra .trace
.mer
    lea 112*160(a6),a0
    move.l VueMer,a1
    lea 78*160(a1),a1
    moveq #43,d7
    bra Copie

Milieu
    rept 2
    movem.l (a1)+,d0-d6/a3-a5
    movem.l d0-d6/a3-a5,(a0)
    lea 40(a0),a0
    endr
    lea 80(a1),a1
    lea 80(a0),a0
    dbra d7,Milieu
    rts

; D7+1 lignes complètes A1 -> A0. Détruit D0-D6/A4.
Copie
    ; Quatre transferts de 40 octets par ligne. Sauver les pointeurs
    ; de houle une fois par rectangle pour dégager deux registres.
    movem.l a2-a3,-(sp)
.ligne
    rept 4
    movem.l (a1)+,d0-d6/a2-a4
    movem.l d0-d6/a2-a4,(a0)
    lea 40(a0),a0
    endr
    dbra d7,.ligne
    movem.l (sp)+,a2-a3
    rts

Cote
    move.w (a2),d0
    muls Ampleur,d0
    asr.l #8,d0
    add.w (a3),d0
    add.w #128,d0
    asr.w #8,d0
    cmp.w #2,PlanMer
    bne.s .fin
    sub.w #20,d0
.fin
    rts

Surface
    move.l Courant,a3
    lea 140*160(a6),a4
    lea Cretes,a5
    moveq #0,d5
    move.b Phase,d5
    sub.b DecalageVue+1,d5
    lsr.w #3,d5
    ; Quatre phases de 17 pentes. Un groupe fait avancer de deux
    ; phases modulo quatre. Le bit 1 change dans les deux demi-octets.
    and.w #3,d5
    mulu #17,d5
    bsr Cote
    move.w d0,d4
    moveq #19,d7
.tile
    move.w d4,(a5)+
    lea 32(a2),a2
    lea 32(a3),a3
    bsr Cote
    move.w d0,d3
    cmp.w #2,PlanMer
    bne.s .proche
    moveq #16,d0
    lea Vallee+EcumeLarge,a1
    bra.s .motif
.proche
    lea Vagues,a1
    move.w d5,d0
    addq.w #8,d0
.motif
    add.w d3,d0
    sub.w d4,d0
    add.w d0,d0
    adda.w (a1,d0.w),a1
    bsr PanEau
    eor.w #$22,d5
    dbra d7,.tile
    move.w d4,(a5)
    tst.w Etat
    beq.s .fin
    cmp.l #Approche*256,Distance
    blo.s DosVague
.fin
    rts

; Une veine turquoise court dans la pente de réception. Elle commence
; un groupe après le vrai sommet et s'éteint au bas du versant.
; Cretes contient les ordonnées interpolées à chaque bord de travée.
DosVague
    move.w Onde,d6
    sub.w #144+192,d6
    sub.w DecalageVue,d6
    lea Cretes,a3
    lea 142*160(a6),a4
    lea Caps,a5
    moveq #19,d7
.pan
    btst #8,d6
    beq.s .suite
    move.w d6,d0
    lsr.w #7,d0
    and.w #14,d0
    move.w d6,d1
    and.w #255,d1
    sub.w (a5,d0.w),d1
    sub.w #16,d1
    cmp.w #64,d1
    bhi.s .suite
    move.w 2(a3),d0
    cmp.w (a3),d0
    ble.s .suite
    muls #160,d0
    lea (a4,d0.w),a0
    move.w Temps,d2
    add.w d2,d2
    sub.w d1,d2
    lsr.w #2,d1
    add.w d1,d2
    move.w #$fc21,d1
    rol.w d2,d1
    move.w d1,d3
    not.w d3
    ; Couleur 12, puis une seconde ligne d'écume plus fine.
    and.w d3,(a0)
    and.w d3,2(a0)
    or.w d1,4(a0)
    or.w d1,6(a0)
    and.w #$c318,d1
    ror.w #4,d1
    not.w d1
    and.w d1,640(a0)
    and.w d1,642(a0)
    not.w d1
    or.w d1,644(a0)
    or.w d1,646(a0)
.suite
    add.w #16,d6
    addq.l #2,a3
    addq.l #8,a4
    dbra d7,.pan
    rts

; Entrées de la boucle déroulée de PanEau, de 16 lignes masquées à zéro.
SautsMasque
pente set 0
    rept 17
    dc.w pente*PasMasque
pente set pente+1
    endr
PanEau
    ; D0 = premier rang de la crête, D6 = premier rang opaque.
    move.w d4,d0
    move.w d3,d6
    cmp.w d0,d6
    bge.s .sens
    exg d0,d6
.sens
    move.w d3,d4
    moveq #16,d2
    add.w d0,d2
    sub.w d6,d2
    add.w d2,d2
    move.w SautsMasque(pc,d2.w),d2
    muls #160,d0
    lea (a4,d0.w),a0
    ; Les 26 premières lignes opaques portent tout le relief. Sous
    ; la ligne moyenne, terminer par des groupes unis si nécessaire.
    jmp .masque(pc,d2.w)
.masque
    rept 16
    move.w (a1)+,d0
    move.w d0,d1
    swap d0
    move.w d1,d0
    move.l (a0),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a0)+
    move.l (a0),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a0)
    lea 156(a0),a0
    endr
.suite
    tst.w d6
    bmi.s .corps
    lsl.w #3,d6
    jmp .corps(pc,d6.w)
.corps
    rept 26
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)
    lea 156(a0),a0
    endr
.remplit
    tst.w d6
    bpl .avance
    lsl.w #3,d6
    moveq #0,d0
    move.l #$0000ffff,d1
    lea .avance(pc),a1
    jmp (a1,d6.w)
    rept 76
    move.l d0,(a0)+
    move.l d1,(a0)
    lea 156(a0),a0
    endr
.avance
    addq.l #8,a4
    rts
PasMasque equ (.suite-.masque)/16

; Les trois indices de garde permettent de lire quatre motifs d'un coup.
; Garder les 64 pixels dans les registres jusqu'à la dernière répétition.
QuartClapot macro
    move.w (a1)+,d0
    movem.l (a3,d0.w),d1-d2
    move.w (a1)+,d0
    movem.l (a3,d0.w),d3-d4
    move.w (a1)+,d0
    movem.l (a3,d0.w),d5-d6
    move.w (a1)+,d0
    movem.l (a3,d0.w),a4-a5
    endm

PremierPlan
    moveq #0,d0
    move.b EcumeVue,d0
    move.w d0,d1
    and.w #15,d0
    mulu #20*22,d0
    lsr.w #3,d1
    and.w #14,d1
    lea Clapot+16*20*22,a3
    lea Clapot,a1
    adda.w d0,a1
    lea 16(a1),a2
    adda.w d1,a1
    lea 166*160(a6),a0
    moveq #19,d7
    tst.w Etat
    bne.s .ligne
    moveq #6,d7
.ligne
    ; Période de 128 pixels. Le dernier demi-motif couvre le bord droit.
    QuartClapot
    movem.l d1-d6/a4-a5,(a0)
    movem.l d1-d6/a4-a5,64(a0)
    movem.l d1-d6/a4-a5,128(a0)
    cmpa.l a2,a1
    blo.s .reste
    lea -16(a1),a1
.reste
    QuartClapot
    movem.l d1-d6/a4-a5,32(a0)
    movem.l d1-d6/a4-a5,96(a0)
    cmpa.l a2,a1
    blo.s .suivante
    lea -16(a1),a1
.suivante
    lea 160(a0),a0
    lea 22(a1),a1
    lea 22(a2),a2
    dbra d7,.ligne
    rts

; Un changement de vue ou de tableau renouvelle les deux fonds.
; Les chiffres sont positifs, -1 impose une première copie. Préserver D0.
NouveauBord
    move.w #2,Reste
    move.l Dos,PageBord
    lea CacheBord,a0
    moveq #-1,d1
    rept 7
    move.l d1,(a0)+
    endr
    rts

Route
    tst.w Etat
    bne.s .jeu
    lea Menu,a1
    lea 173*160(a6),a0
    moveq #15,d7
    bsr Copie
    move.w Choix,d0
    addq.w #1,d0
    mulu #7*160,d0
    adda.w d0,a1
    moveq #6,d7
    bsr Copie
    lea Menu+12*160,a1
    moveq #3,d7
    bsr Copie
    bra MenuSuite
.jeu
    ; A5 désigne les valeurs du dernier dessin sur cette page vidéo.
    ; La page voisine peut encore porter les chiffres précédents.
    lea CacheBord,a5
    cmpa.l PageBord,a6
    beq.s .page
    lea 14(a5),a5
.page
    bsr Chronometre
    moveq #0,d0
    move.w Pieces,d0
    cmp.w #9999,d0
    bls.s .or
    move.w #9999,d0
.or
    cmp.w 4(a5),d0
    beq.s .serie
    move.w d0,4(a5)
    divu #100,d0
    move.l d0,d4
    cmp.w 6(a5),d0
    beq.s .unites
    move.w d0,6(a5)
    lea 7*160+8(a6),a0
    lea Chiffres,a1
    bsr Paire
.unites
    swap d4
    move.w d4,d0
    lea 7*160+16(a6),a0
    lea Chiffres,a1
    bsr Paire
    ; La série et le record encadrent la jauge. Deux chiffres chacun.
.serie
    move.w Chaine,d0
    cmp.w 8(a5),d0
    beq.s .record
    move.w d0,8(a5)
    lea Chiffres,a1
    lea 7*160+32(a6),a0
    bsr Paire
.record
    move.w RecordSurf,d0
    cmp.w 10(a5),d0
    beq.s .avancee
    move.w d0,10(a5)
    lea Chiffres,a1
    lea 7*160+112(a6),a0
    bsr Paire
.avancee
    move.l Distance,d1
    ; 256 pixels sur trois tronçons. Le quotient donne la largeur
    ; totale, la partie basse la largeur du dernier mot incomplet.
    divu #Etendue,d1
    cmp.w 12(a5),d1
    beq .actions
    move.w d1,12(a5)
    lea 187*160+16(a6),a0
    move.w d1,d0
    and.w #15,d0
    lsr.w #4,d1
    moveq #15,d7
    moveq #-1,d2
.suite
    tst.w d1
    bgt.s .plein
    blt.s .vide
    moveq #16,d3
    sub.w d0,d3
    lsl.w d3,d2
    bra.s .plein
.vide
    clr.w d2
.plein
    move.w d2,(a0)+
    move.w #-1,(a0)+
    move.w d2,(a0)+
    move.w d2,d4
    not.w d4
    move.w d4,(a0)+
    subq.w #1,d1
    dbra d7,.suite
    ; Deux encoches blanches aux tiers de la jauge de 256 pixels.
    lea 186*160(a6),a0
    moveq #2,d7
.tiers
    or.l #$04000400,56(a0)
    or.w #$0400,60(a0)
    and.w #$fbff,62(a0)
    or.l #$00200020,96(a0)
    or.w #$0020,100(a0)
    and.w #$ffdf,102(a0)
    lea 160(a0),a0
    dbra d7,.tiers
.actions
    ; Souligner les commandes actives en turquoise sur le fond 8
    ; du bandeau (ligne vide 197, groupes de 16 pixels).
    ; Sur les deux pages, réécrire aussi les indicateurs relâchés.
    cmp.w #1,Etat
    bne .retour
    lea 197*160+4(a6),a0
    ; Axe gauche/droite. Sans voile, représenter l'allure signée.
    ; Avec feu, les deux demi-jauges suivent le poids de Bram.
    move.w Assiette,d0
    tst.b SousVoile
    bne.s .axe
    move.w Allure,d0
    asr.w #6,d0
    neg.w d0
    cmp.w #-16,d0
    bge.s .axe
    moveq #-16,d0
.axe
    moveq #0,d1
    moveq #0,d2
    tst.w d0
    bmi.s .droite
    moveq #-1,d1
    lsl.w d0,d1
    not.w d1
    bra.s .barre
.droite
    neg.w d0
    moveq #-1,d2
    lsr.w d0,d2
    not.w d2
.barre
    move.w d1,16(a0)
    move.w d2,24(a0)
    ; Une barre corail atteint 64 pixels à pleine charge.
    ; Elle reste pleine tant que le bouton est enfoncé. Le turquoise
    ; prend le relais au lâcher, même pour un saut mis en attente.
    move.w ChargeNef,d2
    beq.s .vol
    mulu #32,d2
    divu #ChargeMax,d2
    lea 36(a0),a1
    moveq #3,d3
.jauge
    moveq #0,d0
    tst.w d2
    ble.s .trait
    moveq #-1,d0
    cmp.w #8,d2
    bhs.s .trait
    moveq #8,d1
    sub.w d2,d1
    add.w d1,d1
    lsl.w d1,d0
.trait
    move.w d0,(a1)+
    move.w d0,(a1)+
    move.w d0,(a1)+
    addq.l #2,a1
    subq.w #8,d2
    dbra d3,.jauge
    bra.s .pique
.vol
    move.w Vol,d0
    or.w Appel,d0
    or.w SautLibre,d0
    sne d0
    ext.w d0
    moveq #0,d1
    move.l d1,36(a0)
    move.l d1,44(a0)
    move.l d1,52(a0)
    move.l d1,60(a0)
    move.w d0,40(a0)
    move.w d0,48(a0)
    move.w d0,56(a0)
    move.w d0,64(a0)
.pique
    tst.w Plongee
    sne d0
    ext.w d0
    move.w d0,120(a0)
    move.w d0,128(a0)
    move.w d0,136(a0)
    move.w Appel,d0
    or.w SautLibre,d0
    or.w Vol,d0
    sne d0
    ext.w d0
    move.w d0,88(a0)
    move.w d0,96(a0)
    move.w d0,104(a0)
.retour
    rts
