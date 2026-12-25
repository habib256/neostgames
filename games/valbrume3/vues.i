; Trois tampons de 158 lignes : le paysage visible, son décalage d'un
; pixel et la prochaine vue. Échanger les pointeurs, jamais les images.
TAILLE_VUE equ H_PAYS*PAS_FOND

; D0.W = numéro de vue. Repartir du début si le choix du joueur change.
; Modifie D0, A1. Les blocs LZ restent en mémoire, alignés sur deux octets.
Anticipe
    cmp.w VueReserve,d0
    beq.s .fin
    move.w d0,VueReserve
    lsl.w #2,d0
    lea Panoramas,a1
    move.l (a1,d0.w),a1
    move.w (a1)+,BandesVue
    move.l a1,FluxVue
    move.l ReserveFond,CibleVue
.fin
    rts

; Un bloc par image dans l'attente de la VBL. Conserver la cible contiguë
; pour les références aux bandes déjà dépliées dans cette même vue.
; Le SDK rend les deux pointeurs en fin de bloc. D0-D3, A0-A3 libres.
LitBande
    move.l FluxVue,a0
    move.l CibleVue,a1
    moveq #0,d0
    move.w (a0)+,d0
    bsr Decompacte
    move.l a0,d0
    addq.l #1,d0
    bclr #0,d0
    move.l d0,FluxVue
    move.l a1,CibleVue
    subq.w #1,BandesVue
    rts

; Une vue complète seulement. L'ancienne image devient la réserve.
BasculeVue
    move.l FondCourant,d0
    move.l ReserveFond,FondCourant
    move.l d0,ReserveFond
    move.w VueReserve,DecorActif
    move.w #-1,VueReserve
    move.w #1,NouveauFond
    move.l #-1,Sale
    rts

; Au démarrage, au départ libre ou à la reprise d'un niveau, terminer
; les blocs manquants avant la première image. Aucun accès disque.
OuvreVue
    clr.w Brume
    clr.w Voile
    move.w Etage,d0
    lsl.w #2,d0
    lea Itineraires,a0
    moveq #0,d4
    move.b (a0,d0.w),d4
    cmp.w DecorActif,d4
    beq.s .pret
    move.w d4,d0
    bsr Anticipe
    tst.w BandesVue
    beq.s .montre
.charge
    bsr LitBande
    bne.s .charge
.montre
    bsr BasculeVue
.pret
    ; Même montagne après une chute : recaler le défilement sur le
    ; nouveau départ, même si le tampon n'a pas changé.
    move.w #1,NouveauFond
    lea HeuresDepart(pc),a0
    move.w Etage,d2
    moveq #0,d0
    move.b (a0,d2.w),d0
    bsr PaletteVue
    move.l a0,Lumiere
    move.l a0,Source
    rts

; D0.W = instant 0..47, D4.W = paysage. A0 = palette, D0 et D2 libres.
PaletteVue
    move.w d4,d2
    add.w d2,d2
    lea PalettesVues,a0
    lsl.w #6,d0
    add.w (a0,d2.w),d0
    lea Lumieres,a0
    adda.w d0,a0
    rts

; Toutes les trois trames. La zone pilote le terrain et l'avalanche.
; Les deux vues d'un même versant gardent la même zone. Le changement
; à mi-pente est purement visuel et n'accorde aucune invulnérabilité.
Suite
    move.l PivotX,d0
    moveq #18,d1
    lsr.l d1,d0
    move.l d0,-(sp)
    bsr ZoneDe
    move.w d0,d1
    move.l (sp)+,d0
    moveq #0,d4              ; vue demandée
    moveq #0,d5              ; suivante, à déplier à l'avance
    cmp.w #3,Etat
    beq.s .demo
    move.w Etage,d2
    tst.w Etat
    bne.s .route
    move.w DepartLibre,d2    ; aperçu au choix d'une piste
    beq.s .route
    subq.w #1,d2
.route
    ; Même lumière au sélecteur, en campagne et au retour au refuge.
    lea HeuresDepart(pc),a1
    moveq #0,d3
    move.b (a1,d2.w),d3
    lsl.w #2,d2
    lea Itineraires,a1
    adda.w d2,a1
    moveq #0,d0
    move.w PasNiveau,d0
    cmp.w #AIR_LIBRE,d0
    blo.s .pente
    addq.l #2,a1
    bra.s .heure
.pente
    cmp.w #AIR_LIBRE/2,d0
    blo.s .heure
    addq.l #1,a1
.heure
    ; L'horloge avance aussi pendant les douze secondes du col.
    ; Une piste dure moins d'un cycle, un seul retour à zéro suffit.
    add.w #PasLumiere/2,d0
    divu #PasLumiere,d0
    add.w d3,d0
    cmp.w #NbLumieres,d0
    blo.s .etape
    sub.w #NbLumieres,d0
.etape
    move.b (a1)+,d4
    move.b (a1),d5
    bra.s .choisi
.demo
    ; La démonstration enchaîne trois pentes séparées par le col.
    divu #NbLumieres,d0
    swap d0
    move.w d1,d4
    moveq #VueCol,d5
    cmp.w #3,d1
    bne.s .choisi
    moveq #VueCol,d4
    move.w d0,d5
    lsr.w #3,d5
    lea ApresCol,a1
    move.b (a1,d5.w),d5
.choisi
    bsr PaletteVue
    tst.w Brume
    bne .voile
    cmp.w DecorActif,d4
    beq.s .stable
    move.w d4,d0
    bsr Anticipe
    tst.w BandesVue
    bne Regles
    tst.w Etat
    bne.s .leve
    bsr BasculeVue
.stable
    move.l a0,Lumiere
    move.l a0,Source
    ; Au bilan, le prochain départ est plus utile que le prochain col.
    cmp.w #2,Etat
    bne.s .avance
    move.w Etage,d5
    tst.w Vies
    bne.s .retour
    move.w DepartLibre,d5
    beq.s .retour
    subq.w #1,d5
.retour
    move.w d5,d2
    lsl.w #2,d2
    lea Itineraires,a1
    moveq #0,d5
    move.b (a1,d2.w),d5
.avance
    move.w d5,d0
    bsr Anticipe
    bra Regles
.leve
    move.w #1,Brume
    cmp.w Zone,d1
    beq.s .voile
    move.w #1,Voile
.voile
    ; Une traversée dure deux secondes, le passage du col une seconde.
    ; L'échange des images se fait au blanc maximal.
    move.w Brume,d2
    addq.w #1,Brume
    tst.w Voile
    beq.s .lent
    addq.w #1,Brume
.lent
    addq.w #1,d2
    lsr.w #1,d2
    cmp.w #8,d2
    bne.s .milieu
    cmp.w DecorActif,d4
    beq.s .milieu
    bsr BasculeVue
    move.w d1,Zone
    move.l a0,Source
.milieu
    cmp.w #15,d2
    blo.s .force
    clr.w Brume
    tst.w Voile
    beq.s .force
    clr.w Voile
    move.w #50,Accalmie
.force
    ; D3 = force de 1 à 8, au plus fort au milieu.
    move.w d2,d3
    cmp.w #8,d3
    ble.s .monte
    neg.w d3
    add.w #16,d3
.monte
    move.w d3,d5
    lsl.w #3,d5
    lea Fondus,a3
    adda.w d5,a3
    lea Teintes,a1
    btst #0,d2
    beq.s .tampon
    lea 64(a1),a1
.tampon
    move.l a1,a2
    move.l Source,a0
    moveq #31,d7
.encre
    move.w (a0)+,d0
    ; La brume du col épargne le ciel, les contours et les balises.
    move.l #$379b0000,d4
    btst d7,d4
    beq.s .direct
    moveq #0,d4
    moveq #2,d6
.canal
    lsl.w #4,d0
    move.w d0,d1
    lsr.w #8,d1
    lsr.w #4,d1
    and.w #7,d1
    lsl.w #4,d4
    or.b (a3,d1.w),d4
    dbra d6,.canal
    move.w d4,d0
.direct
    move.w d0,(a1)+
    dbra d7,.encre
    move.l a2,Lumiere
    bra Regles
; Force 0 à 8, puis valeur 0 à 7 : la part de blanc.
Fondus
    dc.b 0,1,2,3,4,5,6,7
    dc.b 0,1,2,3,4,5,6,7
    dc.b 1,2,3,4,4,5,6,7
    dc.b 2,3,3,4,5,5,6,7
    dc.b 3,4,4,5,5,6,6,7
    dc.b 4,4,5,5,5,6,6,7
    dc.b 5,5,5,6,6,6,6,7
    dc.b 6,6,6,6,6,6,6,7
    dc.b 7,7,7,7,7,7,7,7
ApresCol dc.b 1,2,0,1,2,0

; Un pixel panoramique pour 32 pixels de piste. Si le ST est occupé,
; patienter jusqu'à la fin du décalage sans rattrapage brusque.
; D0-D2, A0-A1 libres, résultat dans PhaseFond.
Panoramique
    move.l VueX,d0
    lsr.l #5,d0
    tst.w NouveauFond
    bne.s .montre
    tst.w PrepReste
    bne.s .fin
    cmp.l PasFond,d0
    bls.s .fin
    move.l FondCourant,d1
    move.l SuivantFond,FondCourant
    move.l d1,SuivantFond
.montre
    clr.w NouveauFond
    move.l d0,PasFond
    move.l SuivantFond,PrepCible
    move.l FondCourant,a0
    move.l a0,PrepSource
    lea -(HAUT+CIEL_VIDE)*PAS_FOND(a0),a0
    move.l a0,PhaseFond
    move.w #H_PAYS,PrepReste
.fin
    rts

; Occuper le temps libre avant la VBL avec une seule ligne par appel.
; Quatre plans ST, vingt mots par plan. Le bit de gauche revient à droite.
; MOVE conserve X entre les ADDX successifs. D0, A0-A1 libres.
Prepare
    tst.w PrepReste
    beq .fin
    move.l PrepSource,a0
    move.l PrepCible,a1
PlanFond set 0
    rept 4
    move.w PlanFond(a0),d0
    add.w d0,d0
MotFond set PlanFond+152
    rept 20
    move.w MotFond(a0),d0
    addx.w d0,d0
    move.w d0,MotFond(a1)
MotFond set MotFond-8
    endr
PlanFond set PlanFond+2
    endr
    add.l #PAS_FOND,PrepSource
    add.l #PAS_FOND,PrepCible
    subq.w #1,PrepReste
.fin
    rts
