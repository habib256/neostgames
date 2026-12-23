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
    bsr Lointain
    lea 38*160(a1),a1
.ciel
    move.l Dos,a0
    moveq #59,d7
    suba.l a6,a6
    bsr CopieRoute
    lea Portraits,a1
    move.l Dos,a0
    bsr Portrait
    lea Portraits+3840,a1
    cmp.w #3,Panneau
    bne.s .droite
    lea Portraits+1920,a1
.droite
    move.l Dos,a0
    lea 128(a0),a0
    bsr Portrait
    move.l Dos,a0
    lea 60*160(a0),a0
    bsr BordRecit
    move.l Dos,a0
    lea 174*160(a0),a0
    bsr BordRecit
    bsr Fronton
    cmp.w #1,Panneau
    bne FicheBilan
    ; Trois pages : accueil et réglages de quatre lignes, arène de cinq.
    bsr PageCourante
    lea NomsMenu(pc),a2
    tst.w d5
    beq.s .noms
    lea 4*14(a2),a2
    cmp.w #2,d5
    beq.s .noms
    lea 4*14(a2),a2
.noms
    move.l Dos,a4
    lea 74*160+24(a4),a4
    moveq #0,d4
.ligne
    ; Chaque ligne est composée puis centrée dans la barre : libellé,
    ; deux espaces, valeur entre flèches si elle se règle.
    lea TamponMenu(pc),a3
    move.l a2,a1
    bsr CopieChamp
    lea 14(a2),a2
    move.l a2,-(sp)
    bsr ValeurMenu
    move.l a2,a1
    move.w d5,d0
    or.w d4,d0
    bne.s .meme
    ; À l'accueil, le niveau occupe sa propre ligne, sous PLAY.
    move.l a1,-(sp)
    bsr MontreLigne
    move.l (sp)+,a1
    lea 12*160(a4),a4
    lea TamponMenu(pc),a3
    bsr AjouteValeur
    bsr MontreLigne
    lea -12*160(a4),a4
    bra.s .ecrite
.meme
    cmp.b #' ',(a1)
    beq.s .seule
    move.b #' ',(a3)+
    move.b #' ',(a3)+
    bsr AjouteValeur
.seule
    bsr MontreLigne
.ecrite
    move.l (sp)+,a2
    cmp.w LigneMenu,d4
    bne.s .suivante
    ; Barre pleine sous la ligne active : fond ambre (encre 12) et
    ; lettres sombres (encre 0), dans les tons des deux filets.
    lea -160(a4),a3
    moveq #13,d7
.barre
    moveq #13,d6
    move.l a3,a0
.fond
    move.w 2(a0),d0
    not.w d0
    clr.l (a0)+
    move.w d0,(a0)+
    move.w d0,(a0)+
    dbra d6,.fond
    lea 160(a3),a3
    dbra d7,.barre
.suivante
    ; Cinq lignes se serrent un peu plus que quatre.
    lea 24*160(a4),a4
    cmp.w #1,d5
    bne.s .pas
    lea -5*160(a4),a4
.pas
    addq.w #1,d4
    cmp.b DerniereLigne,d4
    bls .ligne
    ; Une seule aide. Sur PLAY en récit, le rang du niveau la remplace.
    ; Sur ARENA, dire que c'est l'endroit où essayer les coups.
    lea AideMenu(pc),a2
    tst.w d5
    bne.s .texte
    move.w LigneMenu,d0
    cmp.w #1,d0
    bne.s .rang
    lea AideArene(pc),a2
.rang
    or.w ModeMenu,d0
    bne.s .texte
    jsr AideRang
.texte
    move.l Dos,a0
    lea 183*160+8(a0),a0
    moveq #35,d7
    bra TexteVoyage

; A1 = champ de 14 lettres, copié sans ses espaces de fin vers (A3)+.
; Détruit D0/A0.
CopieChamp
    lea 14(a1),a0
    moveq #13,d0
.fin
    cmp.b #' ',-(a0)
    dbne d0,.fin
    bmi.s .vide
.lettre
    move.b (a1)+,(a3)+
    dbra d0,.lettre
.vide
    rts
; A1 = valeur. Flèches de part et d'autre si la ligne D4 de la page D5
; se règle. Détruit D0-D2/A0.
AjouteValeur
    lea ReglagesMenu(pc),a0
    move.b (a0,d5.w),d0
    btst d4,d0
    sne d2
    beq.s .valeur
    move.b #'<',(a3)+
    move.b #' ',(a3)+
.valeur
    bsr.s CopieChamp
    tst.b d2
    beq.s .fin
    move.b #' ',(a3)+
    move.b #'>',(a3)+
.fin
    rts
; Écrit le tampon, centré sur les 28 colonnes de la barre qui commence
; en A4. Longueur et colonne paires, comme le veut TexteVoyage.
MontreLigne
    lea TamponMenu(pc),a2
    move.l a3,d7
    sub.l a2,d7
    beq.s .fin
    btst #0,d7
    beq.s .paire
    move.b #' ',(a3)+
    addq.w #1,d7
.paire
    moveq #28,d0
    sub.w d7,d0
    lsr.w #1,d0
    and.w #-2,d0
    lsl.w #2,d0
    lea (a4,d0.w),a0
    subq.w #1,d7
    bra TexteVoyage
.fin
    rts
TamponMenu dcb.b 30,0

; D5 = page affichée : 0 accueil, 1 arène, 2 réglages. Préserve D0.
PageCourante
    moveq #1,d5
    move.b #4,DerniereLigne
    tst.b PageArene
    bne.s .fin
    move.b #3,DerniereLigne
    moveq #2,d5
    tst.b PageOptions
    bne.s .fin
    moveq #0,d5
.fin
    rts

; D5 = page, D4 = ligne. Sortie A2 = valeur de 14 lettres.
; Détruit D0-D1/A0.
ValeurMenu
    lea ValeursMenu(pc),a2
    moveq #0,d0
    cmp.b DerniereLigne,d4
    bne.s .reglable
    tst.w d5
    bne.s .valeur
    ; QUIT rend l'écran titre ou, au choix, le bureau.
    moveq #17,d0
    move.b SortieChoix(pc),d1
    beq.s .valeur
    moveq #18,d0
    bra.s .valeur
.reglable
    cmp.w #1,d5
    beq ValeurArene
    bhi.s .options
    tst.w d4
    bne.s .valeur
    ; PLAY montre le niveau du récit, ou le défi choisi dans les réglages.
    move.w NiveauDepart,d0
    bsr IndexNiveau
    tst.w ModeMenu
    beq.s .valeur
.mode
    moveq #9,d0
    add.w ModeMenu,d0
    bra.s .valeur
.options
    tst.w d4
    beq.s .mode
    moveq #6,d0
    add.w Difficulte,d0
    cmp.w #1,d4
    beq.s .valeur
    moveq #13,d0
    add.w Serment,d0
.valeur
    mulu #14,d0
    adda.w d0,a2
    rts


FicheBilan
    ifd CONTINENT
    cmp.w #Arene,Epreuve
    bne.s .recit
    bra FicheArene
.recit
    endc
    lea Arcade,a1
    move.l Dos,a0
    lea 80*160+24(a0),a0
    move.l ScoreComplet,d0
    bsr AffichePoints
    lea Arcade+576,a1
    move.l Dos,a0
    lea 80*160+88(a0),a0
    move.l RecordComplet,d0
    bsr AffichePoints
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
    bsr TexteVoyage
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
    bsr TexteVoyage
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
    bsr TexteVoyage
    move.l Dos,a0
    lea 183*160+32(a0),a0
    moveq #23,d7
    bra TexteVoyage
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
    ; Une victoire d'arène invite à recommencer plutôt qu'à finir.
    cmp.w #Arene,Epreuve
    bne.s .titre
    cmp.b #2,MancheArene+1
    bne.s .titre
    cmp.w #2,d0
    bne.s .titre
    moveq #1,d0
.titre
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
NomsMenu
    dc.b 'PLAY          '
    dc.b 'ARENA         '
    dc.b 'OPTIONS       '
    dc.b 'QUIT          '
    dc.b 'MODE          '
    dc.b 'DIFFICULTY    '
    dc.b 'RUNE          '
    dc.b 'BACK          '
    dc.b 'PLACE         '
    dc.b 'FIRST FOE     '
    dc.b 'SECOND FOE    '
    dc.b 'FOE LIFE      '
    dc.b 'BACK          '
; Un bit par ligne réglable, une page par octet.
ReglagesMenu dc.b %1001,%1111,%0111
    even
; Garder contigus les libellés existants des difficultés et des défis.
IndexNiveau
    cmp.w #5,d0
    bls.s .fin
    add.w #(EscalesMenu-ValeursMenu)/14-6,d0
.fin
    rts
ValeursMenu
    dc.b '              '
    dc.b '1  FIELDS     '
    dc.b '2  FOREST     '
    dc.b '3  BRIDGES    '
    dc.b '4  CITY       '
    dc.b '5  HARBOR     '
    dc.b 'EASY          '
    dc.b 'NORMAL        '
    dc.b 'HARD          '
    dc.b 'STORY         '
    dc.b 'SIEGE         '
    dc.b 'KING DUEL     '
    dc.b 'SURVIVAL      '
    dc.b 'IRON          '
    dc.b 'EMBER         '
    dc.b 'STORM         '
    dc.b 'STONE         '
    dc.b 'TITLE         '
    dc.b 'DESKTOP       '
EscalesMenu
    dc.b '6  MARKET     '
    dc.b '7  SHIPYARD   '
    dc.b '8  FOUNDRY    '
    dc.b '9  GROTTO     '
    dc.b '10 LOCK       '
    dc.b '11 BEACON     '
AideMenu
    dc.b ' UP DOWN / LEFT RIGHT / FIRE TO GO  '
AideArene
    dc.b '           TRY YOUR MOVES           '
MessageFin
    dc.b '    THE RAID IS OVER    '
    dc.b '  BACK TO THE MAIN MENU '
MessageVie
    dc.b '  RESERVES LEFT  0      '
    dc.b '   FIRE / TRY AGAIN     '
