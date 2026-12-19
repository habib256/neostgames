    include "asm/ste/detect.i"

; Fenêtre basse résolution du STE. Même x et même source que NgScrollST.
; En début de VBL et en superviseur, a0 source paire, d0.w x (0..2*pas-320),
; d1.w pas source (multiple de 8, 160..664). Modifie d0-d2,a0-a1 et CCR.
; [D] NeoST 83f542e06, src/core/Shifter.cpp:496-518,2369,2481-2501.
NgScrollSTE
    move.w d0,d2
    and.w #$fff0,d2
    lsr.w #1,d2
    adda.w d2,a0
    lsr.w #1,d1
    sub.w #80,d1
    and.w #15,d0
    beq.s .registres
    ; Préchargement d'un groupe de quatre mots sur les phases 1..15.
    subq.w #4,d1
.registres
    lea $ffff8201.w,a1
    move.l a0,d2

    lsr.l #8,d2
    movep.w d2,0(a1)
    movep.w d2,4(a1)
    ; L'écriture des octets haut et médian efface l'octet bas.
    move.l a0,d2
    move.b d2,12(a1)
    move.b d2,8(a1)

    move.b d1,14(a1)
    move.b d0,$ffff8265.w
    rts
