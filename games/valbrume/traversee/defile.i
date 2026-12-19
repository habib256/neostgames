CopieRoute
    include "../../sdk/asm/common/copie.i"

Panorama
    move.l Dos,a0
    moveq #3,d6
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
    ifd RAID
    adda.w a6,a1
    adda.w a6,a2
    else
    lea 96(a1),a1
    lea 96(a2),a2
    endc
    lea 160(a0),a0
    dbra d7,.ligne
    rts

PublieRoute
    move.l Dos,a0
    lea 84*160(a0),a0
    move.l Camera,d6
    move.l d6,d0
    lsr.l #2,d0
    ifd RAID
    moveq #39,d7
    bsr AfficheTalus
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
    move.w #88,a6
    move.w #4048,d2
    else
    move.w #4416,d2
    endc
    moveq #45,d7
    bsr Travee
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
    lea Muret,a1
    ifd RAID
    move.w #96,a6
    endc
    move.w #1632,d2
    moveq #16,d7
    bsr Travee
    lea Ancien,a3
    adda.w Page,a3
    rts
