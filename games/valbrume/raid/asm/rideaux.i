    include "../../sdk/asm/common/wipe.i"

; -1 prépare la première vue dans Dos, 1..500 réserve cette page au
; SDK. La page précédente est celle du Shifter après la bascule VBL.
ArmeRideau
    ; Trois ou quatre pages selon l'écran : partir de la page présentée.
    move.l PagePubliee,a0
    move.l a0,PageRideau
    ifd CONTINENT
    ; Hors de la visite, les tables des rideaux et la quatrième page ont
    ; pu être remplacées par les banques du combat : suivre l'ordre
    ; développé une fois pour toutes au démarrage.
    tst.w PlanDemo
    bne.s .visite
    move.l #OrdreJeu,OrdreCourant
    move.w #1,EffetDemo
    rts
.visite
    move.l #OrdreRideau,OrdreCourant
    endc
    move.w PlanDemo,PlanEncres
    move.w IndexRideau,d0
    lea TablesRideau,a0
    adda.w d0,a0
    move.w #-1,CleArcher
    lea OrdreRideau,a1
    bsr NgWipeExpand
    move.w IndexRideau,d0
    add.w #250,d0
    cmp.w #FinRideaux-TablesRideau,d0
    blo.s .suivant
    moveq #0,d0
.suivant
    move.w d0,IndexRideau
    move.w #1,EffetDemo
    rts

; Douze pavés par VBL, environ 6 200 cycles avant la zone visible.
; La page source reste immobile jusqu'à la fin ou une entrée du joueur.
RideauVbl
    movem.l d0-d2/a0-a5,-(sp)
    move.l PageRideau,a0
    move.l Dos,a1
    ifd CONTINENT
    move.l OrdreCourant,a2
    else
    lea OrdreRideau,a2
    endc
    move.w EffetDemo,d0
    subq.w #1,d0
    moveq #12,d1
    bsr NgWipe
    addq.w #1,d0
    cmp.w #501,d0
    blo.s .pas
    moveq #0,d0
.pas
    move.w d0,EffetDemo
    movem.l (sp)+,d0-d2/a0-a5
    rts
