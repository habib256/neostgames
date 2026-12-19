; Extraire les groupes non vides et conserver leur décalage. Lors de
; la deuxième exposition d'une pose, il ne reste que le masquage.
DecaleNain macro
    move.l \1(a1),d0
    lsr.l d6,d0
    tst.w d0
    beq.s .vide\@
    move.w d5,(a2)+
    not.w d0
    move.w d0,(a2)+
    move.w d0,(a2)+
plan set 0
    rept 4
    move.l 12+plan*12+\1(a1),d1
    lsr.l d6,d1
    move.w d1,(a2)+
plan set plan+1
    endr
.vide\@
    addq.w #8,d5
    endm

NainRapide
    move.w Pose,d0
    lsl.w #5,d0
    or.w d6,d0
    tst.w Sens
    bpl.s .cle
    ori.w #16,d0
.cle
    cmp.w DerniereCle,d0
    beq .pret
    move.w d0,DerniereCle
    bsr Prepare
    lea CachePose,a2
    moveq #0,d5
    moveq #47,d7
.ligne
    DecaleNain 0
    DecaleNain 2
    DecaleNain 4
    DecaleNain 6
    DecaleNain 8
    add.w #120,d5
    lea 60(a1),a1
    dbra d7,.ligne
    move.w #-1,(a2)
.pret
    move.l Dos,a3
    lea 32000(a3),a3
    lea CachePose,a1
.bloc
    move.w (a1)+,d1
    bmi.s .fin
    lea (a0,d1.w),a2
    cmpa.l a3,a2
    bhs.s .fin
    move.l (a1)+,d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    bra.s .bloc
.fin
    rts

; Une fois par top logique PAL. D0 modifié, ni Action ni les collisions
; ne sont touchées. La garde et les commandes reprennent la priorité
; dès la première trame. Un seul salut par période de repos.
ReposNain
    tst.b Solo
    beq .annule
    move.w Etat,d0
    or.w Action,d0
    or.w Charge,d0
    or.w Canal,d0
    or.w Hauteur,d0
    or.b Feu,d0
    or.b Gauche,d0
    or.b Droite,d0
    or.b Haut,d0
    or.b Bas,d0
    tst.w d0
    bne.s .annule
    cmp.w #16,Pose
    bhs.s .annule
    move.w Inactif,d0
    addq.w #1,Inactif
    cmp.w #200,d0
    blo.s .souffle
    sub.w #200,d0
    cmp.w #192,d0
    bhs.s .apres
    lsr.w #3,d0
    add.w #536,d0
    bra.s .pose
.apres
    ; Après le salut, boucler uniquement sur les huit poses du souffle.
    sub.w #192,d0
    cmp.w #127,d0
    bne.s .souffle
    move.w #392,Inactif
.souffle
    lsr.w #4,d0
    and.w #7,d0
    add.w #528,d0
.pose
    move.w d0,Pose
.fin
    rts
.annule
    clr.w Inactif
    rts

; L'action 6 verrouille l'orientation. D5 est le bouton lu par Armer.
; Le retour au neutre horizontal ne range pas la rondache.
LeveEcu
    clr.w Charge
    clr.w Puissance
    clr.w Elan
    clr.w Fenetre
    clr.b Contre
    move.w #6,Action
    move.w #6,Etat
    clr.w Temps
MaintienEcu
    clr.b MemoSaut
    clr.w Etape
    tst.b d5
    bne.s .fin
    clr.w Action
    clr.w Etat
    clr.w Temps
.fin
    rts

; D0 modifié. Déployer la rondache puis amortir les chocs sans
; redémarrer l'animation complète, même après un maintien très long.
PoseEcu
    move.w Temps,d0
    cmp.w #4,d0
    beq.s .stable
    cmp.w #8,d0
    bhs.s .stable
    addq.w #1,Temps
    lea .poses(pc),a1
    move.b (a1,d0.w),d0
    move.w d0,Pose
    rts
.poses dc.b 98,98,99,99,100,104,104,103
.stable
    move.w #100,Pose
    rts

; D2 = sens de l'attaque (-1 ou +1). Z si l'écu l'a interceptée.
; Conserver les registres de l'attaquant. Pas de points de contre.
PareDeFace
    cmp.w #6,Action
    bne.s .non
    cmp.w Sens,d2
    beq.s .non
    move.w #5,Temps
    move.w #4,Bruit
    cmp.w d2,d2
    rts
.non
    tst.w d2
    rts
