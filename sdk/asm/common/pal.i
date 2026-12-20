; Macros pour un programme en superviseur avec systeme.i. Pas de code émis
; hors des appels. Chaque entrée validée exige une sortie sur la même pile.
; NgEntreeCouleur retour[,préparation] garde la fréquence du TOS.
; Refuser le monochrome avant de toucher à la pile. La préparation
; éventuelle s'exécute avant le blocage des IRQ.
NgEntreeCouleur macro
    btst #1,$ffff8260.w
    bne \1
    movem.l d2-d7/a2-a6,-(sp)
    ifd NG_BLITTER
    bsr NgBlitterProbe
    endc
    ifnb \2
    bsr \2
    endc
    move.w sr,-(sp)
    move.w #$2700,sr
    bsr SauveSysteme
    ifd NG_RESTORE
    bsr NgRestoreInit
    ifd NG_DMA
    bsr NgDmaOpen
    endc
    endc
    ifd NG_BLITTER
    bsr NgBlitterOpen
    endc
    bsr CoupeIkbd
    clr.b $fffffa07.w
    clr.b $fffffa09.w
    clr.b $fffffa1b.w
    clr.b $ffff8260.w
    endm

; Les productions calées sur le PAL conservent le même code machine.
NgEntreePAL macro
    ifnb \2
    NgEntreeCouleur \1,\2
    else
    NgEntreeCouleur \1
    endc
    move.b #2,$ffff820a.w
    endm

; Masquer les IRQ et débrancher les extensions avant cet appel.
NgSortiePAL macro
    ifd NG_RESTORE
    bsr NgRestoreRelease
    endc
    bsr RendIkbd
    bsr RendSysteme
    ifd NG_RESTORE
    bsr NgRestoreVideo
    endc
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
    endm

; NgAligneEcran réserve,adresse : laisser 255 octets de marge en BSS.
; D0.L reçoit l'adresse physique, aussi écrite dans le long fourni.
NgAligneEcran macro
    move.l #\1+255,d0
    clr.b d0
    move.l d0,\2
    endm

; Base en D0.L, alignée à 256 octets. Détruit D0, A0 et CCR.
NgAfficheEcran macro
    lsr.l #8,d0
    lea $ffff8201.w,a0
    movep.w d0,0(a0)
    endm

; Palette de seize mots. Détruit D0-D7.
NgPalette macro
    movem.l \1,d0-d7
    movem.l d0-d7,$ffff8240.w
    endm

; Installation avec SR=$2700 et timer B arrêté. Active les IRQ à la fin.
; NgInstalleRaster gestionnaireTimerB,gestionnaireVBL
NgInstalleRaster macro
    bclr #3,$fffffa17.w
    bset #0,$fffffa13.w
    bset #0,$fffffa07.w
    move.l #\1,$120.w
    move.l #\2,$70.w
    move.w #$2300,sr
    endm

; À la VBL, compter les fins de ligne en mode événement.
NgArmeRaster macro
    clr.b $fffffa1b.w
    move.b #\1,$fffffa21.w
    move.b #8,$fffffa1b.w
    endm

; Corps complet de l'interruption timer B, acquittement automatique.
NgSignaleRaster macro
    clr.b $fffffa1b.w
    st \1
    rte
    endm

NgStopRaster macro
    clr.b $fffffa1b.w
    clr.b $fffffa07.w
    endm
