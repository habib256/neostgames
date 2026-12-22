; La zone 5 (48 x 16) reçoit un effet à la fois. La jauge de charge
; garde la priorité. Les éclats ne modifient jamais la fiche de combat.
SignalLocal
    tst.w PasScene
    bne .fin
    tst.w Capitaine
    bne .fin
    tst.w Breche
    beq.s .fer
    tst.w Quartier
    beq.s .fer
    move.w HorlogeJeu,d3
    sub.w InstantBreche,d3
    cmp.w #44,d3
    bhs.s .fer
    cmp.w #3,Breche
    beq Vapeur
    cmp.w #4,Breche
    beq Cristaux
.fer
    jmp VentRaid
.fin
    rts
InstantBreche dc.w 0

; L'écharpe part de l'épaule opposée au sabre. La seconde garde
; soulève le pan clair et découvre toute la lame.
Pavillon
    tst.w Bande+VieG
    beq.s .fin
    move.w Bande,d1
    move.w #151*160,d0
    lea .ouest(pc),a1
    tst.w Bande+DirG
    bmi.s .est
    sub.w #26,d1
    bra.s .vent
.est
    add.w #10,d1
    lea .estDessin(pc),a1
.vent
    cmp.w #7,Bande+ModeG
    beq.s .haut
    add.w #480,d0
.haut
    btst #3,HorlogeJeu+1
    beq.s .pose
    add.w #160,d0
.pose
    bra Embleme
.fin
    rts
.ouest dc.w $000f,$e03f,$ffff,$7ffe,$3ff8,$7fe0,$fc00,$c000
.estDessin dc.w $f000,$fc07,$ffff,$7ffe,$1ffc,$07fe,$003f,$0003

; La flamme de vapeur suit le tireur qui recule hors champ.
Vapeur
    move.w #138*160,d0
    move.w #251,d1
    add.w d3,d1
    and.w #7,d3
    mulu #320,d3
    sub.w d3,d0
    lea .jet(pc),a1
    bra.s Embleme
.jet dc.w $0e00,$1f78,$3ffc,$7fce,$edfc,$39f8,$17c0,$0380
Cristaux
    move.w #96*160,d0
    move.w d3,d1
    lsl.w #1,d1
    mulu #160,d1
    add.w d1,d0
    move.w #265,d1
    sub.w d3,d1
    lea .bris(pc),a1
    bra.s Embleme
.bris dc.w $6004,$f00e,$6004,$0180,$03c0,$0182,$1007,$0002

; D0 = ligne en octets, D1 = abscisse, A1 = huit masques. La couleur
; 14 reste claire sur toutes les palettes. Cadrer la zone au bord droit.
Embleme
    cmp.w #288,d1
    bhi .fin
    moveq #15,d3
    and.w d1,d3
    lsr.w #4,d1
    lsl.w #3,d1
    add.w d1,d0
    move.l Dos,a0
    adda.w d0,a0
    cmp.w #136,d1
    bls.s .marque
    subq.w #8,d0
.marque
    ; Le capitaine combat sans mousse. Sa zone reste disponible même
    ; quand Bram tient une charge et que la jauge occupe la zone 5.
    tst.w Capitaine
    beq.s .effet
    Marque 3,1
    bra.s .trace
.effet
    Marque 5,1
.trace
    moveq #7,d7
.ligne
    moveq #0,d4
    move.w (a1)+,d4
    swap d4
    lsr.l d3,d4
    moveq #1,d6
.mot
    swap d4
    or.w d4,2(a0)
    or.w d4,4(a0)
    or.w d4,6(a0)
    move.w d4,d5
    not.w d5
    and.w d5,(a0)
    addq.l #8,a0
    dbra d6,.mot
    lea 144(a0),a0
    dbra d7,.ligne
.fin
    rts

; Utiliser le cache du tireur libre pendant la marche. Le guetteur
; tient le détonateur avant que le coffre ne soit brisé. Aucune vie
; fictive, aucune recherche de cible. Une seule entrée de restauration.
GuetteurFour
    cmp.w #3,Quartier
    bne.s .fin
    cmp.w #1,Vague
    bne.s .fin
    cmp.w #1,ObjetPort
    bne.s .fuite
    cmp.w #260,ObstacleX
    bgt.s .fin
    move.w #274,d0
    bra.s .pose
.fuite
    cmp.w #3,Breche
    bne.s .fin
    move.w HorlogeJeu,d0
    sub.w InstantBreche,d0
    cmp.w #32,d0
    bhs.s .fin
    add.w d0,d0
    add.w #274,d0
.pose
    lea Archer,a5
    move.w (a5),-(sp)
    move.l DirG(a5),-(sp)
    move.w d0,(a5)
    move.l #$ffff0024,DirG(a5)
    jsr PeintTireur
    move.l (sp)+,Archer+DirG
    move.w (sp)+,Archer
.fin
    rts
