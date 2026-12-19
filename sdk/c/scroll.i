; Adaptateurs m68k-elf GCC, appel indirect ou liaison d'objet.
; Sauver les registres non volatils modifiés par chaque implémentation.
    xdef ng_scroll_st,ng_scroll_ste
ng_scroll_st
    movem.l d2-d4,-(sp)
    move.l 16(sp),a0
    move.l 20(sp),a1
    move.w 26(sp),d0
    move.w 30(sp),d1
    move.w 34(sp),d2
    bsr NgScrollST
    movem.l (sp)+,d2-d4
    rts
ng_scroll_ste
    move.l d2,-(sp)
    move.l 8(sp),a0
    move.w 18(sp),d0
    move.w 22(sp),d1
    bsr NgScrollSTE
    move.l (sp)+,d2
    rts
