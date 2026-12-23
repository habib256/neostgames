; Zéro désigne le panorama à quatre plans de la banque locale.
; Les numéros non nuls correspondent aux cartouches du voyage.
ChoisitEtape
    moveq #0,d0
    tst.w Epreuve
    beq.s .recit
    ; L'arène montre le lieu choisi, comme le récit.
    cmp.w #Arene,Epreuve
    bne.s .choix
.recit
    move.w Port,d1
    mulu #5,d1
    add.w Secteur,d1
    lea Itineraire-1(pc),a0
    move.b (a0,d1.w),d0
.choix
    cmp.w Paysage,d0
    beq.s .fin
    move.w d0,Paysage
    move.l #-1,VueFond
    lea Vues,a0
    moveq #3,d1
.page
    move.l #-1,(a0)+
    dbra d1,.page
.fin
    rts
Itineraire
    dc.b 1,2,0,4,4, 0,0,0,0,0, 6,7,8,0,0
    even

; Les trois panoramas de chaque épisode occupent les phases impaires
; libérées du talus et des berges. Chaque vue compte 320 x 128 pixels.
Lointain
    cmp.w #13,d0
    bne.s .escale
    lea Intact,a1
    moveq #3,d0
    rts
.escale
    cmp.w #17,d0
    blo.s .habituel
    lea Escales,a1
    sub.w #16,d0
    cmp.w #1,d0
    beq.s .fin
    lea 15360(a1),a1
    rts
.habituel
    subq.w #1,d0
    lea Plans(pc),a1
    move.b (a1,d0.w),d0
    lea Village+40960,a1
    tst.w d0
    beq.s .fin
    lea Village+61440,a1
    cmp.w #1,d0
    beq.s .fin
    lea Berges+26624,a1
.fin
    rts
Plans dc.b 0,1,0,2,0,0,1,2

CielEtape
    move.w Paysage,d0
    lea Ciels,a2
    adda.w Page,a2
    addq.w #1,d0
    cmp.w (a2),d0
    bne.s .change
    ifd CONTINENT
    jmp EffaceVol
    else
    rts
    endc
.change
    ifd CONTINENT
    lea TraceVol,a1
    move.w Page,d1
    clr.w (a1,d1.w)
    endc
    ; Changer de décor invalide les rectangles de la page.
    tst.w Couronne
    bne.s .enregistre
    move.w Page,d1
    add.w d1,d1
    lea Vues,a1
    ; ChoisitEtape et NouvellePartie invalident déjà la vue commune.
    move.l #-1,(a1,d1.w)
.enregistre
    move.w d0,(a2)
    ifd CONTINENT
    lea ReserveVue,a1
    adda.w Page,a1
    clr.w (a1)
    lea InfoPage,a1
    adda.w Page,a1
    clr.w (a1)
    endc
    move.w Paysage,d0
    move.l #-1,AncienScore
    move.l #-1,AncienScore+4
    lea Rideau,a1
    adda.w Page,a1
    clr.w (a1)
CielVue
    move.l Dos,a0
    lea 2560(a0),a0
    bsr.s SourceCiel
    suba.l a6,a6
    moveq #67,d7
    bra CopieRoute
SourceCiel
    tst.w d0
    beq.s .local
    cmp.w #5,d0
    bhs.s .verifie
    cmp.w #3,d0
    bne.s .propre
    bra.s .local
.verifie
    beq.s .local
    cmp.w #9,d0
    bhs.s .local
.propre
    bra Lointain
.local
    lea Horizon+2560,a1
    rts

DessineEtape
    move.w Paysage,d0
    beq PublieRoute
FondEtape
    move.l Dos,a0
    lea 84*160(a0),a0
    cmp.w #5,d0
    beq .bateau
    move.w d0,-(sp)
    cmp.w #3,Bilan
    bne .action
    ; Au menu, les deux frises bougent tous les deux et quatre pixels.

    cmp.w DecorCache,d0
    beq.s .phase
    move.w d0,DecorCache
    move.w #-1,CleMilieu
    move.w #-1,CleAvant
.phase
    move.l Camera,d1
    lsr.l #1,d1
    cmp.w CleAvant,d1
    beq .reprise
    move.w d1,CleAvant
    lsr.l #1,d1
    cmp.w CleMilieu,d1
    beq .proche
    move.w d1,CleMilieu
    bsr.s .milieuTitre
    bra .proche
.milieuTitre
    bsr Lointain
    mulu #8000,d0
    move.w d0,-(sp)
    lea CacheMilieu+12*160,a0
    suba.l a6,a6
    cmp.w #17,PlanDemo
    blo.s .grand
    ; Le pied des deux escales se reflète dans l’eau.
    bsr BasEscale
    lea 11*160(a1),a1
    movea.w #-320,a6
    moveq #5,d7
    bsr CopieRoute
    bra.s .frise
.grand
    cmp.w #13,PlanDemo
    bne.s .paysage
    lea 102*160(a1),a1
    bra.s .joint
.paysage
    lea 122*160(a1),a1
.joint
    moveq #5,d7
    bsr CopieRoute
.frise
    ; Six lignes de découpe au-dessus de 24 lignes opaques.
    lea -6*160(a0),a0
    lea Paysages,a1
    adda.w (sp)+,a1
    lea PhaseMilieu,a4
    lea CacheFrises,a5
    move.w CleMilieu,d0
    moveq #5,d7
    bsr MasqueLong
    move.w CleMilieu,d0
    moveq #23,d7
    bra BandeLongue
.proche
    lea CacheMilieu+34*160,a1
    lea CacheAvant,a0
    suba.l a6,a6
    moveq #7,d7
    bsr CopieRoute
    lea -8*160(a0),a0
    move.l PhaseMilieu,a1
    lea 4284(a1),a1
    lea PhaseMilieu+12,a4
    lea CacheFrises+4032,a5
    move.l Camera,d0
    lsr.l #1,d0
    moveq #7,d7
    bsr MasqueLong
    move.l Camera,d0
    lsr.l #1,d0
    moveq #15,d7
    bsr BandeLongue
.reprise
    ; Les deux bandes terminées sont indépendantes de leurs phases de
    ; travail. Pendant les images paires, décaler le prochain masque
    ; proche. Pendant les impaires, préparer les blocs opaques.
    move.l Camera,d0
    addq.l #2,d0
    lsr.l #1,d0
    bcs.s .opaques
    lea PhaseMilieu+12,a4
    lea CacheFrises+4032,a5
    move.l PhaseMilieu,a1
    lea 4284(a1),a1
    moveq #7,d7
    bsr PrepareMasque
    bra.s .copie
.opaques
    lea PhaseMilieu+18,a4
    lea CacheFrises+5312,a5
    move.l PhaseMilieu,a1
    lea 5644(a1),a1
    moveq #15,d7
    bsr PrepareLongue
    btst #1,Camera+3
    bne.s .copie
    ; À 4n+1 la frise médiane ne sera relue que deux images plus tard.
    lea PhaseMilieu,a4
    lea CacheFrises,a5
    move.l (a4),a1
    move.l Camera,d0
    lsr.l #2,d0
    addq.w #1,d0
    move.w d0,-(sp)
    moveq #5,d7
    bsr PrepareMasque
    lea 960(a5),a5
    move.w (sp)+,d0
    moveq #23,d7
    bsr PrepareLongue
.copie
    bsr AttendPage
    move.l Dos,a0
    suba.l a6,a6
    lea 138*160(a0),a0
    lea CacheMilieu+12*160,a1
    moveq #21,d7
    bsr CopieRoute
    lea CacheAvant,a1
    moveq #23,d7
    bsr CopieRoute
    ; À 4n+3, le Shifter dispose maintenant de la frise courante.
    ; Composer la suivante pour que 4n n'ait que le premier plan à faire.
    move.l Camera,d1
    moveq #3,d0
    and.w d1,d0
    cmp.w #3,d0
    bne .sol
    addq.l #1,d1
    lsr.l #2,d1
    move.w d1,CleMilieu
    move.w (sp),d0
    move.l a0,-(sp)
    bsr .milieuTitre
    move.l (sp)+,a0
    bra .sol
.action
    ; En combat, rétablir les poses aériennes puis composer directement
    ; sur la page de dessin. Les phases opaques sont prêtes en mémoire.
    bsr Lointain
    mulu #8000,d0
    move.w d0,-(sp)
    lea 68*160(a1),a1
    suba.l a6,a6
    moveq #59,d7
    tst.b HautIntact
    beq.s .restaure
    ; Y=138 est la première ligne masquée. Les douze lignes
    ; précédentes appartiennent encore au panorama immobile.
    lea 54*160(a0),a0
    lea 54*160(a1),a1
    moveq #5,d7
.restaure
    bsr CopieRoute
    lea -6*160(a0),a0
    lea Paysages,a1
    adda.w (sp)+,a1
    ifd CONTINENT
    ; Pendant les trois premières passes, garder les quartiers comprimés
    ; dans Village et Berges. Une seule phase de chaque bande suffit.
    tst.w Exhibition
    beq.s .phases
    lea PhaseMilieu,a4
    lea CacheFrises,a5
    move.l Camera,d0
    lsr.l #2,d0
    moveq #5,d7
    bsr MasqueLong
    move.l Camera,d0
    lsr.l #2,d0
    moveq #23,d7
    bsr BandeLongue
    lea -8*160(a0),a0
    move.l Camera,d0
    lsr.l #1,d0
    moveq #7,d7
    bsr MasqueLong
    move.l Camera,d0
    lsr.l #1,d0
    moveq #15,d7
    bsr BandeLongue
    bra .sol
.phases
    endc
    cmpa.l SourceCourse,a1
    beq.s .rapide
    clr.l PontManquant
    move.l a1,SourceCourse
    lea PhaseMilieu,a4
    rept 6
    clr.l (a4)+
    endr
    move.l #-1,MilieuxManquants
    clr.w LigneCourse
.rapide
    move.l MilieuxManquants,d1
    beq.s .dispo
    move.l a0,-(sp)
    move.l a1,-(sp)
    move.w Camera+2,d2
    lsr.w #1,d2
    and.w #15,d2
    btst d2,d1
    beq.s .milieu
    bsr PrepareCourse
.milieu
    move.w Camera+2,d2
    lsr.w #2,d2
    and.w #15,d2
    add.w #16,d2
    move.l MilieuxManquants,d1
    btst d2,d1
    beq.s .valide
    bsr PrepareCourse
.valide
    move.l (sp)+,a1
    move.l (sp)+,a0
.dispo
    lea PhaseMilieu,a4
    lea CourseActive,a5
    move.l Camera,d0
    lsr.l #2,d0
    moveq #5,d7
    bsr MasqueLong
    move.w Camera+2,d0
    lsr.w #2,d0
    move.w d0,d2
    and.w #15,d2
    and.w #240,d0
    lsr.w #1,d0
    move.l a1,-(sp)
    move.l a4,-(sp)
    move.l a5,-(sp)
    bsr AdresseMilieu
    adda.w d0,a1
    moveq #23,d7
    bsr CopieTalus
    move.l (sp)+,a5
    move.l (sp)+,a4
    move.l (sp)+,a1
    lea 24*136(a1),a1
    lea -8*160(a0),a0
    move.l Camera,d0
    lsr.l #1,d0
    moveq #7,d7
    bsr MasqueLong
    move.w Camera+2,d0
    lsr.w #1,d0
    move.w d0,d1
    and.w #15,d1
    ror.w #5,d1
    and.w #240,d0
    lsr.w #1,d0
    lea Arches,a1
    adda.w d1,a1
    adda.w d0,a1
    moveq #15,d7
    bsr CopieTalus
.sol
    move.w (sp)+,d0
    cmp.w #13,d0
    beq.s .planches
    cmp.w #18,d0
    beq.s .planches
    cmp.w #4,d0
    beq.s .planches
    cmp.w #6,d0
    beq.s .planches
    cmp.w #8,d0
    beq.s .planches
    bra CheminChamps
.bateau
    lea Village+40960,a1
    moveq #98,d7
    suba.l a6,a6
    bsr CopieRoute
    move.w Camera+2,d0
    bra SolRoute
.planches
    lea -160(a0),a0
    move.w Camera+2,d0
    bra SolRoute

    include "raid/asm/masques.i"
    include "raid/asm/relief.i"

; D ou trente secondes sans geste pour la démo complète, V pour la visite.
AvanceDemo
    ifd CONTINENT
    tst.w PlanDemo
    bne.s .controle
    cmp.w #2,TitreDemande
    bne.s .controle
    clr.w TitreDemande
    bra .depart
.controle
    endc
    move.b Manche,d0
    tst.b d0
    bne QuitteBalade
    ; Ignorer les touches de départ dans le test de sortie.
    lea Touches,a0
    move.l (a0)+,d0
    rept 7
    or.l (a0)+,d0
    endr
    move.l (a0)+,d1
    and.l #$00ffffff,d1
    or.l d1,d0
    ifd CONTINENT
    or.l (a0)+,d0
    or.l (a0)+,d0
    move.l (a0)+,d1
    clr.b d1
    or.l d1,d0
    rept 20
    or.l (a0)+,d0
    endr
    else
    rept 23
    or.l (a0)+,d0
    endr
    endc
    tst.l d0
    bne QuitteBalade
    tst.w PlanDemo
    bne TourBalade
    ifd CONTINENT
    tst.b Touches+$2f
    beq.s .clavier
    clr.b DemoComplete
    bra .depart
.clavier
    endc
    tst.b Touches+$20
    bne .jeu
    addq.w #1,DelaiDemo
    move.w SeuilDemo,d0
    cmp.w DelaiDemo,d0
    bhi FinTopDemo
.jeu
    ifd CONTINENT
    st DemoComplete
    endc
.depart
    ifd CONTINENT
    clr.w LettreTitre
    ifd LANCEUR
    tst.w VisiteUsee
    beq.s .prete
    ; Les combats ont réutilisé la quatrième page et les phases du pont.
    ; Recharger les quais et les six quartiers avant le prochain tour.
    move.w #2,TitreDemande
    move.w #4,Transition
    rts
.prete
    endc
    endc
    move.w #1,PlanDemo
    tst.w Port
    beq ReprendDemo
    move.w #6,PlanDemo
ReprendDemo
    clr.w DecorCache
    move.w #-1,EffetDemo
    move.w #-1,CleMilieu
    move.w #-1,CleAvant
    move.l #-1,PositionToits
    move.l #-1,PositionToits+4
    clr.l CielDemo
    clr.l CielDemo+4
    clr.l TexteDemo
    clr.l TexteDemo+4
    ifd CONTINENT
    tst.b DemoComplete
    beq.s .visite
    ; 817 tops de combat et quatre attentes de 1,5 s. Deux courses de 15 s,
    ; puis neuf étapes dont la dernière absorbe les deux tops restants.
    move.w #750,d0
    move.w #709,d1
    cmp.w #1800,SeuilDemo
    bne.s .premieres
    move.w #900,d0
    move.w #869,d1
.premieres
    cmp.w #2,PlanDemo
    bhi.s .suite
    move.w d0,d1
    bra.s .delai
.suite
    cmp.w #26,PlanDemo
    bne.s .delai
    addq.w #2,d1
    bra.s .delai
.visite
    ; Dix rendez-vous de 545 tops suivis de 550. En NTSC, 654 puis
    ; 660. Les rideaux et la préparation font partie des deux minutes.
    moveq #1,d0
    cmp.w #26,PlanDemo
    bne.s .ordinaire
    moveq #0,d0
.ordinaire
    move.w #550,d1
    cmp.w #30*60,SeuilDemo
    bne.s .pal
    move.w #660,d1
    sub.w d0,d1
.pal
    mulu #5,d0
    sub.w d0,d1
.delai
    move.w d1,DelaiDemo
    endc
    ifnd CONTINENT
    move.w #680,DelaiDemo
    endc
FinTopDemo
    rts
TourBalade
    subq.w #1,DelaiDemo
    bne.s FinTopDemo
    ifd CONTINENT
    tst.b DemoComplete
    beq.s .seule
    move.w PlanDemo,d0
    cmp.w #2,d0
    beq.s .combat
    cmp.w #13,d0
    beq.s .combat
    cmp.w #23,d0
    beq.s .combat
    cmp.w #26,d0
    bne.s .suivant
.combat
    move.w d0,-(sp)
    bsr QuitteBalade
    move.w (sp)+,d0
    jmp MontreCombat
.seule
    cmp.w #26,PlanDemo
    bne.s .suivant
    bsr QuitteBalade
    jmp MerciDemo
.suivant
    endc
    lea .ordre(pc),a0
    move.w PlanDemo,d0
    move.b (a0,d0.w),d0
    ifnd CONTINENT
    tst.w ValCharge
    bne.s .choisi
    ; Le banc brut sans VAL.PAK ne contient pas les deux escales.
    cmp.b #17,d0
    blo.s .choisi
    move.b (a0,d0.w),d0
.choisi
    endc
    move.w d0,PlanDemo
    bra ReprendDemo

.ordre
    ifd CONTINENT
    dc.b 0,2,3,4,13,0,0,0,0,0,0,0,0,21,0,0,0,0,0,0,0,22,23,24,25,26,1,0
    else
    dc.b 0,2,17,4,18,0,7,8,9,6,0,0,0,1,0,0,0,3,13,0
    endc
QuitteBalade
    clr.w EffetDemo
    clr.w DelaiDemo
    tst.w PlanDemo
    beq FinTopDemo
    clr.w PlanDemo
    ifd CONTINENT
    jsr FinBalade
    endc
    clr.l CielDemo
    clr.l CielDemo+4
    clr.l Rideau
    clr.l Rideau+4
    clr.l ConseilVu
    clr.l ConseilVu+4
    rts

AttendPage
    tst.w EnAttente
    bne.s AttendPage
    rts
BasEscale
    lea Berges+47104,a1
    cmp.w #17,PlanDemo
    beq.s .fin
    lea 19*160(a1),a1
.fin
    rts


TourDemo
    move.w PlanDemo,d0
    ifd CONTINENT
    cmp.w #21,d0
    bhs.s .port
    cmp.w #3,d0
    bne.s .terre
.port
    jmp VisitePort
.terre
    tst.w VueVisite
    beq.s .val
    jsr FinBalade
    move.w PlanDemo,d0
.val
    endc
    lea CielDemo,a2
    adda.w Page,a2
    cmp.w (a2),d0
    beq .deja
    move.w d0,(a2)
    bsr AttendPage
    cmp.w #13,d0
    bne.s .normal
    ; L'illustration du chargement est une vue plane de 108 lignes.
    ; Doubler vingt rangs d'eau sous les bateaux pour couvrir le champ
    ; de 128 lignes sans retourner les amarres. Les deux frises masquées
    ; sont placées après celles de la ville dans la banque du val.
    lea Intact,a1
    move.l Dos,a0
    lea 2560(a0),a0
    suba.l a6,a6
    moveq #69,d7
    bsr CopieRoute
    moveq #19,d6
    movea.w #-160,a6
.reflet
    moveq #1,d7
    bsr CopieRoute
    lea 160(a1),a1
    dbra d6,.reflet
    suba.l a6,a6
    moveq #11,d7
    bsr CopieRoute
    bra.s .charge
.normal
    cmp.w #3,d0
    beq.s .pont
    cmp.w #9,d0
    beq.s .pont
    bsr Lointain
    move.l Dos,a0
    lea 2560(a0),a0
    cmp.w #17,PlanDemo
    blo.s .large
    suba.l a6,a6
    moveq #95,d7
    bsr CopieRoute
    bsr BasEscale
    moveq #18,d7
    bsr CopieRoute
    lea -160(a1),a1
    movea.w #-320,a6
    moveq #6,d7
    bsr CopieRoute
    bra.s .charge
.large
    moveq #121,d7
    suba.l a6,a6
    bsr CopieRoute
    bra.s .charge
.pont
    bsr CielVue
.charge
    move.w PlanDemo,d0
.deja
    cmp.w #3,d0
    beq.s .route
    cmp.w #9,d0
    bne FondEtape
.route
    ; À 8n+5, les trois pages portent déjà la même toiture.
    ; Préparer la suivante avant l'attente de la page, assez tôt
    ; pour ne pas cumuler sa composition avec les copies à 8n+8.
    tst.w Port
    bne.s .travee
    moveq #7,d0
    and.w Camera+2,d0
    cmp.w #5,d0
    bne.s .travee
    move.w Camera+2,d4
    addq.w #3,d4
    lsr.w #2,d4
    and.w #254,d4
    bsr PreparePignons
.travee
    ; Décaler la travée dans son cache avant d'attendre l'écran libre.
    move.l Camera,d0
    lsr.l #1,d0
    lea PontBrut,a1
    lea PhaseMilieu,a4
    lea CacheFrises,a5
    moveq #45,d7
    bsr PrepareCourte
    bsr AttendPage
    bra PublieRoute

LegendeDemo
    lea TexteDemo,a2
    adda.w Page,a2
    tst.w (a2)
    beq.s .premier
    rts
.premier
    move.w #1,(a2)
    lea Rideau,a2
    adda.w Page,a2
    move.w #1,(a2)
    move.l Dos,a0
    move.w PlanDemo,d0
    ifd CONTINENT
    cmp.w #13,d0
    blo.s .nom
    beq.s .quais
    subq.w #7,d0
.quais
    subq.w #8,d0
.nom
    endc
    subq.w #1,d0
    mulu #160,d0
    lea NomsEtapes,a1
    adda.w d0,a1
    bsr Cartouche
    ifd CONTINENT
    lea ConsignesVisite,a1
    else
    lea NomsEtapes+9*160,a1
    endc
    move.l Dos,a0
    lea 40(a0),a0
    moveq #2,d5
.texte
    move.l a0,-(sp)
    bsr Cartouche
    move.l (sp)+,a0
    lea 40(a0),a0
    dbra d5,.texte
    rts
