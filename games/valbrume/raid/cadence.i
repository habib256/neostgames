; Le compteur indépendant de la musique avance une fois par VBL PAL.
; On consomme exactement les tops reçus, même pendant un arrêt sur coup.
    move.w SignalVbl,d0
    cmp.w HorlogeJeu,d0
    beq.s Boucle
TickRaid
    addq.w #1,HorlogeJeu
    move.w Hauteur,HauteurPrecedente
    tst.w Bilan
    beq.s .actif
    cmp.w #3,Bilan
    bne.s .fin
    bsr Accueil
.fin
    bsr Relance
    tst.w Transition
    bne Fin
    tst.b Touches+1
    bne Fin
    bra FinPas
.actif
    bsr Rythme
    tst.w Envol
    beq.s .combat
    tst.b Touches+1
    bne Fin
    bsr FinEnvol
    bra FinPas
.combat
    bsr Cible
