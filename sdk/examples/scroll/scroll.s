    section text
    pea Essai(pc)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    clr.w -(sp)
    trap #1

    include "../../asm/st/scroll.i"
    include "../../asm/ste/scroll.i"
    ifd AVEC_C
    include "../../c/scroll.i"
CameraC
    incbin "out/camera.bin"
    even
    endc

Vbl
    move.w #37,-(sp)
    trap #14
    addq.l #2,sp
    rts

Essai
    movem.l d2-d7/a2-a6,-(sp)
    move.b $ffff8260.w,d0
    and.b #3,d0
    bne Retour
    bsr NgEstSTE
    move.w d0,d7
    move.b $ffff8201.w,Ancien
    move.b $ffff8203.w,Ancien+1
    tst.w d7
    beq.s .palette
    move.b $ffff820d.w,Ancien+2
    move.b $ffff820f.w,Ancien+3
    move.b $ffff8265.w,Ancien+4
.palette
    lea $ffff8240.w,a0
    movem.l (a0),d0-d4/a1-a3
    movem.l d0-d4/a1-a3,Couleurs
    movem.l Palette,d0-d4/a1-a3
    movem.l d0-d4/a1-a3,(a0)
    move.l #Pages+255,d5
    clr.b d5
    move.w #2,PagesRestantes
    moveq #0,d6
.boucle
    ; La version ST prépare la page cachée puis la publie.
    ; La version STE recadre directement le panorama pendant le retour vertical.
    tst.w d7
    beq.s .dessin
    bsr Vbl
.dessin
    ifd AVEC_C
    lea ng_scroll_st(pc),a0
    tst.w d7
    beq.s .choix
    lea ng_scroll_ste(pc),a0
.choix
    move.l d6,d0
    and.l #63,d0
    move.l d6,d1
    btst #6,d1
    beq.s .avant
    moveq #64,d1
    sub.l d0,d1
    move.l d1,d0
.avant
    move.l #200,-(sp)
    move.l #192,-(sp)
    move.l d0,-(sp)
    move.l d5,-(sp)
    pea Panorama
    move.l a0,-(sp)
    bsr CameraC
    lea 24(sp),sp
    else
    lea Panorama,a0
    move.l d5,a1
    move.w d6,d0
    and.w #63,d0
    btst #6,d6
    beq.s .avant
    neg.w d0
    add.w #64,d0
.avant
    move.w #192,d1
    move.w #200,d2
    tst.w d7
    beq.s .st
    bsr NgScrollSTE
    bra.s .avance
.st
    bsr NgScrollST
    endc
    tst.w d7
    bne.s .avance
    bsr Vbl
    move.l d5,d0
    lsr.l #8,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    subq.w #1,PagesRestantes
    bmi.s .pair
    add.l #32000,d5
    bra.s .avance
.pair
    sub.l #64000,d5
    move.w #2,PagesRestantes
.avance
    addq.w #1,d6
    cmp.w #128,d6
    blo .boucle
    bsr Vbl
    move.b Ancien,$ffff8201.w
    move.b Ancien+1,$ffff8203.w
    tst.w d7
    beq.s .fin
    move.b Ancien+2,$ffff820d.w
    move.b Ancien+3,$ffff820f.w
    move.b Ancien+4,$ffff8265.w
.fin
    movem.l Couleurs,d0-d4/a1-a3
    movem.l d0-d4/a1-a3,$ffff8240.w
    bsr Vbl
Retour
    movem.l (sp)+,d2-d7/a2-a6
    rts

    section data
Palette
    dc.w $001,$112,$123,$235,$346,$457,$567,$777
    dc.w $212,$422,$632,$743,$754,$765,$776,$667
Panorama
    incbin "out/panorama.dat"
    section bss
Ancien ds.b 6
Couleurs ds.b 32
PagesRestantes ds.w 1
Pages ds.b 96256
    end
