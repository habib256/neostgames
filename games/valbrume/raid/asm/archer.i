; Le nombre de fiches ne dépend pas du nombre de vagues. Les renforts
; prennent leur tour au bord et participent au combat dès leur entrée.
PlacePatrouille
    lea Bande,a5
    bsr PlaceEntree
    lea Bande+TailleG,a5
    bsr PlaceEntree
    ifd CONTINENT
    bra Cible
    else
    tst.w Epreuve
    bne Cible
    cmp.w #2,Secteur
    blo Cible
    cmp.w #2,Vague
    blo Cible
    ; En forêt, apprendre à parer le premier trait avant la mêlée.
    ; Sur les ponts puis en ville, un sabreur prend le flanc opposé.
    lea Archer,a5
    move.w #1,VieG(a5)
    move.w #1,DirG(a5)
    move.w Secteur,d0
    add.w Vague,d0
    btst #0,d0
    beq.s .archer
    neg.w DirG(a5)
.archer
    cmp.w #2,Secteur
    bne.s .escorte
    cmp.w #2,Vague
    bne.s .escorte
    ; Premier tir à découvert avant l'entrée du sabreur d'en face.
    clr.w Bande+VieG
    move.w #88,Bande+TailleG+TempsG
.escorte
    bsr.s DecaleEntree
    bsr PlaceEntree
    move.w Secteur,d0
    cmp.w #3,d0
    blo Cible
    add.w Vague,d0
    cmp.w #7,d0
    blo Cible
    lea Eclaireur,a5
    move.w #2,VieG(a5)
    move.w Archer+DirG,d0
    neg.w d0
    move.w d0,DirG(a5)
    move.w Vague,ChoixG(a5)
    bsr.s DecaleEntree
    bsr PlaceEntree
    bra Cible

; Même bord que le premier ou le second sabreur. Une vingtaine de
; tops séparent les entrées pour que chacun ait le temps de passer.
DecaleEntree
    moveq #0,d0
    move.w DirG(a5),d1
    cmp.w Bande+DirG,d1
    bne.s .second
    move.w Bande+TempsG,d0
.second
    cmp.w Bande+TailleG+DirG,d1
    bne.s .delai
    cmp.w Bande+TailleG+TempsG,d0
    bhs.s .delai
    move.w Bande+TailleG+TempsG,d0
.delai
    add.w #22,d0
    move.w d0,TempsG(a5)
    rts

    endc
PlaceEntree
    tst.w VieG(a5)
    beq.s .fin
    move.w #5,ModeG(a5)
    move.w #2,PoseG(a5)
    moveq #-18,d0
    cmpa.l #Archer,a5
    bne.s .bord
    move.w #12,PoseG(a5)
    ifd CONTINENT
    tst.w Artificier
    beq.s .tireur
    move.w #36,PoseG(a5)
.tireur
    endc
    moveq #-22,d0
.bord
    move.w d0,(a5)
    tst.w DirG(a5)
    bpl.s .fin
    neg.w d0
    add.w #320,d0
    move.w d0,(a5)
.fin
    rts

ArriveG
    ifd CONTINENT
    tst.w Salut
    beq.s .ordinaire
    cmpa.l #Bande,a5
    bne.s .ordinaire
    jmp SalutDuChef
.ordinaire
    ; Le guetteur du bois appelle le sabreur au premier tir. Sur
    ; le pont, le second lancier relève son camarade dès sa chute.
    tst.w Port
    bne.s .delai
    tst.w Epreuve
    bne.s .delai
    cmpa.l #Bande+TailleG,a5
    bne.s .delai
    cmp.w #2,Secteur
    bne.s .pont
    cmp.w #2,Vague
    bne.s .delai
    tst.w TirsArcher
    bne.s .appel
    tst.w Archer+VieG
    beq.s .appel
    bra.s .delai
.pont
    cmp.w #3,Secteur
    bne.s .delai
    cmp.w #1,Vague
    bne.s .delai
    tst.w Bande+VieG
    bne.s .delai
.appel
    clr.w TempsG(a5)
.delai
    endc
    tst.w TempsG(a5)
    beq.s .pas
    bsr PlaceEntree
    subq.w #1,TempsG(a5)
    rts
.pas
    move.w DirG(a5),d2
    move.w d2,d0
    lsl.w #2,d0
    add.w d2,d0
    add.w d0,(a5)
    move.w (a5),d0
    lea Archer,a0
    cmpa.l a0,a5
    beq.s .poste
    ; Les vingt premiers pas rejoignent le rythme de la marche normale.
    tst.w d2
    bmi.s .droite
    cmp.w #82,d0
    blt.s .fin
    bra.s .pret
.droite
    cmp.w #238,d0
    bgt.s .fin
    bra.s .pret
.poste
    bsr PasArcher
    move.w (a5),d0
    tst.w d2
    bmi.s .est
    cmp.w #48,d0
    blt.s .fin
    bra.s .pret
.est
    cmp.w #272,d0
    bgt.s .fin
.pret
    clr.w ModeG(a5)
    clr.w PoseG(a5)
    ifd CONTINENT
    tst.w Artificier
    beq.s .fin
    cmpa.l #Archer,a5
    bne.s .fin
    move.w #20,PoseG(a5)
    endc
.fin
    rts

; A5 = fiche du tireur, D0 libre. Une botte en appui, l’autre en vol.
; Le recul peut être entièrement compensé par le suivi de caméra.
; La boucle du décor (73 728 pixels) contient un nombre entier de pas.
PasArcher
    move.w (a5),d0
    add.w Camera+2,d0
    muls DirG(a5),d0
    ; À l'entrée il avance de cinq pixels par top. Un cycle de
    ; 64 pixels évite de sauter des poses en pleine course.
    cmp.w #5,ModeG(a5)
    bne.s .recule
    ifd CONTINENT
    ; Centrer le pas de cinq pixels dans la tranche de huit.
    subq.w #2,d0
    endc
    lsr.w #1,d0
.recule
    lsr.w #2,d0
    and.w #7,d0
    add.w #12,d0
    ifd CONTINENT
    tst.w Artificier
    beq.s .pasArc
    add.w #24,d0
.pasArc
    endc
    move.w d0,PoseG(a5)
    rts

; Une flèche à la fois. Une seule blessure suffit à abattre le tireur.
; Au corps à corps il ne tire plus, même si son arc était déjà tendu.
PenseArcher
    move.w d2,DirG(a5)
    ifd CONTINENT
    tst.w Artificier
    bne PenseArtificier
    ; À l'école, laisser le temps de lire la consigne de riposte.
    cmp.w #5,Lecon
    bne.s .distance
    tst.w TemoinLecon
    bne .immobile
.distance
    endc
    cmp.w #54,d1
    bls .proche
    tst.w TempsG(a5)
    bne.s .arme
    tst.w SensFleche
    bne .immobile
    move.w d1,d3
    sub.w #41,d3
    lsr.w #2,d3
    add.w #35,d3
    bsr CreneauG
    bne .immobile
.arme
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #52,d0
    bhs.s .repos
    cmp.w #36,d0
    beq.s .decoche
    cmp.w #32,d0
    blo.s .monte
    cmp.w #36,d0
    blo.s .tendu
    subq.w #4,d0
.monte
    ifd CONTINENT
    ; Marquer les appuis avant de monter le bras. Rattraper les
    ; deux tops à l'encoche pour décocher à la même date.
    cmp.w #12,d0
    bhs.s .cadence
    cmp.w #4,d0
    blo.s .cadence
    subq.w #2,d0
.cadence
    endc
    lsr.w #2,d0
    bra.s .image
.decoche
    ; Au plus huit pixels de rapprochement par top. Garder la corde
    ; tendue si un changement de distance a rapproché deux impacts.
    move.w RepitParade,d3
    lsl.w #3,d3
    add.w #36,d3
    cmp.w d3,d1
    bhi.s .libre
    subq.w #1,TempsG(a5)
    bra.s .tendu
.libre
    move.w d2,SensFleche
    move.w d2,d3
    ; La flèche quitte la main d'arc et avance dès ce top.
    muls #10,d3
    add.w (a5),d3
    move.w d3,FlecheX
    move.w #160,FlecheY
    clr.w ChuteFleche
    addq.w #1,TirsArcher
    move.w #20,Bruit
    moveq #8,d0
    bra.s .image
.tendu
    moveq #7,d0
.image
    move.w d0,PoseG(a5)
    rts
.repos
    ; En facile, laisser le temps de finir un enchaînement et de se
    ; retourner. La vitesse de la flèche reste identique dans les trois modes.
    move.w Difficulte,d3
    add.w d3,d3
    lea RechargeArc(pc),a0
    cmp.w (a0,d3.w),d0
    bhs.s .reset
    bra.s .immobile
.proche
    ; Quelques pas de recul après avoir été rejoint. Bram est plus
    ; rapide et le tireur n'a ni parade, ni riposte à courte portée.
    ifd CONTINENT
    ; Après son premier trait il cherche à conserver la portée de tir.
    tst.w TirsArcher
    bne.s .fuit
    endc
    cmp.w #38,d1
    bhs.s .reset
.fuit
    ifd CONTINENT
    cmp.w #44,d1
    blo.s .vite
    endc
    move.w HorlogeJeu,d0
    btst #0,d0
    bne.s .fin
.vite
    sub.w d2,(a5)
    clr.w TempsG(a5)
    bra BorneG
.reset
    clr.w TempsG(a5)
.immobile
    clr.w PoseG(a5)
.fin
    rts

RechargeArc dc.w 108,88,148

VolFleche
    move.w SensFleche,d2
    tst.w ChuteFleche
    bne .tombe
    move.w d2,d0
    lsl.w #2,d0
    add.w d0,FlecheX
    move.w X,d1
    sub.w FlecheX,d1
    muls d2,d1
    cmp.w #30,d1
    bgt .bord
    ; La flèche continue sous les bottes. Une fois la pointe passée,
    ; la réception de Bram ne peut plus provoquer un impact dans son dos.
    cmp.w #-6,d1
    blt .bord
    cmp.w #26,Hauteur
    blo.s .contact
    ifd CONTINENT
    ; Prime au franchissement de l'axe du joueur, une fois par vague.
    tst.w d1
    bgt .bord
    tst.w Lecon
    bne .bord
    bset #4,PrimesVague+1
    bne .bord
    jsr PrimeAdresse
    endc
    bra .bord
.contact
    move.w #IntervalleG,RepitParade
    bsr PareDeFace
    bne.s .atteint
    move.w #1,ChuteFleche
    tst.w FenetreEcu
    beq .fin
    tst.w Archer+VieG
    beq ParadeJuste
    move.w Sens,SensBond
    ifd CONTINENT
    move.w #30,DureeBond
    tst.w Port
    beq.s .bond
    tst.w Quartier
    bne.s .bond
    move.w #1,FaitLieu
.bond
    else
    move.w #20,DureeBond
    endc
    bra ParadeJuste
.atteint
    clr.w SensFleche
    tst.w Protection
    bne.s .fin
    bra BlesseNain
.tombe
    sub.w d2,FlecheX
    sub.w d2,FlecheX
    move.w ChuteFleche,d0
    addq.w #1,ChuteFleche
    asr.w #1,d0
    subq.w #3,d0
    add.w d0,FlecheY
    cmp.w #216,FlecheY
    bhs.s .perdue
.bord
    cmp.w #16,FlecheX
    blt.s .perdue
    cmp.w #303,FlecheX
    ble.s .fin
.perdue
    clr.w SensFleche
    clr.w ChuteFleche
.fin
    rts

; La clef dépend de la pose, du sens et du décalage, jamais de la page.
    ifnd CONTINENT
CacheArc equ Motifs-(48*5*14+2)
    endc
PaireArc macro
    move.w col(a4),d1
    lea (a3,d1.w),a1
    iflt \1
    ifnd MiroirsRaid
    tst.w d1
    beq.s .videArc\@
    move.l a0,d3
    move.l a1,a0
    lea RefletsRares+col*5,a1
    bsr ReflechitBloc
.videArc\@
    endc
    endc
    DecaleNain 0,1
    endm
LignesArc macro
.ligne\@
    ifd CONTINENT
    lea IndexArcher+50*4,a4
    else
    lea IndexArcher+20*96,a4
    endc
    adda.w (a5)+,a4
    move.l a3,a0
col set \1
    rept 4
    PaireArc \2
col set col+\2
    endr
    move.l a3,a1
    DecaleNain 0,1
    add.w #120,d5
    dbra d7,.ligne\@
    endm

PeintArcher
    lea Archer,a5
; Le dernier survivant peut emprunter le cache du tireur. Il garde
; son ancre et son rectangle, y compris si l'archer est encore en chute.
PeintTireur
    move.l a5,a6
    cmp.w #5,ModeG(a6)
    bne.s .pose
    tst.w TempsG(a6)
    beq.s .pose
    rts
.pose
    move.w (a6),d6
    and.w #15,d6
    move.w PoseG(a6),d0
    lsl.w #5,d0
    or.w d6,d0
    tst.w DirG(a6)
    bmi.s .cle
    ori.w #16,d0
.cle
    cmp.w CleArcher,d0
    beq .pret
    move.w d0,CleArcher
    move.w PoseG(a6),d0
    ifd CONTINENT
    lsl.w #2,d0
    lea IndexArcher,a5
    lea (a5,d0.w),a4
    adda.w (a4)+,a5
    moveq #0,d5
    move.b (a4)+,d5
    mulu #160,d5
    moveq #0,d7
    move.b (a4),d7
    else
    mulu #96,d0
    lea IndexArcher,a5
    adda.w d0,a5
    moveq #0,d5
    moveq #47,d7
    endc
    lea BoisArcher,a3
    lea CacheArc,a2
    ifd CONTINENT
    tst.w Port
    beq.s .val
    lea CacheArcPort,a2
.val
    endc
    tst.w DirG(a6)
    bpl .droite
    LignesArc 0,2
    bra .termine
.droite
    ifd MiroirsRaid
    lea RefletsArc,a3
    endc
    LignesArc 6,-2
.termine
    move.w #-1,(a2)
.pret
    move.w (a6),d5
    asr.w #4,d5
    lsl.w #3,d5
    sub.w #16,d5
    move.w #140*160,d0
    add.w d5,d0
    move.l Dos,a0
    adda.w d0,a0
    lea CacheArc,a1
    ifd CONTINENT
    tst.w Port
    beq.s .adresse
    lea CacheArcPort,a1
.adresse
    endc
    cmp.w #120,d5
    bhi.s .bord
    bsr MarqueArcher
    bra PeintCache
.bord
    move.w #140*160,d0
    tst.w d5
    bmi.s .gauche
    add.w #120,d0
.gauche
    bsr MarqueArcher
RogneCache
.groupe
    moveq #0,d0
    move.w (a1)+,d0
    bmi.s .fin
    lea (a0,d0.w),a2
    divu #160,d0
    swap d0
    add.w d5,d0
    cmp.w #160,d0
    bhs.s .saute
    move.l (a1)+,d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    bra.s .groupe
.saute
    lea 12(a1),a1
    bra.s .groupe
.fin
    rts
MarqueArcher
    move.l a6,d2
    sub.l #Bande,d2
    lsr.w #2,d2
    move.w Page,d3
    lsl.w #4,d3
    add.w d3,d2
    lea Zones+4,a2
    move.w d0,(a2,d2.w)
    move.w #2,2(a2,d2.w)
    rts
PeintFleche
    move.w SensFleche,d2
    beq.s .fin
    move.w FlecheX,d1
    move.w d1,d6
    and.w #15,d6
    lsr.w #4,d1
    lsl.w #3,d1
    move.w FlecheY,d0
    sub.w #16,d0
    mulu #160,d0
    add.w d0,d1
    subq.w #8,d1
    move.w d1,d0
    move.w Page,d3
    lsl.w #4,d3
    lea Zones+28,a2
    move.w d0,(a2,d3.w)
    move.w #31999,d4
    sub.w d0,d4
    and.l #65535,d4
    divu #160,d4
    cmp.w #31,d4
    bls.s .court
    moveq #31,d4
.court
    add.w #320,d4
    move.w d4,2(a2,d3.w)
    subq.w #8,d1
    move.w ChuteFleche,d0
    lsr.w #1,d0
    cmp.w #9,d0
    bls.s DessinArc
    moveq #9,d0
    bra.s DessinArc
.fin
    rts
DessinArc
    move.l Dos,a0
    adda.w d1,a0
TraitEnVol
    lea IndexTrait,a1
    add.w d0,d0
    adda.w (a1,d0.w),a1
    lea BoisArcher,a4
    moveq #0,d5
    tst.w d2
    bmi.s .gauche
    moveq #24,d5
.gauche
    bra PeintVol
