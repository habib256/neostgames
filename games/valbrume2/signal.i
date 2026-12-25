; Une seule révolution régulière du phare, y compris au quai.
Signal
    lea Feux,a1
    clr.b BruitA
    cmp.w #2,PlanMer
    bhs.s .fin
    move.w Temps,d0
    and.w #255,d0
    cmp.w #18,d0
    bhs.s .eteint
    lea 384(a1),a1
    subq.w #4,d0
    cmp.w #10,d0
    bhs.s .eteint
    lea 384(a1),a1
.eteint
    lea 50*160+136(a6),a0
    moveq #23,d7
.lueur
    movem.l (a1)+,d1-d4
    movem.l d1-d4,(a0)
    lea 160(a0),a0
    dbra d7,.lueur
.fin
    rts

; Les jets naissent sur la même surface que les flotteurs. Le dernier
; remous reste dans la vague pendant que la quille s'en éloigne.
Sillage
    adda.w BlocNef,a6
    moveq #4,d5
    cmp.w #2,PlanMer
    beq .son
    tst.w Vol
    beq.s .contact
    bsr Ombre
    move.w Vol,d0
    subq.w #1,d0
    lsr.w #1,d0
    cmp.w #8,d0
    bhs .son
    moveq #14,d1
    sub.w d0,d1
    and.w #$fffe,d1
    lea Cretes,a0
    move.w BlocNef,d2
    asr.w #2,d2
    adda.w d2,a0
    move.w (a0,d1.w),d1
    add.w #125,d1
    mulu #160,d1
    lea 32(a6,d1.w),a0
    lea Ressac,a1
    add.w d0,d0
    adda.w (a1,d0.w),a1
    bsr Calque
    bra.s .son
.contact
    tst.w Allure
    beq.s .son
    lea Embruns,a1
    move.w Temps,d0
    and.w #14,d0
    adda.w d0,a1
    move.w Poupe,d0
    sub.w EauArriere,d0
    cmp.w #-1280,d0
    ble.s .avant
    move.w EauArriere,d1
    moveq #48,d2
    move.l a1,a3
    bsr Jet
    move.l a3,a1
.avant
    move.w Proue,d0
    sub.w EauAvant,d0
    cmp.w #-1280,d0
    ble.s .son
    lea 32(a1),a1
    move.w EauAvant,d1
    moveq #80,d2
    bsr Jet
.son
    suba.w BlocNef,a6
    ; Bruit du vent et de la mer sur la voix C. Chute plus sourde,
    ; d'attaque proportionnelle au choc, puis décroissance sur 400 ms.
    move.w Pluie,d0
    lsr.w #4,d0
    add.w d0,d5
    moveq #26,d1
    sub.w Vent,d1
    sub.w d0,d1
    tst.w Vol
    beq.s .ecume
    moveq #10,d1
    bra.s .bruit
.ecume
    move.w Gerbe,d0
    beq.s .bruit
    lsr.w #2,d0
    addq.w #6,d0
    cmp.w #300,Choc
    blo.s .choc
    addq.w #2,d0
.choc
    moveq #30,d1
    move.w d0,d5
.bruit
    lea $ffff8800.w,a0
    move.b #6,(a0)
    move.b d1,2(a0)
    move.b #10,(a0)
    move.b d5,2(a0)
    ; Brève résonance grave du bordage à la réception. La période de
    ; la voix B double à mesure que le choc s'éteint sous les embruns.
    move.w Gerbe,d0
    sub.w #12,d0
    bgt.s .coque
    clr.b BruitB
    rts
.coque
    st BruitB
    move.w d0,d1
    neg.w d1
    add.w #16,d1
    lsl.w #7,d1
    move.b #2,(a0)
    move.b d1,2(a0)
    lsr.w #8,d1
    move.b #3,(a0)
    move.b d1,2(a0)
    cmp.w #300,Choc
    blo.s .volume
    addq.w #2,d0
.volume
    move.b #9,(a0)
    move.b d0,2(a0)
    rts

; Raccourcir la projection en altitude. La découper en quatre travées
; dont l'inclinaison et la cote sont celles de la surface déjà dessinée.
Ombre
    lea Ombres,a4
    move.w EauMilieu,d0
    sub.w Hauteur,d0
    cmp.w #20*256,d0
    blt.s .proche
    lea 136(a4),a4
.proche
    lea Cretes+14,a3
    move.w BlocNef,d2
    asr.w #2,d2
    adda.w d2,a3
    lea 140*160+56(a6),a5
    moveq #3,d6
.travee
    move.w (a3)+,d0
    move.w (a3),d1
    sub.w d0,d1
    bpl.s .base
    add.w d1,d0
.base
    addq.w #8,d1
    add.w d1,d1
    muls #160,d0
    lea (a5,d0.w),a0
    lea Ombres,a1
    adda.w (a4,d1.w),a1
    bsr Calque
    lea 34(a4),a4
    addq.l #8,a5
    dbra d6,.travee
    rts

Jet
    addq.w #1,d5
    add.w #128,d1
    asr.w #8,d1
    tst.w Gerbe
    beq.s .petit
    ; Lors d'un heurt la grande gerbe ne jaillit qu'à l'étrave.
    ; La poupe garde ses embruns, comme pendant la prise de vitesse.
    cmp.w #80,d2
    beq.s .gerbe
    tst.w DureeMer
    beq.s .gerbe
    cmp.w #1,MessageMer
    beq.s .gerbe
.petit
    cmp.w #512,d0
    ble.s .pose
    addq.w #2,d5
    lea 16(a1),a1
.pose
    add.w #129,d1
    mulu #160,d1
    add.w d2,d1
    lea (a6,d1.w),a0
    move.w (a1),d2
    lea Embruns,a1
    adda.w d2,a1
    bra.s Calque
.gerbe
    lea Impact,a1
    cmp.w #80,d2
    bne.s .arriere
    lea 40(a1),a1
    bra.s .force
.arriere
    moveq #40,d2
.force
    cmp.w #300,Choc
    blo.s .phase
    lea 20(a1),a1
.phase
    move.w Gerbe,d0
    subq.w #1,d0
    lsr.w #1,d0
    add.w d0,d0
    move.w (a1,d0.w),d0
    lea Impact,a1
    adda.w d0,a1
    add.w #114,d1
    mulu #160,d1
    add.w d2,d1
    lea (a6,d1.w),a0

; A1 = groupes non vides avec décalage. Conserver D5-D6 et A2-A6.
Calque
    movem.l a2-a4,-(sp)
    move.l a0,a4
    lea Mousse,a3
; Entrée commune au crabe et aux embruns. A2-A4 sont déjà empilés.
CalqueAligne
.bloc
    move.w (a1)+,d0
    bmi.s .fin
    lea (a4,d0.w),a0
    move.w (a1)+,d0
    lea (a3,d0.w),a2
    move.w (a2)+,d0
    swap d0
    move.w -2(a2),d0
    rept 2
    move.l (a0),d1
    and.l d0,d1
    or.l (a2)+,d1
    move.l d1,(a0)+
    endr
    bra.s .bloc
.fin
    movem.l (sp)+,a2-a4
    rts

Chronometre
    moveq #0,d0
    move.w Chrono,d0
    divu #5,d0
    cmp.w (a5),d0
    beq.s .fin
    move.w d0,(a5)
    and.l #$ffff,d0
    divu #100,d0
    move.l d0,d4
    cmp.w 2(a5),d0
    beq.s .unites
    move.w d0,2(a5)
    lea 7*160+136(a6),a0
    lea Chiffres,a1
    bsr.s Paire
.unites
    lea 7*160+144(a6),a0
    lea Chiffres+70,a1
    swap d4
    move.w d4,d0
    bsr.s Paire
    ; Point entre les secondes et les dixièmes, en blanc.
    or.w #$80,-160(a0)
    or.w #$80,-158(a0)
    or.w #$80,-156(a0)
.fin
    rts

; D0.W = 0..99. A0 = groupe écran, A1 = police des unités.
; Deux octets de glyphe donnent le masque des quatre plans (or sur nuit).
Paire
    and.l #$ffff,d0
    divu #10,d0
    move.w d0,d1
    mulu #7,d1
    lea Chiffres,a2
    adda.w d1,a2
    swap d0
    mulu #7,d0
    adda.w d0,a1
    moveq #6,d7
.chiffre
    move.b (a2)+,d1
    lsl.w #8,d1
    move.b (a1)+,d1
    move.w d1,d2
    not.w d2
    move.w d2,(a0)+
    move.w d1,(a0)+
    move.w d1,(a0)+
    clr.w (a0)+
    lea 152(a0),a0
    dbra d7,.chiffre
    rts

; Chaque colonne du ponton commence à une adresse d'écran alignée.
; Les lignes transparentes sont absentes. A2 porte la houle de Surface.
Ponton
    move.l Distance,d0
    sub.l #Approche*256,d0
    bls.s .loin
    lsr.l #8,d0
    lsr.w #4,d0
    beq.s .loin
    mulu #6,d0
    lea Quai,a1
    lea (a1,d0.w),a3
    lea 76*160(a6),a4
    adda.w (a3)+,a4
    move.w (a3)+,d7
    adda.w (a3),a1
.troncon
    move.w (a1)+,d0
    bmi.s .colonne
    lea (a4,d0.w),a0
    move.w (a1)+,d6
    move.w (a1)+,d0
    move.l (a1)+,d1
    move.l (a1)+,d2
    tst.w d0
    beq.s .plein
    swap d0
    move.w -10(a1),d0
.masque
    and.l d0,(a0)
    or.l d1,(a0)
    and.l d0,4(a0)
    or.l d2,4(a0)
    lea 160(a0),a0
    dbra d6,.masque
    bra.s .troncon
.plein
    move.l d1,(a0)
    move.l d2,4(a0)
    lea 160(a0),a0
    dbra d6,.plein
    bra.s .troncon
.colonne
    addq.l #8,a4
    dbra d7,.troncon
.loin
    rts
