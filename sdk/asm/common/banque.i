    include "asm/common/validation.i"
; NGB1. A0 = banque paire, D0.L = octets disponibles, D1.L = index.
; Valider le répertoire entier avant de renvoyer A1 et D1.L (longueur).
NgRessource
    cmp.l #12,d0
    blo .erreur
    cmp.l #67108864,d0
    bhi .erreur
    cmp.l #$4e474231,(a0)
    bne .erreur
    cmp.l 8(a0),d0
    bne .erreur
    move.l 4(a0),d2
    cmp.l #4096,d2
    bhi .erreur
    cmp.l d2,d1
    bhs .erreur
    move.l d2,d3
    mulu #24,d3
    add.l #12,d3
    cmp.l d0,d3
    bhi .erreur
    lea 12(a0),a2
    subq.w #1,d2
.suite
    cmp.l 16(a2),d3
    bne.s .erreur
    move.l 20(a2),d4
    beq.s .erreur
    add.l d4,d3
    bcs.s .erreur
    cmp.l d0,d3
    bhi.s .erreur
    addq.l #1,d3
    bclr #0,d3
    lea 24(a2),a2
    dbra d2,.suite
    cmp.l d0,d3
    bne.s .erreur
    bra.s NgRessourceRapide
.erreur
    moveq #-1,d0
    rts

; Exclusivement sur une banque déjà validée et inchangée.
NgRessourceRapide
    cmp.l 4(a0),d1
    bhs.s .erreur
    mulu #24,d1
    lea 12(a0,d1.l),a2
    movea.l a0,a1
    adda.l 16(a2),a1
    move.l 20(a2),d1
    moveq #0,d0
    rts
.erreur
    moveq #-1,d0
    rts

; A0 = base, D0.L = taille. Contrôle du conteneur puis des NGA1.
NgValideBanque
    movem.l d1-d5/a0-a3,-(sp)
    moveq #0,d1
    bsr NgRessource
    tst.l d0
    bmi.s .fin
    movea.l a0,a3
    move.l 4(a0),d5
    subq.w #1,d5
.suite
    movea.l a3,a0
    move.l d5,d1
    bsr NgRessourceRapide
    cmp.l #4,d1
    blo.s .autre
    cmp.l #$4e474131,(a1)
    bne.s .autre
    movea.l a1,a0
    move.l d1,d0
    bsr NgValideAnim
    tst.l d0
    bmi.s .fin
.autre
    dbra d5,.suite
    moveq #0,d0
.fin
    movem.l (sp)+,d1-d5/a0-a3
    rts

; Chargement GEMDOS en lecture seule. A0 = nom ASCIIZ, A1 = zone libre
; paire, D0.L = capacité. Conserver la scène active dans un autre tampon.
; D0.L = taille positive validée ou -1. Hors IRQ et avant la prise du MFP.
NgChargeBanque
    movem.l d3-d7/a2-a6,-(sp)
    move.l d0,d6
    movea.l a1,a5
    clr.w -(sp)
    move.l a0,-(sp)
    move.w #$3d,-(sp)
    trap #1
    addq.l #8,sp
    tst.l d0
    bmi .erreur
    move.w d0,d7
    moveq #-1,d5
    moveq #2,d0
    bsr .position
    cmp.l #12,d0
    blt.s .ferme
    cmp.l d6,d0
    bhi.s .ferme
    cmp.l #67108864,d0
    bhi.s .ferme
    move.l d0,d4
    moveq #0,d0
    bsr .position
    tst.l d0
    bne.s .ferme
    move.l a5,-(sp)
    move.l d4,-(sp)
    move.w d7,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    cmp.l d4,d0
    bne.s .ferme
    move.l d4,d5
.ferme
    move.w d7,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    tst.l d0
    bne.s .erreur
    move.l d5,d0
    bmi.s .erreur
    movea.l a5,a0
    bsr NgValideBanque
    tst.l d0
    bmi.s .erreur
    move.l d5,d0
    bra.s .fin
.erreur
    moveq #-1,d0
.fin
    movem.l (sp)+,d3-d7/a2-a6
    rts
.position
    move.w d0,-(sp)
    move.w d7,-(sp)
    clr.l -(sp)
    move.w #$42,-(sp)
    trap #1
    lea 10(sp),sp
    rts
