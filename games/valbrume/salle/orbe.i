; X est transmis par NeoST comme Espace. Le port ST classique
; permet aussi Bas, diagonale avant basse, avant puis Feu.
Quart
    tst.w QuartTemps
    beq.s .expire
    subq.w #1,QuartTemps
    bne.s .lit
.expire
    clr.w Etape
.lit
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    tst.b Haut
    bne.s .expireFin
    tst.b Bas
    beq.s .horizontal
    tst.w d0
    bne.s .diagonale
    move.w #1,Etape
    move.w #28,QuartTemps
    rts
.diagonale
    cmp.w Sens,d0
    bne.s .expireFin
    cmp.w #1,Etape
    bne.s .fin
    move.w #2,Etape
    rts
.horizontal
    tst.w d0
    beq.s .fin
    cmp.w Sens,d0
    bne.s .expireFin
    ; Accepter aussi les manches qui sautent la diagonale.
    tst.w Etape
    beq.s .fin
    cmp.w #3,Etape
    beq.s .fin
    move.w #3,Etape
    move.w #16,QuartTemps
    rts
.expireFin
    clr.w Etape
.fin
    rts

    ifnd RAID
Sort
    tst.w Orbe
    bne.s .fin
    move.w #1,d0
    tst.w Sens
    bpl.s .face
    neg.w d0
.face
    move.w d0,Sens
    move.w #1,Canal
    tst.b $39(a0)
    beq.s .debut
    move.w #2,Canal
.debut
    clr.w Etape
    clr.w Fenetre
    clr.b MemoSaut
    clr.w Puissance
    bra.s Concentre
.fin
    rts
Concentre
    cmp.w #2,Canal
    bne.s .port
    tst.b $39(a0)
    bra.s .teste
.port
    tst.b d5
.teste
    beq.s .libere
    cmp.w #50,Charge
    bhs.s .fin
    addq.w #1,Charge
    ifd RAID
    jsr ForgeCharge
    cmp.w #48,Charge
    bne .fin
    move.w #14,Bruit
    endc
.fin
    rts
.libere
    move.w Charge,Energie
    clr.w Charge
    clr.w Canal
    moveq #42,d1
    bsr Lance
    move.w Energie,d0
    lsr.w #1,d0
    cmp.w #7,d0
    bls.s .suite
    moveq #7,d0
.suite
    move.w d0,Temps
    rts

Incante
    clr.w Hauteur
    move.w #42,Etat
    move.w Charge,d0
    lsr.w #1,d0
    cmp.w #6,d0
    blo.s .pose
    addq.w #1,Vibration
    move.w Vibration,d0
    lsr.w #2,d0
    and.w #1,d0
    addq.w #6,d0
.pose
    add.w #512,d0
    move.w d0,Pose
    rts

Projette
    clr.w Hauteur
    move.w Temps,d0
    add.w #512,d0
    move.w d0,Pose
    addq.w #1,Temps
    cmp.w #11,Temps
    bne.s .suite
    move.w Sens,d0
    muls #22,d0
    add.w X,d0
    move.w d0,Orbe
    ifd RAID
    move.w #5,Bruit
    endc
    move.w Sens,Cap
    move.w Energie,d0
    lsr.w #4,d0
    addq.w #3,d0
    muls Sens,d0
    move.w d0,VitesseOrbe
.suite
    cmp.w #16,Temps
    blo.s .fin
    clr.w Action
.fin
    rts

    endc
    ifnd CONTINENT
Trajet
    tst.w Orbe
    beq .fin
    addq.w #1,Lueur
    tst.w Explosion
    beq.s .avance
    subq.w #1,Explosion
    bne .fin
    bra .eteint
.avance
    move.w VitesseOrbe,d0
    add.w d0,Orbe
    ifd RAID
    bra .bord
    endc
    tst.b Solo
    bne.s .bord
    move.w GX,d0
    sub.w Orbe,d0
    muls Cap,d0
    cmp.w #22,d0
    bgt.s .bord
    cmp.w #-10,d0
    blt.s .bord
    move.w Energie,d0
    lsr.w #3,d0
    addq.w #2,d0
    move.w d0,Poussee
    lsr.w #1,d0
    move.w d0,Gel
    move.w #8,Explosion
    st Recule
    move.w #10,Repos
.bord
    cmp.w #16,Orbe
    blt.s .eteint
    cmp.w #303,Orbe
    ble.s .fin
.eteint
    clr.w Orbe
    clr.w Explosion
.fin
    rts

; Chaque page a sa propre empreinte, restaurée avant les personnages.
    ifnd ROUTE
EffaceOrbe
    lea TracesOrbe,a2
    adda.w Page,a2
    move.w (a2),d0
    beq.s .fin
    clr.w (a2)
    lea Fond,a1
    move.l Dos,a0
    adda.w d0,a1
    adda.w d0,a0
    moveq #15,d7
.ligne
    movem.l (a1),d0-d5
    movem.l d0-d5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts
    endc
DessineOrbe
    move.w Orbe,d6
    beq .fin
    sub.w #16,d6
    move.w d6,d0
    and.w #15,d6
    lsr.w #4,d0
    lsl.w #3,d0
    add.w #(SolNain+14)*160,d0
    lea TracesOrbe,a2
    adda.w Page,a2
    move.w d0,(a2)
    ifd RAID
    Marque 5,1
    endc
    move.l Dos,a0
    adda.w d0,a0
    move.w Lueur,d0
    and.w #1,d0
    cmp.w #25,Energie
    blo.s .choc
    addq.w #2,d0
.choc
    tst.w Explosion
    beq.s .sens
    moveq #16,d0
    sub.w Explosion,d0
    lsr.w #1,d0
.sens
    tst.w Cap
    bpl.s .image
    addq.w #8,d0
.image
    ifd RAID
    lsl.w #5,d0
    lea Orbes,a3
    lea 512(a3),a4
    adda.w d0,a3
    moveq #15,d7
.ligne
    move.w (a3)+,d0
    lea (a4,d0.w),a1
    Groupe 0,4
    Groupe 2,4
    Groupe 4,4
    else
    mulu #960,d0
    lea Orbes,a1
    adda.w d0,a1
    moveq #15,d7
.ligne
    Groupe 0,12
    Groupe 2,12
    Groupe 4,12
    lea 60(a1),a1
    endc
    lea 136(a0),a0
    dbra d7,.ligne
.fin
    rts
    endc
