; Un seul choc par vol. Seule une nouvelle frappe peut relancer le corps.
; Le dernier coup peut aussi lancer un corps déjà vaincu.
; Un coup plein accélère le vol horizontal des cibles légères.
; Les adversaires lourds restent au sol et le roi conserve sa parade.
Enclume
    bsr ProjetteG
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

; D0 = côté de la frappe, zéro au neutre. Z si le geste ordinaire
; reste disponible. Au neutre, Bram se tourne vers le corps en vol.
; Une commande vers l'autre côté reste disponible pour la garde.
RenvoiActif dc.w 0
PasRenvoi dc.w 0
TenteRenvoi
    lea Bande,a1
    moveq #2,d2
.cherche
    move.w ModeG(a1),d1
    sub.w #VolG,d1
    cmp.w #RebondG-VolG,d1
    bhi.s .suite
    move.w TempsG(a1),d1
    ; Le fer passe devant Bram trois à huit tops après l'impulsion.
    sub.w #16,d1
    cmp.w #11,d1
    bhi.s .suite
    moveq #1,d4
    move.w (a1),d1
    sub.w X,d1
    bpl.s .distance
    neg.w d1
    neg.w d4
.distance
    cmp.w #64,d1
    bhi.s .suite
    tst.w d0
    beq.s .arme
    cmp.w d4,d0
    beq.s .arme
.suite
    lea TailleG(a1),a1
    dbra d2,.cherche
    moveq #0,d1
    rts
.arme
    move.w d4,Sens
    ; Rapprocher le fer sur les six premiers appuis, sans dépasser
    ; le corps si la première collision l'a déjà immobilisé tout près.
    sub.w #24,d1
    bpl.s .pas
    moveq #0,d1
.pas
    lsr.w #3,d1
    muls d4,d1
    move.w d1,PasRenvoi
    clr.w Puissance
    moveq #4,d1
    jsr Lance
    move.w #1,RenvoiActif
    move.w #12,Temps
    rts

; t(32-t)/8 pixels au-dessus du sol. Le rectangle de restauration
; est calculé depuis la même origine sur chacune des pages.
HauteurVolG
    move.w TempsG(a5),d4
    moveq #32,d0
    sub.w d4,d0
    mulu d4,d0
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .arc
    cmp.w #RenvoiG,ModeG(a5)
    bhs.s .arc
    lsr.w #1,d0
.arc
    lsr.w #3,d0
    mulu #160,d0
    suba.w d0,a3
    rts

; A5 = fiche du gobelin. Comme pour une cabriole, le profil de 64 pixels
; est décalé à l'abscisse exacte. Borner les cinq groupes à restaurer
; même si la caméra continue après une collision au bord de l'écran.
PeintVolG
    move.w (a5),d0
    cmp.w #32,d0
    bge.s .droite
    moveq #32,d0
.droite
    cmp.w #287,d0
    ble.s .ancre
    move.w #287,d0
.ancre
    move.w d0,d6
    and.w #15,d6
    lsr.w #4,d0
    lsl.w #3,d0
    move.l Dos,a3
    adda.w d0,a3
    lea 140*160-16(a3),a3
    bsr HauteurVolG
    move.l a3,a0
    move.l a0,d0
    sub.l Dos,d0
    move.l a5,a6
    jsr MarqueArcher
    moveq #0,d5
    tst.w DirG(a5)
    bmi.s .pose
    moveq #24,d5
.pose
    ; Genoux repliés au remontant et après le choc. Le coup chargé
    ; et la reprise étendent les jambes dans le sillage du casque.
    move.w ModeG(a5),d0
    cmp.w #EnclumeG,d0
    beq.s .tendu
    cmp.w #RelaisG,d0
    beq.s .tendu
    cmp.w #RenvoiG,d0
    beq.s .tendu
    moveq #0,d0
    bra.s .liste
.tendu
    moveq #2,d0
.liste
    lea PosesVolG+6,a4
    move.l a4,a1
    adda.w -6(a4,d0.w),a1
    jsr PeintVol
    ; PeintVol conserve l'ancre A0, le dictionnaire A4 et D5-D6.
    move.l a4,a1
    adda.w -2(a4),a1
    jmp PeintVol

AvanceVolG
    ; Seule la descente du remontant accepte une reprise. La phase
    ; vient du marteau actuel, même sans autre adversaire au sol.
    cmp.w #EnclumeG,ModeG(a5)
    bhs .avance
    cmp.w #20,TempsG(a5)
    blo .avance
    tst.w RenvoiActif
    beq .avance
    tst.b Touche
    bne .avance
    cmp.w #4,Etat
    bne .avance
    move.w Pose,d0
    and.w #15,d0
    move.w d0,PhaseCoup
    jsr DistanceG
    cmp.w Sens,d2
    beq.s .avance
    jsr Contact
    tst.b Touche
    beq.s .avance
    clr.w Poussee
    jsr ChocEnnemi
    sub.w #14,ChocY
    bsr PrimeAdresse
    ; Repartir de la même hauteur sur la branche montante de la parabole.
    moveq #32,d0
    sub.w TempsG(a5),d0
    move.w d0,-(sp)
    ; Ne payer le KO et ne déposer la fiole qu'une seule fois.
    tst.w VieG(a5)
    beq.s .renvoi
    moveq #2,d0
    jsr CompteTouche
.renvoi
    move.w (sp)+,TempsG(a5)
    move.w #RenvoiG,ModeG(a5)
    ; Le corps suit le marteau. Le déplacement soustrait DirG à X.
    move.w Sens,DirG(a5)
    neg.w DirG(a5)
    move.w #13,PoseG(a5)
    move.w #7,Gel
    move.w #27,Bruit
    moveq #15,d0
    jmp NommeCoup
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
    beq.s .glisse
    cmp.w #RetombeG,ModeG(a5)
    bne.s .libre
.glisse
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
    cmp.w #RenvoiG,ModeG(a5)
    bne.s .ordinaire
    move.w d2,d0
    lsl.w #3,d0
    sub.w d0,(a5)
    bra.s .pont
.ordinaire
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .pas
    sub.w d2,(a5)
    sub.w d2,(a5)
.pas
    sub.w d2,(a5)
.pont
    ; Sur le pont, la rambarde ne retient pas un fantassin léger.
    ; Les bords suivent le cadre du combat. Ne jamais repayer un KO.
    tst.w Port
    bne.s .rempart
    cmp.w #3,Secteur
    bne.s .rempart
    tst.w Epreuve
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
    bra PrimeAdresse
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
    bsr .retombe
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
.retombe
    ; Conserver la hauteur du vol, sans autre collision ni reprise.
    cmp.w #RenvoiG,ModeG(a5)
    bne.s .bas
    move.w #RetombeG,ModeG(a5)
    rts
.bas
    move.w #ChuteG,ModeG(a5)
    rts
.choc
    move.w ModeG(a5),-(sp)
    cmp.w #EnclumeG,ModeG(a5)
    blo.s .rebond
    bsr.s .retombe
    bra.s .cible
.rebond
    move.w #RebondG,ModeG(a5)
.cible
    move.l a5,-(sp)
    move.l a0,a5
    jsr ChocEnnemi
    addq.w #1,Carambolages
    bsr PrimeAdresse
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
    bsr EstLancier
    bne.s .termine
.lance
    move.w #RelaisG,ModeG(a5)
.termine
    move.l (sp)+,a5
    addq.l #2,sp
    rts
