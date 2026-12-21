; A0 ancre, A1 liste des groupes masqués, puis des groupes opaques.
; D0-D1/D7 et A1-A2 libres. Le même lecteur sert aux dessins du roi
; en GEMDOS et aux calques du second disque.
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
