; A0 ancre, A1 listes de groupes. D0-D1/D7 et A1-A2 libres.
    ifd RoiCompact
; Quatre listes selon les paires de plans à colorer, puis trois selon
; la longueur des plages opaques. L'ordre des calques reste inchangé.
PaireRoi macro
    ifeq \1
    and.l d0,(a2)+
    else
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endc
    endm
ListeRoi macro
    move.w (a1)+,d7
    bmi.s .fin\@
.bloc\@
    move.w (a1)+,d0
    lea (a0,d0.w),a2
    ifeq \1
    move.l (a1)+,d0
    PaireRoi \2
    PaireRoi \3
    else
    rept 2*\1
    move.l (a1)+,(a2)+
    endr
    endc
    dbra d7,.bloc\@
.fin\@
    endm
PeintCalque
    ListeRoi 0,0,0
    ListeRoi 0,1,0
    ListeRoi 0,0,1
    ListeRoi 0,1,1
    ListeRoi 1
    ListeRoi 2
    ListeRoi 3
    rts
    else
; Le second disque garde son lecteur et le format des banques marines.
PeintCalque
    move.w (a1)+,d7
    bmi.s .pleins
.masque
    move.w (a1)+,d0
    lea (a0,d0.w),a2
    move.w (a1)+,d0
    swap d0
    move.w -2(a1),d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a1)+,d1
    move.l d1,(a2)+
    endr
    dbra d7,.masque
.pleins
    move.w (a1)+,d7
    bmi.s .fin
.opaque
    move.w (a1)+,d0
    lea (a0,d0.w),a2
    move.l (a1)+,(a2)+
    move.l (a1)+,(a2)
    dbra d7,.opaque
.fin
    rts
    endc
