; « Orbite de cuivre » — composition originale pour trois voix YM2149.
; PAL 50 Hz, 125 BPM. Seize mesures de 96 VBL, boucle de 30,72 secondes.
; Appels en superviseur, sérialisés avec tout autre accès au PSG.
; Détruit D0-D6/A0-A3 et CCR. Aucune allocation. État de 16 octets dans
; le segment texte modifiable du PRG, alignement pair. Aucun registre de
; port touché, R7 conserve les directions. R11-R13 restent inchangés.
    even
VibeMusicStart
    lea $ffff8800.w,a0
    lea VmEtat(pc),a1
    clr.l (a1)+
    moveq #0,d0
.sauve
    move.b d0,(a0)
    move.b (a0),(a1)+
    addq.w #1,d0
    cmpi.w #11,d0
    bne.s .sauve
    rts

VibeMusicStop
    lea $ffff8800.w,a0
    lea VmEtat+4(pc),a1
    moveq #0,d0
.rend
    move.b d0,(a0)
    move.b (a1)+,2(a0)
    addq.w #1,d0
    cmpi.w #11,d0
    bne.s .rend
    rts

VibeMusicTick
    lea $ffff8800.w,a0
    lea VmEtat(pc),a1
    move.w (a1),d0              ; position dans la double croche, 0 à 5
    move.w 2(a1),d1             ; pas absolu, 0 à 255
    addq.w #1,(a1)
    cmpi.w #5,d0
    bne.s .joue
    clr.w (a1)
    addq.b #1,3(a1)
.joue
    move.w d1,d2
    lsr.w #4,d2
    ifd COLLECTION
    ; Quatre mesures de batterie, la dernière avec une relance.
    move.w d2,d5
    and.w #3,d5
    lsl.w #5,d5
    else
    lea VmSuite(pc),a2
    move.b (a2,d2.w),d2
    endc
    lsl.w #6,d2
    andi.w #15,d1
    add.w d1,d1
    add.w d1,d2
    lea VmAccords(pc),a2
    move.w (a2,d2.w),d3
    move.w 32(a2,d2.w),d4
    lea VmImpact(pc),a2
    ifd COLLECTION
    adda.w d5,a2
    endc
    move.w (a2,d1.w),d5
    lea VmRythme(pc),a2
    adda.w d5,a2
    adda.w d0,a2
    moveq #0,d6
    move.b (a2),d6
    lsl.w #4,d6                 ; glissando de la grosse caisse
    move.b #0,(a0)
    move.b d3,2(a0)
    lsr.w #8,d3
    move.b #1,(a0)
    move.b d3,2(a0)
    move.b #2,(a0)
    move.b d4,2(a0)
    lsr.w #8,d4
    move.b #3,(a0)
    move.b d4,2(a0)
    move.b #4,(a0)
    move.b d6,2(a0)
    lsr.w #8,d6
    move.b #5,(a0)
    move.b d6,2(a0)
    move.b #6,(a0)
    move.b 6(a2),2(a0)
    move.b 11(a1),d2
    andi.b #$c0,d2
    or.b 12(a2),d2
    move.b #7,(a0)
    move.b d2,2(a0)
    lea VmVolume(pc),a3
    move.b #8,(a0)
    move.b (a3,d0.w),2(a0)
    btst #5,3(a1)
    beq.s .clair
    addq.w #6,d0
.clair
    move.b #9,(a0)
    move.b 6(a3,d0.w),2(a0)
    move.b #10,(a0)
    move.b 18(a2),2(a0)
    rts

VmEtat
    dc.l 0,0,0,0
    ifd COLLECTION
VmVolume
    dc.b 13,12,11,10,9,7
    dc.b 12,11,10,10,9,8
    dc.b 13,12,11,10,9,8
VmImpact
    dc.w 0,72,48,72,24,72,48,0,0,72,48,72,24,72,48,72
    dc.w 0,72,48,0,24,72,48,72,0,72,0,72,24,72,48,48
    dc.w 0,72,48,72,24,72,0,72,72,0,48,72,24,72,48,0
    dc.w 0,72,48,72,24,72,48,0,0,72,48,24,24,48,24,48
    else
VmSuite
    dc.b 0,1,2,3,0,1,7,5,4,5,6,0,2,1,3,3
VmVolume
    dc.b 13,12,12,11,11,9
    dc.b 11,10,9,9,8,7
    dc.b 12,11,11,10,9,8
VmImpact
    dc.w 0,72,48,72,24,72,48,0,0,72,48,72,24,48,48,72
    endc
; Par impact, six valeurs de période, bruit, mélange et volume.
VmRythme
    dc.b 24,56,95,134,155,160, 2,1,1,1,1,1
    dc.b $18,$38,$38,$38,$38,$38, 15,15,14,13,12,10
    dc.b 41,47,51,60,64,68, 11,10,8,7,6,5
    dc.b $18,$18,$1c,$1c,$1c,$1c, 15,14,13,12,11,9
    dc.b 0,0,0,0,0,0, 1,2,1,2,1,1
    dc.b $1c,$1c,$1c,$1c,$1c,$1c, 12,10,8,7,6,4
    dc.b 0,0,0,0,0,0, 2,1,1,1,1,1
    dc.b $1c,$1c,$1c,$1c,$1c,$1c, 8,6,4,3,0,0
VmAccords
    ifd COLLECTION
    incbin "../neostmegademo2/out/orbite.bin"
    else
; Lam
    dc.w 2273,1136,2273,2273,1517,2273,1136,2273,2273,1136,2273,1517,2273,1136,1517,1136
    dc.w 568,478,379,284,253,379,478,379,568,379,253,478,379,284,478,379
; Fa
    dc.w 2863,1432,2863,2863,1911,2863,1432,2863,2863,1432,2863,1911,2863,1432,1911,1432
    dc.w 716,568,478,358,379,478,568,478,716,478,379,568,478,358,568,478
; Rem
    dc.w 3405,1703,3405,3405,2273,3405,1703,3405,3405,1703,3405,2273,3405,1703,2273,1703
    dc.w 851,716,568,426,478,568,716,568,851,568,478,716,568,426,716,568
; Mi7
    dc.w 3034,1517,3034,3034,2025,3034,1517,3034,3034,1517,3034,2025,3034,1517,2025,1517
    dc.w 758,602,506,379,426,506,602,506,758,506,426,602,506,379,602,506
; Do
    dc.w 1911,956,1911,1911,1276,1911,956,1911,1911,956,1911,1276,1911,956,1276,956
    dc.w 478,379,319,239,253,319,379,319,478,319,253,379,319,239,379,319
; Sol
    dc.w 2551,1276,2551,2551,1703,2551,1276,2551,2551,1276,2551,1703,2551,1276,1703,1276
    dc.w 638,506,426,319,284,426,506,426,638,426,284,506,426,319,506,426
; Mim
    dc.w 3034,1517,3034,3034,2025,3034,1517,3034,3034,1517,3034,2025,3034,1517,2025,1517
    dc.w 758,638,506,379,426,506,638,506,758,506,426,638,506,379,638,506
; Sol sus4
    dc.w 2551,1276,2551,2551,1703,2551,1276,2551,2551,1276,2551,1703,2551,1276,1703,1276
    dc.w 638,478,426,319,358,426,478,426,638,426,358,478,426,319,478,426
    endc
