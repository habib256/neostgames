; Huit actions logiques. Les 128 premiers octets restent le tableau de
; touches brutes de NgReceptionIkbd, utilisable aussi pour les raccourcis.
NG_INPUT_PACKET   equ 128
NG_INPUT_STICK    equ 129
NG_INPUT_HELD     equ 130
NG_INPUT_HITS     equ 131
NG_INPUT_KEYBOARD equ 132
NG_INPUT_COUNTS   equ 133
NG_INPUT_MAP      equ 142
NG_INPUT_BYTES    equ NG_INPUT_MAP+128

; A0 = état pair, A1 = couples (scancode, bit), D0.W = nombre de couples.
; Construire l'index hors interruption. Zéro signifie touche non affectée.
NgInputInit
    movea.l a0,a2
    move.w #NG_INPUT_BYTES/2-1,d1
.clear
    clr.w (a2)+
    dbra d1,.clear
    ; Les relâchements $fd..$ff sont des en-têtes de paquet IKBD.
    cmp.w #$7c,d0
    bhi.s .bad
    subq.w #1,d0
    bmi.s .done
    lea NG_INPUT_MAP(a0),a2
    moveq #0,d1
.bind
    move.b (a1)+,d1
    beq.s .bad
    cmp.b #$7c,d1
    bhi.s .bad
    tst.b (a2,d1.w)
    bne.s .bad
    move.b (a1)+,d2
    cmp.b #7,d2
    bhi.s .bad
    addq.b #1,d2
    move.b d2,(a2,d1.w)
    dbra d0,.bind
.done
    moveq #0,d0
    rts
.bad
    moveq #-1,d0
    rts

; Les deux décodeurs sont appelés en série par la même IRQ. Compter les
; touches par action permet de relâcher une touche sans perdre ses alias.
NgInputKey
    movem.l d1/a1,-(sp)
    bclr #7,d0
    seq d1
    cmp.b (a0,d0.w),d1
    beq.s .done
    move.b d1,(a0,d0.w)
    lea NG_INPUT_MAP(a0),a1
    moveq #0,d1
    move.b (a1,d0.w),d1
    beq.s .done
    subq.w #1,d1
    lea NG_INPUT_COUNTS(a0),a1
    tst.b (a0,d0.w)
    beq.s .up
    addq.b #1,(a1,d1.w)
    bset d1,NG_INPUT_KEYBOARD(a0)
    bra.s NgInputMerge
.up
    subq.b #1,(a1,d1.w)
    bne.s .done
    bclr d1,NG_INPUT_KEYBOARD(a0)
    bra.s NgInputMerge
.done
    movem.l (sp)+,d1/a1
    rts

NgInputStick
    movem.l d1/a1,-(sp)
    and.b #$8f,d0
    move.b d0,NG_INPUT_STICK(a0)
NgInputMerge
    move.b NG_INPUT_STICK(a0),d0
    or.b NG_INPUT_KEYBOARD(a0),d0
    move.b NG_INPUT_HELD(a0),d1
    move.b d0,NG_INPUT_HELD(a0)
    not.b d1
    and.b d1,d0
    or.b d0,NG_INPUT_HITS(a0)
    movem.l (sp)+,d1/a1
    rts

; L'état courant et les fronts forment un seul mot. Vider uniquement les
; fronts, sans remonter les anciennes directions du paquet de tir.
NgInputRead
    move.w sr,-(sp)
    ori.w #$0700,sr
    move.w NG_INPUT_HELD(a0),d2
    clr.b NG_INPUT_HITS(a0)
    move.w (sp)+,sr
    move.w d2,d1
    lsr.w #8,d1
    and.w #$ff,d2
    rts

NgInputReceive macro
    NgReceptionIkbd \1,\1+NG_INPUT_PACKET,\1+NG_INPUT_STICK,,NgInputKey,,NgInputStick
    endm
