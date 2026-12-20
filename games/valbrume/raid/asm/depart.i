; Une rencontre au quai, le départ de Bram, puis la mer calme.
; Les deux bateaux occupent des banques différentes. Le port conserve
; ses marins jusqu'au dernier combat et ne transporte aucun boss.
Voilier equ BanqueRaid-14960
; Pas des silhouettes défini par raid/generators/depart.rb.
CoqueLoin equ 4608
CoquePres equ 7744
FinFuite equ Paysages+15760
LargueAmarres
    moveq #2,d0
FilmPort
    move.w d0,FilmMer
    move.w #4,PagesMer
    move.w #-1,CleRade
    move.w #4,Bilan
    move.w #1,Traversee
    clr.b FrontFeu
    st Feu
    ifnd CONTINENT
    tst.w EnMer
    beq DecalagesCoque
    rts
    else
    bra DecalagesCoque
    endc
VersMer
    move.w #3,Transition
    rts

TempsMer
    ifd CONTINENT
    cmp.w #4,FilmMer
    bne.s .avance
    ; Un nouvel appui sur Feu ramène au menu après le départ.
    move.b Feu,d1
    move.b Manche,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    move.b d0,Feu
    beq.s .houle
    tst.b d1
    bne.s .houle
    cmp.w #562,Traversee
    bhs OuvreMenu
.houle
    addq.w #1,Traversee
    cmp.w #1024,Traversee
    blo.s .attente
    move.w #768,Traversee
.attente
    rts
.avance
    endc
    addq.w #1,Traversee
    move.b Feu,d1
    move.b Manche,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    move.b d0,Feu
    beq.s .attend
    tst.b d1
    bne.s .attend
    ifd CONTINENT
    ; Les derniers coups enchaînés ne doivent pas escamoter le départ.
    cmp.w #50,Traversee
    blo.s .attend
    endc
    bra.s .fin
.attend
    cmp.w #1,FilmMer
    bne.s .duree
    cmp.w #48,Traversee
    bne.s .duree
    move.w #19,Bruit
.duree
    cmp.w #320,Traversee
    blo.s .suite
.fin
    cmp.w #2,FilmMer
    ifd CONTINENT
    bne.s .combat
    move.w #4,FilmMer
    st Feu
    clr.b FrontFeu
    move.w #512,Traversee
    move.w #10,Bruit
    rts
.combat
    else
    beq VersMer
    endc
    clr.w Traversee
    clr.w FilmMer
    move.l #$00010001,Rideau
    move.l #$00010001,Rideau+4
    tst.w EnMer
    bne.s .kraken
    clr.w Bilan
    rts
.kraken
    clr.w Bilan
    bra EntreeRoi
.suite
    rts
RejoueKraken
    jsr NouvellePartie
    move.w ScoreDuel,Points
    bra EntreeRoi

; Les caches de la visite et du combat sont libres pendant le départ.
; Les trois derniers décalages du grand bateau empruntent les phases
; 1 à 7 de la rive. OuvreMenu les rétablit avant une nouvelle partie.
PhasesLointaines
    dc.l Paysages,Intact,Intact+CoqueLoin,Intact+2*CoqueLoin,Intact+3*CoqueLoin
    dc.l FinFuite,FinFuite+CoqueLoin,FinFuite+2*CoqueLoin
PhasesProches
    dc.l Voilier,Intact,Intact+CoquePres,FinFuite,FinFuite+CoquePres
    dc.l Berges+3328,Berges+3328+CoquePres,Berges+3328+2*CoquePres

DecalagesCoque
    lea PhasesLointaines(pc),a4
    cmp.w #1,FilmMer
    beq.s .pret
    lea PhasesProches(pc),a4
.pret
    move.l (a4)+,a5
    moveq #2,d2
.phase
    move.l (a4)+,a0
    move.l a5,a1
    moveq #103,d7
.ligne
    move.w (a1)+,d6
    move.w d6,(a0)+
    tst.b d6
    bmi.s .suite
    and.w #255,d6
    lea VideCoque(pc),a3
.groupe
    move.l a1,a2
    rept 5
    move.w (a3)+,d0
    swap d0
    move.w (a1)+,d0
    lsr.l d2,d0
    move.w d0,(a0)+
    endr
    move.l a2,a3
    dbra d6,.groupe
.suite
    dbra d7,.ligne
    addq.w #2,d2
    cmp.w #16,d2
    blo.s .phase
    rts
VideCoque dc.w -1,0,0,0,0

; A4 marque la première adresse interdite du rang. Un groupe tronqué
; est sauté dans la source, sans jamais atteindre le bord gauche suivant.
DessineCoque
    lea (a0,d6.w),a4
    moveq #103,d7
    moveq #0,d3
.ligne
    move.b (a1)+,d3
    moveq #0,d4
    move.b (a1)+,d4
    bmi.s .suite
    lea (a0,d3.w),a2
.groupe
    cmpa.l a4,a2
    bhs.s .coupe
    move.w (a1)+,d1
    beq.s .plein
    cmp.w #-1,d1
    beq.s .vide
    swap d1
    move.w -2(a1),d1
    rept 2
    move.l (a2),d0
    and.l d1,d0
    or.l (a1)+,d0
    move.l d0,(a2)+
    endr
    bra.s .avance
.plein
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)+
    bra.s .avance
.vide
    addq.l #8,a1
    addq.l #8,a2
.avance
    dbra d4,.groupe
    bra.s .suite
.coupe
    addq.w #1,d4
    add.w d4,d4
    lea (a1,d4.w),a1
    lsl.w #2,d4
    adda.w d4,a1
.suite
    lea 160(a4),a4
    lea 160(a0),a0
    dbra d7,.ligne
    rts

    ifnd CONTINENT
; La banque du large conserve son format rectangulaire.
PhaseCoque
    lea Intact,a0
    lea Voilier,a1
    moveq #103,d7
.ligne
    ; Groupe transparent à gauche de la voile.
    moveq #4,d6
    moveq #-1,d1
.bord
    move.w d1,d0
    swap d0
    move.w (a1)+,d0
    lsr.l d2,d0
    move.w d0,(a0)+
    moveq #0,d1
    dbra d6,.bord
    moveq #44,d6
.groupe
    move.w -10(a1),d0
    swap d0
    move.w (a1)+,d0
    lsr.l d2,d0
    move.w d0,(a0)+
    dbra d6,.groupe
    dbra d7,.ligne
    rts
    endc

; Les mâts avancent de deux pixels toutes les seize VBL. Leurs seize
; rangs composés tiennent dans la marge de la silhouette du voilier.
; A0 vise la ligne 84 à l'entrée, la ligne 124 à la sortie.
CacheRade equ Voilier+CoquePres
PeintRade
    move.w Traversee,d4
    lsr.w #3,d4
    and.w #254,d4
    cmp.w CleRade,d4
    beq.s .copie
    move.w d4,CleRade
    jsr PeintPignons
    move.l a0,-(sp)
    lea -32*160(a0),a1
    lea CacheRade,a0
    moveq #15,d7
    suba.l a6,a6
    jsr CopieRoute
    move.l (sp)+,a0
    rts
.copie
    lea Village+36864,a1
    moveq #7,d7
    suba.l a6,a6
    jsr CopieRoute
    lea CacheRade,a1
    moveq #15,d7
    jsr CopieRoute
    ; Les seize rangs d'eau sous les mâts sont opaques.
    move.w CleRade,d0
    move.w d0,d1
    and.w #14,d1
    mulu #2304,d1
    lea Village+2048,a1
    adda.l d1,a1
    and.w #240,d0
    lsr.w #1,d0
    adda.w d0,a1
    moveq #15,d7
    jmp CopieTalus

DepartValbrume
    move.l Dos,a0
    suba.l a6,a6
    ; Une fois le cartouche et le ciel des quatre pages installés,
    ; le sommet du pavillon, roulis compris, reste au-dessous de y=66.
    tst.w PagesMer
    beq.s .fixe
    subq.w #1,PagesMer
    lea Voilier+12400,a1
    cmp.w #1,FilmMer
    bne.s .titre
    lea Paysages+13200,a1
.titre
    moveq #15,d7
    jsr CopieRoute
    lea Horizon+2560,a1
    moveq #67,d7
    bra.s .ciel
.fixe
    lea 66*160(a0),a0
    lea Horizon+66*160,a1
    moveq #17,d7
.ciel
    jsr CopieRoute
    tst.w EnMer
    beq.s .baie
    move.w Traversee,d0
    lsr.w #1,d0
    lea Arches,a1
    jsr PontCompact
    lea -960(a0),a0
    bra.s .eau
.baie
    bsr PeintRade
.eau
    ; L'eau proche commence à la ligne 154. Les seize rangs qu'elle
    ; recouvre ne sont jamais lus par le Shifter.
    move.w Traversee,d0
    lea Arches,a1
    move.w d0,d1
    and.w #15,d1
    mulu #2944,d1
    adda.l d1,a1
    moveq #29,d7
    jsr TraveeCompacte
    move.w Traversee,d0
    add.w d0,d0
    lea Arches,a1
    jsr PontCompact
    ifd CONTINENT
    cmp.w #4,FilmMer
    bne.s .depart
    bsr Epilogue
.depart
    endc
    ifd ILES
    tst.w EnMer
    beq.s .depart
    bsr RecitMer
.depart
    endc
    ; Départ lent puis vitesse de croisière. Laisser filer le sillage.
    move.w Traversee,d0
    tst.w EnMer
    beq.s .port
    lsr.w #2,d0
    add.w #46,d0
    bra.s .placement
.port
    cmp.w #64,d0
    bhs.s .large
    mulu d0,d0
    lsr.l #7,d0
    add.w #54,d0
    bra.s .placement
.large
    add.w #22,d0
.placement
    cmp.w #320,d0
    bhs .quai
    move.w d0,d2
    and.w #14,d2
    and.w #$fff0,d0
    lsr.w #1,d0
    move.w #160,d6
    sub.w d0,d6
    move.l Dos,a0
    adda.w d0,a0
    move.w Traversee,d0
    lsr.w #2,d0
    and.w #30,d0
    lea Roulis(pc),a2
    adda.w (a2,d0.w),a0
    ifnd CONTINENT
    tst.w EnMer
    beq.s .rade
    movem.l d6/a0,-(sp)
    bsr PhaseCoque
    movem.l (sp)+,d6/a0
    lsr.w #3,d6
    cmp.w #10,d6
    bls.s .taille
    moveq #10,d6
.taille
    lea Intact,a1
    moveq #103,d7
    moveq #100,d5
    bsr PeintCoque
    bra .quai
.rade
    endc
    lea PhasesProches(pc),a1
    cmp.w #1,FilmMer
    bne.s .coque
    lea -36*160(a0),a0
    lea PhasesLointaines(pc),a1
.coque
    move.w d2,d0
    add.w d0,d0
    move.l (a1,d0.w),a1
    move.l a0,-(sp)
    bsr DessineCoque
    move.l (sp)+,a0
    ; SonEira frappe à 48, 80 puis 112. Les deux états de l'éclat
    ; sont des masques distincts. Aucun ne modifie la coque en mémoire.
    cmp.w #1,FilmMer
    bne.s .quai
    move.w Traversee,d0
    sub.w #48,d0
    cmp.w #74,d0
    bhs.s .quai
    and.w #31,d0
    cmp.w #10,d0
    bhs.s .quai
    lea Paysages+CoqueLoin,a1
    cmp.w #4,d0
    blo.s .reflet
    lea 2560(a1),a1
.reflet
    mulu #160,d2
    adda.w d2,a1
    lea 71*160+24(a0),a0
    moveq #15,d7
    moveq #2,d6
    moveq #20,d5
    bsr PeintCoque
.quai
    tst.w EnMer
    bne.s .fin
    move.l Dos,a0
    lea 154*160(a0),a0
    lea Voilier+10400,a1
    moveq #5,d6
    moveq #39,d7
    moveq #50,d5
    cmp.w #1,FilmMer
    bne.s PeintCoque
    lea -16*160(a0),a0
    lea Paysages+10400,a1
    moveq #55,d7
    bra.s PeintCoque
.fin
    rts
Roulis dc.w 11520,11520,11680,11680,11840,11680,11680,11520
    dc.w 11520,11360,11360,11200,11200,11360,11360,11520

; d6 groupes visibles par rang, d5 pas complet du sprite. Le groupe
; suivant hors cadre ne doit jamais atteindre la ligne vidéo suivante.
PeintCoque
    subq.w #1,d6
.ligne
    move.l a0,a2
    move.l a1,a3
    move.w d6,d4
.bloc
    move.w (a3)+,d1
    beq.s .plein
    cmp.w #-1,d1
    beq.s .vide
    swap d1
    move.w -2(a3),d1
    rept 2
    move.l (a2),d0
    and.l d1,d0
    or.l (a3)+,d0
    move.l d0,(a2)+
    endr
    bra.s .avance
.plein
    move.l (a3)+,(a2)+
    move.l (a3)+,(a2)+
    bra.s .avance
.vide
    addq.l #8,a3
    addq.l #8,a2
.avance
    dbra d4,.bloc
    lea 160(a0),a0
    adda.w d5,a1
    dbra d7,.ligne
    rts
    ifd CONTINENT
Epilogue
    lea .texte(pc),a2
    move.l Dos,a0
    lea 0*160(a0),a0
    moveq #39,d7
    bsr TexteVoyage
    move.l Dos,a0
    lea 96*160(a0),a0
    moveq #39,d7
    bsr TexteVoyage
    move.l Dos,a0
    lea 185*160(a0),a0
    moveq #39,d7
    bsr TexteVoyage
    rts
.texte
    dc.b '         VALBRUME I    THE END          '
    dc.b '    BRAM FOLLOWS EIRA INTO THE NIGHT    '
    dc.b '          FIRE OR ESC FOR MENU          '
    endc
    ifd ILES
RecitMer
    lea .texte(pc),a2
    move.l Dos,a0
    lea 176*160(a0),a0
    moveq #39,d7
    bsr TexteVoyage
    move.l Dos,a0
    lea 188*160(a0),a0
    moveq #39,d7
    bsr TexteVoyage
    rts
.texte
    dc.b '     GOBLINS TOOK EIRA TO THE ISLES     '
    dc.b '    BRAM SETS SAIL TO FIND HIS LOVE     '
    endc
