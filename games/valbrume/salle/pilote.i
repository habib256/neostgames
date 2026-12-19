Reception
    ifd RAID
    NgReceptionIkbd Touches,Paquet,Manche,FrontFeu
    else
    NgReceptionIkbd Touches,Paquet,Manche
    endc

Commandes
    lea Touches,a0
    ifd RAID
    NgLisManche Manche,FrontFeu
    else
    NgLisManche Manche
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
