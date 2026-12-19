; Défilement circulaire en quatre plans, 512 pixels ou NG_PANO_320.
; A3 = source linéaire, A4 = destination, D2.W = 8, D1.W = pas en pixels,
; D3.W = hauteur - 1, D4.W = nombre de phases supplémentaires (au moins 1).
; NgCylindre avance A3/A4, détruit A0/A2/D0/D4-D6. Préparation hors rendu.
; NgFenetre : D0.W = X normalisé, D2.L = décalage de phase, A1 = banque.
; NgCopie : D0.W et A2 issus de NgFenetre, A0 = écran, D7.W = hauteur - 1.
; Détruit D0-D5/D7/A0/A2-A6. Quatre paires de MOVEM par ligne.
NgCylindre
    move.l a4,a2
    move.w d3,d5
.brut
    move.l a4,a0
    ifd NG_PANO_320
    moveq #39,d6
    else
    move.w d2,d6
    lsl.w #3,d6
    subq.w #1,d6
    endc
.source
    move.l (a3)+,(a4)+
    dbra d6,.source
    bsr NgRaccord
    dbra d5,.brut
    ; Pour chaque plan, le mot suivant fournit les pixels entrants.

.phase
    move.w d3,d5
.ligne
    move.l a4,a0
    ifd NG_PANO_320
    moveq #79,d6
    else
    move.w d2,d6
    lsl.w #4,d6
    subq.w #1,d6
    endc
.mot
    move.w (a2),d0
    swap d0
    move.w 0(a2,d2.w),d0
    lsl.l d1,d0
    swap d0
    move.w d0,(a4)+
    addq.l #2,a2
    dbra d6,.mot
    bsr NgRaccord
    adda.w d6,a2
    dbra d5,.ligne
    subq.w #1,d4
    bne.s .phase
    rts
NgRaccord
    ; d6 rend le nombre d’octets supplémentaires à sauter à la lecture.
    moveq #32,d6
    ifd NG_PANO_GARDE_200
    cmp.w #8,d2
    beq.s .plans
    move.w #200,d6
.plans
    endc
    move.w d6,d0
    lsr.w #2,d0
    subq.w #1,d0
.double
    move.l (a0)+,(a4)+
    dbra d0,.double
    rts

NgFenetre
    and.w #496,d0
    lsr.w #1,d0
    lea 0(a1,d0.w),a2
    adda.l d2,a2
    rts
; Un transfert MOVEM couvre cinq groupes. Quatre copies en bout de ligne
; suffisent pour le dernier transfert, même depuis le dernier groupe.
; Choisir une seule fois par bande le transfert après lequel reboucler.
NgTranche macro
    movem.l (a2)+,d0-d5/a3-a6
    movem.l d0-d5/a3-a6,\1(a0)
    endm
    ifd NG_PANO_320
NgPeriode equ 160
    else
NgPeriode equ 256
    endc
NgCopie
    cmp.w #NgPeriode-120,d0
    blo.s .direct
    cmp.w #NgPeriode-80,d0
    blo .apres3
    cmp.w #NgPeriode-40,d0
    blo .apres2
.apres1
    NgTranche 0
    lea -NgPeriode(a2),a2
    NgTranche 40
    NgTranche 80
    NgTranche 120
    lea 160(a0),a0
    lea 2*NgPeriode-128(a2),a2
    dbra d7,.apres1
    rts
.direct
    NgTranche 0
    NgTranche 40
    NgTranche 80
    NgTranche 120
    lea 160(a0),a0
    lea NgPeriode-128(a2),a2
    dbra d7,.direct
    rts
.apres2
    NgTranche 0
    NgTranche 40
    lea -NgPeriode(a2),a2
    NgTranche 80
    NgTranche 120
    lea 160(a0),a0
    lea 2*NgPeriode-128(a2),a2
    dbra d7,.apres2
    rts
.apres3
    NgTranche 0
    NgTranche 40
    NgTranche 80
    lea -NgPeriode(a2),a2
    NgTranche 120
    lea 160(a0),a0
    lea 2*NgPeriode-128(a2),a2
    dbra d7,.apres3
    rts
