; Un état par emplacement de banque. Base, descripteur résident, génération.
NG_ASSET_BYTES equ 12
    ifd NG_ASSET_LOG
NG_ASSET_LOG_BYTES equ 4+4*NG_ASSET_COUNT
    endc

; A0 = nom, A1 = zone libre, D0.L = capacité, A2 = état vide,
; A3 = descripteur produit par NgAssetTables. GEMDOS hors interruption.
NgAssetLoad
    tst.l (a2)
    bne NgAssetError
    move.l a1,d1
    btst #0,d1
    bne NgAssetError
    cmp.l (a3),d0
    blo NgAssetError
    move.l a1,-(sp)
    bsr NgChargeBanque
    movea.l (sp)+,a0
    tst.l d0
    bmi NgAssetError
    bra.s NgAssetBind

; A0 = NGB1 déjà en RAM, D0.L = longueur exacte. A2, A3 comme ci-dessus.
NgAssetOpen
    tst.l (a2)
    bne NgAssetError
    move.l a0,d1
    btst #0,d1
    bne NgAssetError
    move.l d0,-(sp)
    bsr NgValideBanque
    move.l (sp)+,d1
    tst.l d0
    bmi NgAssetError
    move.l d1,d0

; Les deux entrées ont déjà validé le répertoire et les animations.
; CRC32 IEEE réfléchi, deux demi-octets par tour.
NgAssetBind
    cmp.l (a3),d0
    bne NgAssetError
    move.w 6(a0),d1
    cmp.w 10(a3),d1
    bne NgAssetError
    movea.l a0,a1
    lea NgAssetCrc(pc),a4
    moveq #-1,d1
    moveq #0,d2
.loop
    move.b (a1)+,d2
    eor.b d2,d1
    rept 2
    move.w d1,d3
    and.w #15,d3
    lsl.w #2,d3
    lsr.l #4,d1
    move.l (a4,d3.w),d3
    eor.l d3,d1
    endr
    subq.l #1,d0
    bne.s .loop
    not.l d1
    cmp.l 4(a3),d1
    bne.s NgAssetError
    addq.l #1,8(a2)
    bne.s .publish
    addq.l #1,8(a2)
.publish
    ifd NG_ASSET_STATS
    move.l (a3),d1
    add.l d1,NgAssetLive
    move.l NgAssetLive,d1
    cmp.l NgAssetPeak,d1
    bls.s .known
    move.l d1,NgAssetPeak
.known
    endc
    move.l a3,4(a2)
    move.l a0,(a2)
    move.l 8(a2),d3
    moveq #0,d0
    rts
NgAssetError
    moveq #-1,d0
    rts
NgAssetCrc
    dc.l $00000000,$1db71064,$3b6e20c8,$26d930ac
    dc.l $76dc4190,$6b6b51f4,$4db26158,$5005713c
    dc.l $edb88320,$f00f9344,$d6d6a3e8,$cb61b38c
    dc.l $9b64c2b0,$86d3d2d4,$a00ae278,$bdbdf21c

; A2 = état, D3.L = génération reçue à l'ouverture. Une scène à la fois.
; D0.L = identifiant global, D1.L = type attendu, D2.L = bit de scène.
; Succès : A1 = données, D1.L = taille, D0.L = 0. Conserver A2 et D2-D3.
NgAssetGet
    tst.l (a2)
    beq NgAssetError
    cmp.l 8(a2),d3
    bne NgAssetError
    tst.l d2
    beq NgAssetError
    move.l d2,d4
    subq.l #1,d4
    and.l d2,d4
    bne NgAssetError
    movea.l 4(a2),a3
    ; D4 est nul après le contrôle du bit unique.
    move.w 8(a3),d4
    move.l d0,d5
    sub.l d4,d5
    move.w 10(a3),d4
    cmp.l d4,d5
    bhs NgAssetError
    move.w d5,d4
    lsl.w #3,d4
    lea 12(a3,d4.w),a3
    cmp.l (a3),d1
    bne NgAssetError
    ifd NG_ASSET_LOG
    lea NgAssetUses,a1
    lsl.w #2,d0
    or.l d2,4(a1,d0.w)
    endc
    move.l 4(a3),d0
    and.l d2,d0
    beq NgAssetError
    movea.l (a2),a0
    move.l d5,d1
    move.l a2,-(sp)
    bsr NgRessourceRapide
    movea.l (sp)+,a2
    rts

; Refuser la libération tant qu'un lecteur matériel peut référencer la banque.
NgAssetRelease
    tst.l (a2)
    beq NgAssetError
    cmp.l 8(a2),d3
    bne NgAssetError
    ifd NG_DMA
    tst.b NgDmaReady
    beq.s .idle
    btst #0,$ffff8901.w
    bne NgAssetError
.idle
    endc
    ifd NG_BLITTER
    bsr NgBlitWait
    endc
    ifd NG_ASSET_STATS
    movea.l 4(a2),a3
    move.l (a3),d1
    sub.l d1,NgAssetLive
    endc
    clr.l (a2)
    clr.l 4(a2)
    moveq #0,d0
    rts
