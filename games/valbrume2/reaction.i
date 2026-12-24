; Réaction des crabes et des scarabées à partir du deuxième tableau.
; Ronde, annonce sur place, charge en ligne droite, puis souffle.
; La fiche en A2 garde ses douze octets. Son mot 2 donne toujours la
; vitesse de ronde. L'annonce n'en change que le signe, si bien que les
; demi-tours de l'écu ou d'un choc interrompent aussitôt la charge.
;
; L'annonce dure de 40 à 31 pas selon la salle, soit 620 ms au moins. Il faut
; environ 250 ms pour la voir, puis 160 ms avant qu'un marteau touche ou
; 100 ms pour qu'un saut dégage les pinces. La charge va de 14 à 20
; seizièmes de pixel par pas. Bram marche à 24 et court à 40.
PorteeCharge equ 64*16
ContactCharge equ 20*16      ; plus près, garder la ronde
PlaceCharge equ 16*16        ; course minimale avant la butée
CourseCharge equ 56*16
RepitCharge equ 90           ; ronde assurée entre deux annonces
EntreeCharge equ 75          ; aucun départ pendant l'arrivée de Bram

; État d'un adversaire : 0 phase, 2 reste, 4 sens annoncé, 6 répit.
; Phases : 0 ronde, 1 annonce, 2 charge, 3 souffle.
; À l'entrée d'une salle, A0 parcourt encore son plan. Conserve tout.
ReactionDebut
    clr.l Reactions
    clr.l Reactions+4
    clr.l Reactions+8
    clr.l Reactions+12
    rts

; Avant les patrouilles : une fiche vide, étourdie ou sur le dos oublie
; sa charge, même si une vague la réécrit plus tard. Détruit A0-A1.
OublieCharges
    lea Crabes,a1
    lea Reactions,a0
    bsr.s .fiche
    lea 12(a1),a1
    addq.l #8,a0
.fiche
    tst.w 8(a1)
    beq.s .oublie
    tst.w 10(a1)
    beq.s .fin
.oublie
    clr.l (a0)
    clr.l 4(a0)
.fin
    rts

; A0 = état de la fiche A2. Conserve le reste.
EtatCrabe
    lea Reactions,a0
    cmpa.l #Crabes,a2
    beq.s .fin
    addq.l #8,a0
.fin
    rts

; Un pas de déplacement. L'archer a une vitesse nulle et ne bouge pas.
; Détruit D0-D2/A0-A1.
AvanceCrabe
    tst.w 2(a2)
    beq .fin
    tst.w Etape
    beq .ronde
    bsr.s EtatCrabe
    move.w (a0),d0
    beq.s .guet
    cmp.w #3,d0
    beq .souffle
    ; L'écu ou un choc ont fait faire demi-tour : la charge est rompue.
    move.w 4(a0),d1
    cmp.w 2(a2),d1
    bne .rompt
    cmp.w #2,d0
    beq.s .charge
    subq.w #1,2(a0)
    bne .fin
    tst.w Protection
    bne .rompt
    move.w #2,(a0)
    move.w #CourseCharge,2(a0)
    rts
.guet
    tst.w 6(a0)
    beq.s .libre
    subq.w #1,6(a0)
    bra .ronde
.libre
    bsr VoitBram
    beq .ronde
    move.w #1,(a0)
    moveq #0,d0
    move.w Etape,d0
    lsr.w #1,d0
    neg.w d0
    add.w #40,d0
    move.w d0,2(a0)
    move.w 2(a2),4(a0)
    move.w #90,Note
    move.w #8,Duree
    rts
.charge
    moveq #0,d1
    move.w Etape,d1
    divu #3,d1
    add.w #14,d1
    sub.w d1,2(a0)
    ble.s .rompt
    tst.w 4(a0)
    bpl.s .avance
    neg.w d1
.avance
    add.w (a2),d1
    cmp.w 4(a2),d1
    bgt.s .droite
    move.w 4(a2),(a2)
    bra.s .rompt
.droite
    cmp.w 6(a2),d1
    blt.s .pose
    move.w 6(a2),(a2)
    bra.s .rompt
.pose
    move.w d1,(a2)
    rts
.rompt
    move.w #3,(a0)
    move.w #60,d0
    sub.w Etape,d0
    move.w d0,2(a0)
    rts
.souffle
    subq.w #1,2(a0)
    bne.s .fin
    clr.w (a0)
    move.w #RepitCharge,6(a0)
    rts
.ronde
    move.w 2(a2),d0
    add.w d0,(a2)
    move.w (a2),d0
    cmp.w 4(a2),d0
    blt.s .tourne
    cmp.w 6(a2),d0
    ble.s .fin
.tourne
    neg.w 2(a2)
.fin
    rts

; Z=0 si la fiche A2 peut annoncer une charge. Elle est alors tournée vers
; Bram. Conserve A0. Détruit D0-D2/A1.
VoitBram
    cmp.w #EntreeCharge,TempsPlage
    blo .non
    tst.w Protection
    bne .non
    move.w Sol,d2
    beq .non
    cmp.w 8(a2),d2
    bne .non
    ; Une seule annonce ou charge à la fois dans la salle.
    lea Reactions,a1
    cmpa.l a0,a1
    bne.s .autre
    addq.l #8,a1
.autre
    move.w (a1),d0
    beq.s .seul
    cmp.w #3,d0
    bne .non
.seul
    move.w BramX,d1
    sub.w (a2),d1
    bmi.s .gauche
    move.w 6(a2),d0
    sub.w (a2),d0
    bra.s .place
.gauche
    neg.w d1
    move.w (a2),d0
    sub.w 4(a2),d0
.place
    cmp.w #PlaceCharge,d0
    blt.s .non
    cmp.w #ContactCharge,d1
    blo.s .non
    cmp.w #PorteeCharge,d1
    bhi.s .non
    ; Même planche, pas seulement même hauteur de part et d'autre d'un vide.
    move.l Solides,a1
.troncon
    tst.w (a1)
    beq.s .non
    cmp.w 4(a1),d2
    bne.s .suivant
    move.w (a2),d0
    cmp.w (a1),d0
    blt.s .suivant
    cmp.w 2(a1),d0
    bgt.s .suivant
    move.w BramX,d0
    cmp.w (a1),d0
    blt.s .non
    cmp.w 2(a1),d0
    bgt.s .non
    move.w BramX,d0
    sub.w (a2),d0
    move.w 2(a2),d1
    eor.w d0,d1
    bpl.s .oui
    neg.w 2(a2)
.oui
    moveq #1,d0
    rts
.suivant
    addq.l #6,a1
    bra.s .troncon
.non
    moveq #0,d0
    rts

; Pose du crabe du port dans D0. La pince monte et reste en l'air pendant
; l'annonce, se tend pendant la charge et retombe pendant le souffle. En
; ronde, D0 = -1 : le pas ordinaire. Détruit A0.
PoseReaction
    bsr EtatCrabe
    move.w 2(a0),d0
    move.w (a0),-(sp)
    beq.s .ronde
    cmp.w #2,(sp)
    beq.s .charge
    bhi.s .souffle
    ; Les quatre premiers pas dessinent la pince à mi-hauteur.
    move.w Etape,d5
    lsr.w #1,d5
    add.w d5,d0
    cmp.w #37,d0
    blo.s .haute
    moveq #2,d0
    bra.s .fin
.haute
    moveq #3,d0
    bra.s .fin
.charge
    move.w TempsPlage,d0
    lsr.w #2,d0
    and.w #1,d0
    addq.w #4,d0
    bra.s .fin
.souffle
    moveq #0,d0
    bra.s .fin
.ronde
    moveq #-1,d0
.fin
    addq.l #2,sp
    tst.w d0
    rts

; Le scarabée se dresse et tremble pendant l'annonce, puis file en charge.
; D0 = abscisse et D1 = ligne haute, en pixels, corrigées sur place.
; A1 = pose choisie, remplacée pendant le souffle. Détruit A0/D2.
PoseScarabee
    bsr EtatCrabe
    move.w (a0),d2
    beq.s .fin
    subq.w #1,d2
    bne.s .file
    ; Une image sur deux, un pixel de côté et trois au-dessus du sol.
    subq.w #1,d1
    btst #1,TempsPlage+1
    beq.s .fin
    addq.w #1,d0
    subq.w #2,d1
    rts
.file
    lea Mine,a1
    subq.w #1,d2
    bne.s .fin
    btst #1,TempsPlage+1
    beq.s .fin
    lea 120(a1),a1
.fin
    rts

    section data
    section bss
Reactions ds.w 2*4
    section text
