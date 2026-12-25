; Comparer les lignes entières au rendu hôte, puis vérifier les pages et
; leurs gardes après effacement des seules lignes attendues.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_CLIP equ 1
NG_SPRITE equ 1
NG_SPARSE equ 1
    section text
    include "include/asm/neost.i"

Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    moveq #119,d7
.wait
    stop #$2300
    dbra d7,.wait
    move.w #$2700,sr
    lea Pages,a0
    move.w #(EndPages-Pages)/4-1,d0
    move.l #$55aa1234,d1
.fill
    move.l d1,(a0)+
    dbra d0,.fill
    lea Cases,a4
    lea Expected,a5
Draw
    lea PageA,a0
    movea.l 8(a4),a1
    movem.w (a4),d0-d3
Masked
    bsr NgSpriteClip
EndMasked
    lea PageB,a0
    movea.l 12(a4),a1
    movem.w (a4),d0-d3
Sparse
    bsr NgSparseClip
EndSparse
    move.w 16(a4),d1
    lea PageA,a0
    lea PageB,a1
    adda.w d1,a0
    adda.w d1,a1
    move.w 18(a4),d0
    beq.s .next
    subq.w #1,d0
    move.l #$55aa1234,d1
.check
    move.l (a5)+,d2
    cmp.l (a0),d2
    bne Echec
    cmp.l (a1),d2
    bne Echec
    move.l d1,(a0)+
    move.l d1,(a1)+
    dbra d0,.check
.next
    lea 20(a4),a4
    cmpa.l #EndCases,a4
    blo Draw
    cmpa.l #EndExpected,a5
    bne Echec
    lea Pages,a0
    move.w #(EndPages-Pages)/4-1,d0
    move.l #$55aa1234,d1
.guards
    cmp.l (a0)+,d1
    bne Echec
    dbra d0,.guards
Succes
    nop
Echec
    NgSortiePAL
Retour
    rts
Vertical
    rte
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Pages ds.b 32000
PageA ds.b 32000
    ds.b 32000
PageB ds.b 32000
    ds.b 32000
EndPages
