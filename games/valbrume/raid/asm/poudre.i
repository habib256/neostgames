; Tir et déroute de la patrouille de Valbrume.
; Le poste de tir accueille soit un arc, soit un tonnelet. Bit n = vague n.
ChoixTireur
    lea .roles(pc),a0
    move.w Secteur,d0
    move.w Vague,d1
    btst d1,(a0,d0.w)
    beq.s .fin
    move.w #1,Artificier
.fin
    rts
.roles dc.b 0,0,%001000,%010100,%001100,0

; D1 distance, D2 direction de Bram. Le lanceur change de geste à
; chaque bombe. Au contact on peut interrompre son armé ou le coincer.
PenseArtificier
    ; Le tonnelet revient vers ses bottes. Les deux poses de sursaut
    ; partagent le cache du tireur. Ne toucher ni à la mèche ni au délai.
    tst.w RenvoiBombe
    beq.s .calme
    tst.w MecheBombe
    beq.s .calme
    move.w CibleBombe,d0
    sub.w (a5),d0
    add.w #32,d0
    cmp.w #64,d0
    bhi.s .calme
    move.w AgeBombe,d0
    cmp.w #20,d0
    bhs.s .calme
    lsr.w #2,d0
    and.w #1,d0
    add.w #44,d0
    move.w d0,PoseG(a5)
    rts
.calme
    cmp.w #54,d1
    bls .proche
    tst.w TempsG(a5)
    bne.s .arme
    move.w MecheBombe,d0
    or.w SouffleBombe,d0
    bne .repos
    ; Même la mèche la plus courte dépasse tous les armés des sabreurs.
    moveq #95,d3
    bsr CreneauG
    bne .repos
    ; En forêt la première bombe passe au-dessus de la mêlée. Aux
    ; ponts et en ville, le rouleur ouvre, puis vient le lanceur haut.
    moveq #0,d0
    cmp.w #2,Vague
    seq d0
    add.w TirsBombe,d0
    and.w #1,d0
    ; Sur la côte, l'artificier voit le bouclier et fait rouler
    ; la mèche sous la garde haute. Il garde son choix jusqu'au lâcher.
    tst.w Port
    beq.s .choisi
    cmp.w #6,Action
    bne.s .choisi
    tst.w HauteurEcu
    ble.s .choisi
    moveq #1,d0
.choisi
    move.w d0,RouleBombe
.arme
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #48,d0
    bhs.s .attend
    cmp.w #32,d0
    bne.s .image
    bsr LanceBombe
.image
    move.w TempsG(a5),d0
    lsr.w #2,d0
    lea .poses(pc),a0
    tst.w RouleBombe
    beq.s .lit
    lea 12(a0),a0
.lit
    move.b (a0,d0.w),d0
    move.w d0,PoseG(a5)
    rts
.poses dc.b 20,21,21,22,23,24,25,26,27,28,29,20
       dc.b 20,21,21,22,30,31,32,33,34,35,29,20
.attend
    move.w Difficulte,d3
    add.w d3,d3
    lea .recharge(pc),a0
    cmp.w (a0,d3.w),d0
    blo.s .repos
    bra.s .annule
.recharge dc.w 150,128,178
.proche
    cmp.w #38,d1
    bhs.s .annule
    clr.w TempsG(a5)
    btst #0,HorlogeJeu+1
    bne.s .fin
    sub.w d2,(a5)
    bra BorneG
.annule
    clr.w TempsG(a5)
.repos
    move.w #20,PoseG(a5)
.fin
    rts

LanceBombe
    addq.w #1,TirsBombe
    move.w #15,Bruit
    move.w Difficulte,d0
    ; La leçon emploie la longue mèche pour laisser le temps de lire.
    cmp.w #LeconBombe,Lecon
    bne.s .regle
    moveq #Facile,d0
.regle
    add.w d0,d0
    lea .meches(pc),a0
    move.w (a0,d0.w),MecheBombe
    clr.w AgeBombe
    clr.w RenvoiBombe
    muls #19,d2
    add.w (a5),d2
    move.w d2,DepartBombe
    ; Les deux ancres suivent le défilement, jamais les pas de Bram.
    move.w X,CibleBombe
    rts
.meches dc.w 80,64,96

; N'avancer qu'en temps de combat. Le souffle a sept dessins de trois
; tops. Seul le passage de la mèche à zéro inflige des dégâts.
VolBombe
    tst.w MecheBombe
    bne.s .allumee
    tst.w SouffleBombe
    beq.s .fin
    subq.w #1,SouffleBombe
.fin
    rts
.allumee
    move.w AgeBombe,d1
    cmp.w #48,d1
    bhs .pied
    move.w #177,BombeY
    tst.w RouleBombe
    bne.s .portee
    lea ArcBombe(pc),a0
    move.b (a0,d1.w),BombeY+1
.portee
    move.w CibleBombe,d0
    cmp.w #40,d1
    bhs.s .arrive
    lea CourseBombe(pc),a0
    tst.w RouleBombe
    beq.s .vol
    lea 40(a0),a0
.vol
    moveq #0,d3
    move.b (a0,d1.w),d3
    sub.w DepartBombe,d0
    muls d3,d0
    asr.l #8,d0
    add.w DepartBombe,d0
.arrive
    move.w d0,BombeX
    addq.w #1,AgeBombe
    cmp.w #40,d1
    bne.s .pied
    tst.w RenvoiBombe
    bne.s .pied
    move.w #35,Bruit
    move.w d0,ChocX
    ; Garder les quatre voyants de la mèche entièrement lisibles.
    move.w #155,ChocY
    move.w #6,TeinteChoc
    jsr NoteChoc
.pied
    cmp.w #18,Etat
    bne.s .temps
    bsr RenvoieBombe
.temps
    subq.w #1,MecheBombe
    beq Detone
    cmp.w #12,MecheBombe
    bne .fin
    move.w #15,Bruit
    rts

; Progression sur 256 en quarante tops : t puis 1-(1-t)^2.
; La cloche passe de la main au sommet puis au sol, avec un petit rebond.
CourseBombe
    dc.b 0,6,13,19,26,32,38,45,51,58
    dc.b 64,70,77,83,90,96,102,109,115,122
    dc.b 128,134,141,147,154,160,166,173,179,186
    dc.b 192,198,205,211,218,224,230,237,243,250
    dc.b 0,12,24,36,48,60,71,81,92,102
    dc.b 112,121,130,139,147,156,163,171,178,185
    dc.b 192,198,204,209,215,220,224,228,232,236
    dc.b 240,243,245,248,250,252,253,254,255,255
ArcBombe
    dc.b 149,144,140,136,132,128,125,122,119,117
    dc.b 115,113,111,110,109,108,107,107,107,107
    dc.b 108,109,110,111,113,115,117,120,122,125
    dc.b 129,132,136,140,145,149,154,160,165,171
    dc.b 177,175,173,172,172,173,175,177

; La même fenêtre que le coup rasant contre la pince des quais.
; Un renvoi ne rallume jamais la mèche. La bombe roule de nouveau et
; s'arrête aux pieds du premier adversaire dans la direction du coup.
RenvoieBombe
    tst.w RenvoiBombe
    bne .fin
    cmp.w #172,BombeY
    blo .fin
    move.w Pose,d0
    and.w #15,d0
    subq.w #8,d0
    cmp.w #3,d0
    bhi .fin
    move.w Sens,d2
    move.w BombeX,d1
    sub.w X,d1
    muls d2,d1
    cmp.w #42,d1
    bhi.s .fin
    move.w #144,d3
    lea Bande,a0
    moveq #3,d4
.vise
    tst.w VieG(a0)
    beq.s .suite
    cmp.w #5,ModeG(a0)
    beq.s .suite
    cmp.w #FuiteG,ModeG(a0)
    bhs.s .suite
    move.w (a0),d0
    sub.w BombeX,d0
    muls d2,d0
    cmp.w #30,d0
    blo.s .suite
    cmp.w d3,d0
    bhi.s .suite
    move.w d0,d3
.suite
    lea TailleG(a0),a0
    dbra d4,.vise
    muls d2,d3
    add.w BombeX,d3
    move.w d3,CibleBombe
    move.w BombeX,DepartBombe
    move.w #1,RenvoiBombe
    move.w #1,RouleBombe
    clr.w AgeBombe
    move.w #16,Bruit
.fin
    rts

RayonBombe equ 30
Detone
    move.w #21,SouffleBombe
    move.w #IntervalleG,RepitParade
    tst.w RenvoiBombe
    beq .bram
    lea Bande,a5
    moveq #3,d7
.troupe
    tst.w VieG(a5)
    beq.s .suivant
    cmp.w #5,ModeG(a5)
    beq.s .suivant
    cmp.w #FuiteG,ModeG(a5)
    bhs.s .suivant
    move.w (a5),d0
    sub.w BombeX,d0
    add.w #RayonBombe,d0
    cmp.w #2*RayonBombe,d0
    bhi.s .suivant
    movem.l d7/a5,-(sp)
    bsr DistanceG
    bsr ChocEnnemi
    ; Une prime par explosion renvoyée qui atteint une cible.
    cmp.w #1,RenvoiBombe
    bne.s .degats
    addq.w #1,RenvoiBombe
    addq.w #1,BombesJustes
    tst.w Port
    bne.s .primeRetour
    cmp.w #3,Secteur
    bne.s .primeRetour
    move.w #1,FaitLieu
.primeRetour
    jsr PrimeAdresse
.degats
    moveq #3,d0
    bsr Degats
    movem.l (sp)+,d7/a5
.suivant
    lea TailleG(a5),a5
    dbra d7,.troupe
.bram
    tst.w Protection
    bne.s .son
    cmp.w #22,Hauteur
    bge.s .son
    move.w X,d1
    sub.w BombeX,d1
    moveq #1,d2
    tst.w d1
    bpl.s .distance
    neg.w d1
    moveq #-1,d2
.distance
    cmp.w #RayonBombe,d1
    bhi.s .son
    ; La garde basse protège du front de flamme, pas du centre du feu.
    cmp.w #12,d1
    blo.s .touche
    jsr PareSouffle
    beq.s .son
.touche
    bsr BlesseNain
.son
    move.w #17,Bruit
    cmp.w #2,RenvoiBombe
    bne.s .finSon
    move.w #36,Bruit
.finSon
    rts

; Les pertes appartiennent à chaque témoin, jamais à la patrouille
; entière. Hors champ ou encore en file au bord de l'écran, on ne voit
; rien. Au corps à corps, un voisin peut tomber juste derrière soi.
TemoinMort
    move.w Epreuve,d0
    or.w Lecon,d0
    or.w Port,d0
    bne .fin
    lea Bande,a0
    lea PertesVues,a1
    moveq #3,d3
    moveq #0,d4
    moveq #0,d5
.autre
    tst.w VieG(a0)
    beq.s .suite
    addq.w #1,d4
    cmp.w #5,ModeG(a0)
    beq.s .suite
    move.w (a5),d0
    sub.w (a0),d0
    muls DirG(a0),d0
    add.w #48,d0
    cmp.w #48+208,d0
    bhi.s .suite
    addq.b #1,(a1)
    move.b (a1),d5
    move.l a0,a2
.suite
    lea TailleG(a0),a0
    addq.l #1,a1
    dbra d3,.autre
    cmp.w #1,d4
    bne.s .fin
    cmp.b #2,d5
    blo.s .fin
    ; Deux pertes vues : une chance sur deux selon le top du coup.
    ; Trois : il craque toujours. Le vétéran garde sa position.
    bhi.s .courage
    btst #1,HorlogeJeu+1
    bne.s .fin
.courage
    cmp.w #5,Vague
    bne.s .seul
    cmpa.l #Bande,a2
    beq.s .fin
.seul
    move.l a2,DernierTemoin
.fin
    rts

Panique
    move.l DernierTemoin,a5
    clr.l DernierTemoin
    tst.w VieG(a5)
    beq.s .fin
    addq.w #1,Fuites
    ; Ne pas étouffer le départ d'une explosion qui vient de faire fuir
    ; le dernier survivant.
    cmp.w #21,SouffleBombe
    beq.s .sursaut
    move.w #22,Bruit
.sursaut
    move.w #FuiteG,ModeG(a5)
    clr.w TempsG(a5)
    move.w #44,PoseG(a5)
.fin
    rts
Detale
    addq.w #1,TempsG(a5)
    moveq #0,d0
    move.w TempsG(a5),d0
    cmp.w #20,d0
    bhs.s .part
    lsr.w #2,d0
    and.w #1,d0
    add.w #44,d0
    move.w d0,PoseG(a5)
    rts
.part
    bne.s .court
    ; Choisir une seule fois le bord opposé à Bram.
    bsr DistanceG
    neg.w d2
    move.w d2,DirG(a5)
.court
    move.w DirG(a5),d1
    muls #5,d1
    add.w d1,(a5)
    ; Même pendant le défilement du pont et le souffle, laisser trois
    ; tops à chaque appui. La course dépasse le sprint de Bram.
    sub.w #20,d0
    divu #3,d0
    and.w #3,d0
    add.w #46,d0
    move.w d0,PoseG(a5)
    move.w (a5),d1
    add.w #24,d1
    cmp.w #368,d1
    blo.s .fin
    ; Ni cadavre ni points ni deuxième potion. La vague peut se clore.
    clr.w VieG(a5)
    clr.w ModeG(a5)
.fin
    rts

; La flèche et la bombe se partagent la huitième empreinte de la page.
; Seul le feu étalé réclame cinq groupes au lieu de deux.
PeintBombe
    move.w MecheBombe,d4
    beq Souffle
    move.w BombeX,d0
    addq.w #7,d0
    cmp.w #334,d0
    bhi .fin
    sub.w #15,d0
    bpl.s .visible
    moveq #0,d0
.visible
    cmp.w #288,d0
    ble.s .ancre
    move.w #288,d0
.ancre
    and.w #-16,d0
    lsr.w #1,d0
    move.w BombeY,d1
    sub.w #17,d1
    mulu #160,d1
    add.w d1,d0
    Marque 7,256+23
    move.l Dos,a0
    adda.w d1,a0
    lea DessinsPoudre,a1
    ; Mèche longue, moyenne, courte, puis fonte incandescente.
    ; Chaque paire anime la braise et les rivets à deux phases.
    cmp.w #48,d4
    bhi.s .phase
    lea 480(a1),a1
    cmp.w #24,d4
    bhi.s .phase
    lea 480(a1),a1
    cmp.w #12,d4
    bhi.s .phase
    lea 480(a1),a1
    add.w d4,d4
    cmp.w #8,d4
    bls.s .brille
.phase
    btst #2,d4
    beq.s .objet
.brille
    lea 240(a1),a1
.objet
    move.w BombeX,d0
    subq.w #8,d0
    moveq #23,d7
    bra PeintObjet
.fin
    rts
Souffle
    move.w SouffleBombe,d4
    beq .fin
    move.w BombeX,d0
    add.w #31,d0
    cmp.w #382,d0
    bhi.s .fin
    sub.w #63,d0
    bpl.s .visible
    moveq #0,d0
.visible
    cmp.w #240,d0
    ble.s .ancre
    move.w #240,d0
.ancre
    and.w #-16,d0
    lsr.w #1,d0
    add.w #142*160,d0
    Marque 7,448+43
    moveq #21,d0
    sub.w d4,d0
    divu #3,d0
    add.w d0,d0
    lea DessinsPoudre+2880,a4
    adda.w (a4,d0.w),a4
.braise
    move.w (a4)+,d1
    bmi.s .fin
    lea DessinsPoudre+1920,a1
    adda.w d1,a1
    move.b (a4)+,d0
    ext.w d0
    add.w BombeX,d0
    subq.w #8,d0
    move.b (a4)+,d1
    ext.w d1
    add.w #169,d1
    mulu #160,d1
    move.l Dos,a0
    adda.w d1,a0
    moveq #15,d7
    bsr PeintObjet
    bra.s .braise
.fin
    rts
