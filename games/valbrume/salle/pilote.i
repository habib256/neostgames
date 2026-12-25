Reception
    ifd RAID
    ifd CONTINENT
    NgReceptionIkbd Touches,Paquet,Manche,FrontFeu,ClavierRaid,MancheZero

    ; Conserver les appuis indépendants même si le joueur mélange les
    ; deux dispositions. Le joystick et la boucle de jeu ne paient rien.
FusionTouche macro
    move.b TouchesPhysiques-Touches+\1(a0),d0
    or.b \2(a0),d0
    move.b d0,\1(a0)
    endm
; Lire les appuis dans leur ordre IKBD, même entre deux images.
; Dans TR..., le A français ($10) ne doit pas valider le titre.
CodeTitre dc.b $14,$13,$1e,$17,$31,$12,$13
    even
ClavierRaid
    tst.b d0
    bmi .normal
    cmp.w #4,Bilan
    beq .beffroi
    cmp.w #3,Bilan
    bne .normal
    tst.w PlanDemo
    bne.s .normal
    tst.w Generique
    bne.s .normal
    cmp.b #$2a,d0
    beq.s .normal
    cmp.b #$36,d0
    beq.s .normal
    cmp.b #$3a,d0
    beq.s .normal
    move.l d1,-(sp)
    move.w LettreTitre,d1
    cmp.w #2,d1
    bne.s .compare
    cmp.b #$10,d0
    bne.s .compare
    addq.w #1,LettreTitre
    move.l (sp)+,d1
    rts
.compare
    cmp.b CodeTitre(pc,d1.w),d0
    bne.s .erreur
    addq.w #1,LettreTitre
    cmp.w #7,LettreTitre
    bne.s .suite
    clr.w LettreTitre
    move.w #1,Trainer
    move.b #$80,FrontFeu
    bra.s .suite
.erreur
    clr.w LettreTitre
    cmp.b #$14,d0
    bne.s .suite
    addq.w #1,LettreTitre
.suite
    move.l (sp)+,d1
.normal
    bclr #7,d0
    seq (a0,d0.w)
    lea TouchesPhysiques-Touches(a0),a0
    seq (a0,d0.w)
    lea Touches-TouchesPhysiques(a0),a0
    FusionTouche $48,$17   ; haut, I
    FusionTouche $4b,$24   ; gauche, J
    FusionTouche $50,$25   ; bas, K
    FusionTouche $4d,$26   ; droite, L
    FusionTouche $1d,$10   ; Ctrl, A en AZERTY ou Q en QWERTY/QWERTZ
    FusionTouche $32,$11   ; orage, Z ou W
    or.b $39(a0),d0        ; Espace
    move.b d0,$32(a0)
    FusionTouche $2a,$36   ; les deux Maj protègent
    rts
.beffroi
    ; Au beffroi, mémoriser le front physique avant la fusion AZERTY.
    cmp.w #4,CleRade
    bne .normal
    cmp.b #$1d,d0
    beq.s .cloche
    cmp.b #$10,d0
    beq.s .cloche
    cmp.b #$1c,d0
    beq.s .cloche
    cmp.b #$39,d0
    bne .normal
.cloche
    lea TouchesPhysiques-Touches(a0),a0
    tst.b (a0,d0.w)
    lea Touches-TouchesPhysiques(a0),a0
    bne .normal
    st ToucheCloche
    bra .normal
    else
    NgReceptionIkbd Touches,Paquet,Manche,FrontFeu
    endc
    else
    NgReceptionIkbd Touches,Paquet,Manche
    endc

Commandes
    lea Touches,a0
    ifd RAID
    ifd CONTINENT
    cmp.w #DeuxJoueurs,EnArene
    bne.s .seul
    jsr ManettesDuo
    bra .directions
.seul
    ; Après la parade, l'IKBD peut avoir reçu le relâchement et le
    ; nouvel appui entre deux lectures. Livrer d'abord la direction
    ; du bond, puis laisser NgLisManche consommer Feu au top suivant.
    tst.w DureeBond
    beq.s .manche
    cmp.w #6,Action
    bne.s .manche
    tst.b $1d(a0)
    bne.s .manche
    move.b FrontFeu,d6
    and.b #12,d6
    beq.s .manche
    moveq #8,d0
    tst.w SensBond
    bpl.s .cote
    moveq #4,d0
.cote
    cmp.b d0,d6
    beq.s .lu
.manche
    endc
    NgLisManche Manche,FrontFeu
.lu
    ifd CONTINENT
    tst.w Exhibition
    beq.s .reel
    move.w GesteDemo,d6
.reel
    endc
    else
    NgLisManche Manche
    endc
.directions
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
