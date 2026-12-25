; Chargeur autonome en mode utilisateur. Le TOS réserve exactement la RAM
; de l'exécutable d'origine. Copier vers le haut avant de déplier sur place.
    include "tailles.i"
    ifnd ReserveDense
ReserveDense equ 0
    endc
Debut
    lea Debut(pc),a6
    move.l a6,a1
    adda.l #Fin-Debut,a1
    move.l a6,a2
    adda.l #Memoire-1024-ReserveDense,a2
    move.l a2,a5
    suba.l #Fin-Lance,a5
    move.l #(Fin-Flux)/2,d0
.haut
    move.w -(a1),-(a2)
    subq.l #1,d0
    bne.s .haut
    move.l a2,a0
    move.l a6,a1
    move.l #TailleFlux,d0
    jmp (a5)
Flux
    incbin "flux.bin"
    even
Lance
    ; a6 base du programme, a1 cible, a0 source. Le flux inclut la
    ; table de relogement du PRG après le texte et les données.
    ifd RASTERS
    ; Seule la décompression de ce flux interne accède au Shifter.
    ; XBIOS Supexec rétablit le mode utilisateur avant les relogements.
    lea .param(pc),a2
    movem.l a0-a1,(a2)
    move.l a6,-(sp)
    pea .deplie(pc)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    move.l (sp)+,a6
    bra.s .reprend
.param dc.l 0,0
.deplie
    movem.l d0-d7/a0-a6,-(sp)
    move.w $ffff8240.w,-(sp)
    movem.l .param(pc),a0-a1
    move.l a1,a6
    bsr Decompacte
    move.w (sp)+,$ffff8240.w
    movem.l (sp)+,d0-d7/a0-a6
    rts
.reprend
    else
    bsr Decompacte
    endc
    ifd PREDICTION
    lea TablePrediction(pc),a0
    move.l a6,a1
    bsr NgRestaurePredictions
    endc
    ifd LAYOUT
    ; Après les relogements stockés, dans la BSS que .nettoie va effacer.
    ifd PAIRS
    movea.l a6,a2
    adda.l #LayoutWork,a2
    bsr NgPairsInit
    else
    movea.l a6,a1
    adda.l #LayoutWork,a1
    endc
    include "layout.i"
    endc
    move.l a6,a0
    adda.l #TailleImage,a0
    move.l (a0)+,d1
    beq.s .nettoie
    move.l a6,a1
    adda.l d1,a1
.fixe
    move.l a6,d2
    add.l d2,(a1)
.suite
    moveq #0,d1
    move.b (a0)+,d1
    beq.s .nettoie
    cmp.b #1,d1
    beq.s .long
    adda.w d1,a1
    bra.s .fixe
.long
    adda.w #254,a1
    bra.s .suite
.nettoie
    ; Effacer aussi le décodeur en fin de BSS. La dernière boucle tient
    ; dans douze octets sur la pile. Retour à la pile TOS avant le saut.
    move.l a6,a0
    adda.l #TailleImage,a0
    move.l a6,a1
    adda.l #Memoire,a1
    lea Fin(pc),a2
    move.l -(a2),-(sp)
    move.l -(a2),-(sp)
    move.l -(a2),-(sp)
    jmp (sp)
STUB equ 1
    ifd DENSE
    include "dense.i"
    else
    include "pack.i"
    endc
    ifd PREDICTION
    include "prediction.i"
TablePrediction incbin "prediction.bin"
    endc
    ifd PAIRS
    include "pairs.i"
    endc
    ifd SPLIT
    include "interleave.i"
    endc
.boucle
    clr.w (a0)+
    cmpa.l a1,a0
    blo.s .boucle
    lea 12(sp),sp
    jmp (a6)
Fin
