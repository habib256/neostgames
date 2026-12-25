; Deux coureurs désarmés. La phase dépend du déplacement du sol,
; avec cinq poses de décalage. Ne jamais activer les fiches de combat.
FuiteTitre
    tst.w AccueilIles
    beq.s .course
    rts
.course
    lea Bande,a5
    move.w #208,d1
    move.w Camera+2,d0
    lsr.w #1,d0
    bsr.s .court
    lea Bande+TailleG,a5
    move.w #272,d1
    move.w Camera+2,d0
    lsr.w #1,d0
    addq.w #5,d0
.court
    and.w #15,d0
    lsl.w #2,d0
    lea FuiteIndex,a2
    bra DessinePoseG
DessineHorde
    cmp.w #3,Bilan
    beq FuiteTitre
    ifd CONTINENT
    ; La course de la démo commence comme l'écran titre : même place et
    ; même foulée pour Bram, mêmes coureurs désarmés devant lui.
    tst.w Exhibition
    beq.s .jeu
    tst.w PhaseDemo
    bne.s .jeu
    move.w #109,X
    bsr PoseTitre
    cmp.w #PaniqueDemo,TempsDemo
    blo FuiteTitre
.jeu
    endc
    tst.w AccueilIles
    beq.s .course
    rts
.course
    tst.w Couronne
    beq.s .bande
    bsr PeintRoi
    bra TraceOnde
.bande
    ifnd CONTINENT
    cmp.w #2,Port
    beq DessineMines
    endc
    ifd EXTRA
    bsr PeintFigurants
    endc
    lea Bande,a5
    bsr.s PeintG
    lea Bande+TailleG,a5
    bsr.s PeintG
    lea Eclaireur,a5
    bsr.s PeintG
    tst.w Archer+VieG
    bne PeintArcher
.fin
    rts
PeintG
    ifd CONTINENT
    cmp.w #VolG,ModeG(a5)
    blo.s .auSol
    tst.w Port
    bne.s .poseVisible
    jmp PeintVolG
.auSol
    endc
    tst.w VieG(a5)
    bne.s .visible
.fin
    rts
.visible
    ifd CONTINENT
    cmp.w #FuiteG,ModeG(a5)
    beq PeintTireur
    endc
    cmp.w #5,ModeG(a5)
    bne.s .poseVisible
    tst.w TempsG(a5)
    bne.s .fin
.poseVisible
    move.w PoseG(a5),d0
    move.w (a5),d1
    tst.w Port
    bne PhaseMarin
    ; Les seize poses d'attaque occupent les 64 anciennes entrées.
    ; Deux orientations et deux décalages par pose, au plus quatre
    ; pixels d'écart avec l'ancre de combat.
    cmp.w #16,d0
    blo.s .pas
    sub.w #16,d0
    lsl.w #2,d0
    add.w #32,d0
    addq.w #4,d1
    btst #3,d1
    beq.s .sens
    addq.w #1,d0
.sens
    tst.w DirG(a5)
    bmi.s .index
    addq.w #2,d0
    bra.s .index
.pas
    cmp.w #2,d0
    bne.s .fixe
    addq.w #1,d1
    and.w #-2,d1
    move.w d1,d0
    tst.w DirG(a5)
    bmi.s .phase
    neg.w d0
    addq.w #1,d0
.phase
    and.w #15,d0
    add.w #16,d0
    bra.s .index
.fixe
    lsl.w #3,d0
    addq.w #2,d1
    move.w d1,d2
    and.w #12,d2
    lsr.w #2,d2
    add.w d2,d0
    tst.w DirG(a5)
    bmi.s .index
    addq.w #4,d0
.index
    ifd CONTINENT
    cmp.w #32,PoseG(a5)
    bne.s .courant
    ; Même pas de huit pixels que les assauts, hors de la table
    ; qui change de contenu à l'arrivée sur les quais.
    sub.w #96,d0
    lsl.w #2,d0
    lea GardeIndex,a2
    bra.s DessinePoseG
.courant
    endc
    lsl.w #2,d0
    lea Adresses,a2
DessinePoseG
    lea Horde,a1
    moveq #0,d4
    move.w 2(a2,d0.w),d4
    adda.l d4,a1
    move.w (a2,d0.w),d3
    move.l Dos,a0
    asr.w #4,d1
    lsl.w #3,d1
    adda.w d1,a0
    lea 140*160-16(a0),a3
    cmp.w #3,Bilan
    beq MasqueG
    ifd CONTINENT
    cmp.w #VolG,ModeG(a5)
    blo.s .appui
    jsr HauteurVolG
    bra.s .sol
.appui
    ; Soulèvement bref, puis tassement. Garder les pieds du crabe au sol.
    cmp.w #2,ModeG(a5)
    bne.s .sol
    tst.w Port
    beq.s .secousse
    cmpa.l #Bande+TailleG,a5
    beq.s .sol
.secousse
    move.w TempsG(a5),d0
    cmp.w #10,d0
    bhs.s .sol
    lea .elan(pc),a0
    move.b (a0,d0.w),d0
    ; Le mousse décolle plus haut, le capitaine plie à peine.
    tst.w Port
    beq.s .leve
    cmpa.l #Eclaireur,a5
    bne.s .chef
    add.w d0,d0
    bra.s .leve
.chef
    tst.w Capitaine
    beq.s .leve
    lsr.w #1,d0
.leve
    mulu #160,d0
    suba.w d0,a3
    bra.s .sol
.elan dc.b 3,5,6,6,5,3,1,0,1,0
.sol
    endc
    move.l a3,d0
    sub.l Dos,d0
    ifd EXTRA
    lea SilhouetteTest,a2
    cmpa.l a2,a5
    beq.s MasqueG
    endc
    ; En franchissant le bord, une colonne masquée peut commencer hors
    ; écran. Le chemin courant garde sa boucle sans test par bloc.
    move.w Page,d2
    lsl.w #4,d2
    move.l a5,d4
    sub.l #Bande,d4
    lsr.w #2,d4
    add.w d4,d2
    lea Zones+4,a2
    adda.w d2,a2
    sub.w #16,d1
    cmp.w #120,d1
    bhi RogneG
    ; Le mot haut de l'index borne les seuls groupes à restaurer.
    ; A3 garde l'origine du dessin, D0 avance au coin du rectangle.
    move.w d3,d1
    lsr.w #8,d1
    moveq #3,d2
    and.w d1,d2
    lsl.w #3,d2
    add.w d2,d0
    lsr.w #2,d1
    mulu #160,d1
    add.w d1,d0
    and.w #255,d3
    or.w #256,d3
    move.w d0,(a2)
    move.w d3,2(a2)
MasqueG
    lea Motifs+32768,a2
    move.w (a1)+,d7
.bloc
    move.w (a1)+,d0
    lea (a3,d0.w),a4
    move.w (a1)+,d1
    lea (a2,d1.w),a0
    move.w (a0)+,d0
    swap d0
    move.w -2(a0),d0
    rept 2
    move.l (a4),d2
    and.l d0,d2
    or.l (a0)+,d2
    move.l d2,(a4)+
    endr
    dbra d7,.bloc
    move.w (a1)+,d7
    bmi.s .fin
    lea Pleins,a2
.opaque
    move.w (a1)+,d0
    lea (a3,d0.w),a4
    move.w (a1)+,d1
    lea (a2,d1.w),a0
    move.l (a0)+,(a4)+
    move.l (a0),(a4)
    dbra d7,.opaque
.fin
    rts

; Le reste modulo 160 est la colonne de la liste de dessin. Ne jamais
; reporter des pixels d'un bord sur la ligne précédente ou suivante.
RogneG
    lea ColonnesBord,a6
    move.w d1,d5
    move.w #140*160,(a2)
    tst.w d5
    bmi.s .gauche
    add.w #120,(a2)
.gauche
    move.w #2,2(a2)
    lea Motifs+32768,a2
    move.w (a1)+,d7
.masque
    move.w (a1)+,d0
    move.w d0,d1
    ColonneBord d2,a6
    add.w d5,d0
    cmp.w #160,d0
    bhs.s .saute
    lea (a3,d1.w),a4
    move.w (a1)+,d1
    lea (a2,d1.w),a0
    move.w (a0)+,d0
    swap d0
    move.w -2(a0),d0
    rept 2
    move.l (a4),d1
    and.l d0,d1
    or.l (a0)+,d1
    move.l d1,(a4)+
    endr
    bra.s .suite
.saute
    addq.l #2,a1
.suite
    dbra d7,.masque
    move.w (a1)+,d7
    bmi.s .fin
    lea Pleins,a2
.plein
    move.w (a1)+,d0
    move.w d0,d1
    ColonneBord d2,a6
    add.w d5,d0
    cmp.w #160,d0
    bhs.s .ignore
    lea (a3,d1.w),a4
    move.w (a1)+,d1
    lea (a2,d1.w),a0
    move.l (a0)+,(a4)+
    move.l (a0),(a4)
    bra.s .prochain
.ignore
    addq.l #2,a1
.prochain
    dbra d7,.plein
.fin
    rts

; Le bit haut du code distingue les deux phases des poses fixes
; des quatre phases des pas. Seule la marche suit la distance parcourue.
PhaseMarin
    lea TableMarins(pc),a0
    cmpa.l #Bande+TailleG,a5
    bne.s .sabre
    lea TablePinces(pc),a0
    cmp.w #2,d0
    bne.s .pose
    move.w d1,d0
    lsr.w #2,d0
    and.w #1,d0
    bra.s .pose
.sabre
    cmp.w #2,d0
    bne.s .garde
    move.w d1,d2
    tst.w DirG(a5)
    bmi.s .pas
    neg.w d2
.pas
    lsr.w #2,d2
    and.w #3,d2
    bra.s CodeMarin
.garde
    ifd CONTINENT
    moveq #10,d2
    cmp.w #7,ModeG(a5)
    bne.s .botte
    cmp.w #2,Capitaine
    bne.s CodeMarin
    move.w d0,d2
    bra.s CodeMarin
.botte
    ; L’estoc reste horizontal pendant que le lourd monte au-dessus du crâne.
    cmp.w #6,d0
    bne.s .angle
    tst.w BotteG(a5)
    bne.s .angle
    moveq #16,d2
    bra.s CodeMarin
.angle
    cmp.w #1,BotteG(a5)
    bne.s .pose
    lea TableBasse(pc),a0
    endc
.pose
    moveq #0,d2
    move.b (a0,d0.w),d2
CodeMarin
    lea CodesMarins(pc),a0
    moveq #0,d0
    move.b (a0,d2.w),d0
    bmi.s .fixe
    addq.w #2,d1
    move.w d1,d2
    and.w #12,d2
    lsr.w #2,d2
    add.w d2,d0
    tst.w DirG(a5)
    bmi.s .index
    addq.w #4,d0
    bra.s .index
.fixe
    and.w #127,d0
    addq.w #4,d1
    btst #3,d1
    beq.s .sens
    addq.w #1,d0
.sens
    tst.w DirG(a5)
    bmi.s .index
    addq.w #2,d0
.index
    lsl.w #2,d0
    lea Adresses,a2
    bra DessinePoseG
TableMarins
    dc.b 13,0,0,0,4,4,5,5,6,7,9,13,11,12,13
TableBasse
    dc.b 13,0,0,0,4,4,8,8,9,9,8,13,11,12,13
TablePinces
    dc.b 17,18,17,18,19,19,20,20,21,21,22,17,23,23,17
CodesMarins
    incbin "out/marins.idx"
    even

; Une signature par page évite de repeindre les gemmes à chaque VBL.
Statut
    ifd CONTINENT
    tst.w PasScene
    beq.s .normal
    cmp.w #2,PasScene
    beq.s .normal
    jmp AfficheRang
.normal
    endc
    move.w AvanceRaid,d0
    lsl.w #2,d0
    or.w Bilan,d0
    ifd CONTINENT
    ; Pas de cible pendant un passage. L'indice du geste remplace la
    ; phase de répit dans la clé de chaque page et expire avec l'objet.
    tst.w ObjetPort
    beq.s .combat
    move.w ObjetPort,d0
.combat
    endc
    lsl.w #4,d0
    or.w Vague,d0
    lsl.w #4,d0
    or.w Coeurs,d0
    lsl.w #4,d0
    or.w VieCible,d0
    lea Scores,a0
    adda.w Page,a0
    move.w (a0),d3
    cmp.w d3,d0
    beq .fin
    move.w d0,(a0)
    ; En combat, ne remplacer que les gemmes gagnées ou perdues.
    cmp.w #$1000,d0
    bhs .complet
    eor.w d3,d0
    cmp.w #$100,d0
    bhs.s .transition
    bra ActualiseVie
.transition
    ; Pendant la course, la flèche recouvre les cinq gemmes de droite.
    ; À l'arrivée des renforts, le côté de Bram est encore à jour.
    move.w d3,d1
    and.w #$f0ff,d1
    move.w Coeurs,d2
    lsl.w #4,d2
    or.w #$4000,d2
    cmp.w d1,d2
    bne .complet
    tst.w Couronne
    bne .complet
    move.l Dos,a0
    lea 120(a0),a0
    lea Bandeau+120,a1
    moveq #15,d7
.efface
    movem.l (a1),d0-d6/a2-a4
    movem.l d0-d6/a2-a4,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.efface
    bra .ennemi
.complet
    move.l Dos,a0
    lea Bandeau,a1
    moveq #15,d7
    suba.l a6,a6
    bsr CopieRoute
    ifd CONTINENT
    ; Une seule barre. La ligne du dessous n'a pas de cadre : elle ne
    ; porte que les textes du moment. La vider, puis faire redessiner
    ; le score, les reprises, les cristaux et le ruban de cette page.
    move.l Dos,a0
    lea 16*160(a0),a0
    move.w #16*40-1,d7
.noir
    clr.l (a0)+
    dbra d7,.noir
    ; Le même filet violet que sous la barre ferme la ligne de texte :
    ; encres 3, 2 puis 1 sur ses trois dernières lignes.
    lea -3*160(a0),a0
    lea .filet(pc),a1
    moveq #2,d6
.rang
    move.l (a1)+,d0
    moveq #19,d7
.trait
    move.l d0,(a0)+
    addq.l #4,a0
    dbra d7,.trait
    dbra d6,.rang
    moveq #-1,d0
    lea AncienScore,a0
    adda.w Page,a0
    move.w d0,(a0)
    lea AncienRuban,a0
    adda.w Page,a0
    move.w d0,(a0)
    lea ReserveVue,a0
    adda.w Page,a0
    move.w #$7fff,(a0)
    endc
    move.l Dos,a0
    addq.l #8,a0
    ifd CONTINENT
    ; Six socles dans le bandeau. Couvrir le sixième au deuxième niveau
    ; (cinq points), le cinquième aussi au troisième (quatre points).
    tst.w Difficulte
    beq.s .normale
    lea 40(a0),a0
    lea InviteDroite+360,a1
    bsr Gemme
    lea -40(a0),a0
    cmp.w #Facile,Difficulte
    bne.s .normale
    lea 32(a0),a0
    lea InviteDroite+360,a1
    bsr Gemme
    lea -32(a0),a0
.normale
    endc
    move.w Coeurs,d6
    beq.s .ennemi
.heros
    lea Bandeau+2560,a1
    bsr Gemme
    addq.l #8,a0
    subq.w #1,d6
    bne.s .heros
.ennemi
    move.l Dos,a0
    lea 152(a0),a0
    move.w VieCible,d6
    beq.s .chiffre
.vert
    lea Bandeau+2688,a1
    bsr Gemme
    subq.l #8,a0
    subq.w #1,d6
    bne.s .vert
.chiffre
    ifd CONTINENT
    ; La progression reste lisible même si une consigne masque le lieu.
    ; La redessiner aussi à l’arrivée des renforts après la flèche.
    move.w Epreuve,d0
    bne.s .centre
    move.w Vague,d0
    subq.w #1,d0
    cmp.w #4,d0
    bhi.s .centre
    lea .etapes(pc),a2
    add.b #'1',d0
    move.b d0,(a2)
    bsr LongueurLieu
    add.b #'0',d0
    move.b d0,2(a2)
    move.l Dos,a0
    lea 17*160+56(a0),a0
    moveq #3,d7
    bsr TexteVoyage
    bra.s .centre
.etapes dc.b '1/5 '
.centre
    endc
    move.l Dos,a0
    lea 16*160+96(a0),a0
    tst.w Couronne
    beq.s .vague
    lea Bandeau+7936,a1
    moveq #15,d7
.roi
    movem.l (a1)+,d0-d5/a2-a3
    movem.l d0-d5/a2-a3,-16(a0)
    lea 160(a0),a0
    dbra d7,.roi
    bra .sort
.vague
    ifd CONTINENT
    tst.w Capitaine
    beq.s .numero
    jmp NomChef
.numero
    tst.w AlertePort
    beq.s .ordinaire
    tst.w AvanceRaid
    bne.s .ordinaire
    jmp ConsignePort
.ordinaire
    tst.w Epreuve
    beq.s .lieu
    cmp.w #Arene,Epreuve
    bne.s .numeroCourt
    bsr NomManche
    bra.s .obstacle
.lieu
    jsr NomDuLieu
    bra.s .obstacle
.numeroCourt
    endc
    move.w Vague,d0
    lsl.w #7,d0
    lea Bandeau+2688,a1
    adda.w d0,a1
    bsr Gemme
    ifd CONTINENT
.obstacle
    tst.w ObjetPort
    beq.s .sansObjet
    jmp GuidePiste
.sansObjet
    endc
    tst.w AvanceRaid
    beq.s .sort
    ifd CONTINENT
    move.l Dos,a0
    cmp.w #2,AvanceRaid
    bne.s .invite
    ; Relâcher la direction pour allumer les chevrons.
    lea InviteRepos,a1
    lea 3*160+120(a0),a0
    moveq #8,d7
    bra .fleche
.invite
.marche
    lea InviteDroite,a1
    lea 3*160+120(a0),a0
    moveq #8,d7
    else
    lea Bandeau+7296,a1
    move.l Dos,a0
    lea 112(a0),a0
    moveq #15,d7
    endc
.fleche
    rept 10
    move.l (a1)+,(a0)+
    endr
    lea 120(a0),a0
    dbra d7,.fleche
    rts
.sort
    tst.w Bilan
    beq .fin
    ifd CONTINENT
    cmp.w #3,Bilan
    beq .fin
    tst.w Epreuve
    beq.s .raid
    move.l Dos,a0
    lea 18*160+40(a0),a0
    lea .bravo(pc),a2
    moveq #19,d7
    bra TexteVoyage
.bravo dc.b 'VICTORY  FIRE / MENU'
.raid
    endc
    lea Bandeau+3456,a1
    cmp.w #1,Bilan
    beq.s .message
    lea 1280(a1),a1
    cmp.w #3,Bilan
    bne.s .message
    lea 1280(a1),a1
.message
    move.l Dos,a0
    lea 16*160+40(a0),a0
    moveq #15,d7
.ligne
    rept 20
    move.l (a1)+,(a0)+
    endr
    lea 80(a0),a0
    dbra d7,.ligne
.fin
    rts
.filet dc.l $ffffffff,$0000ffff,$ffff0000
Gemme
    move.l a0,a2
    moveq #15,d7
.ligne
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)
    lea 156(a2),a2
    dbra d7,.ligne
    rts

ActualiseVie
    move.w d3,d4
    lsr.w #4,d4
    and.w #15,d4
    move.w Coeurs,d5
    lea Bandeau+2560,a3
    moveq #8,d1
    moveq #8,d2
    bsr.s .serie
    move.w d3,d4
    and.w #15,d4
    move.w VieCible,d5
    lea Bandeau+2688,a3
    move.w #152,d1
    moveq #-8,d2
.serie
    cmp.w d5,d4
    beq.s .fin
    blo.s .ajout
    ; Les emplacements vides ne sont pas forcément identiques.
    ; Prendre chaque socle à sa position dans le bandeau d'origine.
    subq.w #1,d4
    move.w d4,d0
    muls d2,d0
    add.w d1,d0
    lea Bandeau,a1
    adda.w d0,a1
    move.l Dos,a0
    adda.w d0,a0
    moveq #15,d7
.vide
    move.l (a1),(a0)
    move.l 4(a1),4(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.vide
    bra.s .serie
.ajout
    move.w d4,d0
    muls d2,d0
    add.w d1,d0
    move.l Dos,a0
    adda.w d0,a0
    move.l a3,a1
    bsr Gemme
    addq.w #1,d4
    bra.s .serie
.fin
    rts

    include "raid/asm/figurants.i"
    ifnd CONTINENT
    include "raid/asm/silhouettes.i"
    endc
