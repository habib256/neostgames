; Un seul choc par vol. Après le choc, suivre la même parabole.
; Le dernier coup peut aussi lancer un corps déjà vaincu.
; Un coup plein accélère le vol horizontal des cibles légères.
; Les adversaires lourds restent au sol et le roi conserve sa parade.
Enclume
    jsr ProjetteG
    tst.w Couronne
    bne.s .fin
    cmp.w #17,Bruit
    beq.s .fin
    move.w #27,Bruit
    move.w #8,Gel
    cmp.w #VolG,ModeG(a5)
    bne.s .fin
    move.w #EnclumeG,ModeG(a5)
.fin
    rts

ProjetteG
    tst.w Lecon
    beq.s .jeu
    cmp.w #LeconChoc,Lecon
    bne .normal
    cmp.w #20,Etat
    bne .normal
.jeu
    tst.w Couronne
    bne .normal
    cmpa.l #Archer,a5
    beq .normal
    cmpa.l #Eclaireur,a5
    beq.s .leger
    tst.w Port
    bne .normal
    cmp.w #4,Secteur
    bhs .normal
    cmp.w #3,VieG(a5)
    bhi .normal
    movem.l d0/a0,-(sp)
    bsr EstLancier
    movem.l (sp)+,d0/a0
    bne .normal
.leger
    ; Un remontant pendant l'armé du premier sabreur des champs
    ; l'emporte d'un coup. Le corps reste dangereux pendant le vol.
    cmp.w #1,ModeG(a5)
    bne.s .lance
    cmp.w #1,Secteur
    bne.s .lance
    cmp.w #3,Vague
    bne.s .lance
    cmpa.l #Bande,a5
    bne.s .lance
    move.w Port,d1
    or.w Epreuve,d1
    or.w Lecon,d1
    bne.s .lance
    cmp.w #19,Etat
    bne.s .lance
    move.w VieG(a5),d0
.lance
    jsr CompteTouche
    move.w #VolG,ModeG(a5)
    move.w #12,PoseG(a5)
    ; Le deuxième gobelin des champs se cabre puis recule.
    ; Laisser sa fiche disponible pour la collision pendant le retrait.
    cmp.w #1,Secteur
    bne.s .fin
    cmp.w #3,Vague
    bne.s .fin
    move.w Port,d0
    or.w Epreuve,d0
    or.w Lecon,d0
    bne.s .fin
    cmpa.l #Bande,a5
    bne.s .fin
    lea Bande+TailleG,a0
    tst.w VieG(a0)
    beq.s .fin
    tst.w ModeG(a0)
    bne.s .fin
    move.w #4,ModeG(a0)
    move.w #16,TempsG(a0)
    move.w #12,PoseG(a0)
.fin
    rts

.normal
    jmp CompteTouche

; t(32-t)/8 pixels au-dessus du sol. Le rectangle de restauration
; est calculé depuis la même origine sur chacune des pages.
HauteurVolG
    move.w TempsG(a5),d4
    moveq #32,d0
    sub.w d4,d0
    mulu d4,d0
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .arc
    lsr.w #1,d0
.arc
    lsr.w #3,d0
    mulu #160,d0
    suba.w d0,a3
    rts

AvanceVolG
    ; Une reprise sur la descente exige un autre coup actif.
    ; Le corps repart en trajectoire basse, sans seconde collision.
    cmp.w #EnclumeG,ModeG(a5)
    bhs .avance
    cmp.w #20,TempsG(a5)
    blo.s .avance
    tst.w VieG(a5)
    beq.s .avance
    tst.b Touche
    bne.s .avance
    move.w Etat,d0
    sub.w #27,d0
    cmp.w #2,d0
    bhi.s .avance
    jsr DistanceG
    cmp.w Sens,d2
    beq.s .avance
    cmp.w #54,d1
    bhi.s .avance
    jsr Contact
    tst.b Touche
    beq.s .avance
    jsr ChocEnnemi
    sub.w #14,ChocY
    jsr PrimeAdresse
    moveq #2,d0
    jsr CompteTouche
    move.w #ChuteG,ModeG(a5)
    move.w #16,TempsG(a5)
    move.w #7,Gel
    move.w #4,Bruit
    rts
.avance
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #32,d0
    bhs .sol
    ; Dos en arrière, bascule puis genoux en avant avant la réception.
    lsr.w #3,d0
    lea .rotation(pc),a0
    move.b (a0,d0.w),d0
    bra.s .tourne
.rotation dc.b 12,13,14,13
.tourne
    move.w d0,PoseG(a5)
    cmp.w #ChuteG,ModeG(a5)
    bne.s .libre
    ; L'élan ne cesse pas net au contact de la deuxième cible.
    cmp.w #23,TempsG(a5)
    bhi .fin
    move.w DirG(a5),d2
    sub.w d2,(a5)
    jmp BorneG
.libre
    cmp.w #RebondG,ModeG(a5)
    beq .fin
    move.w DirG(a5),d2
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .pas
    sub.w d2,(a5)
    sub.w d2,(a5)
.pas
    sub.w d2,(a5)
    ; Sur le pont, la rambarde ne retient pas un fantassin léger.
    ; Les bords suivent le cadre du combat. Ne jamais repayer un KO.
    tst.w Port
    bne.s .rempart
    cmp.w #3,Secteur
    bne.s .rempart
    tst.w Epreuve
    bne.s .rempart
    tst.w Lecon
    bne.s .rempart
    ; Le remontant porte plus loin ici. Depuis le bord de la
    ; caméra, on peut précipiter une cible vivante sans pleine charge.
    cmp.w #VolG,ModeG(a5)
    bne.s .bord
    sub.w d2,(a5)
.bord
    move.w (a5),d0
    sub.w #40,d0
    cmp.w #240,d0
    bls.s .rempart
    tst.w VieG(a5)
    beq.s .vide
    move.w VieG(a5),d0
    jsr CompteTouche
.vide
    ; Rejoindre la descente de la cabriole à la hauteur du vol.
    move.w #3,ModeG(a5)
    move.w #30,TempsG(a5)
    jsr ChocEnnemi
    move.w #179,ChocY
    move.w #5,Gel
    jmp PrimeAdresse
.rempart
    ; En bout de course, un corps lancé à pleine force rebondit
    ; vers le centre. Passé en chute, il ne frappe plus personne.
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .borne
    cmp.w #40,(a5)
    blt.s .mur
    cmp.w #280,(a5)
    ble.s .borne
.mur
    neg.w DirG(a5)
    move.w #ChuteG,ModeG(a5)
    jsr ChocEnnemi
    move.w #3,Gel
    move.w #4,Bruit
    jmp BorneG
.borne
    jsr BorneG
    lea Bande,a0
    moveq #3,d7
.cherche
    cmpa.l a0,a5
    beq.s .suite
    tst.w VieG(a0)
    beq.s .suite
    cmp.w #5,ModeG(a0)
    beq.s .suite
    cmp.w #FuiteG,ModeG(a0)
    bhs.s .suite
    move.w (a5),d0
    sub.w (a0),d0
    muls d2,d0
    cmp.w #24,d0
    bls .choc
.suite
    lea TailleG(a0),a0
    dbra d7,.cherche
.fin
    rts
.sol
    ; Un seul nuage de poussière, sans masquer une frappe simultanée.
    tst.w DureeChoc
    bne.s .pose
    move.w (a5),ChocX
    move.w #182,ChocY
    move.w #5,TeinteChoc
    jsr NoteChoc
    move.w #4,DureeChoc
.pose
    clr.w TempsG(a5)
    clr.w ModeG(a5)
    tst.w VieG(a5)
    beq .fin
    move.w #6,ModeG(a5)
    move.w #12,PoseG(a5)
    rts
.choc
    move.w ModeG(a5),-(sp)
    ; Conserver la hauteur de la trajectoire basse après collision.
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .rebond
    move.w #ChuteG,ModeG(a5)
    bra.s .cible
.rebond
    move.w #RebondG,ModeG(a5)
.cible
    move.l a5,-(sp)
    move.l a0,a5
    jsr ChocEnnemi
    addq.w #1,Carambolages
    jsr PrimeAdresse
    ; Dans les champs, une collision à la troisième
    ; rencontre arme le prochain coup.
    tst.w Port
    bne.s .gel
    cmp.w #1,Secteur
    bne.s .gel
    cmp.w #3,Vague
    bne.s .gel
    move.w #1,FaitLieu
    move.w #1,FoudrePrete
.gel
    move.w #7,Gel
    move.w #4,Bruit
    moveq #1,d0
    jsr CompteTouche
    ; La victime de la collision reste exposée pendant la retombée.
    tst.w VieG(a5)
    beq.s .termine
    cmpa.l #Archer,a5
    beq.s .termine
    cmp.w #2,ModeG(a5)
    bne.s .termine
    move.w #6,ModeG(a5)
    ; Une pleine charge transmet l'impulsion une seule fois.
    ; Pas de relais sur une cuirasse, un lancier ou une pince.
    cmp.w #EnclumeG,4(sp)
    bne.s .termine
    cmpa.l #Eclaireur,a5
    beq.s .lance
    tst.w Port
    bne.s .termine
    cmp.w #4,Secteur
    bhs.s .termine
    cmp.w #2,VieG(a5)
    bhi.s .termine
    jsr EstLancier
    bne.s .termine
.lance
    move.w #RelaisG,ModeG(a5)
.termine
    move.l (sp)+,a5
    addq.l #2,sp
    rts
