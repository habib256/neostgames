; Quatre passes avec le vrai pilote. Le chronomètre suit les tops du jeu,
; arrêts sur impact compris. Aucun déblocage, aucune écriture du record.
Exhibition dc.w 0
AttentePasse dc.w 0
GesteDemo dc.w 0
DemoComplete dc.w 0
; Le fond des combats remplace la vue des quais. La garder entre les
; frises à phase unique et le chemin, sans écraser le blason du titre.
SauveQuais equ Arches+19584
MontreCombat
    ; Laisser lire les positions avant le premier geste de chaque passe.
    move.w #75,AttentePasse
    cmp.w #1800,SeuilDemo
    bne.s .pretTempo
    move.w #90,AttentePasse
.pretTempo
    clr.w GesteDemo
    cmp.w #26,d0
    beq.s .dernier
    move.w d0,-(sp)
    lea Intact,a1
    lea SauveQuais,a0
    bsr CopieQuais
    move.w (sp)+,d0
    cmp.w #13,d0
    beq ForetDemo
    cmp.w #23,d0
    beq BombeDemo
    bra.s .premier
.dernier
    ifd LANCEUR
    tst.w VisiteUsee
    bne.s .pret
    jsr ProchaineVue
.pret
    endc
    st VisiteUsee
    move.l #$fefeffff,PontManquant
    bra PontCombat
.premier
    clr.w LettreTitre
    clr.w Rejoue
    clr.w Epreuve
    clr.w Lecon
    clr.w FoudrePrete
    move.w #1,Exhibition
    jsr NouvellePartie
    move.w #1,Secteur
    move.w #2,Vague
    jsr Renforts
    clr.w PauseRecit
    clr.w Flacon
    move.w #3,Mana
    move.w #196,Bande
    move.w #234,Bande+TailleG
    clr.w Bande+ModeG
    move.w #35,Bande+TempsG
    clr.w Bande+TailleG+ModeG
    move.w #60,Bande+TailleG+TempsG
    rts

ForetDemo
    move.w #215,Exhibition
    jsr NouvellePartie
    move.w #2,Secteur
    clr.w Vague
    jsr Renforts
    clr.w PauseRecit
    clr.w Mana
    clr.w FoudrePrete
    rts

BombeDemo
    move.w #390,Exhibition
    jsr NouvellePartie
    move.w #2,Secteur
    move.w #2,Vague
    jsr Renforts
    clr.w Bande+VieG
    clr.w Bande+TailleG+VieG
    clr.w PauseRecit
    clr.w Mana
    rts

PontCombat
    move.w #620,Exhibition
    jsr NouvellePartie
    move.w #3,Secteur
    move.w #2,Vague
    jsr Renforts
    clr.w PauseRecit
    move.w #3,Mana
    rts

JoueCombat
    move.b MancheZero,d0
    and.b #$80,d0
    or.b Manche,d0
    or.b Touches+1,d0
    or.b Touches+$1d,d0
    or.b Touches+$1c,d0
    or.b Touches+$32,d0
    or.b Touches+$2a,d0
    or.b Touches+$48,d0
    or.b Touches+$4d,d0
    or.b Touches+$50,d0
    or.b Touches+$4b,d0
    bne .menu
    tst.w AttentePasse
    bne.s .fin
    addq.w #1,Exhibition
    move.w Exhibition,d0
    clr.w GesteDemo
    cmp.w #28,d0
    blo.s .fin
    cmp.w #34,d0
    bhs.s .charge
    move.w #129,GesteDemo
.fin
    rts
.charge
    cmp.w #66,d0
    blo.s .fin
    cmp.w #125,d0
    bhs.s .suite
    move.w #128,GesteDemo
    rts
.suite
    cmp.w #215,d0
    blo.s .fin
    bne.s .tir
    moveq #3,d0
    bra RepriseCourse
.tir
    cmp.w #390,d0
    bhs.s .poudre
    cmp.w #270,d0
    blo .fin
    cmp.w #296,d0
    bhs.s .court
    move.w #9,GesteDemo
    rts
.court
    cmp.w #305,d0
    bhs.s .poursuit
    move.w #137,GesteDemo
    rts
.poursuit
    cmp.w #347,d0
    bhs .fin
    move.w #8,GesteDemo
    rts
; Un lancer en cloche. Attendre le rebond pour renvoyer la bombe.
.poudre
    bne.s .attend
    moveq #21,d0
    bra RepriseCourse
.attend
    cmp.w #620,d0
    bhs.s .pont
    sub.w #530,d0
    cmp.w #6,d0
    bhs .fin
    move.w #130,GesteDemo
    rts
.pont
    bne.s .orage
    moveq #24,d0
    bra RepriseCourse
.orage
    cmp.w #680,d0
    bne.s .temps
    move.w #3,OrageDemande
.temps
    cmp.w #818,d0
    blo .fin
    bsr.s FinCombatDemo
    jsr RetourTitre
    jmp MerciDemo
.menu
    bsr.s FinCombatDemo
    jmp OuvreMenu
RepriseCourse
    move.w d0,-(sp)
    bsr.s FinCombatDemo
    jsr RetourTitre
    move.w (sp)+,PlanDemo
    jmp ReprendDemo
FinCombatDemo
    clr.w AttentePasse
    clr.w Exhibition
    clr.w Mana
    clr.l ScoreComplet
    clr.w FoudrePrete
    tst.w VisiteUsee
    beq.s .restore
    rts
.restore
    lea SauveQuais,a1
    lea Intact,a0
CopieQuais
    moveq #115,d7
    suba.l a6,a6
    jmp CopieRoute
