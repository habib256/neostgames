CopieRoute
    include "../../sdk/asm/common/copie.i"

Panorama
    move.l Dos,a0
    moveq #3,d6
    ifd RAID
    ifnd CONTINENT
    tst.w ValCharge
    beq.s .toutes
    endc
    tst.w Port
    bne.s .toutes
    moveq #2,d6
.toutes
    endc
    suba.l a6,a6
.page
    lea Horizon,a1
    moveq #83,d7
    bsr CopieRoute
    lea 116*160(a0),a0
    dbra d6,.page
    rts

; Les bandes du pont et du muret se répètent tous les 128 pixels.
; Charger deux moitiés de travée une fois puis les afficher en alternance.
    ifnd RAID
Travee
    move.w d0,d1
    and.w #15,d1
    mulu d2,d1
    adda.l d1,a1
    and.w #112,d0
    lsr.w #1,d0
    lea (a1,d0.w),a2
    eori.w #32,d0
    adda.w d0,a1
.ligne
    movem.l (a2),d0-d5/a3-a4
    movem.l d0-d5/a3-a4,(a0)
    movem.l d0-d5/a3-a4,64(a0)
    movem.l d0-d5/a3-a4,128(a0)
    movem.l (a1),d0-d5/a3-a4
    movem.l d0-d5/a3-a4,32(a0)
    movem.l d0-d5/a3-a4,96(a0)
    lea 96(a1),a1
    lea 96(a2),a2
    lea 160(a0),a0
    dbra d7,.ligne
    rts
    endc

PublieRoute
    ifd RAID
    tst.w PlanDemo
    bne.s .demo
    jsr RestituePont
.demo
    endc
    move.l Dos,a0
    lea 84*160(a0),a0
    move.l Camera,d6
    move.l d6,d0
    lsr.l #2,d0
    ifd RAID
    ifnd CONTINENT
    cmp.w #2,Port
    beq.s .talus
    tst.w EnMer
    bne.s .talus
    endc
    jsr AffichePignons
    ifnd CONTINENT
    bra.s .arches
.talus
    moveq #39,d7
    bsr AfficheTalus
.arches
    endc
    else
    lea Village,a1
    move.w d0,d1
    and.w #15,d1
    mulu #11520,d1
    adda.l d1,a1
    and.w #240,d0
    lsr.w #1,d0
    adda.w d0,a1
    move.w #128,a6
    moveq #39,d7
    bsr CopieRoute
    endc
    move.w d6,d0
    lsr.w #1,d0
    lea Arches,a1
    ifd RAID
    tst.w PlanDemo
    beq.s .phase
    jsr PontDemo
    bra.s .rive
.phase
    bsr PontCompact
.rive
    else
    move.w #4416,d2
    moveq #45,d7
    bsr Travee
    endc
    move.l d6,d0
    add.l d0,d0
    divu #3,d0
    ifd RAID
    bsr AfficheRive
    else
    lea Berges,a1
    move.w d0,d1
    and.w #15,d1
    mulu #5408,d1
    adda.l d1,a1
    and.w #496,d0
    lsr.w #1,d0
    adda.w d0,a1
    move.w #256,a6
    moveq #12,d7
    bsr CopieRoute
    endc
    move.w d6,d0
SolRoute
    lea Muret,a1
    ifd RAID
    move.w d0,d1
    and.w #15,d1
    mulu #1088,d1
    adda.l d1,a1
    moveq #16,d7
    bsr TraveeCompacte
    else
    move.w #1632,d2
    moveq #16,d7
    bsr Travee
    endc
    lea Ancien,a3
    adda.w Page,a3
    rts

    ifd RAID
; Une demi-travée de 32 octets se compose de quatre groupes planaires.
; Si elle traverse la fin de la ligne, le deuxième MOVEM charge les
; registres restants au début de la même ligne. Aucun accès hors tampon.
DemiPont macro
    ifle \1-32
    movem.l \1(a1),d0-d5/a3-a4
    endc
    ifeq \1-40
    movem.l 40(a1),d0-d5
    movem.l (a1),a3-a4
    endc
    ifeq \1-48
    movem.l 48(a1),d0-d3
    movem.l (a1),d4-d5/a3-a4
    endc
    ifeq \1-56
    movem.l 56(a1),d0-d1
    movem.l (a1),d2-d5/a3-a4
    endc
    movem.l d0-d5/a3-a4,\2(a0)
    movem.l d0-d5/a3-a4,64+\2(a0)
    ifeq \2
    movem.l d0-d5/a3-a4,128(a0)
    endc
    endm

BouclePont macro
.ligne\@
    DemiPont \1,0
    DemiPont \2,32
    lea 64(a1),a1
    lea 160(a0),a0
    dbra d7,.ligne\@
    rts
    endm

; Un seul aiguillage pour les 46 lignes. d6 garde la caméra de la rive.
PontCompact
    move.w d0,d1
    and.w #15,d1
    mulu #2944,d1
    adda.l d1,a1
    moveq #45,d7
TraveeCompacte
    and.w #112,d0
    lsr.w #3,d0
    lea .table(pc),a2
    move.w (a2,d0.w),d0
    jmp (a2,d0.w)
.table
    dc.w .p0-.table,.p1-.table,.p2-.table,.p3-.table
    dc.w .p4-.table,.p5-.table,.p6-.table,.p7-.table
.p0
    BouclePont 0,32
.p1
    BouclePont 8,40
.p2
    BouclePont 16,48
.p3
    BouclePont 24,56
.p4
    BouclePont 32,0
.p5
    BouclePont 40,8
.p6
    BouclePont 48,16
.p7
    BouclePont 56,24
    endc
