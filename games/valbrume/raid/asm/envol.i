PerdVie
    move.w #7,Bruit
    clr.w Ruban
    clr.w Protection
    clr.w Gel
    clr.w OndeRoi
    clr.w Eclat
    clr.w Orbe
    move.w #1,Envol
    rts

FinEnvol
    cmp.w #54,Envol
    bhs.s .perdu
    addq.w #1,Envol
    rts
.perdu
    move.w #11,Bruit
    clr.b FrontFeu
    move.w #2,Bilan
    move.b Manche,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    move.b d0,Feu
    rts

; Les corps passent devant le parapet. Réutiliser les zones des acteurs
; normaux, y compris si plusieurs corps sont en vol dans la même image.
Sorties
    tst.w Couronne
    bne.s .roi
    cmp.w #2,Port
    beq.s .heros
    lea Bande,a5
    moveq #4,d4
    bsr.s VictimeG
    lea Bande+TailleG,a5
    moveq #8,d4
    bsr.s VictimeG
    bra.s .heros
.roi
    tst.w ChuteRoi
    beq.s .heros
    move.w ChuteRoi,d3
    subq.w #1,d3
    move.w #230,d1
    moveq #-1,d2
    moveq #8,d4
    bsr Cabrioles
.heros
    move.w Envol,d3
    beq.s .fin
    subq.w #1,d3
    move.w X,d1
    move.w Sens,d2
    moveq #0,d4
    bra Cabrioles
.fin
    rts
VictimeG
    cmp.w #3,ModeG(a5)
    bne.s .fin
    move.w TempsG(a5),d3
    move.w (a5),d1
    move.w DirG(a5),d2
    bra.s Cabrioles
.fin
    rts

; d1 origine, d2 orientation, d3 âge, d4 index de zone en octets.
Cabrioles
    cmp.w #44,d3
    bhs .fin
    move.w d3,d0
    subq.w #3,d0
    ble.s .ancre
    muls d2,d0
    sub.w d0,d1
.ancre
    sub.w #30,d1
    bpl.s .droite
    moveq #0,d1
.droite
    cmp.w #240,d1
    ble.s .borne
    move.w #240,d1
.borne
    move.w d1,d6
    and.w #15,d6
    lsr.w #4,d1
    lsl.w #3,d1
    lsl.w #2,d3
    lea Trajectoire,a1
    move.w (a1,d3.w),d0
    tst.w Couronne
    beq.s .bas
    tst.w d4
    beq.s .bas
    ; Le pilote jaillit du col de sa cuirasse puis rejoint la parabole.
    move.w #88,d5
    sub.w d3,d5
    ble.s .bas
    mulu #30,d5
    sub.w d5,d0
.bas
    cmp.w #32000,d0
    bhs .fin
    add.w d1,d0
    move.l Dos,a0
    adda.w d0,a0
    move.w Page,d5
    lsl.w #3,d5
    add.w d4,d5
    lea Zones,a2
    move.w d0,(a2,d5.w)
    move.w #4,2(a2,d5.w)
    move.w 2(a1,d3.w),d0
    tst.w d4
    bne.s .ennemi
    lsr.w #8,d0
    bra.s .nain
.ennemi
    and.w #255,d0
    add.w #10,d0
    tst.w Port
    beq.s .nain
    cmp.w #8,d4
    bne.s .nain
    add.w #10,d0
.nain
    add.w d0,d0
    lea BlocsChutes,a4
    moveq #0,d5
    tst.w d2
    bpl.s .face
    ; 160 est multiple de 32. Inverser les deux bits de colonne
    ; permute les quatre groupes sans changer le rang de la ligne.
    moveq #24,d5
    lea 10(a4),a4
.face
    ; Chaque bloc de seize pixels déborde au plus sur le groupe suivant.
    ; Faire tourner le masque et les plans en registre, sans écraser le
    ; cache de la pose courante du combattant encore au sol.
    lea Chutes,a1
    adda.w (a1,d0.w),a1
    move.l Dos,a5
    lea 32000(a5),a5
.bloc
    move.w (a1)+,d1
    bmi .fin
    eor.w d5,d1
    lea (a0,d1.w),a2
    cmpa.l a5,a2
    bhs .fin
    move.w (a1)+,d1
    lea (a4,d1.w),a3
    moveq #0,d0
    move.w (a3)+,d0
    ror.l d6,d0
    not.l d0
    move.l d0,d2
    swap d2
plan set 0
    rept 4
    moveq #0,d1
    move.w (a3)+,d1
    ror.l d6,d1
    and.w d0,plan(a2)
    or.w d1,plan(a2)
    swap d1
    and.w d2,8+plan(a2)
    or.w d1,8+plan(a2)
plan set plan+2
    endr
    bra .bloc
.fin
    rts
