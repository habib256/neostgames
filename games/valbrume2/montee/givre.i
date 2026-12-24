; La neige gagne la tour pendant que Bram traverse une porte. Une passe
; blanchit une ligne de pierre sur les 64 images du fût, sans tampon :
; environ 390 000 cycles, 25 000 si la ligne est entière. La traversée
; attend la dernière. Une porte reprise vers le bas ne change rien.
Gele
    cmp.w #12,Porte
    blo .fin
    move.l PasseSuite,d0
    bne.s .passes
    ; Niveau de la porte : on en sort au même étage, plus haut dans la tour.
    lea Paliers(pc),a0
    moveq #1,d1
    move.w Cote,d2
.niveau
    cmp.w (a0)+,d2
    blo.s .trouve
    addq.w #1,d1
    bra.s .niveau
.trouve
    cmp.w Niveau,d1
    bls .fin
    addq.w #1,Niveau
    move.w Niveau,d1
    bsr GeleDalles
    subq.w #2,d1
    add.w d1,d1
    lea DebutsPasses(pc),a0
    move.w (a0,d1.w),d1
    lea Passes,a0
    adda.w d1,a0
    move.l a0,PasseSuite
    rts
.passes
    move.l d0,a5
.une
    move.w (a5)+,d0
    bmi.s .fini
    lea Pilier,a4
    adda.w d0,a4
    lea Tons,a6
    adda.w (a5)+,a6
    move.l (a5)+,d0
    move.l (a5)+,d1
    move.l d0,d2
    and.l d1,d2
    addq.l #1,d2
    beq.s .entiere
    bsr.s Passe
    move.l a5,PasseSuite
.fin
    rts
.entiere
    moveq #1,d7             ; moitié gauche, puis droite
.moitie
    movem.l (a6)+,d0-d5/a0-a3
    move.l a4,-(sp)
    moveq #63,d6
.copie
    movem.l d0-d5/a0-a3,(a4)
    lea 2*Marche*80(a4),a4
    dbra d6,.copie
    move.l (sp)+,a4
    lea 40(a4),a4
    dbra d7,.moitie
    move.l a5,PasseSuite
    bra .une
.fini
    clr.l PasseSuite
    rts
; Cote à partir de laquelle une porte mène au niveau suivant.
Paliers dc.w 5*384,9*384,15*384,21*384,$7fff
    include "out/passes.i"

; D0/D1 = 64 bits de la ligne, A4 = ligne de la première image, A6 = ton.
Passe
    lea Etalon,a0
    moveq #31,d2
.haut
    add.l d0,d0
    scs (a0)
    move.b (a0)+,63(a0)
    dbra d2,.haut
    moveq #31,d2
.bas
    add.l d1,d1
    scs (a0)
    move.b (a0)+,63(a0)
    dbra d2,.bas
    lea Etalon,a1
    moveq #0,d0
    moveq #63,d6
.image
    lea Tours,a0
    move.l a6,a3
    move.l a4,a2
    moveq #9,d5
.groupe
    rept 16
    move.b (a0)+,d0
    move.b (a1,d0.w),d1
    add.b d1,d1
    addx.w d2,d2
    endr
    move.w d2,d1
    beq.s .rien
    swap d1
    move.w d2,d1
    rept 2
    move.l (a3)+,d3
    move.l (a2),d4
    eor.l d4,d3
    and.l d1,d3
    eor.l d4,d3
    move.l d3,(a2)+
    endr
    dbra d5,.groupe
    bra.s .suivante
.rien
    addq.l #8,a3
    addq.l #8,a2
    dbra d5,.groupe
.suivante
    addq.l #1,a1
    lea 2*Marche*80(a4),a4
    dbra d6,.image
    rts

; Les dalles empruntent, ligne à ligne, à la banque enneigée. Les runes et
; les fissures, plus bas, restent visibles. Conserve D1.
GeleDalles
    movem.l d1/d7,-(sp)
    subq.w #2,d1
    add.w d1,d1
    lea LotsDalles(pc),a5
    adda.w (a5,d1.w),a5
.lot
    move.b (a5)+,d0          ; style
    bmi.s .fin
    ext.w d0
    mulu #16*Epaisseur*112,d0
    moveq #0,d1
    move.b (a5)+,d1          ; ligne
    mulu #112,d1
    lea Dalles,a1
    lea 0(a1,d1.l),a0
    adda.l #3*16*Epaisseur*112,a0
    adda.l d1,a1
    adda.l d0,a1
    moveq #15,d7
.cran
    rept 28
    move.l (a0)+,(a1)+
    endr
    lea Epaisseur*112-112(a0),a0
    lea Epaisseur*112-112(a1),a1
    dbra d7,.cran
    bra.s .lot
.fin
    movem.l (sp)+,d1/d7
    rts
; 0 bronze, 1 fragile, 4 braise, 5 quartz, 6 monte-charge.
LotsDalles dc.w .deux-LotsDalles,.trois-LotsDalles,.quatre-LotsDalles,.cinq-LotsDalles
.deux   dc.b 0,0,1,0,-1
.trois  dc.b 0,1,1,1,4,0,5,0,6,0,-1
.quatre dc.b 0,2,0,8,0,9,1,8,1,9,4,8,4,9,5,8,5,9,-1
.cinq   dc.b 0,3,0,7,6,8,6,9,-1
    even

    section data
Passes incbin "out/passes.bin"
    even
Tons   incbin "out/tons.bin"
    section bss
PasseSuite ds.l 1
Etalon ds.b 128
    section text
