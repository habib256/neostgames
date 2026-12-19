; A0 = écran + 2 * plan, A1 = liste de positions Y*320+X, D7.W = nombre - 1.
; Chaque mot non signé décrit un pixel déjà cadré (0..63999).
; Détruit D0-D2, D7, A1-A2 et CCR. Aucune allocation.
; Environ 100 cycles/point sur 68000 hors contention et interruptions.
NgCloud
    lea .masques(pc),a2
.point
    move.w (a1)+,d0
    move.w d0,d1
    and.w #15,d1
    add.w d1,d1
    move.w (a2,d1.w),d2
    lsr.w #1,d0
    and.w #$7ff8,d0
    or.w d2,(a0,d0.w)
    dbra d7,.point
    rts
.masques
    dc.w $8000,$4000,$2000,$1000,$800,$400,$200,$100
    dc.w $80,$40,$20,$10,8,4,2,1
