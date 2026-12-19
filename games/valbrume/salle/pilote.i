; Réception sur interruption : un mouvement du manche arrive en deux
; octets. Conserver l'en-tête entre deux passages dans le gestionnaire.
Reception
    movem.l d0/a0,-(sp)
    lea Touches,a0
.lit
    btst #0,$fffffc00.w
    beq.s .fin
    moveq #0,d0
    move.b $fffffc02.w,d0
    tst.b Paquet
    beq.s .entete
    ifd RAID
    cmp.b #$fd,Paquet
    bne.s .evenement
    ; Réponse à $16, écarter le port zéro puis lire le port un.
    move.b #$ff,Paquet
    bra.s .lit
.evenement
    endc
    cmp.b #$ff,Paquet
    bne.s .ignore
    ifd RAID
    ; Conserver le front de feu même si le relâchement arrive
    ; avant le prochain tour de logique.
    tst.b d0
    bpl.s .manche
    tst.b Manche
    bmi.s .manche
    move.b d0,FrontFeu
.manche
    endc
    move.b d0,Manche
.ignore
    clr.b Paquet
    bra.s .lit
.entete
    ifd RAID
    cmp.b #$fd,d0
    else
    cmp.b #$fe,d0
    endc
    blo.s .touche
    move.b d0,Paquet
    bra.s .lit
.touche
    tst.b d0
    bmi.s .relache
    st (a0,d0.w)
    bra.s .lit
.relache
    and.w #127,d0
    clr.b (a0,d0.w)
    bra.s .lit
.fin
    bclr #6,$fffffa11.w
    movem.l (sp)+,d0/a0
    rte

Commandes
    lea Touches,a0
    ifd RAID
    move.w sr,-(sp)
    ori.w #$0700,sr
    move.b FrontFeu,d6
    clr.b FrontFeu
    tst.b d6
    bne.s .lu
    move.b Manche,d6
.lu
    move.w (sp)+,sr
    else
    move.b Manche,d6
    endc
    btst #0,d6
    sne Haut
    btst #1,d6
    sne Bas
    btst #2,d6
    sne Gauche
    btst #3,d6
    sne Droite
    move.b $48(a0),d0
    or.b d0,Haut
    move.b $50(a0),d0
    or.b d0,Bas
    move.b $4b(a0),d0
    or.b d0,Gauche
    move.b $4d(a0),d0
    or.b d0,Droite
    ifd RAID
    move.b Gauche,d0
    sub.b Droite,d0
    else
    move.b d6,d0
    and.b #12,d0
    endc
    beq.s .repos
    cmp.b Direction,d0
    beq.s .suite
.repos
    clr.w Elan
.suite
    move.b d0,Direction
    cmp.w #18,Elan
    bhs.s .vite
    ifd ROUTE
    addq.w #2,Elan
    else
    addq.w #1,Elan
    endc
.vite
    bsr Esquive
    bsr DemandeSaut
    bra Armer
Menu
    ifd ROUTE
    tst.b Bas
    beq.s .ignore
    moveq #18,d1
    clr.w Puissance
    bra Lance
.ignore
    rts
    else
    tst.b d5
    bne.s .feu
    tst.b $1c(a0)
    beq.s .relache
.feu
    cmp.w #15,Duree
    bhs.s .menu
    addq.w #1,Duree
    clr.w Choix
    move.b Gauche,d0
    sub.b Droite,d0
    move.b d0,Precedent
    bra .fin
.menu
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    cmp.b Precedent,d0
    beq.s .fin
    move.b d0,Precedent
    add.w d0,Choix
    bpl.s .positif
    move.w #23,Choix
.positif
    cmp.w #24,Choix
    blo.s .fin
    clr.w Choix
    bra.s .fin
.relache
    tst.w Duree
    beq.s .fin
    move.w Duree,d0
    clr.w Duree
    cmp.w #15,d0
    bhs.s .selection
    moveq #18,d1
    clr.w Puissance
    bra Lance
.selection
    lea Gestes(pc),a1
    move.w Choix,d0
    moveq #0,d1
    move.b (a1,d0.w),d1
    tst.w d1
    beq.s .fin
    clr.w Puissance
    bra Lance
.fin
    rts
Gestes dc.b 4,6,7,8,9,10,11,12,13,20,31,26,29,32,33,34,35,36,37,38,39,40,41,0
    endc
