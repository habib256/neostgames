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
    beq.s .fin
    bra PeintArcher
.fin
    rts
PeintG
    tst.w VieG(a5)
    bne.s .visible
.fin
    rts
.visible
    cmp.w #5,ModeG(a5)
    bne.s .poseVisible
    tst.w TempsG(a5)
    bne.s .fin
.poseVisible
    move.w PoseG(a5),d0
    move.w (a5),d1
    tst.w Port
    beq.s .ville
    cmp.w #2,d0
    bne.s .marin
    move.w d1,d0
    lsr.w #2,d0
    and.w #1,d0
.marin
    lea TableMarins(pc),a0
    lea Bande+TailleG,a2
    cmpa.l a2,a5
    bne.s .pose
    lea 15(a0),a0
.pose
    move.b (a0,d0.w),d0
    bra.s .fixe
.ville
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
    moveq #0,d0
    move.w (a1)+,d0
    move.w d0,d1
    divu #160,d0
    swap d0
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
    moveq #0,d0
    move.w (a1)+,d0
    move.w d0,d1
    divu #160,d0
    swap d0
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

TableMarins
    dc.b 0,1,0,1,2,2,3,3,4,5,6,0,7,7,0
    dc.b 8,9,8,9,10,10,11,11,12,12,13,8,14,14,8

; Une signature par page évite de repeindre les gemmes à chaque VBL.
Statut
    move.w AvanceRaid,d0
    lsl.w #2,d0
    or.w Bilan,d0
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
    bhs.s .complet
    eor.w d3,d0
    cmp.w #$100,d0
    blo ActualiseVie
    ; Pendant la course, la flèche recouvre les cinq gemmes de droite.
    ; À l'arrivée des renforts, le côté de Bram est encore à jour.
    move.w d3,d1
    and.w #$f0ff,d1
    move.w Coeurs,d2
    lsl.w #4,d2
    or.w #$4000,d2
    cmp.w d1,d2
    bne.s .complet
    tst.w Couronne
    bne.s .complet
    move.l Dos,a0
    lea 112(a0),a0
    lea Bandeau+112,a1
    moveq #15,d7
.efface
    movem.l (a1),d0-d6/a2-a4
    movem.l d0-d6/a2-a4,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.efface
    bra.s .ennemi
.complet
    move.l Dos,a0
    lea Bandeau,a1
    moveq #15,d7
    suba.l a6,a6
    bsr CopieRoute
    move.l Dos,a0
    addq.l #8,a0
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
    lea 144(a0),a0
    move.w VieCible,d6
    beq.s .chiffre
.vert
    lea Bandeau+2688,a1
    bsr Gemme
    subq.l #8,a0
    subq.w #1,d6
    bne.s .vert
.chiffre
    move.l Dos,a0
    lea 96(a0),a0
    tst.w Couronne
    beq.s .vague
    lea Bandeau+7936,a1
    moveq #15,d7
.roi
    movem.l (a1)+,d0-d5/a2-a3
    movem.l d0-d5/a2-a3,-16(a0)
    lea 160(a0),a0
    dbra d7,.roi
    bra.s .sort
.vague
    move.w Vague,d0
    lsl.w #7,d0
    lea Bandeau+2688,a1
    adda.w d0,a1
    bsr Gemme
    tst.w AvanceRaid
    beq.s .sort
    lea Bandeau+7296,a1
    move.l Dos,a0
    lea 112(a0),a0
    moveq #15,d7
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
    lea 2*160+40(a0),a0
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
    lea 40(a0),a0
    moveq #15,d7
.ligne
    rept 20
    move.l (a1)+,(a0)+
    endr
    lea 80(a0),a0
    dbra d7,.ligne
.fin
    rts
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
    move.w #144,d1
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
