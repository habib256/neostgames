; Extension facultative de NgEntreePAL / NgSortiePAL. Un seul propriétaire.
; EtatExtensions est pair, indépendant des 64 octets historiques.
    ifnd NG_SYSTEME
    fail "NG_RESTORE requires NG_SYSTEME"
    endc
    ifnd NG_PAL
    fail "NG_RESTORE requires NG_PAL"
    endc
    include "asm/ste/detect.i"
NG_RESTORE_DMA equ 0
NG_RESTORE_BLITTER equ 4
NG_RESTORE_STE equ 8
NG_RESTORE_LOW equ 9
NG_RESTORE_WIDTH equ 10
NG_RESTORE_SHIFT equ 11
NG_RESTORE_VECTOR equ 12
NG_RESTORE_MASK equ 16
NG_RESTORE_IKBD equ 17
NG_RESTORE_BYTES equ 18

NgRestoreInit
    clr.l EtatExtensions+NG_RESTORE_DMA
    clr.l EtatExtensions+NG_RESTORE_BLITTER
    clr.b EtatExtensions+NG_RESTORE_IKBD
    bsr NgEstSTE
    move.b d0,EtatExtensions+NG_RESTORE_STE
    beq.s .fin
    move.b $ffff820d.w,EtatExtensions+NG_RESTORE_LOW
    move.b $ffff820f.w,EtatExtensions+NG_RESTORE_WIDTH
    move.b $ffff8265.w,EtatExtensions+NG_RESTORE_SHIFT
    clr.b $ffff820f.w
    clr.b $ffff8265.w
.fin
    rts

; À appeler une seule fois après installation de la VBL.
    ifd NG_IKBD
NgRestoreIkbd macro
    NgBrancheIkbd EtatExtensions+NG_RESTORE_VECTOR,EtatExtensions+NG_RESTORE_MASK,\1
    st EtatExtensions+NG_RESTORE_IKBD
    endm
    endc

; Armer seulement après détection et sauvegarde par le pilote concerné.
NgRestoreDma macro
    move.l #\1,EtatExtensions+NG_RESTORE_DMA
    endm
NgRestoreBlitter macro
    move.l #\1,EtatExtensions+NG_RESTORE_BLITTER
    endm

; SR=$2700. Désarmer avant chaque rappel. Le pilote détient son tampon.
NgRestoreRelease
    move.l EtatExtensions+NG_RESTORE_DMA,d0
    beq.s .blitter
    clr.l EtatExtensions+NG_RESTORE_DMA
    movea.l d0,a0
    jsr (a0)
.blitter
    move.l EtatExtensions+NG_RESTORE_BLITTER,d0
    beq.s .ikbd
    clr.l EtatExtensions+NG_RESTORE_BLITTER
    movea.l d0,a0
    jsr (a0)
.ikbd
    ifd NG_IKBD
    tst.b EtatExtensions+NG_RESTORE_IKBD
    beq.s .fin
    clr.b EtatExtensions+NG_RESTORE_IKBD
    NgDebrancheIkbd EtatExtensions+NG_RESTORE_VECTOR,EtatExtensions+NG_RESTORE_MASK
    endc
.fin
    rts

; Écrire l'octet bas après les deux octets hauts rendus par RendSysteme.
NgRestoreVideo
    tst.b EtatExtensions+NG_RESTORE_STE
    beq.s .fin
    move.b EtatExtensions+NG_RESTORE_WIDTH,$ffff820f.w
    move.b EtatExtensions+NG_RESTORE_SHIFT,$ffff8265.w
    move.b EtatExtensions+NG_RESTORE_LOW,$ffff820d.w
.fin
    rts
