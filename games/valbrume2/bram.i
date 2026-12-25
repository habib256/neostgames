; Index de pose D0, centre X en D1, semelles Y en D2. Les deux sens
; parcourent la page de gauche à droite. Seule la lecture des motifs
; change de sens. A5 et A6 restent à la disposition de l'appelant.
; Pose 0..575, centre 32..287, lignes visibles dans la page Dos
; (160 octets par ligne). Pas de découpe. Modifie D0-D7 et A0-A4.
DessineBram
    move.w d0,Pose
    movem.l a5-a6,-(sp)
    move.l Dos,a6
    sub.w #32,d1
    move.w d1,d4
    and.w #7,d4
    move.w d4,d5
    lsl.w #2,d5
    lea Fenetres(pc),a0
    move.l (a0,d5.w),d5
    lsr.w #3,d1
    lsl.w #2,d1
    move.w d1,DepartBram
    lea Images,a2
    add.w d0,d0
    moveq #0,d1
    move.w (a2,d0.w),d1
    lea 576*2(a2),a2
    adda.l d1,a2
    sub.w #44,d2
    add.w (a2)+,d2
    move.w (a2)+,LignesBram
    mulu #160,d2
    adda.l d2,a6
    lea Masques-MotifsPleins,a4
    lea Couvertures,a5
    tst.w Regard
    beq.s BramDroite
    ; À l'échelle, Bram est de dos.
    and.w #$ffe0,d0
    cmp.w #2*224,d0
    bne BramGauche

DeuxPlans macro
    move.b (a1)+,d0
    move.b (a5,d0.w),d3
    lsl.w #8,d3
    move.b (a1)+,d0
    move.b (a5,d0.w),d3
    endm

; A2 parcourt le cadre, A3 une ligne. Pour chaque bloc de huit pixels
; A0 pointe sur le premier plan, D6 donne le pas jusqu'au bloc suivant.
TraceBram macro
.ligne
    moveq #0,d0
    move.w (a2)+,d0
    add.l d0,d0
    lea Lignes,a3
    adda.l d0,a3
    ; Les trois paires de bits hauts donnent la longueur moins un
    ; (D7) et la marge gauche avant retournement (D0). Le deuxième
    ; mot livre un bit à chacun par l'intermédiaire du drapeau X.
    move.w 4(a3),d0
    rol.w #2,d0
    and.w #3,d0
    move.w 2(a3),d1
    add.w d1,d1
    addx.w d0,d0
    add.w d1,d1
    move.w (a3),d7
    roxr.w #1,d7
    rol.w #3,d7
    and.w #7,d7
    ifne \1
    add.w d7,d0
    eor.w #7,d0             ; marge droite = 7 - (marge + dernier)
    lea 2(a3,d7.w),a3
    adda.w d7,a3
    endc
    lsl.w #2,d0
    add.w DepartBram,d0
    lea Colonnes(pc),a0
    move.w 2(a0,d0.w),d6
    move.w (a0,d0.w),d0
    lea (a6,d0.w),a0
.bloc
    moveq #0,d0
    ifne \1
    move.w -(a3),d0
    else
    move.w (a3)+,d0
    endc
    and.w #$3fff,d0
    moveq #-1,d1
    cmp.w #MotifsPleins,d0
    blo.s .plans
    ifne \1
    move.b (a4,d0.w),d1
    cmp.b #-1,d1
    beq .passe
    moveq #0,d2
    move.b (a5,d1.w),d2
    move.w d2,d1
    else
    moveq #0,d1
    move.b (a4,d0.w),d1
    cmp.b #-1,d1
    beq .passe
    endc
    lsl.w #2,d1
    move.l (a5,d1.w),d1
.plans
    lsl.w #2,d0
    ifne \1
    lea Motifs,a1
    adda.l d0,a1
    ; Indices -256..-1 devant la table de couverture. Deux plans
    ; par demi-registre, un SWAP suffit pour passer aux deux autres.
    moveq #-1,d0
    DeuxPlans
    swap d3
    DeuxPlans
    else
    move.l (a1,d0.l),d3
    endc
    tst.w d4
    bne.s .decale
    ; Aligné : aucun débordement. Ne lire le fond qu'au contour.
    not.l d1
    beq.s .pose
    movep.l 0(a0),d2
    and.l d1,d2
    or.l d2,d3
.pose
    movep.l d3,0(a0)
.passe
    adda.w d6,a0
    eor.w #6,d6
    dbra d7,.bloc
.suite
    lea 160(a6),a6
    subq.w #1,LignesBram
    bpl .ligne
    movem.l (sp)+,a5-a6
    rts
.decale
    ; D5 sépare les bits restés dans leur octet du débordement.
    ; Faire le pas une seule fois, même si les deux octets changent.
    ror.l d4,d3
    ror.l d4,d1
    move.l d1,d0
    and.l d5,d0
    eor.l d0,d1
    not.l d0
    movep.l 0(a0),d2
    and.l d0,d2
    move.l d3,d0
    and.l d5,d0
    or.l d0,d2
    movep.l d2,0(a0)
    adda.w d6,a0
    eor.w #6,d6
    tst.l d1
    beq.s .suivant
    eor.l d0,d3
    rol.l #8,d3
    not.l d1
    movep.l 0(a0),d2
    and.l d1,d2
    or.l d3,d2
    movep.l d2,0(a0)
.suivant
    dbra d7,.bloc
    bra.s .suite
    endm

BramDroite
    lea Motifs,a1
    TraceBram 0
BramGauche
    TraceBram 1

Fenetres
    dc.l $ffffffff,$7f7f7f7f,$3f3f3f3f,$1f1f1f1f
    dc.l $0f0f0f0f,$07070707,$03030303,$01010101
Colonnes
col set 0
    rept 20
    dc.w col,1,col+1,7
col set col+8
    endr

Miroir  incbin "out/miroir.bin"
Couvertures
octet set 255
    rept 256
    dc.b octet,octet,octet,octet
octet set octet-1
    endr
