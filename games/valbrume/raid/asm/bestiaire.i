; Deux fiches par salle, espèce puis points de vie. Le premier
; duel laisse le temps d'essayer la frappe basse.
SallesMine
    dc.b 0,3,0,0, 2,2,0,3, 1,4,3,3, 4,5,5,3, 2,3,1,4
ReleveMine
    lea MemoMines,a0
    moveq #7,d0
.cache
    move.w #-1,(a0)
    lea PhaseMine(a0),a0
    dbra d0,.cache
    bsr Formation
    tst.w Epreuve
    bne.s .formation
    ; Faire tourner les cinq familles de rencontres d'un paysage à l'autre.
    add.w Secteur,d0
    subq.w #1,d0
    cmp.w #5,d0
    blo.s .formation
    subq.w #5,d0
.formation
    lsl.w #2,d0
    lea SallesMine(pc),a0
    cmp.w #Siege,Epreuve
    beq.s .autre
    cmp.w #Survie,Epreuve
    bne.s .table
.autre
    lea Galeries(pc),a0
.table
    adda.w d0,a0
    move.w #274,(a5)
    move.w #-1,DirG(a5)
    move.w #44,TailleG(a5)
    move.w #1,TailleG+DirG(a5)
    move.w #55,TailleG+TempsG(a5)
    moveq #1,d1
.suite
    move.b (a0)+,RaceG+1(a5)
    move.b (a0)+,VieG+1(a5)
    cmp.w #2,RaceG(a5)
    bne.s .sol
    move.w #52,AltitudeG(a5)
.sol
    lea TailleG(a5),a5
    dbra d1,.suite
    bra Cible

; d1 distance, d2 direction de l'adversaire vers le joueur.
MarteauMine
    cmp.w #8,PhaseCoup
    blo PenseMine
    cmp.w #11,PhaseCoup
    bhi PenseMine
    move.w RaceG(a5),d3
    beq.s .petit
    cmp.w #3,d3
    beq.s .petit
    cmp.w #2,d3
    beq.s .vol
    cmp.w #1,d3
    bne.s .normal
    cmp.w DirG(a5),d2
    bne.s .dos
    cmp.w #10,Puissance
    bhs.s .dos
    bra ParadeMine
.dos
    moveq #4,d0
    bra.s .touche
.vol
    cmp.w #19,Etat
    bne PenseMine
    cmp.w #24,AltitudeG(a5)
    bhi PenseMine
    moveq #3,d0
    bra.s .touche
.petit
    cmp.w #19,Etat
    beq PenseMine
    cmp.w #18,Etat
    beq.s .bas
    cmp.w #4,ModeG(a5)
    beq PenseMine
.normal
    bsr Contact
    tst.b Touche
    beq PenseMine
    clr.w Poussee
    move.w Puissance,d0
    lsr.w #4,d0
    addq.w #2,d0
    bra Blessure
.bas
    moveq #4,d0
.touche
    st Touche
    move.w #3,Gel
    move.w #5,Eclat
    move.w #34,PointY
    cmp.w #2,d3
    bne Blessure
    move.w #8,PointY
    bra Blessure

ParadeMine
    st Touche
    move.w #3,Bruit
    move.w #2,Gel
    move.w #7,PoseG(a5)
    move.w #6,Eclat
    move.w #22,PointY
    rts

PenseMine
    cmp.w #2,ModeG(a5)
    beq RepliG
    move.w RaceG(a5),d3
    cmp.w #2,d3
    beq AileMine
    cmp.w #4,ModeG(a5)
    beq .esquive
    tst.w ModeG(a5)
    bne .arme
    ; Le bouclier met une demi-seconde à pivoter après un franchissement.
    cmp.w #1,d3
    bne.s .face
    cmp.w DirG(a5),d2
    beq.s .face
    cmp.w #20,TempsG(a5)
    bhs.s .face
    addq.w #1,TempsG(a5)
    rts
.face
    move.w d2,DirG(a5)
    clr.w PoseG(a5)
    tst.w TempsG(a5)
    beq.s .pas
    subq.w #1,TempsG(a5)
    cmp.w #3,d3
    beq.s .repli
    cmp.w #5,d3
    bne .fin
.repli
    cmp.w #100,d1
    bhs .fin
    cmp.w #14,TempsG(a5)
    blo .fin
    btst #0,HorlogeJeu+1
    bne .fin
    move.w #7,PoseG(a5)
    sub.w d2,(a5)
    bra BorneG
.pas
    moveq #36,d0
    cmp.w #3,d3
    beq.s .tir
    cmp.w #5,d3
    bne.s .avance
.tir
    move.w #86,d0
.avance
    cmp.w d0,d1
    bls.s .pret
    cmp.w #4,d3
    bne.s .marche
    btst #0,HorlogeJeu+1
    beq .fin
.marche
    add.w d2,(a5)
    tst.w d3
    bne.s .cycle
    add.w d2,(a5)
    cmp.w #68,d1
    blo.s .cycle
    add.w d2,(a5)
.cycle
    move.w (a5),d0
    lsr.w #2,d0
    and.w #3,d0
    move.w d0,PoseG(a5)
    bra BorneG
.pret
    move.w #1,ModeG(a5)
    move.w #4,PoseG(a5)
    rts
.arme
    addq.w #1,TempsG(a5)
    moveq #17,d0
    tst.w d3
    bne.s .lourd
    moveq #12,d0
.lourd
    cmp.w #4,d3
    bne.s .attend
    moveq #32,d0
.attend
    cmp.w TempsG(a5),d0
    bhi .fin
    blo.s .retour
    move.w #5,PoseG(a5)
    cmp.w #3,d3
    beq LanceTir
    cmp.w #5,d3
    beq LanceTir
    cmp.w DirG(a5),d2
    bne.s .fin
    cmp.w #46,d1
    bhi.s .fin
    bsr PeutBlesser
    bne.s .fin
    tst.w d3
    beq.s .tibia
    cmp.w #4,d3
    beq.s .masse
    bsr PareDeFace
    bra.s .pare
.masse
    bsr PareHaut
    bra.s .pare
.tibia
    bsr PareBas
.pare
    beq.s .fin
    tst.b Contre
    beq.s .touche
    tst.w Action
    beq PareLame
.touche
    cmp.w #4,d3
    bne BlesseNain
    cmp.w #2,Coeurs
    blo BlesseNain
    subq.w #1,Coeurs
    bra BlesseNain
.retour
    addq.w #8,d0
    cmp.w TempsG(a5),d0
    bhi.s .fin
    tst.w d3
    beq.s .fuite
    clr.w ModeG(a5)
    move.w #29,TempsG(a5)
    cmp.w #3,d3
    blo.s .fin
    move.w #40,TempsG(a5)
.fin
    rts
.fuite
    move.w #4,ModeG(a5)
    move.w #7,PoseG(a5)
    move.w #11,TempsG(a5)
.esquive
    sub.w d2,(a5)
    sub.w d2,(a5)
    subq.w #1,TempsG(a5)
    bne BorneG
    clr.w ModeG(a5)
    move.w #10,TempsG(a5)
    bra BorneG

PeutBlesser
    tst.w Protection
    bne.s .non
    cmp.w #24,Action
    beq.s .non
    cmp.w #25,Action
    beq.s .non
    tst.w Hauteur
    rts
.non
    moveq #1,d0
    rts

; Plongeon en quatre temps. Suspendre le vol au niveau du remontant.
AileMine
    move.w d2,DirG(a5)
    move.w HorlogeJeu,d0
    lsr.w #2,d0
    and.w #3,d0
    move.w d0,PoseG(a5)
    cmp.w #34,d1
    bls.s .dessus
    add.w d2,(a5)
    add.w d2,(a5)
    tst.w ModeG(a5)
    beq BorneG
.dessus
    move.w #1,ModeG(a5)
    addq.w #1,TempsG(a5)
    move.w TempsG(a5),d0
    cmp.w #15,d0
    blo.s .fin
    cmp.w #40,d0
    bhs.s .pique
    move.w #7,PoseG(a5)
    cmp.w #2,AltitudeG(a5)
    bls.s .fin
    subq.w #2,AltitudeG(a5)
    rts
.pique
    cmp.w #62,d0
    bne.s .remonte
    move.w #5,PoseG(a5)
    cmp.w #41,d1
    bhi.s .fin
    cmp.w #6,Action
    beq.s .garde
    tst.b Bas
    bne.s .fin
.garde
    bsr PeutBlesser
    bne.s .fin
    bsr PareHaut
    bne BlesseNain
    rts
.remonte
    cmp.w #76,d0
    blo.s .fin
    addq.w #2,AltitudeG(a5)
    cmp.w #52,AltitudeG(a5)
    blo.s .fin
    clr.w TempsG(a5)
    clr.w ModeG(a5)
.fin
    rts

; Un seul tireur par vague et un projectile au maximum en vol.
LanceTir
    tst.w TirMine
    bne.s .fin
    move.w #5,Bruit
    cmp.w #5,d3
    bne.s .lance
    move.w #15,Bruit
.lance
    move.w (a5),TirMine
    move.w DirG(a5),d0
    add.w d0,d0
    move.w d0,PasTir
    move.w d3,GenreTir
    clr.w AgeTir
.fin
    rts
VolMine
    move.w PasTir,d2
    add.w d2,TirMine
    addq.w #1,AgeTir
    move.w TirMine,d1
    cmp.w #16,d1
    blt .perdu
    cmp.w #302,d1
    bgt .perdu
    tst.w GenreTir
    beq .renvoi
    sub.w X,d1
    bpl.s .distance
    neg.w d1
.distance
    cmp.w #5,GenreTir
    bne .contact
    cmp.w #44,d1
    bhi .fin
    move.w TirMine,d0
    sub.w X,d0
    muls Sens,d0
    tst.l d0
    bmi.s .contact
    tst.w Charge
    bne.s .contact
    move.w Etat,d0
    cmp.w #4,d0
    beq.s .long
    cmp.w #18,d0
    blo.s .contact
    cmp.w #20,d0
    bls.s .long
    cmp.w #27,d0
    blo.s .contact
    cmp.w #31,d0
    bhi.s .contact
    move.w Pose,d0
    and.w #7,d0
    add.w d0,d0
    bra.s .phase
.long
    move.w Pose,d0
    and.w #15,d0
.phase
    cmp.w #5,d0
    blo.s .contact
    cmp.w #13,d0
    bhi.s .contact
    neg.w d2
    add.w d2,d2
    move.w d2,PasTir
    clr.w GenreTir
    move.w #16,Bruit
    move.w #3,Gel
    rts
.contact
    cmp.w #11,d1
    bhi.s .fin
    bsr PeutBlesser
    bne.s .fin
    clr.w TirMine
    asr.w #1,d2
    cmp.w #5,GenreTir
    bne.s .flamme
    bsr PareHaut
    bra.s .impact
.flamme
    bsr PareDeFace
.impact
    beq.s .fin
    bra BlesseNain
.renvoi
    lea Bande+TailleG,a5
    tst.w VieG(a5)
    beq.s .perdu
    sub.w (a5),d1
    add.w #14,d1
    cmp.w #28,d1
    bhi.s .fin
    clr.w TirMine
    bsr DistanceG
    moveq #5,d0
    bra Blessure
.perdu
    clr.w TirMine
.fin
    rts
