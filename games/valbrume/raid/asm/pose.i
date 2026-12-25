; Assembler deux colonnes adjacentes directement depuis le dictionnaire.
; A0 = bloc précédent, A1 = bloc courant, A3 = bloc vide (indice zéro).
; Un masque nul évite de lire les quatre plans. Aucun tampon de 48 lignes.
; Le 68000 paie deux cycles par bit. Au-delà de huit bits, inverser
; l'ordre des mots et faire tourner la paire de 16-décalage vers la gauche.
CoupleNain macro
    ifeq \2
    move.w (a0)+,\1
    swap \1
    move.w (a1)+,\1
    lsr.l d6,\1
    else
    move.w (a1)+,\1
    swap \1
    move.w (a0)+,\1
    rol.l d6,\1
    endc
    endm

DecaleNain macro
    CoupleNain d0,\1
    tst.w d0
    beq.s .vide\@
    move.w d5,(a2)+
    not.w d0
    move.w d0,d1
    swap d0
    move.w d1,d0
    move.l d0,(a2)+
    ; Peindre immédiatement, sauf pour une pose dont le lecteur
    ; vérifiera les bords de l'écran après le décalage.
    rept 2
    CoupleNain d1,\1
    CoupleNain d2,\1
    swap d1
    move.w d2,d1
    move.l d1,(a2)+
    ifb \2
    move.l (a6),d2
    and.l d0,d2
    or.l d1,d2
    move.l d2,(a6)+
    endc
    endr
    lea -10(a1),a0
    bra.s .suite\@
.vide\@
    lea -2(a1),a0
    ifb \2
    addq.l #8,a6
    endc
.suite\@
    addq.w #8,d5
    endm

PaireNain macro
    moveq #0,d1
    move.w col(a4),d1
    add.l d1,d1
    lea (a3,d1.l),a1
    iflt \1
    ifd DISQUETTE
    cmp.l #TailleReflets,d1
    else
    cmp.l #BlocsActifs-Reflets,d1
    endc
    blo.s .pret\@
    lea RefletsRares+col*5,a1
    bsr RetourneBloc
.pret\@
    endc
    DecaleNain \2
    endm

LignesNain macro
.ligne\@
    move.w (a5)+,d1
    lea LignesActives+32768,a4
    adda.w d1,a4
    move.l a3,a0
col set \1
    rept 4
    PaireNain \2,\3
col set col+\2
    endr
    move.l a3,a1
    DecaleNain \3
    add.w #120,d5
    lea 120(a6),a6
    dbra d7,.ligne\@
    endm

; Les blocs absents de la banque miroir sont retournés dans un espace
; de dix octets par colonne. La paire suivante peut encore les lire.
RetourneBloc
    move.l a0,d3
    lea BlocsActifs,a0
    adda.l d1,a0
ReflechitBloc
    move.l a2,d4
    lea Inverse,a2
    moveq #0,d2
    rept 5
    move.b (a0)+,d2
    move.b (a2,d2.w),1(a1)
    move.b (a0)+,d2
    move.b (a2,d2.w),(a1)
    addq.l #2,a1
    endr
    lea -10(a1),a1
    move.l d3,a0
    move.l d4,a2
    rts

; Entrée : A0 ancre écran, D0 décalage de page, D6 décalage dans le mot.
; Sortie commune à Aligne et NainRapide : A5 première ligne, D7 hauteur
; moins un, D5 écart vertical en octets. A0 et D6 restent inchangés.
CadreNain
    move.w Pose,d3
    cmp.w #512,d3
    blo.s .normal
    sub.w #80,d3
.normal
    cmp.w #208,d3
    blo.s .actif
    sub.w #96,d3
.actif
    ; Six octets par cadre. Le décalage évite de multiplier par la
    ; hauteur de la planche et de sauter le haut vide à chaque image.
    add.w d3,d3
    move.w d3,d1
    add.w d3,d3
    add.w d1,d3
    lea CadresNain,a1
    adda.w d3,a1
    lea Actifs,a5
    adda.w 4(a1),a5
    moveq #0,d5
    move.b 2(a1),d5
    moveq #0,d7
    move.b 3(a1),d7
    mulu #160,d5
    add.w d5,d0
    move.w (a1),d1
    tst.w Sens
    bpl.s .sens
    ror.w #8,d1
.sens
    moveq #63,d2
    sub.b d1,d2
    lsr.w #8,d1
    add.w d6,d1
    add.w d6,d2
    lsr.w #4,d1
    lsr.w #4,d2
    sub.w d1,d2
    lsl.w #3,d1
    add.w d1,d0
    ; 256 + 64*(largeur-2) + hauteur-1, comme pour les gobelins.
    lsl.w #6,d2
    add.w #192,d2
    add.w d7,d2
    move.w Page,d1
    lsl.w #4,d1
    lea Zones,a2
    move.w d0,(a2,d1.w)
    move.w d2,2(a2,d1.w)
    rts

NainRapide
    ; A5 identifie le segment partagé par les poses identiques. Les
    ; adresses des segments tiennent dans une plage de 32 Kio.
    move.w a5,d0
    swap d0
    move.w d6,d0
    tst.w Sens
    bpl.s .cle
    ori.w #16,d0
.cle
    cmp.l DerniereCle,d0
    beq .pret
    ifd CONTINENT
    ; Remplacer l'entrée la moins récemment utilisée. Le film du
    ; phare emprunte la seconde pour les gros plans.
    tst.w FilmMer
    bne.s .premier
    cmp.l AutreCle,d0
    beq .autre
    tst.w DernierCache
    bne.s .premier
    move.l d0,AutreCle
    st DernierCache
    lea AutrePose,a2
    bra.s .compose
.premier
    clr.w DernierCache
    endc
    move.l d0,DerniereCle
    lea CachePose,a2
.compose
    move.l a0,a6
    adda.w d5,a6
    tst.w Sens
    bmi .gauche
    lea BlocsActifs,a3
    cmp.w #8,d6
    bhi .finDroite
    LignesNain 0,2,0
    bra .finPose
.finDroite
    neg.w d6
    add.w #16,d6
    LignesNain 0,2,1
    bra .finPose
.gauche
    lea Reflets,a3
    cmp.w #8,d6
    bhi .finGauche
    LignesNain 6,-2,0
    bra .finPose
.finGauche
    neg.w d6
    add.w #16,d6
    LignesNain 6,-2,1
.finPose
    move.w #-1,(a2)
    rts
    ifd CONTINENT
.autre
    st DernierCache
    lea AutrePose,a1
    bra.s PeintCache
    endc
.pret
    ifd CONTINENT
    clr.w DernierCache
    endc
    ; Ancre au plus à la ligne 140, pose haute de 48 lignes.
    ; Les chutes quittant l'écran passent par Cabrioles.
    lea CachePose,a1
PeintCache
.bloc
    rept 2
    move.w (a1)+,d1
    bmi.s .fin
    lea (a0,d1.w),a2
    move.l (a1)+,d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    endr
    bra.s .bloc
.fin
    rts
