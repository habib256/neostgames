; Le pointeur de la jauge et le feu utilisent le même âge du choc.
; Temps est figé en pause. La soustraction sur un mot tolère son bouclage.
OR_DEBUT equ 20
OR_FIN equ 44
Secours
    tst.w Deferle
    bne .fin
    move.w Temps,d0
    sub.w Impact,d0
    sub.w #OR_DEBUT,d0
    cmp.w #OR_FIN-OR_DEBUT,d0
    bhs.s .tape
    move.w #1,Redressement
    move.w #1,Chute
    rts
.tape
    sub.w #12,Chute
    bgt .fin
    move.w #1,Chute
.fin
    rts

; Seule la fin d'une chute ouvre cette marge. Releve est aussi appelé
; lors des contacts protégés, sans toucher à la vitesse du front.
Repart
    bsr Releve
    cmp.w #1,Etat
    bne .fin
    tst.w Deferle
    bne .fin
    ; D4 = vitesse horizontale commune restituée par Releve, en 24.8.
    moveq #0,d0
    move.w Poussee,d0
    sub.l #128,d0
    move.l #160*256,d1
    moveq #50,d2
    tst.w Redressement
    beq.s .marge
    clr.w Redressement
    addq.w #1,ReprisesVives
    move.w #60,Elan
    move.l #RepriseVive,InfoVie
    move.w #45,DureeVie
    add.l #768,d0
    move.l #320*256,d1
    moveq #100,d2
.marge
    cmp.w Abri,d2
    ble.s .ecart
    move.w d2,Abri
.ecart
    neg.l d1
    add.l PivotX,d1
    cmp.l Avalanche,d1
    bge.s .elan
    move.l d1,Avalanche
.elan
    sub.l d4,d0
    ble .fin
    sub.l d0,Points+PN+8
    sub.l d0,Points+PT+8
    sub.l d0,Points+PH+8
.fin
    rts

; Une fois par image. Au sol seulement, conseiller une action encore
; disponible lorsque le front se rapproche. D0-D1 libres.
SurveilleFront
    tst.w DureeVie
    beq.s .danger
    subq.w #3,DureeVie
    bgt.s .danger
    clr.w DureeVie
.danger
    clr.l Alerte
    cmp.w #2,Niveau
    blo .fin
    tst.l Exercice
    bne .fin
    tst.w Appui
    beq .fin
    move.w Chute,d0
    or.w Super,d0
    or.w Voile,d0
    or.w Accalmie,d0
    or.w SignalSaut,d0
    bne .fin
    move.l PivotX,d0
    sub.l Avalanche,d0
    cmp.l #225*256,d0
    bgt .fin
    move.w Poussee,d1
    lsr.w #8,d1
    cmp.w Allure,d1
    blo .fin
    cmp.w #CHARGES,Souffles
    blo.s .glisse
    move.l #AideTurbo,Alerte
    rts
.glisse
    cmp.w #M_DRAGON,Monture
    beq .fin
    cmp.w #2,Monture
    beq .fin
    tst.w Monture
    bne.s .pousse
    tst.w Schuss
    bne.s .pousse
    move.l #AideBas,Alerte
    rts
.pousse
    btst #3,Dir+1
    bne .fin
    move.l #AidePousse,Alerte
.fin
    rts

; Trois zones à la même hauteur que le combo. La jauge et la consigne
; de droite ne sont nécessaires qu'à terre, sans figure ni série.
AfficheSecours
    tst.w Deferle
    bne .fin
    tst.w Chute
    bne.s .chute
    move.l Alerte,a0
    tst.l Alerte
    bne.s .texte
    tst.w DureeVie
    beq .fin
    move.l InfoVie,a0
    bra.s .texte
.fin
    rts
.chute
    bsr JaugeReprise
    move.l InfoVie,a0
    tst.l Exercice
    beq.s .texte
    lea SansPerte,a0
.texte
    move.l Dos,a1
    lea 43*160+8(a1),a1
    moveq #0,d5
EcritSecours
    move.w #160,d3
    moveq #11,d7
    bra EcritTexte

; 64 pixels, un par pas. La zone dorée va de 20 inclus à 44 exclu.
; Trait clair sur les bords, sombre sur le fond blanc ou doré.
JaugeReprise
    move.w Temps,d6
    sub.w Impact,d6
    lea ViseOr,a0
    moveq #-1,d5
    cmp.w #OR_DEBUT,d6
    blo.s .invite
    lea FeuVif,a0
    moveq #0,d5
    cmp.w #OR_FIN,d6
    blo.s .invite
    lea FeuSimple,a0
    moveq #-1,d5
    cmp.w #63,d6
    bls.s .invite
    moveq #63,d6
.invite
    move.l Dos,a1
    lea 43*160+104(a1),a1
    bsr EcritSecours
    move.l Dos,a1
    lea 43*160+64(a1),a1
    lea PisteOr,a0
    moveq #3,d7
.groupe
    moveq #0,d0
    cmp.w #16,d6
    bhs.s .vide
    move.w #$c000,d0
    lsr.w d6,d0
.vide
    sub.w #16,d6
    move.w d0,d1
    not.w d1
    move.w (a0)+,d2
    and.w d1,d2
JLsec set 0
    rept 2
    move.w #$ffff,JLsec(a1)
    move.w d0,JLsec+2(a1)
    move.w d0,JLsec+4(a1)
    move.w d0,JLsec+6(a1)
    move.w #$ffff,JLsec+960(a1)
    move.w d0,JLsec+962(a1)
    move.w d0,JLsec+964(a1)
    move.w d0,JLsec+966(a1)
JLsec set JLsec+160
    endr
    rept 4
    move.w d0,JLsec(a1)
    move.w d1,JLsec+2(a1)
    move.w d2,JLsec+4(a1)
    move.w d1,JLsec+6(a1)
JLsec set JLsec+160
    endr
    addq.l #8,a1
    dbra d7,.groupe
    rts

ConseilFin
    lea Conseils,a0
    tst.w Deferle
    beq.s .ecrit
    move.w Cause,d0
    mulu #28,d0
    adda.w d0,a0
.ecrit
    move.l Dos,a1
    lea 171*160+24(a1),a1
    move.w #160,d3
    moveq #-1,d5
    moveq #27,d7
    bra EcritTexte

PisteOr dc.w $ffff,$f000,$000f,$ffff
Pertes dc.b ' -0.5 HEART '
    dc.b '  -1 HEART  '
    dc.b '-1.5 HEARTS '
    dc.b ' -2 HEARTS  '
GainCoeur dc.b '  &1 HEART  '
GainDemi dc.b ' &0.5 HEART '
SansPerte dc.b '  PRACTICE  '
ViseOr dc.b 'FIRE ON GOLD'
FeuVif dc.b '  FIRE NOW  '
FeuSimple dc.b '  TAP FIRE  '
RepriseVive dc.b ' QUICK RISE '
AmiSauve dc.b ' ALLY SAVE  '
BetePerdue dc.b ' MOUNT LOST '
AideTurbo dc.b ' DOWN TWICE '
AideBas dc.b ' HOLD DOWN  '
AidePousse dc.b ' PUSH RIGHT '
Conseils dc.b 'HOLD DOWN TO OUTRUN THE SNOW'
    dc.b '   LET GO BEFORE LANDING    '
    dc.b ' JUMP OVER MARKED OBSTACLES '
    dc.b ' STOP SPINNING AT THE SPARK '
    even
