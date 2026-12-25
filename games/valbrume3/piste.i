; Terrain : anneau de 128 nœuds, un tous les 16 pixels du monde. Objets : 72
; places. HautsE garde un nœud sur trois, déjà divisé pour l'écran.
OX equ 0
OY equ 4
OT equ 8
OVu equ 10                    ; rocher déjà frôlé
OTaille equ 12
NbObjets equ 72
T_RUNE equ 1
T_ROCHER equ 2
T_ARBRE equ 3
T_ARBUSTE equ 4
T_BELIER equ 5
T_CORBEAU equ 6
T_RAFALE equ 7
T_YETI equ 9
T_LOUP equ 10
T_COFFRE equ 11
T_POUDRE equ 12
T_POTEAU equ 13
T_SAPIN equ 14
T_MORT equ 16
T_GIVRE equ 17
T_PONT equ 19
T_CABLE equ 20
; Types visibles après les 18 motifs historiques. Les numéros 19 et 20
; dans le flux de piste restent réservés au pont et au câble.
T_OR equ 19
T_RECORD equ 20
T_ABRI equ 21
T_MUR equ 22
T_PALIER equ 23
T_RIDE equ 24
T_BLOC equ 28
; Objets des trois régions de jeu puis du col, indépendants du panorama.
Contrees dc.b T_ARBRE,4,7,0, T_MORT,15,7,0, T_SAPIN,18,7,0, T_GIVRE,15,18,0
Betes dc.b 5,6,9,10
; Durées en pas de 20 ms de jeu. Une descente de 96 secondes à ciel
; ouvert, puis douze secondes au col. La pause arrête cette horloge.
AIR_LIBRE equ 96*50
FIN_PISTE equ AIR_LIBRE+12*50
; Les paramètres actifs sont contigus dans Variables, comme dans
; la table de pistes.rb. D0 et A0 libres, Etage commence à zéro.
Reglage
    move.w Etage,d0
    lsl.w #4,d0
    lea Campagne,a0
    adda.w d0,a0
    move.l (a0)+,Famille
    move.l (a0)+,LimiteFront
    move.l (a0)+,MargeFront
    move.l (a0),Intervalle
    rts
ChronoPiste
    tst.w Deferle
    bne.s .fin
    addq.w #1,PasNiveau
    cmp.w #FIN_PISTE,PasNiveau
    blo.s .fin
    ; Ne jamais enregistrer une chute en guise de point de reprise.
    tst.w Chute
    beq.s .passe
    subq.w #1,PasNiveau
    rts
.passe
    cmp.w #NbNiveaux-1,Etage
    blo.s .suite
    move.w #1,Victoire
    rts
.suite
    clr.w PasNiveau
    bsr.s PaysSuivant
    move.w d0,Pays
    move.l Noeud,Prochain
    clr.w PhasePiste
    clr.b Relief
    addq.w #1,Etage
    bra Reglage
.fin
    rts
PaysSuivant
    move.w Pays,d0
    addq.w #1,d0
    cmp.w #3,d0
    blo.s .fin
    moveq #0,d0
.fin
    rts
; D0.W = 0 à 2 sur la piste, 3 au col. La démo seule conserve son
; circuit condensé, D0.L en paliers de 1 024 pixels. Détruit D7.
ZoneDe
    cmp.w #3,Etat
    beq.s .circuit
    move.w Pays,d0
    cmp.w #AIR_LIBRE,PasNiveau
    blo.s .fin
    moveq #3,d0
.fin
    rts
.circuit
    moveq #7,d7
    and.w d0,d7
    cmp.w #5,d7
    blo.s .dehors
    moveq #3,d0
    rts
.dehors
    lsr.l #3,d0
    divu #3,d0
    swap d0
    rts
Genere
    move.l PivotX,d0
    moveq #12,d1
    lsr.l d1,d0
    add.l #58,d0
.noeud
    move.l Noeud,d1
    cmp.l d0,d1
    bge .fini
    move.l d0,-(sp)
    tst.w Reste
    bne.s .suite
    bsr Troncon
.suite
    subq.w #1,Reste
    ; À l'élan, la pente passe de 1,5 à 5,4 pixels par nœud.
    ; L'anneau est garni aussi derrière la planche au premier pas.
    tst.l Trace
    bne.s .lit
    moveq #0,d4
    move.w #1229,d3
    cmp.w #3,Etat
    beq.s .profil
    move.w #384,d3
    move.w Noeud+2,d2
    sub.w #103,d2
    ble.s .profil
    mulu #40,d2
    add.w d2,d3
    bra.s .profil
.lit
    move.l Trace,a0
    move.w (a0)+,d3
    move.w (a0)+,d4
    move.l a0,Trace
.profil
    move.l Noeud,d1
    move.w d1,d2
    and.w #127,d2
    add.w d2,d2
    lea Pentes,a0
    move.w d3,(a0,d2.w)
    add.w d2,d2
    lea Hauts,a0
    move.l (a0,d2.w),d5
    ext.l d3
    add.l d5,d3
    addq.w #4,d2
    and.w #508,d2
    move.l d3,(a0,d2.w)
    addq.w #1,Tierce
    cmp.w #3,Tierce
    bne.s .plein
    clr.w Tierce
    move.w RangE,d6
    addq.w #4,d6
    and.w #252,d6
    move.w d6,RangE
    movem.l d1-d2,-(sp)
    move.l d3,d0
    bsr Tiers
    movem.l (sp)+,d1-d2
    lea HautsE,a0
    move.l d0,(a0,d6.w)
.plein
    tst.l Repere
    beq.s .objet
    move.l Repere,d0
    lsr.l #4,d0
    cmp.l d1,d0
    bne.s .objet
    ; Le mètre impair tombe à mi-chemin entre deux nœuds.
    movem.l d1/d3-d5,-(sp)
    bsr PoseRecord
    movem.l (sp)+,d1/d3-d5
.objet
    tst.w d4
    beq.s .rien
    ; En balade, conserver uniquement les arbres ou le givre du col.
    ; Filtrer avant Pose pour écarter aussi les cordes et bifurcations.
    tst.w Balade
    beq.s .pose
    cmp.b #T_ARBRE,d4
    bne.s .rien
.pose
    bsr Pose
.rien
    addq.l #1,Noeud
    move.l (sp)+,d0
    bra .noeud
.fini
    rts

; D0.L = nœud pour la démo, D0.W en sortie = difficulté de 0 à 7.
; L'école garde le niveau de son exercice.
NIVEAU_DEMO equ 3
NiveauDe
    tst.l Exercice
    beq.s .normal
    move.w Niveau,d0
    subq.w #1,d0
    rts
.normal
    cmp.w #3,Etat
    beq.s .demo
    move.w Famille,d0
    rts
.demo
    lsr.l #8,d0
    lsr.l #1,d0
    addq.w #NIVEAU_DEMO,d0
    cmp.w #7,d0
    bls.s .fin
    moveq #7,d0
.fin
    rts
    include "out/tirages.i"

; Tirer un tronçon parmi les huit du niveau, jamais deux fois de suite. Sous
; terre, les tronçons au trésor, un de plus par niveau.
; Démo : six figures et des saltos sur terrain dégagé, puis une
; passerelle et les quatre montures, avec au moins 260 nœuds entre elles.
; 16 = longues vagues, 13 = pont, 2 = schuss.
Reliefs dc.b 4,9,10,14            ; pont, terrasses, ravin, grand tremplin
Circuit
    dc.b 16,PisteChoix,16,2,16,PisteChoix,16,16,16,PisteChoix
    dc.b 16,2,16,16,PisteChoix,16,16,16,16,16
FinFigures
    dc.b 13,PisteChoix,PisteChoix,PisteBelier,16,16,16,16
    dc.b PisteYeti,16,16,16,16
    dc.b PisteLoup,16,16,16,16,PisteCorbeau
FinCircuit
    even
Troncon
    tst.l Exercice
    beq.s .demo
    move.l Exercice,a0
    moveq #16,d0
    move.w EtapeDemo,d1
    cmp.w #6,d1
    bhs .neuf
    move.b 6(a0,d1.w),d0
    addq.w #1,EtapeDemo
    bra .neuf
.demo
    cmp.w #3,Etat
    bne.s .libre
    move.w EtapeDemo,d1
    moveq #PisteChoix,d0
    cmp.w #FinCircuit-Circuit,d1
    bhs .neuf
    lea Circuit,a0
    move.b (a0,d1.w),d0
    addq.w #1,EtapeDemo
    bra .neuf
.libre
    move.l Noeud,d0
    bsr NiveauDe
    move.w d0,d2
    ; Au premier raccord après chaque seuil, réserver une ligne lisible
    ; sans couper une rampe ni une corde. Le reste est tiré normalement.
    cmp.w #1,Etat
    bne .tirageLibre
    ; Ne plus engager de long atelier à l'approche du tunnel.
    cmp.w #AIR_LIBRE-500,PasNiveau
    bhs .tirageLibre
    ; Première glisse et première rangée de runes toujours dégagées.
    moveq #0,d0
    cmp.l #129,Noeud
    beq .neuf
    ; Trois obstacles isolés au premier niveau, puis des appels plus
    ; rapprochés. Ne couper ni saut ni corde en cours de génération.
    cmp.w #2,d2
    bhs.s .classique
    move.w PasNiveau,d1
    cmp.w ProchainSaut,d1
    blo.s .classique
    ; Ne pas poser la balise dans la réception d'un schuss, d'un
    ; tremplin ou des grandes vagues. Garder l'appel pour le raccord suivant.
    move.w Dernier,d0
    cmp.w #2,d0
    beq.s .retombe
    cmp.w #3,d0
    beq.s .retombe
    cmp.w #7,d0
    beq.s .retombe
    cmp.w #20,d0
    bne.s .appel
.retombe
    moveq #PisteDegagement,d0
    bra .neuf
.appel
    moveq #PisteSaut,d0
    tst.w Etage
    bne.s .suivants
    ; Deux haies avant le premier rocher, dans le dernier tiers.
    cmp.w #60*50,d1
    bhs.s .suivants
    moveq #PisteHaie,d0
.suivants
    move.w Intervalle,d1
    add.w d1,ProchainSaut
    bra .neuf
.classique
    move.b Relief,d0
    beq.s .seuil
    clr.b Relief
    bra .neuf
.seuil
    move.l Noeud,d0
    cmp.l Prochain,d0
    blo .tirageLibre
    moveq #PisteChoix,d0
    tst.w PhasePiste
    beq.s .ouverture
    cmp.w #1,PhasePiste
    bne.s .grotteChoix
    move.w #2,PhasePiste
    add.l #166,Prochain
    ; Après la bifurcation extérieure, garantir le relief du niveau
    ; même quand le tirage libre ne lui laisserait pas de place.
    cmp.w #4,d2
    blo .neuf
    lea Reliefs-4,a0
    move.b (a0,d2.w),Relief
    bra .neuf
.grotteChoix
    clr.w PhasePiste
    ; Niveaux 2 à 4 : le bélier ouvre la piste une seule fois.
    ; Puis alterner les bifurcations entre les sauts programmés.
    cmp.w #1,d2
    bne.s .raccord
    move.w #1,PhasePiste
.raccord
    add.l #134,Prochain
    bra .neuf
.ouverture
    move.w #1,PhasePiste
    add.l #212,Prochain
    tst.w d2
    beq .neuf
    cmp.w #1,d2
    bne.s .deux
    moveq #PisteInitiation,d0
    cmp.w #1,Etage
    beq .neuf
    moveq #PisteDeuxMurs,d0
    bra .neuf
.deux
    cmp.w #2,d2
    bne.s .atelier
    moveq #PisteDeuxSauts,d0
    bra .neuf
.atelier
    moveq #3,d0
    and.w Atelier,d0
    addq.w #1,Atelier
    add.w #PisteBelier,d0
    bra .neuf
.tirageLibre
    move.l Noeud,d0
    lsr.l #6,d0
    bsr ZoneDe
    cmp.w #3,d0
    bne.s .dehors
    move.w d2,d1
    addq.w #2,d1
    cmp.w #NbGrottes,d1
    bls.s .grottes
    moveq #NbGrottes,d1
.grottes
    bsr Hasard
    and.l #$ffff,d0
    divu d1,d0
    swap d0
    add.w #NbPistes,d0
    cmp.w Dernier,d0
    bne.s .neuf
    addq.w #1,d0
    sub.w #NbPistes,d0
    cmp.w d1,d0
    blo.s .grotte
    moveq #0,d0
.grotte
    add.w #NbPistes,d0
    bra.s .neuf
.dehors
    move.w Etage,d2
    lsl.w #3,d2
    lea Tirages,a0
    adda.w d2,a0
    bsr Hasard
.autre
    and.w #7,d0
    moveq #0,d1
    move.b (a0,d0.w),d1
    addq.w #1,d0
    cmp.w Dernier,d1
    beq.s .autre
    move.w d1,d0
    ; Éviter qu'un tremplin projette Bram au-dessus du tout premier
    ; coffre. Le premier choix doit pouvoir se prendre sans sauter.
    cmp.w #1,Etat
    bne.s .neuf
    tst.w Etage
    bne.s .neuf
    ; Trente secondes de neige facile avant la première grande cassure.
    cmp.w #1500,PasNiveau
    bhs.s .neuf
    cmp.w #20,d0
    beq.s .autre
.neuf
    move.w d0,Dernier
    lea Pistes,a0
    add.w d0,d0
    move.w (a0,d0.w),d0
    adda.w d0,a0
    move.w (a0)+,Reste
    move.l a0,Trace
    rts
Hasard
    move.w Graine,d0
    mulu #25173,d0
    add.w #13849,d0
    move.w d0,Graine
    lsr.w #4,d0
    rts

; D1 = nœud, D4 = type et hauteur, D5 = Y du sol en 24.8, D3 = Y du suivant.
Pose
    move.w d4,d6
    lsr.w #8,d6
    and.w #255,d4
    cmp.w #T_ABRI,d4
    beq Bifurcation
    cmp.w #T_MUR,d4
    beq PlaceLibre
    cmp.w #T_BLOC,d4
    beq BlocYeti
    cmp.w #T_RIDE,d4
    bhs Bestiole
    cmp.w #T_PONT,d4
    bhs PoseCorde
    move.w d6,d0
    ext.l d0
    asl.l #8,d0
    sub.l d0,d5
    ; Une bête au hasard, jamais deux fois la même.
    cmp.w #T_BELIER,d4
    bne.s .decor
    bsr Hasard
    and.w #3,d0
    cmp.w Bete,d0
    bne.s .bete
    addq.w #1,d0
    and.w #3,d0
.bete
    move.w d0,Bete
    lea Betes,a0
    move.b (a0,d0.w),d4
    cmp.w #T_CORBEAU,d4
    bne.s Place
    sub.l #18*256,d5
    bra.s Place
.decor
    ; Arbre, arbuste et rafale changent avec la contrée.
    cmp.w #T_RAFALE,d4
    bne.s .arbre
    ; Les vagues douces ne contiennent aucun obstacle. Au col,
    ; substituer un glaçon au souffle au lieu d'un cairn.
    cmp.w #16,Dernier
    bne.s .rafale
    move.l d1,d0
    lsr.l #6,d0
    bsr ZoneDe
    cmp.w #3,d0
    bne.s Place
    moveq #T_GIVRE,d4
    bra.s Place
.rafale
    moveq #T_ARBUSTE+1,d4
.arbre
    cmp.w #T_ARBRE,d4
    blo.s Place
    cmp.w #T_ARBUSTE+1,d4
    bhi.s Place
    move.l d1,d0
    lsr.l #6,d0
    bsr ZoneDe
    lsl.w #2,d0
    add.w d4,d0
    lea Contrees-T_ARBRE,a0
    move.b (a0,d0.w),d4
; D1 = nœud, D4 = type, D5 = Y en 24.8. Conserve D1-D6.
Place
    lea Solides,a0
    tst.b (a0,d4.w)
    beq PlaceLibre
    ; Préserver les abords des fondus. À la sortie, laisser aussi le temps
    ; de voir le nouveau terrain et de réagir au bandeau de niveau.
    cmp.w #3,Etat
    beq.s .circuit
    tst.l Exercice
    bne.s .clair
    cmp.w #70,PasNiveau
    blo .refuse
    cmp.w #AIR_LIBRE-250,PasNiveau
    bhs .refuse
    bra.s .clair
.circuit
    move.w d1,d0
    and.w #511,d0
    cmp.w #92,d0
    blo .refuse
    cmp.w #304,d0
    blo.s .clair
    cmp.w #412,d0
    blo .refuse
    cmp.w #496,d0
    bhs .refuse
.clair
    move.l d1,d0
    bsr NiveauDe
    cmp.w #3,Etat
    beq.s .ancien
    tst.l Exercice
    bne.s .ancien
    ; Les premiers niveaux réservent les obstacles aux approches balisées.
    cmp.w #2,d0
    bhs.s .espace
    cmp.w #PisteHaie,Dernier
    beq.s .balise
    cmp.w #PisteSaut,Dernier
    bne .refuse
.balise
    ; Ces rendez-vous sont déjà espacés par le chronomètre de Troncon.
    move.w EcartSolides,d0
    bra.s .compare
.espace
    ; À partir du niveau 7, autoriser le second saut du duo balisé.
    ; Laisser l'intervalle normal avant et après le duo.
    cmp.w #PisteDeuxSauts,Dernier
    bne.s .delai
    cmp.w #6,Etage
    blo.s .delai
    move.l d1,d0
    sub.l DernierSolide,d0
    cmp.l #EcartDuo,d0
    beq.s .accepte
.delai
    ; Au-delà du niveau 4, conserver aussi un intervalle de temps :
    ; à pleine vitesse, la seule distance entre obstacles ne suffit plus.
    move.w PasNiveau,d0
    cmp.w ProchainSaut,d0
    blo .refuse
    move.w EcartSolides,d0
    bra.s .compare
.ancien
    add.w d0,d0
    lea Ecarts,a0
    move.w (a0,d0.w),d0
    beq.s .refuse
.compare
    ext.l d0
    add.l DernierSolide,d0
    cmp.l d1,d0
    bgt.s .refuse
.accepte
    cmp.w #2,Famille
    blo.s .retenu
    move.w PasNiveau,d0
    add.w Intervalle,d0
    move.w d0,ProchainSaut
.retenu
    move.l d1,DernierSolide
    ; Arche de trois runes, uniquement si l'obstacle a bien été retenu.
    ; Les deux ailes suivent la tangente locale, à quatre nœuds du centre.
    movem.l d1-d5,-(sp)
    sub.l d5,d3
    asl.l #2,d3
    moveq #T_RUNE,d4
    subq.l #4,d1
    sub.l d3,d5
    sub.l #54*256,d5
    bsr.s PlaceLibre
    addq.l #4,d1
    add.l d3,d5
    sub.l #28*256,d5
    bsr.s PlaceLibre
    addq.l #4,d1
    add.l d3,d5
    add.l #28*256,d5
    bsr.s PlaceLibre
    movem.l (sp)+,d1-d5
    bra.s PlaceLibre
.refuse
    rts
PlaceLibre
    lea Objets,a0
    moveq #NbObjets-1,d7
.cherche
    tst.w OT(a0)
    beq.s .place
    lea OTaille(a0),a0
    dbra d7,.cherche
    rts
.place
    ; Ne jamais tasser les cases : la parité et l'ordre des contacts
    ; comptent. Seules les cases jamais atteintes peuvent être sautées.
    moveq #NbObjets-1,d0
    sub.w d7,d0
    cmp.w DernierObjet,d0
    bls.s .ecrit
    move.w d0,DernierObjet
.ecrit
    move.l d1,d0
    lsl.l #4,d0
    move.l d0,(a0)+
    move.l d5,d0
    asr.l #8,d0
    move.l d0,(a0)+
    move.w d4,(a0)+
    clr.w (a0)
    rts

; D1 = nœud, D3 = Y du suivant, D5 = Y du sol. Le fanion est purement
; visuel, sans incidence sur l'ordre des contacts ni sur le tirage.
PoseRecord
    btst #3,Repere+3
    beq.s .pile
    sub.l d5,d3
    asr.l #1,d3
    add.l d3,d5
.pile
    move.l Repere,FanionRecord
    asr.l #8,d5
    move.l d5,FanionRecord+OY
    move.w #T_RECORD,FanionRecord+OT
    clr.l Repere
    rts
Bifurcation
    cmp.w #1,Niveau
    bne.s .pose
    tst.w AideChoix
    bne.s .pose
    move.w #1,AideChoix
    lea BanChoix,a0
    bsr Message
    move.w #75,DureeMessage
.pose
    bsr PlaceLibre
    moveq #T_OR,d4
    sub.l #108*256,d5
    bra PlaceLibre
Bestiole
    sub.w #T_RIDE,d4
    lea Betes,a0
    move.b (a0,d4.w),d4
    cmp.w #T_CORBEAU,d4
    bne PlaceLibre
    sub.l #18*256,d5
    bra PlaceLibre
BlocYeti
    moveq #T_ROCHER,d4
    move.l d1,DernierSolide
    bra PlaceLibre

; Les solides balisés blessent. Les quatre variantes du sapin sont
; du décor : aucun contact dans Contacts2, aucun effet sur la glisse.
Solides dc.b 0,0,1,0,1,0,0,0,0,0,0,0,0,0,0,1,0,0,1,0,0,0,0,0
; Écart minimal entre deux obstacles, en nœuds, selon le niveau. Zéro : aucun.
Ecarts dc.w 0,82,55,53,50,46,42,36

; Corde de D6 travées : les deux ancres suivent le sol, 30 pixels plus haut
; pour un câble. Une seule à la fois. Au repos elle pend en parabole.
PoseCorde
    tst.w CordeN
    bne .fin
    cmp.w #T_PALIER,d4
    bne.s .type
    moveq #T_PONT+2,d4
.type
    sub.w #T_PONT-1,d4
    move.w d4,CordeType
    move.w d6,CordeN
    move.l d1,CordeX
    clr.w CordeTemps
    move.l Trace,a0
    move.w d6,d7
    subq.w #2,d7
.somme
    move.w (a0),d0
    ext.l d0
    add.l d0,d3
    addq.l #4,a0
    dbra d7,.somme
    ; La passerelle du loup se prend par le dessus au deuxième bond.
    cmp.w #3,CordeType
    bne.s .auSol
    sub.l #154*256,d3
    sub.l #154*256,d5
.auSol
    ; Un piquet à chaque bout.
    moveq #T_POTEAU,d4
    cmp.w #2,CordeType
    bne.s .piquet
    moveq #T_GIVRE,d4
.piquet
    bsr Place
    exg d3,d5
    move.w d6,d0
    ext.l d0
    add.l d0,d1
    bsr Place
    exg d3,d5
    cmp.w #2,CordeType
    bne.s .tend
    sub.l #30*256,d3
    sub.l #30*256,d5
.tend
    sub.l d5,d3
    divs d6,d3
    ext.l d3
    lea CordeP,a0
    moveq #0,d7
.point
    move.w d6,d0
    sub.w d7,d0
    mulu d7,d0
    lsl.l #5,d0
    add.l d5,d0
    move.l d0,(a0)+
    move.l d0,(a0)+
    add.l d3,d5
    addq.w #1,d7
    cmp.w d6,d7
    ble.s .point
.fin
    rts

; Suivi de la corde : temps passé dessus, prime à la sortie, oubli derrière.
SuitCorde
    move.w CordeN,d1
    beq.s .fin
    tst.w SurCorde
    beq.s .loin
    addq.w #1,CordeTemps
    move.w CordeTemps,d0
    and.w #7,d0
    bne.s .loin
    moveq #5,d0
    bsr Gagne
    bsr Flocon
.loin
    move.l CordeX,d0
    ext.l d1
    add.l d1,d0
    lsl.l #4,d0
    move.l PivotX,d2
    asr.l #8,d2
    sub.l d0,d2
    ble.s .fin
    cmp.w #12,CordeTemps
    blt.s .oublie
    move.w #150,d0
    moveq #C_CORDES,d1
    moveq #3,d2
    lea BanPont,a0
    cmp.w #1,CordeType
    beq.s .paie
    lea BanCable,a0
.paie
    bsr Exploit
    clr.w CordeTemps
    rts
.oublie
    cmp.l #330,d2
    ble.s .fin
    clr.w CordeN
.fin
    rts

; Contacts avec le décor, une fois par pas. D0,D1 = objet moins Bram.
Rencontres
    move.l PivotX,d5
    asr.l #8,d5
    move.l PivotY,d6
    asr.l #8,d6
    ; Conserver le déplacement exact depuis le dernier contrôle de cette
    ; moitié des objets. X et Y sont en pixels entiers du monde.
    moveq #1,d2
    and.w Temps,d2
    lsl.w #2,d2
    lea DernierX,a0
    move.l d5,d0
    sub.l (a0,d2.w),d0
    move.l d5,(a0,d2.w)
    move.w d0,PasX
    lea DernierY,a0
    move.l d6,d0
    sub.l (a0,d2.w),d0
    move.l d6,(a0,d2.w)
    move.w d0,PasY
    lea Objets,a5
    btst #0,Temps+1
    beq.s .paires
    lea OTaille(a5),a5
.paires
    move.w DernierObjet,d7
    lsr.w #1,d7
UnObjet
    move.w OT(a5),d4
    beq Suivant
    move.l (a5),d0
    sub.l d5,d0
    cmp.l #-340,d0
    bge.s .pres
    clr.w OT(a5)
    bra Suivant
.pres
    cmp.l #420,d0
    bgt Suivant
    tst.w Joue
    beq Suivant
    add.w d4,d4
    move.w Contacts2-2(pc,d4.w),d4
    beq Suivant
    move.l OY(a5),d1
    sub.l d6,d1
    jmp Contacts2(pc,d4.w)
Contacts2
    dc.w Rune-Contacts2,Rocher-Contacts2,0,Rocher-Contacts2
    dc.w Bete1-Contacts2,Vole-Contacts2,VentPortant-Contacts2,0
    dc.w Bete1-Contacts2,Bete1-Contacts2,Coffre-Contacts2,Poudre-Contacts2
    dc.w 0,0,Rocher-Contacts2,0,0,Rocher-Contacts2
    dc.w Sommet-Contacts2,0,AbriBas-Contacts2,Mur-Contacts2
Suivant
    lea 2*OTaille(a5),a5
    dbra d7,UnObjet
    rts
; Les bêtes trottent devant Bram, qui les rattrape.
Bete1
    movem.l d0-d1,-(sp)
    addq.l #5,(a5)
    move.l (a5),d0
    lsl.l #8,d0
    bsr Sol
    asr.l #8,d1
    move.l d1,OY(a5)
    movem.l (sp)+,d0-d1
Vole
    add.l #28,d0
    cmp.l #56,d0
    bhi.s Suivant
    add.l #36,d1
    cmp.l #80,d1
    bhi.s Suivant
    tst.w Chute
    bne.s Suivant
    ; On peut sauter d'une monture à l'autre.
    lea Montures,a0
    move.w OT(a5),d4
.type
    cmp.w (a0)+,d4
    beq.s .trouve
    addq.l #6,a0
    bra.s .type
.trouve
    move.w (a0)+,d4
    cmp.w Monture,d4
    beq Suivant
    ; Les quatre premières secondes, une bête de passage sert de bouclier
    ; sans modifier la conduite. Un choc peut toujours coûter la monture.
    clr.w OT(a5)
    tst.w Monture
    beq.s .seul
    cmp.w #2,Compagnons
    bge.s .pleine
    addq.w #1,Compagnons
.pleine
    tst.w Protection
    bne Suivant
.seul
    move.w d4,Monture
    ; Une prise de monture en plein saut interrompt la figure au bouclier.
    bsr OublieFigures
    move.l (a0),a0
    move.w #200,Protection
    move.w #700,Selle
    cmp.w #1,Famille
    bne.s .longue
    move.w #250,Selle
.longue
    move.w Selle,DureeSelle
    clr.w Tour
    clr.w Tourne
    move.w #100,d0
    moveq #C_MONTURES,d1
    moveq #2,d2
    bsr Exploit
    moveq #S_PONT,d0
    bsr Son
    bra Suivant
Montures
    dc.w T_BELIER,1
    dc.l BanRam
    dc.w T_CORBEAU,2
    dc.l BanRaven
    dc.w T_YETI,3
    dc.l BanYeti
    dc.w T_LOUP,4
    dc.l BanLoup
; Deux trajectoires au même X. Les fenêtres verticales sont disjointes.
Sommet
    ; La couronne dépasse des runes. Tolérer environ une image autour
    ; du sommet, en laissant une séparation nette avec le coffre.
    add.l #36,d0
    cmp.l #72,d0
    bhi Suivant
    add.l #42,d1
    cmp.l #84,d1
    bhi Suivant
    tst.w Chute
    bne Suivant
    ; Le relief seul ne donne pas de combo.
    cmp.w #2,Monture
    beq.s .couronne
    cmp.w #M_DRAGON,Monture
    beq.s .couronne
    ; Dans la leçon de vol, seule la trajectoire du corbeau compte.
    tst.l Exercice
    beq.s .saut
    move.l Exercice,a0
    cmp.w #C_SOMMETS*2,(a0)
    beq Suivant
.saut
    move.w SautVoulu,d2
    or.w Tourne,d2
    or.w Figure,d2
    beq Suivant
.couronne
    clr.w OT(a5)
    move.w #250,d0
    moveq #C_SOMMETS,d1
    moveq #6,d2
    lea BanSommet,a0
    bsr Exploit
    moveq #S_BUT,d0
    bsr Son
    bra Suivant
AbriBas
    tst.w Chute
    bne Suivant
    tst.w Appui
    beq Suivant
    btst #1,Dir+1
    beq Suivant
    bsr Touche2
    bne Suivant
    move.w #75,Repit
    move.w #100,Abri
    add.w #60,Elan
    lea BanAbri,a0
    bsr Message
    bra Ouvre
; Le mur de glace partage le balayage, l'appel et les dégâts du rocher.
Mur
    bra Rocher
Rune
    ; Une rune laissée derrière rompt la série.
    cmp.l #-60,d0
    bge.s .prise
    tst.w OVu(a5)
    bne Suivant
    move.w #1,OVu(a5)
    clr.w Serie
    bra Suivant
.prise
    add.l #20,d0
    cmp.l #40,d0
    bhi Suivant
    add.l #26,d1
    cmp.l #52,d1
    bhi Suivant
    clr.w OT(a5)
    addq.w #1,Runes
    bsr Entretient
    moveq #5,d0
    bsr Gagne
    ; Huit d'affilée paient, et de plus en plus.
    addq.w #1,Serie
    move.w Serie,d0
    and.w #7,d0
    bne.s .seule
    move.w Serie,d0
    lsl.w #3,d0
    moveq #C_SERIES,d1
    moveq #2,d2
    lea BanSerie,a0
    bsr Exploit
    add.w #60,Elan            ; huit d'affilée lancent aussi la planche
    cmp.w #240,Elan
    ble.s .seule
    move.w #240,Elan
.seule
    ; La gamme monte avec la série.
    move.w Serie,d0
    subq.w #1,d0
    and.w #7,d0
    bsr Son
    bra Suivant
Coffre
    bsr Touche2
    bne Suivant
    tst.w Chute
    bne Suivant
    ; Pour ouvrir un coffre au sol, se baisser. Sur le perchoir du
    ; loup, avoir réussi le saut suffit.
    btst #1,Dir+1
    bne.s Ouvre
    tst.w SurCorde
    bne.s Ouvre
    tst.w SautVoulu
    beq Suivant
Ouvre
    clr.w OT(a5)
    bsr Gerbe
    move.w #100,d0
    moveq #C_COFFRES,d1
    moveq #10,d2
    lea BanCoffre,a0
    bsr Exploit
    bsr Soigne                ; un cœur, s'il en manque
    moveq #S_COFFRE,d0
    bsr Son
    bra Suivant
Poudre
    ; La congère éclate au contact du bouclier.
    bsr Touche2
    bne Suivant
    bra Fracas
Rocher
    ; Filet de sécurité à très grande vitesse, si le fondu a débordé
    ; du tronçon réservé. Ne pas payer de frôlement sous le voile.
    tst.w Voile
    bne Suivant
    tst.w Accalmie
    bne Suivant
    ; À l'apprentissage, appeler le saut environ 3/4 de seconde avant
    ; l'obstacle. Le même objet revient tous les deux pas : le signal
    ; expire de lui-même dès qu'on décolle ou qu'on dépasse la balise.
    tst.l d0
    ble.s .franchit
    cmp.w #1,Etat
    bne.s .franchit
    cmp.w #16,Niveau
    bhi.s .franchit
    cmp.w #1,Monture
    beq.s .franchit
    cmp.w #3,Monture
    beq.s .franchit
    cmp.w #M_OURS,Monture
    beq.s .franchit
    move.w Super,d2
    or.w Repit,d2
    or.w Chute,d2
    bne.s .franchit
    tst.w Appui
    beq.s .franchit
    move.w Allure,d2
    tst.l Exercice
    bne.s .ecole
    mulu DelaiSaut,d2
    bra.s .compare
.ecole
    mulu #38,d2
.compare
    cmp.l d2,d0
    bgt.s .franchit
    move.w #3,SignalSaut
.franchit
    ; Au franchissement de l'axe, interpoler la garde au-dessus du
    ; rocher. Même fenêtre de 39 à 64 pixels à toutes les vitesses.
    tst.l d0
    bgt.s .choc
    move.w PasX,d2
    ble.s .choc
    add.w d0,d2
    ble.s .choc
    tst.w OVu(a5)
    bne.s .choc
    tst.w Appui
    bne.s .choc
    tst.w Chute
    bne.s .choc
    move.w SautVoulu,d2
    or.w Tourne,d2
    or.w Figure,d2
    beq.s .choc
    cmp.l #38,d1
    ble.s .choc
    move.w d0,d2
    muls PasY,d2
    divs PasX,d2
    neg.w d2
    add.w d1,d2
    cmp.w #38,d2
    ble.s .choc
    ; Compter aussi les vrais sauts qui passent trop haut pour un frôlement.
    addq.w #1,Compteurs+2*C_SAUTS
    st OVu(a5)
    cmp.w #64,d2
    bgt.s .choc
    movem.l d0-d1,-(sp)
    moveq #50,d0
    moveq #C_FROLES,d1
    moveq #1,d2
    lea BanFrole,a0
    bsr Exploit
    movem.l (sp)+,d0-d1
.choc
    ; Boîte de l'obstacle, prolongée derrière Bram du chemin parcouru en deux
    ; pas : à pleine vitesse, il ne passe pas au travers.
    move.w PasX,d2
    cmp.w #15,d2
    bge.s .balaye
    moveq #15,d2
.balaye
    ext.l d2
    add.l d2,d0
    bmi Suivant
    add.l #15,d2
    cmp.l d2,d0
    bhi Suivant
    addq.l #6,d1
    cmp.l #44,d1
    bhi Suivant
    tst.w Repit
    bne Suivant
    ; Bélier, yéti et ours pulvérisent les rochers.
    cmp.w #M_OURS,Monture
    beq.s Fracas
    cmp.w #1,Monture
    beq.s Fracas
    cmp.w #3,Monture
    beq.s Fracas
    tst.w Super               ; lancé à fond, Bram aussi
    bne.s Fracas
    ; Arbuste un demi-cœur, rocher et glace un, cairn un et demi.
    moveq #2,d0
    cmp.w #15,OT(a5)
    beq.s .coup
    cmp.w #4,OT(a5)
    bne.s .cairn
    moveq #1,d0
.cairn
    cmp.w #18,OT(a5)
    bne.s .coup
    moveq #3,d0
.coup
    move.w d0,Degat
    clr.w OT(a5)
    bsr Gerbe
    movem.l d5-d7,-(sp)
    bsr Tombe
    clr.w Degat               ; encaissé par une monture : rien à garder
    movem.l (sp)+,d5-d7
    bra Suivant
Fracas
    clr.w OT(a5)
    bsr Gerbe
    moveq #50,d0
    moveq #C_FRACAS,d1
    moveq #1,d2
    lea BanFracas,a0
    bsr Exploit
    moveq #S_MONTURE,d0
    bsr Son
    bra Suivant
; Choc contre un obstacle balisé : réduire de moitié la vitesse
; des trois points sans changer l'assiette du skieur.
FreinImpact
    lea Points,a0
    moveq #2,d2
.point
    move.l (a0),d0
    sub.l 8(a0),d0
    asr.l #1,d0
    add.l d0,8(a0)
    lea 16(a0),a0
    dbra d2,.point
    rts
; Traverser un souffle propulse Bram.
VentPortant
    tst.w OVu(a5)
    bne Suivant
    add.l #24,d0
    cmp.l #48,d0
    bhi Suivant
    add.l #10,d1
    cmp.l #80,d1
    bhi Suivant
    st OVu(a5)
    bsr Gerbe
    add.w #110,Elan           ; un élan ; la super vitesse se gagne aux saltos
    bra Suivant
; Z si l'objet au sol touche la planche. Détruit D0-D1.
Touche2
    add.l #15,d0
    cmp.l #30,d0
    bhi.s .non
    add.l #6,d1
    cmp.l #34,d1
    bhi.s .non
    moveq #0,d0
    rts
.non
    moveq #1,d0
    rts
