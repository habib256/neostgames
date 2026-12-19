; Une seule phase sur disque. Décaler deux mots consécutifs du même
; plan, puis recopier les 32 octets de raccord de chaque ligne.
FabriquePont
    lea Arches,a0
    moveq #0,d2
.phase
    lea PontBrut,a1
    moveq #45,d7
.ligne
    moveq #31,d6
.mot
    move.w (a1),d0
    swap d0
    move.w 8(a1),d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a0)+
    addq.l #2,a1
    dbra d6,.mot
    addq.l #8,a1
    lea -64(a0),a2
    ; Au pire 56 octets de décalage et 32 de lecture.
    rept 6
    move.l (a2)+,(a0)+
    endr
    dbra d7,.ligne
    addq.w #1,d2
    cmp.w #16,d2
    blo .phase
    rts

ChargeBande
    tst.w Couronne
    beq.s BanquePrete
    clr.w Couronne
    bra.s ChargeActeurs
ChargeRoi
    tst.w Couronne
    bne.s BanquePrete
    move.w #1,Couronne
ChargeActeurs
    ; Permutation réversible sans troisième copie des motifs.
    lea BanqueRaid,a0
    lea BanqueRoi,a1
    move.w #(FinRoi-BanqueRoi)/2-1,d0
.copie
    move.w (a0),d1
    move.w (a1),(a0)+
    move.w d1,(a1)+
    dbra d0,.copie
BanquePrete
    rts

; Chaque page mémorise les rectangles du dernier dessin. Le fond commun
; reste valide tant que la caméra ne bouge pas. Après un changement,
; une première page est produite normalement, puis copiée au premier
; réemploi de la même position. Pas de sauvegarde pendant une course.
PrepareFond
    bsr EffaceTir
    move.w Page,d0
    add.w d0,d0
    lea Vues,a1
    adda.w d0,a1
    lsl.w #2,d0
    lea Zones,a2
    adda.w d0,a2
    move.l Camera,d6
    cmp.l (a1),d6
    beq .stable
    move.l d6,(a1)
    clr.l (a2)
    clr.l 4(a2)
    clr.l 8(a2)
    clr.l 12(a2)
    tst.w Couronne
    beq.s .route
    move.l Dos,a0
    lea 84*160(a0),a0
    lea Intact,a1
    suba.l a6,a6
    moveq #115,d7
    bra CopieRoute
.route
    bsr PublieRoute
    move.l Camera,d6
    cmp.l VueFond,d6
    beq FinFond
    lea Vues,a1
    moveq #3,d7
    moveq #0,d0
.compte
    cmp.l (a1)+,d6
    bne .autre
    addq.w #1,d0
.autre
    dbra d7,.compte
    cmp.w #2,d0
    blo FinFond
    move.l d6,VueFond
    move.l Dos,a1
    lea 84*160(a1),a1
    lea Intact,a0
    moveq #115,d7
    suba.l a6,a6
    bra CopieRoute
.stable
    cmp.l VueFond,d6
    bne PublieRoute
    ifd EXTRA
    move.l a2,-(sp)
    bsr EffaceFigurants
    move.l (sp)+,a2
    endc
    move.l Dos,a0
    lea Intact,a1
    lea -84*160(a1),a1
    move.l a2,a6
    moveq #3,d7
ZoneMobile
    move.w (a6)+,d0
    move.w (a6)+,d1
    beq SuiteZone
    clr.w -2(a6)
    lea (a0,d0.w),a2
    lea (a1,d0.w),a3
    cmp.w #1,d1
    beq .orbe
    cmp.w #3,d1
    beq .roi
    moveq #47,d1
    cmp.w #152*160,d0
    blo.s .acteur
    ; Dernières lignes du vol. Ne jamais restaurer la page suivante.
    moveq #0,d1
    move.w #31999,d1
    sub.w d0,d1
    divu #160,d1
.acteur
    movem.l (a3),d2-d6/a4-a5
    movem.l d2-d6/a4-a5,(a2)
    movem.l 28(a3),d2-d4
    movem.l d2-d4,28(a2)
    lea 160(a2),a2
    lea 160(a3),a3
    dbra d1,.acteur
    bra SuiteZone
.orbe
    moveq #15,d1
.magie
    movem.l (a3),d2-d6/a4
    movem.l d2-d6/a4,(a2)
    lea 160(a2),a2
    lea 160(a3),a3
    dbra d1,.magie
    bra SuiteZone
.roi
    lea RoiArt,a4
    adda.w d0,a4
    lea FinRangRoi(pc),a5
BandeMobile
    move.w (a4)+,d0
    bmi SuiteZone
    lea (a0,d0.w),a2
    lea (a1,d0.w),a3
    move.w (a4)+,d1
    move.w (a4)+,d2
    move.w (a4)+,d3
RangMobile
    jmp (a5,d3.w)
    rept 20
    move.l (a3)+,(a2)+
    endr
FinRangRoi
    adda.w d2,a2
    adda.w d2,a3
    dbra d1,RangMobile
    bra BandeMobile
SuiteZone
    dbra d7,ZoneMobile
FinFond
    rts
