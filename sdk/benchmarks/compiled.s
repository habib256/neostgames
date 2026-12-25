NG_SYSTEME equ 1
NG_PAL equ 1
NG_SPRITE equ 1
NG_SPARSE equ 1
NG_TRACES equ 1
NG_BLITTER equ 1
NG_RESTORE equ 1
    section text
    include "include/asm/neost.i"

; Les deux références reçoivent le même pivot. Le cadrage vertical
; reste à la charge de l'appelant pour ces deux interfaces historiques.
DrawRef macro
    lea \2,a0
    lea \3,a1
    move.w (a6),d0
    move.w 2(a6),d1
\1
    sub.w #Px,d0
    sub.w #Py,d1
    mulu #160,d1
    adda.w d1,a0
    move.w #Groups,d1
    move.w #Height,d2
    bsr \4
End\1
    lea \2,a0
    bsr Verify
    endm

Restore macro
    lea PageC,a0
    lea Raw,a1
    move.w (a6),d0
    move.w 2(a6),d1
    bsr FastPose
    lea PageC,a0
    lea List,a2
\1
    lea Table\2,a4
    ifc '\2','Columns'
    move.w (a6),d0
    sub.w #Px,d0
    ifd NG_SPRITE_PAIRS
    and.w #14,d0
    else
    and.w #15,d0
    endc
    add.w d0,d0
    adda.w (a4,d0.w),a4
    endc
    move.w (a4)+,d7
    subq.w #1,d7
.loop\@
    move.w (a6),d0
    sub.w #Px,d0
    ifd NG_SPRITE_PAIRS
    ; Arrondir l'origine avant d'ajouter un décalage de bande impair.
    and.w #-2,d0
    endc
    add.w (a4)+,d0
    move.w (a4)+,d1
    add.w 2(a6),d1
    sub.w #Py,d1
    move.w (a4)+,d2
    move.w (a4)+,d3
    bsr NgTrace
    dbra d7,.loop\@
    lea Background,a1
Recorded\1
    bsr \3
End\1
    tst.w (a2)
    bne Echec
    lea PageC,a0
    bsr CheckRestore
    endm

Demarre
    NgEntreePAL Retour
    move.l #Vertical,$70.w
    move.w #119,d7
.wait
    stop #$2300
    dbra d7,.wait
    move.w #$2700,sr
Measure
    lea Cases,a6
    clr.w Index
Loop
    cmp.w #50,Index
    bhs.s Fast
    DrawRef Masked,PageA,Raw,Silhouette
    DrawRef Sparse,PageB,Compact,NgSparse
Fast
    lea PageC,a0
    lea Raw,a1
    move.w (a6),d0
    move.w 2(a6),d1
Compiled
    bsr FastPose
EndCompiled
    lea PageC,a0
    ifd InsideOnly
    lea Visible,a3
    move.w Index,d0
    tst.b (a3,d0.w)
    bne.s .visible
    ; Même les pixels de la partie visible doivent rester intacts.
    bsr CheckRestore
    bra Advance
.visible
    endc
    bsr Verify
    cmp.w #16,Index
    bhs Advance
    Restore Rect,Rect,NgRestaureTraces
    Restore Bands,Bands,NgRestaureTraces
    Restore Columns,Columns,NgRestaureTraces
    move.b #2,NgBlitterMode
    Restore BlitCols,Columns,NgBlitTraces
    tst.w NgBlitterLast
    beq.s Advance
Hardware
    nop
Advance
    move.w 4(a6),d0
    mulu #10,d0
    lea 6(a6,d0.l),a6
    addq.w #1,Index
    cmp.w #CasesCount,Index
    blo Loop
    ; Toute écriture hors de l'empreinte ou sur les gardes subsiste ici.
    lea Guard,a0
    move.w #(EndPages-Guard)/4-1,d0
.check
    cmp.l #$a55a55aa,(a0)+
    bne Echec
    dbra d0,.check
Succes
    nop
Echec
    NgSortiePAL
Retour
    rts
Vertical
    rte

Verify
    moveq #0,d6
    bra.s Compare
CheckRestore
    moveq #1,d6
Compare
    lea 4(a6),a3
    move.w (a3)+,d7
    beq.s .end
    subq.w #1,d7
.loop
    move.w (a3)+,d0
    lea (a0,d0.w),a4
    tst.w d6
    beq.s .drawn
    cmp.l #$a55a55aa,(a4)
    bne Echec
    cmp.l #$a55a55aa,4(a4)
    bne Echec
    addq.l #8,a3
    bra.s .next
.drawn
    cmpm.l (a3)+,(a4)+
    bne Echec
    cmpm.l (a3)+,(a4)+
    bne Echec
    move.l #$a55a55aa,-(a4)
    move.l #$a55a55aa,-(a4)
.next
    dbra d7,.loop
.end
    rts

    include "fast.i"
    section data
Raw incbin "masked"
Compact incbin "sparse"
Cases incbin "cases"
    ifd InsideOnly
Visible incbin "visible"
    even
    endc
TableRect incbin "Rect"
TableBands incbin "Bands"
TableColumns incbin "Columns"
Guard dcb.l 8,$a55a55aa
PageA dcb.l 8000,$a55a55aa
    dcb.l 8,$a55a55aa
PageB dcb.l 8000,$a55a55aa
    dcb.l 8,$a55a55aa
PageC dcb.l 8000,$a55a55aa
    dcb.l 8,$a55a55aa
Background dcb.l 8000,$a55a55aa
EndPages
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
EtatBlitter ds.b NG_BLITTER_BYTES
List ds.b NG_TRACE_BYTES
Index ds.w 1
