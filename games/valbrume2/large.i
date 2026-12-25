; Plan rapproché au départ et à l'arrivée, grand angle entre les deux.
; La réserve Vallee héberge successivement le clapot, l'illustration,
; la mer ouverte et le clapot de l'île. La page visible reste intacte.
ChangementDePlan
    tst.w PlanMer
    bne .suite
    cmp.l #Grain*256,Distance
    blo .jeu
    ; Montrer deux images du premier impact. Le délai dépend du passage
    ; du seuil, y compris si R coupe les éclairs et le tonnerre.
    tst.w PauseMer
    bne.s .vision
    tst.w Vol
    bne .jeu
    st PauseMer
    bra .jeu
.vision
    clr.w Eclair
    st EauEcrasee
    move.w #1,PlanMer
    move.w #66,PauseMer
    ; Couper la dernière note de pièce pendant le décodage. Le coup
    ; de tonnerre commence dès l'impact, puis décroît sur l'image.
    lea $ffff8800.w,a0
    move.b #8,(a0)
    clr.b 2(a0)
    move.b #9,(a0)
    clr.b 2(a0)
    tst.b Sec
    bne.s .silence
    move.b #6,(a0)
    move.b #31,2(a0)
    move.b #10,(a0)
    move.b #15,2(a0)
.silence
    lea Furie,a0
    bsr OuvrePlan
    move.w #3999,d7
    bsr Convertit
    clr.w Trames
    bra.s .image
.suite
    cmp.w #2,PlanMer
    beq .large
    bhi .jeu
    tst.w PauseMer
    beq .elargit
.image
    ; Relâcher le bouton pendant l'illustration rend la main aussi.
    tst.b Manche
    bmi.s .orage
    clr.w VoileTenue
.orage
    bsr Meteo
    cmp.w #3,Etat
    bne.s .son
    ; En démo, un appui sur feu pendant la vision relance au phare.
    move.b Appui,d0
    or.b Manche,d0
    or.b Touches+$39,d0
    or.b Touches+$1c,d0
    or.b Touches+$1d,d0
    or.b Touches+$10,d0
    bpl.s .relache
    tst.b Feu
    bne.s .son
    bsr Accueil
    move.b #$80,Appui
    bra .jeu
.relache
    clr.b Feu
.son
    ; Roulement grave décroissant durant la vision.
    lea $ffff8800.w,a0
    moveq #0,d1
    tst.b Sec
    bne.s .volume
    move.w PauseMer,d1
    lsr.w #3,d1
    addq.w #6,d1
    move.b #6,(a0)
    move.b #31,2(a0)
.volume
    move.b #10,(a0)
    move.b d1,2(a0)
    cmp.w #64,PauseMer
    bls.s .attend
    lea Vallee,a1
    move.l Dos,a0
    move.w #199,d7
    bsr Copie
.attend
    subq.w #1,PauseMer
    moveq #1,d0
    rts
.elargit
    lea CielDense,a0
    bsr OuvrePlan
    lea Ocean,a0
    bsr DeplieHoule
    bsr CadreMer
    move.w #2,PlanMer
    bsr NouveauBord
    move.w #7*256,d0
    bsr NouveauRepere
    clr.b DemiManche
    ; Au large, décaler le clapot de retour pour qu'il accompagne
    ; le dernier versant descendant quand la houle s'apaise.
    move.w #80*256,RetourMer
    bra.s .jeu
.large
    cmp.l #RetourCote*256,Distance
    blo.s .jeu
    tst.w Vol
    bne.s .jeu
    bsr RetourNef
    move.w #3,PlanMer
.jeu
    moveq #0,d0
    rts

OuvrePlan
    lea Vallee,a1
    move.l Dos,a6
    bra Decompacte

; Le temps de dépliage change avec les motifs de l'eau. Garder la
; dernière image jusqu'à la VBL suivante à chaque changement de focale.
; Ainsi la première image jouable dispose de deux trames. Détruit D1.
CadreMer
    move.w Trames,d1
.attend
    stop #$2300
    cmp.w Trames,d1
    beq.s .attend
    clr.w Trames
    rts

RetourNef
    jsr MusiqueCharge
    bsr RechargeEau
    jsr MusiqueJeu
    bsr CadreMer
    move.w #-1,Tableau
    move.w #2,RetourPlage
    move.w #Rayon*256,d0
NouveauRepere
    ; Garder l’allure, le butin, la distance et la position horizontale
    ; à l’écran. Recentrer ici ferait sauter la nef au changement de plan.
    move.w d0,Demi
    move.w d0,AncienDemi
    lea Poupe,a0
    moveq #(Crete+2-Poupe)/2-1,d0
.raz
    clr.w (a0)+
    dbra d0,.raz
    clr.w ProchainSurf
    clr.w Chaine
    clr.w Serie
    clr.w RafaleSurf
    clr.w Plongee
    clr.w SautLibre
    clr.w ChargeNef
    clr.w DetenteNef
    clr.w Planeur
    clr.w AlerteSaut
    lea Balises,a0
    moveq #(FinMer-Balises)/4-1,d0
.objets
    clr.l (a0)+
    dbra d0,.objets
    clr.w Scintille
    clr.w DureeMer
    clr.w SonMer
    clr.w Eclair
    clr.w Tonnerre
    clr.w Survent
    clr.w Accord
    move.w #64,Onde
    st Calage
    move.w #176*256,Phase
    clr.w RetourMer
    rts

; A0 = 297 nœuds Q8.8. Déplier les quatre paires puis la largeur
; de l'écran à la suite de la vue. Détruit D0-D2 et A0-A1.
DeplieHoule
    lea Vallee+Relief,a1
    move.w #296-1,d2
.troncon
    move.w (a0)+,d0
    move.w (a0),d1
    sub.w d0,d1
    asr.w #3,d1
    rept 8
    move.w d0,(a1)+
    add.w d1,d0
    endr
    dbra d2,.troncon
    ; A1 atteint DemiMasques. Déployer l’octet sur les quatre plans
    ; une fois par chargement. À terre les gardiens réutilisent la zone.
    moveq #0,d0
    move.l #$01010101,d1
    move.w #255,d2
.masque
    move.l d0,(a1)+
    add.l d1,d0
    dbra d2,.masque
    rts

Clairance equ 32*256
; D6 = manche unifié. Vitesse signée en Q8.8. Sur l'eau, contrer
; freine deux fois plus vite que pousser. En vol garder son élan au neutre.
Manoeuvre
    clr.w Accord
    moveq #0,d2
    move.b d6,d1
    and.b #12,d1
    cmp.b #8,d1
    beq.s .avant
    cmp.b #4,d1
    bne.s .neutre
    move.w #-768,d2
    bra.s .pousse
.avant
    move.w #1024,d2
.pousse
    move.w Allure,d1
    eor.w d2,d1
    bmi.s .inverse
    moveq #112,d1
    bra.s .ecart
.inverse
    move.w #224,d1
    bra.s .ecart
.neutre
    moveq #112,d1
    tst.w Vol
    beq.s .ecart
    moveq #4,d1
.ecart
    sub.w Allure,d2
    cmp.w d1,d2
    ble.s .negatif
    move.w d1,d2
    bra.s .applique
.negatif
    neg.w d1
    cmp.w d1,d2
    bge.s .applique
    move.w d1,d2
.applique
    add.w d2,Allure
    ; Recul libre dans le cadre. Une fois la nef à gauche, limiter
    ; le recul du champ à 1 px/pas, en deçà de la vitesse de la houle.
    ; Au large la réduction au tiers assure déjà cette limite.
    cmp.w #2,PlanMer
    beq.s .fin
    move.w #-Clairance-256,d1
    sub.w VueFine,d1
    cmp.w Allure,d1
    ble.s .fin
    move.w d1,Allure
.fin
    rts

; Vitesse en Q8.8. D2 = cible du vent. La différence des immersions
; est l'erreur de pente sur la longueur réelle de la flottaison.
; AppuiMer donne la correction signée, Accord le nombre de pas alignés.
; Une vague bien prise accélère la nef, y compris si le nez est sous
; l'eau comme le reste de la coque. Aucune poussée hydrodynamique en vol.
Glisse
    clr.w AppuiMer
    clr.w Voilure
    tst.b d0
    beq Manoeuvre
    cmp.w #1152,d2
    blo.s .cible
    st Voilure
.cible
    sub.w Allure,d2
    asr.w #5,d2
    tst.w Vol
    bne .libre
    move.w EauAvant,d3
    sub.w EauArriere,d3
    move.w Pente,d4
    add.w d4,d4
    sub.w d3,d4
    cmp.w #2,PlanMer
    bne.s .pente
    muls #3,d4
    muls #3,d3
.pente
    move.w d4,d5
    bpl.s .ecart
    neg.w d5
.ecart
    cmp.w #4*256,d5
    bhi.s .frein
    move.w d3,d1
    bpl.s .descend
    neg.w d1
.descend
    cmp.w #3*256,d1
    blo.s .libre
    cmp.w #384,Allure
    blt.s .libre
    moveq #9,d1
    tst.w d3
    bmi.s .surf
    moveq #15,d1
.surf
    addq.w #1,Accord
    move.w d1,AppuiMer
    add.w d1,d2
    tst.b d0
    beq.s .avance
    ; Même en sortie d'une rafale, ne pas freiner une coque dans l'axe.
    tst.w d2
    bgt.s .avance
    moveq #3,d2
    bra.s .avance
.frein
    sub.w #4*256,d5
    lsr.w #8,d5
    cmp.w #14,d5
    bls.s .sens
    moveq #14,d5
.sens
    ; À erreur égale, une proue enfournée perd plus qu'une proue levée.
    tst.w d4
    bmi.s .corrige
    add.w d5,d5
.corrige
    neg.w d5
    move.w d5,AppuiMer
    add.w d5,d2
.libre
    clr.w Accord
.avance
    add.w d2,Allure
    cmp.w #160,Allure
    bge.s .plafond
    move.w #160,Allure
.plafond
    cmp.w #1408,Allure
    bls.s .fin
    move.w #1408,Allure
.fin
    rts

; Profondeur du champ et progression de la houle. Un palier par leçon,
; avec un raccord linéaire. Dans l'orage les lames montent, se calment au
; milieu, puis culminent. Les 1 024 dernières unités ramènent le calme.
; Détruit D0-D3/A0.
RegleHoule
    move.l Distance,d0
    lsr.l #8,d0
    cmp.w #2,PlanMer
    bne.s .palier
    cmp.w #Accalmie,d0
    blo.s .palier
    neg.w d0
    add.w #RetourCote,d0
    bpl.s .baisse
    moveq #0,d0
.baisse
    mulu #53,d0
    lsr.l #8,d0
    add.w #44,d0
    bra.s .note
.palier
    lea Houles(pc),a0
    move.w PlanMer,d1
    beq.s .phare
    ; Chaque plan a ses huit repères. L'illustration porte le numéro 1.
    lea 16(a0),a0
    sub.w #Grain,d0
    cmp.w #3,d1
    bne.s .phare
    lea 16(a0),a0
    sub.w #Troncon,d0
.phare
    move.w d0,d1
    lsr.w #8,d1
    lsr.w #3,d1
    add.w d1,d1
    adda.w d1,a0
    and.w #2047,d0
    move.w (a0)+,d2
    move.w (a0),d3
    sub.w d2,d3
    muls d0,d3
    asr.l #8,d3
    asr.l #3,d3
    add.w d3,d2
    move.w d2,d0
.note
    move.w d0,Ampleur
    rts
Houles dc.w 100,122,142,164,188,216,240,256
       dc.w 112,200,256,172,120,240,256,256
       dc.w 108,132,152,180,196,186,146,96

; A2/A3 = trains de houle, D0 = abscisse en octets. Résultat en D0.
Niveau
    move.w (a2,d0.w),d1
    muls Ampleur,d1
    asr.l #8,d1
    add.w (a3,d0.w),d1
    move.w d1,d0
    rts

; En mer ouverte, le ciel est repeint jusqu'au fond des creux.
; Le tampon de traces n'est pas relu ici, les deux pages sont neuves.
DessineLarge
    move.l Dos,a6
    tst.w Reste
    beq.s .ciel
    subq.w #1,Reste
    lea Vallee+BasLarge,a1
    tst.w SurfAuto
    beq.s .bandeau
    lea 2240(a1),a1
.bandeau
    lea 186*160(a6),a0
    moveq #13,d7
    bsr Copie
    move.l a6,a0
    lea Vallee+ToileLarge,a1
    moveq #15,d7
    bsr Copie
.ciel
    lea 16*160(a6),a0
    lea Vallee+ToileLarge+16*160,a1
    moveq #103,d7
    bsr Copie
    moveq #2,d6
.fond
    move.w d6,-(sp)
    lea Vallee+110*160,a1
    moveq #9,d7
    bsr Copie
    move.w (sp)+,d6
    dbra d6,.fond
    lea Ciels+2,a0
    move.l a0,Traces
    bsr Meteo
    bsr Orage
    bsr Rideau
    bsr Panache
    bsr OrDuLarge
    move.w PenteVue,d0
    addq.w #8,d0
    asr.w #4,d0
    add.w #112,d0
    bpl.s .positif
    moveq #0,d0
.positif
    cmp.w #224,d0
    ble.s .angle
    move.w #224,d0
.angle
    add.w d0,d0
    lea Vallee+Esquif,a1
    move.w (a1,d0.w),d0
    lea 450(a1),a1
    adda.w (a1,d0.w),a1
    moveq #120,d2
    bsr DessineNef
    bsr Surface
    bsr Deferle
    bsr ContreJour
    bsr Sillage
    bsr Signal
    bsr SignauxMer
    bsr Route
    bra Averse

; Un courant indépendant ondule devant les lames. Sa pointe la plus
; haute reste sous les flotteurs. Le pas est borné à cinq lignes.
ContreJour
    moveq #0,d0
    move.b EcumeVue,d0
    add.w d0,d0
    lea Houle,a2
    adda.w d0,a2
    move.l Courant,a3
    lea 160*160(a6),a4
    bsr.s .hauteur
    move.w d3,d4
    moveq #19,d7
.pan
    lea 32(a2),a2
    lea 32(a3),a3
    bsr.s .hauteur
    moveq #5,d0
    add.w d3,d0
    sub.w d4,d0
    add.w d0,d0
    lea Vallee+RessacLarge,a1
    adda.w (a1,d0.w),a1
    bsr PanEau
    dbra d7,.pan
    rts
.hauteur
    move.w (a2),d3
    add.w (a3),d3
    add.w #256,d3
    asr.w #8,d3
    asr.w #1,d3
    subq.w #1,d3
    rts

; La bourrasque arrache l'écume vers la gauche sur les hautes lames.
; Les éclats suivent les vingt intervalles effectivement affichés.
Deferle
    lea Cretes,a1
    move.l a6,a0
    move.w Temps,d3
    moveq #19,d7
.lame
    move.w (a1)+,d0
    cmp.w #-30,d0
    bgt .suite
    cmp.w (a1),d0
    ble.s .haut
    move.w (a1),d0
.haut
    add.w #140,d0
    move.w d0,d4
    lsr.w #1,d4
    add.w #80,d4
    mulu #160,d4
    mulu #160,d0
    lea (a0,d0.w),a3
    ; Le reflet suit le relief, de moins en moins en profondeur.
    ; Deux trains à contre-courant sur les deux premières encres
    ; du bleu de fond. D4 reste entre les lignes 113 et 135.
    move.w Onde,d2
    add.w d3,d2
    move.w #$9fc4,d1
    ror.w d2,d1
    or.w d1,26*160(a3)
    and.w #$5b6d,d1
    or.w d1,30*160(a3)
    lea (a0,d4.w),a4
    move.w #$7ff1,d1
    rol.w d3,d1
    or.w d1,(a4)
    ror.w #3,d1
    and.w #$3e1c,d1
    or.w d1,160(a4)
    or.w d1,6*160+2(a4)
    cmp.w #-51,-2(a1)
    bgt.s .grains
    move.w #$3f0e,d1
    ror.w d2,d1
    or.w d1,16*160(a4)
    and.w #$f00f,d1
    or.w d1,18*160(a4)
    or.w d1,24*160(a4)
.grains
    move.w #$0c21,d1
    rol.w d3,d1
    bsr Mouton
    and.w #$5555,d1
    rol.w #3,d1
    lea -480(a3),a3
    bsr Mouton
.suite
    addq.w #3,d3
    addq.l #8,a0
    dbra d7,.lame
    tst.w Vol
    bne.s .fin
    move.w EauArriere,d0
    asr.w #8,d0
    add.w #120,d0
    mulu #160,d0
    lea 64(a6,d0.w),a3
    adda.w BlocNef,a3
    move.w #$d280,d1
    move.w Temps,d3
    rol.w d3,d1
    bsr Mouton
    tst.w Gerbe
    beq.s .fin
    lea -800(a3),a3
    bsr Mouton
    move.w EauAvant,d0
    asr.w #8,d0
    add.w #116,d0
    mulu #160,d0
    lea 72(a6,d0.w),a3
    adda.w BlocNef,a3
    bsr Mouton
.fin
    rts
Mouton
    or.w d1,-320(a3)
    or.w d1,-318(a3)
    or.w d1,-316(a3)
    move.w d1,d2
    not.w d2
    and.w d2,-314(a3)
    rts

; Les trois pièces dessinent une trajectoire au-dessus de chaque creux.
; Leur niveau suit la crête d'origine. Le test et le dessin partagent
; la même position. Entre deux dessins la nef avance de moins de 7 px.
Sommets incbin "out/sommets.bin"
OrDuLarge
    moveq #0,d6
    move.b Onde,d6
    subq.w #1,d6
    move.w Onde,d5
    and.w #255,d5
    neg.w d5
    add.w #96,d5
    add.w DecalageVue,d5
    tst.w d6
    bmi .suite
.arc
    move.w d6,d0
    and.w #7,d0
    add.w d0,d0
    lea Caps,a0
    add.w (a0,d0.w),d5
    lea Sommets(pc),a0
    move.w (a0,d0.w),d7
    mulu Ampleur,d7
    lsr.l #8,d7
    neg.w d7
    add.w #103,d7
    lea Prises,a4
    move.w d6,d0
    and.w #63,d0
    adda.w d0,a4
    moveq #0,d4
.piece
    cmp.w #324,d5
    bgt .fin
    cmp.w #-4,d5
    blt.s .autre
    btst d4,(a4)
    bne.s .autre
    move.w d7,d1
    cmp.w #1,d4
    bne.s .prise
    sub.w #12,d1
.prise
    move.w d5,d0
    sub.w DecalageVue,d0
    sub.w #130,d0
    cmp.w #28,d0
    bhi.s .dessine
    move.w Hauteur,d0
    asr.w #8,d0
    add.w #120,d0
    sub.w d1,d0
    addq.w #6,d0
    cmp.w #24,d0
    bhi.s .dessine
    bset d4,(a4)
    addq.w #1,Pieces
    move.w d1,Reflet
    move.w #10,Scintille
    move.w d4,d0
    add.w d0,d0
    lea SonsOr,a0
    move.w (a0,d0.w),Timbre
    move.w #9,SonMer
    bra.s .autre
.dessine
    subq.w #3,d1
    move.w d5,d0
    move.w #256,d2
    bsr MotifMer
.autre
    add.w #48,d5
    addq.w #1,d4
    cmp.w #3,d4
    blo .piece
    sub.w #144,d5
    move.w d6,d0
    and.w #7,d0
    add.w d0,d0
    lea Caps,a0
    sub.w (a0,d0.w),d5
.suite
    add.w #256,d5
    addq.w #1,d6
    cmp.w #256,d6
    beq.s .fin
    cmp.b Onde,d6
    bls .arc
.fin
    rts

; La lèvre blanche signale une rampe de lancement. Un seul sommet
; de la grande houle peut entrer dans le champ à la fois (pas de 512).
; A2 reste la table du plan actif. A6 est la page en cours de dessin.
Panache
    tst.w Etat
    beq .fin
    cmp.l #Approche*256,Distance
    bhs .fin
    move.w Onde,d5
    and.w #511,d5
    neg.w d5
    add.w #336,d5
    add.w DecalageVue,d5
    cmp.w #-16,d5
    bge.s .bord
    add.w #512,d5
.bord
    cmp.w #340,d5
    bgt .fin
    move.w d5,d0
    bpl.s .droite
    moveq #0,d0
.droite
    cmp.w #319,d0
    ble.s .point
    move.w #319,d0
.point
    add.w d0,d0
    move.l Courant,a3
    bsr Niveau
    add.w #128,d0
    asr.w #8,d0
    add.w #130,d0
    cmp.w #2,PlanMer
    bne.s .proche
    sub.w #20,d0
.proche
    mulu #160,d0
    sub.w #20-2,d5
    move.w Temps,d1
    and.w #12,d1
    move.w d5,d2
    and.w #12,d2
    lsr.w #2,d2
    add.w d2,d1
    mulu #72,d1
    lea Levres,a1
    adda.w d1,a1
    asr.w #4,d5
    lsl.w #3,d5
    moveq #2,d7
.colonne
    cmp.w #160,d5
    bhs.s .hors
    move.w d0,d2
    add.w d5,d2
    lea (a6,d2.w),a0
    cmp.w #2,PlanMer
    beq.s .blanc
    ; Au large le ciel entier est repeint. Sur la côte, inscrire
    ; chaque bande de douze lignes dans les traces de la page.
    cmp.w #112*160,d2
    bhs.s .blanc
    bset #15,d2
    move.l Traces,a4
    move.w d2,(a4)+
    move.l a4,Traces
.blanc
    ; Le dessus et les gouttes restent blancs (7). Ombrer en bleu
    ; les pixels abrités par le rang précédent (11), sans second masque.
    moveq #0,d3
    moveq #11,d6
.fil
    move.w (a1)+,d1
    and.w d1,d3
    move.w d3,d4
    move.w d1,d3
    beq.s .vide
    or.w d1,(a0)
    or.w d1,2(a0)
    or.w d1,4(a0)
    eor.w d4,4(a0)
    not.w d1
    and.w d1,6(a0)
    or.w d4,6(a0)
.vide
    lea 160(a0),a0
    dbra d6,.fil
    bra.s .suite
.hors
    lea 24(a1),a1
.suite
    addq.w #8,d5
    dbra d7,.colonne
.fin
    rts
