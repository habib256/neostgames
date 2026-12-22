; Les deux premiers mots sont restaurés ensemble après un KO.
FaitLieu dc.w 0
Alarmes dc.w 0
SauveFait dc.l 0
Interactions dc.w 0
ChronoQuai dc.w 0
TotalFaits dc.w 0
BilanFaits dc.b '  RANKS '
BilanRangs dc.b '-----------   FEATS '
NombreFaits dc.b '00/11   '
DebutBilan
    clr.w TotalFaits
    lea BilanRangs(pc),a0
    moveq #10,d0
.vide
    move.b #'-',(a0)+
    dbra d0,.vide
    rts

; D2 = lieu. D0 reste le rang pour le jingle.
MasqueFait
    subq.w #1,d2
    move.w Difficulte,d3
    add.w d3,d3
    lea Medailles(pc),a0
    adda.w d3,a0
    move.w (a0),d3
    rts
InscritFait
    lea BilanRangs-1(pc),a0
    move.b d1,(a0,d2.w)
    tst.w FaitLieu
    beq.s .fin
    bsr.s MasqueFait
    bset d2,d3
    move.w d3,(a0)
    addq.w #1,TotalFaits
.fin
    rts

TitreBilan
    lea ScoreBilan+6(pc),a1
    move.l ScoreComplet,d0
    moveq #5,d7
.chiffre
    divu #10,d0
    swap d0
    add.b #'0',d0
    move.b d0,-(a1)
    clr.w d0
    swap d0
    dbra d7,.chiffre
    lea .titre(pc),a2
    lea 9*160+24(a0),a0
    moveq #27,d7
    jmp TexteVoyage
.titre dc.b ' RAID CLEAR    SCORE  '
ScoreBilan dc.b '000000'

MontreBilan
    moveq #0,d0
    move.w TotalFaits,d0
    divu #10,d0
    add.l #$00300030,d0
    move.b d0,NombreFaits
    swap d0
    move.b d0,NombreFaits+1
    lea BilanFaits(pc),a2
    move.l Dos,a0
    lea 186*160+8(a0),a0
    moveq #35,d7
    jmp TexteVoyage

ButActuel
    move.w Secteur,d2
    tst.w Port
    beq.s ButLieu
    move.w Quartier,d2
    addq.w #5,d2
ButLieu
    subq.w #1,d2
    cmp.w #10,d2
    bls.s .valide
    moveq #0,d2
.valide
    mulu #20,d2
    lea .buts(pc),a2
    adda.w d2,a2
    rts
.buts
    dc.b 'W3 SLAM TWO FOES    '
    dc.b 'DIVE ON THE ARCHER  '
    dc.b 'HIT WITH KICKED BOMB'
    dc.b 'W1 BREAK THE GUARD  '
    dc.b 'PARRY AN ARROW      '
    dc.b 'CUT ALL 3 ALARMS    '
    dc.b 'W4 RACE TO GOLD     '
    dc.b 'W2 KICK THREE FIRES '
    dc.b 'W3 SMASH TWO ICICLES'
    dc.b 'W3 KICK BOTH BARRELS'
    dc.b 'STOP CAPTAIN SIGNAL '

PiegesVague dc.l 0
; Les trois alarmes coupées libèrent la livraison du marchand.
DepartPiste
    move.w NbPieges,d0
    lsl.w #2,d0
    lea Pieges,a1
    adda.w d0,a1
    move.l a1,PiegesVague
    cmp.w #1,Quartier
    bne.s .grue
    cmp.w #5,Vague
    bne.s .fin
    tst.w FaitLieu
    beq.s .fin
    lea .cadeau(pc),a0
    rts
.cadeau dc.b $91,0
.grue
    cmp.w #2,Quartier
    bne.s .fin
    cmp.w #4,Vague
    bne.s .fin
    move.w #536,ChronoQuai
.fin
    rts

TempsGlace dc.w 0
DistanceGlace dc.w 0
GlaceY dc.w 28
; D1 = distance au centre de Bram. Seule l’approche détache la glace.
; 24 tops de vibration, puis y = 28 + 5*t²/32. Le bas de la pointe
; atteint les dalles au 29e top. La chute continue si Bram recule.
ChuteGlace
    move.w TempsGlace,d0
    bne.s .avance
    move.w DistanceGlace,d2
    move.w d1,DistanceGlace
    cmp.w d2,d1
    bge .fin
    cmp.w #56,d1
    bgt .fin
.avance
    addq.w #1,TempsGlace
    move.w TempsGlace,d0
    sub.w #24,d0
    ble .fin
    mulu d0,d0
    mulu #5,d0
    lsr.w #5,d0
    add.w #28,d0
    cmp.w #157,d0
    bls.s .position
    move.w #157,d0
.position
    move.w d0,GlaceY
    cmp.w #102,d0
    blo.s .corps
    cmp.w #19,Etat
    bne.s .corps
    bsr PorteeDecor
    bne.s .corps
    addq.w #1,Interactions
    add.w #22,d0
    bra.s .eclats
.corps
    add.w #12,d1
    cmp.w #24,d1
    bhi.s .sol
    add.w Hauteur,d0
    cmp.w #118,d0
    blo.s .sol
    cmp.w #182,d0
    bhi.s .sol
    tst.w Protection
    bne.s .sol
    moveq #1,d2
    jsr BlesseNain
    tst.w Coeurs
    bne ObjetManque
    jmp PerdVie
.sol
    cmp.w #157,GlaceY
    blo.s .fin
    move.w #172,d0
.eclats
    move.w d0,ChocY
    move.w #36,Bruit
    bra EclatPort
.fin
    rts

; Le bilan précède la capture du point de reprise de la patrouille.
BilanPiste
    clr.w ChronoQuai
    move.w Quartier,d0
    cmp.w #3,d0
    blo.s .fin
    cmp.w #5,d0
    bhi.s .fin
    moveq #2,d1
    cmp.w #3,d0
    bne.s .deux
    cmp.w #2,Vague
    bne.s .fin
    addq.w #1,d1
    bra.s .compare
.deux
    cmp.w #3,Vague
    bne.s .fin
.compare
    cmp.w Interactions,d1
    bhi.s .fin
    move.w #1,FaitLieu
.fin
    rts

; Appliquer une fois par formation, y compris au retour d'un KO.
EffetDecor
    tst.w CoursePort
    bne .fin
    tst.w Breche
    bne .fin
    move.w Quartier,d0
    cmp.w #6,d0
    bne .autres
    cmp.w #4,Vague
    bne .fin
    tst.w Interactions
    beq.s .fin
    ; Le feu du phare chasse le mousse.
    clr.l Eclaireur+VieG
    bra.s .annonce
.autres
    tst.w FaitLieu
    beq.s .fin
    cmp.w #2,d0
    blo.s .fin
    bne.s .four
    cmp.w #4,Vague
    bne.s .fin
    bra.s .arc
.four
    cmp.w #3,d0
    bne.s .grotte
    cmp.w #2,Vague
    bne.s .fin
    ; La coulée brûle les deux combattants en première ligne.
    subq.w #2,Bande+VieG
    subq.w #2,Bande+TailleG+VieG
    bra.s .annonce
.grotte
    cmp.w #3,Vague
    bne.s .fin
    cmp.w #4,d0
    beq.s .arc
    clr.l Eclaireur+VieG
    bra.s .annonce
.arc
    clr.l Archer+VieG
    clr.w Artificier
.annonce
    addq.w #7,d0
    move.w d0,AlertePort
    move.w #36,Bruit
.fin
    rts
