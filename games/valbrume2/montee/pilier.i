; Les 64 images du fût, 48 lignes de 160 pixels chacune, soit 245 760
; octets et six secondes de calcul. Une colonne d'écran garde partout le
; même éclairage : préparer pour elle les deux longs de plans de chaque
; gris, sur les quatre lignes de la trame, puis dérouler la pierre.
; Pilier doit être vide. Détruit tous les registres.
PreparePilier
    lea Pilier,a4
    lea Teintes,a6
    moveq #0,d7             ; colonne
.colonne
    ; Bit de cette colonne dans son groupe de seize pixels.
    move.w d7,d0
    and.w #15,d0
    moveq #0,d6
    move.w #$8000,d6
    lsr.w d0,d6
    lea Nuancier,a0
    moveq #63,d5
.nuance
    move.b (a6)+,d0
    moveq #0,d1
    moveq #0,d2
    btst #0,d0
    beq.s .un
    move.w d6,d1
.un
    swap d1
    btst #1,d0
    beq.s .deux
    move.w d6,d1
.deux
    btst #2,d0
    beq.s .trois
    move.w d6,d2
.trois
    swap d2
    btst #3,d0
    beq.s .quatre
    move.w d6,d2
.quatre
    move.l d1,(a0)+
    move.l d2,(a0)+
    dbra d5,.nuance
    move.w d7,d0
    lsr.w #4,d0
    lsl.w #3,d0
    lea (a4,d0.w),a2
    lea Tours,a0
    moveq #0,d4
    move.b (a0,d7.w),d4
    lea Nuancier+64,a3
    lea Nuancier+320,a5
    moveq #63,d5
    moveq #0,d0
.cran
    move.w d4,d1
    mulu #48,d1
    lea Roche,a1
    adda.l d1,a1
    moveq #11,d3
.quatreLignes
    move.b (a1)+,d0
    move.l -64(a3,d0.w),d1
    or.l d1,(a2)+
    move.l -60(a3,d0.w),d1
    or.l d1,(a2)
    lea 76(a2),a2
    move.b (a1)+,d0
    move.l 64(a3,d0.w),d1
    or.l d1,(a2)+
    move.l 68(a3,d0.w),d1
    or.l d1,(a2)
    lea 76(a2),a2
    move.b (a1)+,d0
    move.l -64(a5,d0.w),d1
    or.l d1,(a2)+
    move.l -60(a5,d0.w),d1
    or.l d1,(a2)
    lea 76(a2),a2
    move.b (a1)+,d0
    move.l 64(a5,d0.w),d1
    or.l d1,(a2)+
    move.l 68(a5,d0.w),d1
    or.l d1,(a2)
    lea 76(a2),a2
    dbra d3,.quatreLignes
    addq.w #1,d4
    and.w #63,d4
    dbra d5,.cran
    addq.w #1,d7
    cmp.w #160,d7
    blo .colonne
    rts

    section data
Roche   incbin "out/roche.bin"
Teintes incbin "out/teintes.bin"
Tours   incbin "out/tours.bin"
    even
    section bss
Nuancier ds.l 128
    section text
