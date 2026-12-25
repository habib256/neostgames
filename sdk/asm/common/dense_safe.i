; Flux de tools/dense.rb lu dans un fichier. A0 source paire, D0.L taille
; exacte, A1 sortie, A4 fin exclusive attendue, A6 réserve paire distincte.
; D0.L = 0 ou -1. Sortie à jeter en cas d'erreur, même partiellement écrite.
; A6 préservé. Les autres registres et CCR sont libres.
NG_DENSE_BYTES equ 5408

    ifd NG_BANK
; NGB1 lu en entier. Comme NgRessource, avec en plus A3 destination,
; A4 fin exclusive attendue et A6 réserve. Ne jamais utiliser un index
; externe comme capacité du tampon de sortie.
NgDenseResource
    ; Protéger le répertoire et les autres entrées, même si le flux
    ; demandé lui-même ne chevauche ni la sortie ni la réserve.
    move.l a0,d2
    btst #0,d2
    bne.s .bad
    add.l d0,d2
    bcs.s .bad
    cmpa.l d2,a3
    bhs.s .reserve
    cmpa.l a0,a4
    bhi.s .bad
.reserve
    cmpa.l d2,a6
    bhs.s .index
    move.l a6,d3
    add.l #NG_DENSE_BYTES,d3
    bcs.s .bad
    cmpa.l d3,a0
    blo.s .bad
.index
    bsr NgRessource
    tst.l d0
    bne.s .return
    movea.l a1,a0
    move.l d1,d0
    movea.l a3,a1
    bra.s NgDenseSafe
.bad
    moveq #-1,d0
.return
    rts
    endc

NgDenseConsume macro
    lsl.l d1,d7
    sub.b d1,d6
    bpl.s .ready\@
    cmpa.l d3,a0
    bhs .error
    neg.b d6
    moveq #0,d0
    move.w (a0)+,d0
    lsl.l d6,d0
    or.l d0,d7
    neg.b d6
    add.b #16,d6
.ready\@
    endm

; D1 vient de la table. Après SWAP, le mot bas est la base de la
; plage et le premier octet est le nombre de bits supplémentaires.
; D4 reçoit la valeur non signée. Refuser 65 536, même pour la distance.
NgDenseValue macro
    moveq #0,d4
    move.w d1,d4
    swap d1
    lsr.w #8,d1
    beq.s .base\@
    move.l d7,d2
    swap d2
    moveq #16,d0
    sub.w d1,d0
    lsr.w d0,d2
    add.w d2,d4
    bcs .error
    NgDenseConsume
.base\@
    endm

NgDenseSafe
    movea.l a6,a2
    link a6,#-12
    move.l a1,-4(a6)
    move.l a4,-8(a6)
    move.l a0,d3
    move.l a2,d1
    or.l d3,d1
    or.l d0,d1
    btst #0,d1
    bne .error
    add.l d0,d3
    bcs .error
    cmpa.l a1,a4
    blo .error
    ; Exclure aussi les recouvrements accidentels entre les trois zones.
    cmpa.l d3,a1
    bhs.s .workspace
    cmpa.l a0,a4
    bhi .error
.workspace
    move.l a2,d1
    add.l #NG_DENSE_BYTES,d1
    bcs .error
    cmpa.l d3,a2
    bhs.s .dest
    cmpa.l d1,a0
    blo .error
.dest
    cmpa.l a4,a2
    bhs.s .setup
    cmpa.l d1,a1
    blo .error
.setup
    move.l d3,-12(a6)
    lea 4096(a2),a3
.block
    cmpa.l d3,a0
    bhs .error
    moveq #0,d0
    move.w (a0)+,d0
    beq .complete
    move.w d0,d1
    and.w #$7fff,d0
    beq .error
    cmp.w #16384,d0
    bhi .error
    move.l -8(a6),d2
    sub.l a1,d2
    cmp.l d0,d2
    blo .error
    lea (a1,d0.l),a4
    move.l d3,d2
    sub.l a0,d2
    tst.w d1
    bmi .raw
    ; Deux tables (144 + 16), puis le premier long du lecteur de bits.
    cmp.l #164,d2
    blo .error
    move.w #288,d2
    move.w #512,d3
    moveq #10,d6
    bsr .table
    moveq #32,d2
    move.w #128,d3
    moveq #8,d6
    bsr .table
    move.l -12(a6),d3
    moveq #16,d6
    move.l (a0)+,d7
.token
    move.l d7,d0
    swap d0
    lsr.w #4,d0
    and.w #$ffc,d0
    move.l (a2,d0.w),d1
    NgDenseConsume
    swap d1
    cmp.w #$ff00,d1
    blo.s .copy
    move.b d1,(a1)+
    cmpa.l a4,a1
    blo.s .token
    bra .padding
.copy
    NgDenseValue
    addq.l #2,d4
    move.l a4,d5
    sub.l a1,d5
    cmp.l d4,d5
    blo .error
    move.w d4,d5
    subq.w #3,d5
    move.l d7,d0
    swap d0
    lsr.w #6,d0
    and.w #$3fc,d0
    move.l (a3,d0.w),d1
    NgDenseConsume
    swap d1
    NgDenseValue
    move.l a1,d0
    sub.l -4(a6),d0
    cmp.l d4,d0
    blo .error
    ; L'historique englobe toutes les tranches déjà produites.
    movea.l a1,a5
    suba.l d4,a5
    ; Toute copie contient au moins trois octets. L'ordre est important
    ; pour les distances 1 et 2, où la source recouvre la destination.
    move.b (a5)+,(a1)+
    move.b (a5)+,(a1)+
.repeat
    move.b (a5)+,(a1)+
    dbra d5,.repeat
    cmpa.l a4,a1
    blo .token
.padding
    tst.l d7
    bne .error
    bra .block
.raw
    cmp.l d0,d2
    blo .error
    subq.w #1,d0
.literal
    move.b (a0)+,(a1)+
    dbra d0,.literal
    move.l a0,d0
    btst #0,d0
    beq .block
    ; La fin source est paire, l'octet de bourrage est encore lisible.
    tst.b (a0)+
    beq .block
    bra .error
.complete
    cmpa.l d3,a0
    bne .error
    cmpa.l -8(a6),a1
    bne .error
    moveq #0,d0
    bra.s .done
.error
    moveq #-1,d0
.done
    ; Une erreur peut provenir de .table.
    unlk a6
    rts

; D7 compte les entrées encore libres. Refuser les arbres trop pleins
; avant chaque écriture et les arbres incomplets avant la première lecture.
.table
    move.l a4,-(sp)
    lea 5120(a2),a4
    movea.l a4,a5
    move.w d2,d4
    lsr.w #1,d4
    subq.w #1,d4
.lengths
    move.b (a0)+,d0
    move.b d0,d1
    lsr.b #4,d0
    and.b #15,d1
    cmp.b d6,d0
    bhi .error
    cmp.b d6,d1
    bhi .error
    move.b d0,(a5)+
    move.b d1,(a5)+
    dbra d4,.lengths
    movea.l a2,a5
    cmp.w #32,d2
    bne.s .first
    movea.l a3,a5
.first
    move.w d3,d7
    add.w d7,d7
    moveq #1,d6
.length
    move.w d2,d4
    subq.w #1,d4
    moveq #0,d0
.symbol
    cmp.b (a4)+,d6
    bne.s .next
    sub.w d3,d7
    bcs .error
    ; Chaque entrée contient directement base, bits en plus et bits
    ; du code. Les bases n'excèdent pas $c001, d'où les littéraux $ffxx.
    cmp.w #32,d2
    beq.s .range
    cmp.w #256,d0
    bhs.s .range
    moveq #-1,d1
    move.b d0,d1
    swap d1
    move.w d6,d1
    bra.s .fill
.range
    moveq #31,d5
    and.w d0,d5
    lsl.w #2,d5
    move.l .bases(pc,d5.w),d1
    move.b d6,d1
.fill
    move.w d3,d5
    subq.w #1,d5
.entry
    move.l d1,(a5)+
    dbra d5,.entry
.next
    addq.w #1,d0
    dbra d4,.symbol
    suba.w d2,a4
    addq.w #1,d6
    lsr.w #1,d3
    bne.s .length
    tst.w d7
    bne .error
    movea.l (sp)+,a4
    rts
.bases
    dc.w 1,0,2,0,3,0,4,0
NgDenseWidth set 1
NgDenseBase set 5
    rept 14
    dc.w NgDenseBase,NgDenseWidth<<8,NgDenseBase+(1<<NgDenseWidth),NgDenseWidth<<8
NgDenseBase set NgDenseBase+(2<<NgDenseWidth)
NgDenseWidth set NgDenseWidth+1
    endr
