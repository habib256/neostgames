; Huit lignes sur une page immobile. On ne la redessine qu'à
; l'ouverture ou lors d'un changement confirmé par la manette.
DessineMenu
    clr.w ARepeindre
    move.l Dos,a0
    lea 60*160(a0),a0
    moveq #0,d0
    move.w #5599,d7
.vide
    move.l d0,(a0)+
    dbra d7,.vide
    lea Horizon+16*160,a1
    tst.w Port
    bne.s .ciel
    move.w NiveauDepart,d0
    cmp.w #3,d0
    beq.s .ciel
    cmp.w #4,d0
    bhi.s .ciel
    jsr Lointain
    lea 38*160(a1),a1
.ciel
    move.l Dos,a0
    moveq #59,d7
    suba.l a6,a6
    jsr CopieRoute
    lea Portraits,a1
    move.l Dos,a0
    jsr Portrait
    lea Portraits+3840,a1
    cmp.w #3,Panneau
    bne.s .droite
    lea Portraits+1920,a1
.droite
    move.l Dos,a0
    lea 128(a0),a0
    jsr Portrait
    move.l Dos,a0
    lea 60*160(a0),a0
    jsr BordRecit
    move.l Dos,a0
    lea 174*160(a0),a0
    jsr BordRecit
    bsr Fronton
    cmp.w #1,Panneau
    bne FicheBilan
    lea NomsMenu(pc),a2
    tst.b PageArene
    beq.s .noms
    lea LignesArene(pc),a2
.noms
    move.l Dos,a4
    lea 68*160+24(a4),a4
    moveq #0,d4
.ligne
    ; L'arène a six libellés propres, puis la fin de la liste ordinaire.
    cmp.w #6,d4
    bne.s .nom
    lea NomsMenu+6*14(pc),a2
.nom
    move.l a4,a0
    moveq #13,d7
    jsr TexteVoyage
    move.l a2,-(sp)
    moveq #0,d0
    lea ValeursMenu(pc),a2
    tst.b PageArene
    beq.s .recit
    cmp.w #2,d4
    bhi.s .reglages
    bsr ValeurArene
    bra.s .valeur
.reglages
    cmp.w #5,d4
    bne.s .regle
    lea RetourArene(pc),a2
    bra.s .valeur
.regle
    cmp.w #3,d4
    bne.s .difficulte
    moveq #7,d0
    add.w Difficulte,d0
    bra.s .valeur
.recit
    tst.w d4
    bne.s .options
    tst.w Trainer
    beq.s .valeur
    lea NomTrainer(pc),a2
    bra.s .valeur
.options
    cmp.w #1,d4
    bne.s .difficulte
    move.w NiveauDepart,d0
    tst.w ModeMenu
    beq.s .niveau
    moveq #6,d0
    bra.s .valeur
.niveau
    bsr IndexNiveau
    bra.s .valeur
.difficulte
    moveq #7,d0
    add.w Difficulte,d0
    cmp.w #2,d4
    beq.s .valeur
    moveq #10,d0
    add.w ModeMenu,d0
    cmp.w #3,d4
    beq.s .valeur
    moveq #14,d0
    add.w Serment,d0
    cmp.w #4,d4
    beq.s .valeur
    moveq #13,d0
    add.w d4,d0
.valeur
    mulu #14,d0
    adda.w d0,a2
    lea 64(a4),a0
    moveq #13,d7
    jsr TexteVoyage
    move.l (sp)+,a2
    cmp.w LigneMenu,d4
    bne.s .suivante
    ; Soulignement en relief et deux pointes de lance symétriques.
    lea -8(a4),a0
    lea Curseurs(pc),a1
    moveq #11,d7
.fleche
    move.w (a1)+,d1
    move.w (a1)+,d2
    move.w d1,(a0)
    move.w d1,4(a0)
    move.w d1,6(a0)
    move.w d2,120(a0)
    move.w d2,124(a0)
    move.w d2,126(a0)
    lea 8(a0),a3
    moveq #13,d6
.fond
    move.w 2(a3),d0
    not.w d0
    move.w d0,(a3)
    lea 8(a3),a3
    dbra d6,.fond
    lea 160(a0),a0
    dbra d7,.fleche
.suivante
    lea 13*160(a4),a4
    addq.w #1,d4
    cmp.w #LigneQuitter+1,d4
    blo .ligne
    lea AidesMenu(pc),a2
    move.w LigneMenu,d0
    tst.b PageArene
    beq.s .ordinaire
    cmp.w #5,d0
    beq.s .texte
    cmp.w #3,d0
    bhi.s .suite
    beq.s .reglage
    lea AideArene(pc),a2
    bra.s .texte
.reglage
    moveq #2,d0
    bra.s .aide
.ordinaire
    tst.w d0
    bne.s .actions
    bra.s .texte
.actions
    cmp.w #1,d0
    bne.s .suite
    tst.w Trainer
    bne.s .suite
    cmp.w #1,NiveauMax
    bne.s .suite
    moveq #LigneQuitter+1,d0
.suite
    cmp.w #LigneQuitter,d0
    bne.s .aide
    tst.w Trainer
    beq.s .aide
    lea QuitteTrainer(pc),a2
    bra.s .texte
.aide
    mulu #36,d0
    adda.w d0,a2
    cmp.w #1,LigneMenu
    bne.s .texte
    tst.w ModeMenu
    bne.s .texte
    jsr AideRang
.texte
    move.l Dos,a0
    lea 183*160+8(a0),a0
    moveq #35,d7
    jmp TexteVoyage

FicheBilan
    lea Arcade,a1
    move.l Dos,a0
    lea 80*160+24(a0),a0
    move.l ScoreComplet,d0
    jsr AffichePoints
    lea Arcade+576,a1
    move.l Dos,a0
    lea 80*160+88(a0),a0
    move.l RecordComplet,d0
    jsr AffichePoints
    move.w Secteur,d0
    tst.w Port
    beq.s .lieu
    moveq #5,d0
    add.w Quartier,d0
    bsr IndexNiveau
.lieu
    lea ValeursMenu(pc),a2
    mulu #14,d0
    adda.w d0,a2
    move.l Dos,a0
    lea 107*160+40(a0),a0
    moveq #13,d7
    jsr TexteVoyage
    lea .vague(pc),a2
    move.w Vague,d0
    add.b #'0',d0
    move.b d0,5(a2)
    tst.w Couronne
    beq.s .etape
    lea .roi(pc),a2
.etape
    move.l Dos,a0
    lea 107*160+88(a0),a0
    moveq #7,d7
    jsr TexteVoyage
    lea MessageFin(pc),a2
    cmp.w #3,Panneau
    beq.s .affiche
    lea MessageVie(pc),a2
    move.w Reprises,d0
    add.b #'0',d0
    move.b d0,17(a2)
.affiche
    move.l Dos,a0
    lea 137*160+32(a0),a0
    moveq #23,d7
    jsr TexteVoyage
    move.l Dos,a0
    lea 183*160+32(a0),a0
    moveq #23,d7
    jmp TexteVoyage
.vague dc.b 'WAVE 1  '
.roi dc.b 'THE KING'

; Masque sur 192 pixels. L'ombre inclinée précède le dessin du cuivre.
Fronton
    ; Aplat de nuit sur le panorama pour que la lumière ne se perde
    ; pas dans le moulin ou les fenêtres. L'image reste en filigrane.
    move.l Dos,a0
    lea 14*160+32(a0),a0
    moveq #30,d7
.verre
    moveq #11,d6
.sombre
    move.w (a0),d0
    or.w 2(a0),d0
    and.w 4(a0),d0
    move.w d0,(a0)
    move.w 6(a0),2(a0)
    clr.l 4(a0)
    addq.l #8,a0
    dbra d6,.sombre
    lea 64(a0),a0
    dbra d7,.verre
    move.w Panneau,d0
    subq.w #1,d0
    mulu #504,d0
    lea TitresMenu,a1
    adda.w d0,a1
    lea Biseau(pc),a2
    move.l Dos,a0
    lea 18*160+32(a0),a0
    moveq #20,d7
.ligne
    moveq #11,d6
    moveq #0,d4
    move.b (a2)+,d4
.mot
    move.w (a1)+,d0
    move.w d0,d1
    lsr.w #2,d1
    or.w d0,d1
    not.w d1
    move.w d1,d2
    swap d2
    move.w d1,d2
    and.l d2,320(a0)
    and.l d2,324(a0)
    move.w d0,d1
    not.w d1
    move.w d4,d2
    moveq #3,d5
.couleur
    and.w d1,(a0)
    lsr.w #1,d2
    bcc.s .suite
    or.w d0,(a0)
.suite
    addq.l #2,a0
    dbra d5,.couleur
    dbra d6,.mot
    lea 64(a0),a0
    dbra d7,.ligne
    rts
Biseau dc.b 6,6,14,14,14,14,13,13,12,11,15,14,14,13,13,13,12,12,13,14,11,0
Curseurs dc.w 0,0,$600,$60,$700,$e0,$780,$1e0,$7fc0,$3fe,$7fe0,$7fe
    dc.w $7fc0,$3fe,$780,$1e0,$700,$e0,$600,$60,0,0,0,0
NomsMenu
    dc.b 'START GAME    '
    dc.b 'LEVEL         '
    dc.b 'DIFFICULTY    '
    dc.b 'MODE          '
    dc.b 'RUNE          '
    dc.b 'ARENA         '
    dc.b 'TITLE SCREEN  '
    dc.b 'QUIT          '
; Garder contigus les libellés existants des difficultés et des défis.
IndexNiveau
    cmp.w #5,d0
    bls.s .fin
    add.w #(EscalesMenu-ValeursMenu)/14-6,d0
.fin
    rts
NomTrainer dc.b 'TRAINER       '
ValeursMenu
    dc.b 'GOBLIN RAID   '
    dc.b '1  FIELDS     '
    dc.b '2  FOREST     '
    dc.b '3  BRIDGES    '
    dc.b '4  CITY       '
    dc.b '5  HARBOR     '
    dc.b 'CHALLENGE     '
    dc.b 'NORMAL        '
    dc.b 'HARD          '
    dc.b 'EASY          '
    dc.b 'STORY         '
    dc.b 'SIEGE         '
    dc.b 'KING DUEL     '
    dc.b 'SURVIVAL      '
    dc.b 'IRON          '
    dc.b 'EMBER         '
    dc.b 'STORM         '
    dc.b 'STONE         '
    dc.b 'CHOOSE FOES   '
    dc.b 'ESC           '
    dc.b 'DESKTOP       '
EscalesMenu
    dc.b '6  MARKET     '
    dc.b '7  SHIPYARD   '
    dc.b '8  FOUNDRY    '
    dc.b '9  GROTTO     '
    dc.b '10 LOCK       '
    dc.b '11 BEACON     '
QuitteTrainer dc.b '     FIRE / QUIT WITHOUT SAVING     '
AidesMenu
    dc.b '  UP DOWN / SELECT    FIRE / PLAY   '
    dc.b '   LEFT RIGHT / LEVEL   FIRE / PLAY '
    dc.b '    LEFT RIGHT / SET DIFFICULTY     '
    dc.b '   LEFT RIGHT / CHOOSE GAME MODE    '
    dc.b '   LEFT RIGHT / CHOOSE YOUR RUNE    '
    dc.b '   FIRE / PICK TWO FOES AND FIGHT   '
    dc.b '    FIRE OR ESC / BACK TO TITLE     '
    dc.b '   FIRE / SAVE AND QUIT TO TOS      '
    dc.b '  WIN FIVE WAVES TO OPEN THE FOREST '
MessageFin
    dc.b '    THE RAID IS OVER    '
    dc.b '  BACK TO THE MAIN MENU '
MessageVie
    dc.b '  RESERVES LEFT  0      '
    dc.b '   FIRE / TRY AGAIN     '
