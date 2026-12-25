; Les deux programmes gardent la page en cours pendant la pause.
; En mer et dans la tour, sept lignes de sauvegarde (1 120 octets).
; Dans les salles, reprendre la fenêtre des défis. Aucun dessin en VBL.
; Appelé en début d'image, détruit D0-D7/A0-A5. Renvoie D0 = 1 pour R.
PauseJeu
    jsr YmMuet
    lea LegendePause(pc),a0
    move.w #4,d0
    ifnd MONTEE
    cmp.w #4,Etat
    bne.s .mer
    moveq #1,d0
    cmp.w #5,Etape
    blo.s .salle
    addq.w #1,d0
    cmp.w #10,Etape
    blo.s .salle
    addq.w #1,d0
    cmp.w #15,Etape
    blo.s .salle
    addq.w #1,d0
.salle
    subq.w #1,d0
    bra.s .code
.mer
    lea PauseMerTexte(pc),a0
    moveq #0,d0
.code
    endc
    lsl.w #2,d0
    lea Codes(pc),a1
    move.l (a1,d0.w),CodePause
    ifnd MONTEE
    cmp.w #4,Etat
    bne.s .simple
    bsr PauseSalle
    bra.s .clavier
.simple
    endc
    bsr TracePause
    st Suspendu
.clavier
    moveq #0,d6
.libere
    stop #$2300
    tst.b Touches+$19
    bne.s .libere
.attend
    stop #$2300
    tst.b Touches+1
    bne.s .rend
    tst.b Touches+$13
    beq.s .p
    moveq #1,d6
    bra.s .rend
.p
    tst.b Touches+$19
    beq.s .attend
.rend
    stop #$2300
    tst.b Touches+$19
    bne.s .rend
    tst.b Touches+$13
    bne.s .rend
    ifnd MONTEE
    cmp.w #4,Etat
    bne.s .ligne
    bsr FermeFenetre
    bra.s .choix
.ligne
    endc
    clr.w Suspendu
    bsr RetirePause
.choix
    move.w d6,d0
    rts

; A0 = texte ASCII majuscule, au plus 40 caractères.
TracePause
    move.l Face,a1
    lea 96*160(a1),a1
    lea Dessous,a2
TraceLigne
    move.l a1,a4
    move.w #279,d0
.garde
    move.l (a1),(a2)+
    clr.l (a1)+
    dbra d0,.garde
.lettre
    moveq #0,d0
    move.b (a0)+,d0
    beq.s .fin
    cmp.b #' ',d0
    beq.s .suite
    ifd MONTEE
    sub.w #32,d0
    lsl.w #3,d0
    lea Lettres,a1
    else
    lea Petites,a1
    cmp.b #'*',d0
    bne.s .lettreAZ
    lea EtoileTexte(pc),a1
    moveq #0,d0
    bra.s .debut
.lettreAZ
    cmp.b #'A',d0
    blo.s .nombre
    sub.w #'A',d0
    lsl.w #3,d0
    bra.s .debut
.nombre
    lea Chiffres,a1
    sub.w #'0',d0
    mulu #7,d0
.debut
    endc
    adda.w d0,a1
    move.l a4,a3
    moveq #6,d1
.ligne
    move.b (a1)+,d0
    move.b d0,2(a3)
    move.b d0,4(a3)
    lea 160(a3),a3
    dbra d1,.ligne
.suite
    addq.l #1,a4
    move.l a4,d0
    btst #0,d0
    bne.s .lettre
    addq.l #6,a4
    bra.s .lettre
.fin
    rts
RetirePause
    move.l Face,a1
    lea 96*160(a1),a1
    lea Dessous,a2
    bsr.s RendLigne
    bra.s VideTouches
RendLigne
    move.w #279,d0
.rend
    move.l (a2)+,(a1)+
    dbra d0,.rend
    rts
VideTouches
    clr.b Appui
    ifnd MONTEE
    clr.b DemiManche
    endc
    clr.w Trames
    rts

    ifnd MONTEE
; Au menu ou pendant la démonstration. Ne pas réinjecter un chiffre
; de code dans les raccourcis 2, 3 ou 4 au retour.
EntreCode
    jsr YmMuet
    move.l #'    ',ChiffresCode
    moveq #0,d6
.libere
    lea InviteCode(pc),a0
    bsr TracePause
.scrute
    stop #$2300
    tst.b Touches+1
    bne.s .sort
    lea Touches+2,a1
    moveq #0,d7
.cherche
    tst.b (a1)+
    bne.s .chiffre
    addq.w #1,d7
    cmp.w #10,d7
    blo.s .cherche
    bra.s .scrute
.chiffre
    stop #$2300
    tst.b -1(a1)
    bne.s .chiffre
    bsr RetirePause
    lea Numeros(pc),a0
    lea ChiffresCode(pc),a1
    move.b (a0,d7.w),(a1,d6.w)
    addq.w #1,d6
    cmp.w #4,d6
    blo.s .libere
    lea Codes(pc),a0
    moveq #0,d0
.valide
    move.l (a0)+,d1
    cmp.l ChiffresCode,d1
    beq.s .ouvre
    addq.w #2,d0
    cmp.w #10,d0
    blo.s .valide
    lea Inconnu(pc),a0
    bsr TracePause
    clr.w Trames
.erreur
    stop #$2300
    cmp.w #50,Trames
    blo.s .erreur
.sort
    bra RetirePause
.ouvre
    bsr RangNeuf
    lea Destinations(pc),a0
    move.w (a0,d0.w),Suite
    bne.s .autre
    st DepartCrique
.autre
    move.w 10(a0,d0.w),Maximum
    rts
Destinations dc.w 0,5,10,15,21,8000,6750,5500,4250,3000
Numeros dc.b "1234567890"
InviteCode dc.b "       ENTER CODE   "
ChiffresCode dc.b "    ","    ESC BACK",0
Inconnu dc.b "           UNKNOWN CODE",0
PauseMerTexte dc.b "     PAUSE   P RESUME   ESC MENU",0
    even
    endc
EtoileTexte dc.b 16,16,254,124,56,108,68,0
Codes dc.b "1357","2648","3719","4826","5963"
LegendePause dc.b "  PAUSE  P PLAY  R RETRY  ESC MENU  "
CodePause dc.b "    ",0
    even
    section bss
Suspendu ds.w 1
Dessous ds.b 1120
    section text
