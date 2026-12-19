; Le lanceur publie le relevé via la console GEMDOS après Supexec.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_IKBD equ 1
NG_RESTORE equ 1
NG_BANK equ 1
NG_YM equ 1
    section text
    ifd LOAD_ERROR
    lea Absent,a0
    lea Zone,a1
    moveq #16,d0
    bsr NgChargeBanque
    move.l d0,LoadResult
    endc
    pea Test
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    lea Report,a0
    lea Hex,a1
    lea Digits(pc),a2
    move.w #EndReport-Report-1,d7
Encode
    moveq #0,d0
    move.b (a0)+,d0
    move.w d0,d1
    lsr.w #4,d0
    and.w #15,d1
    move.b (a2,d0.w),(a1)+
    move.b (a2,d1.w),(a1)+
    dbra d7,Encode
    clr.b (a1)
    pea Prefix
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    clr.w -(sp)
    trap #1
Digits dc.b "0123456789ABCDEF"
Absent dc.b "ABSENT.NGB",0
    even
    include "include/asm/neost.i"

Test
    movem.l d2-d7/a2-a6,-(sp)
    move.w sr,-(sp)
    move.w #$2700,sr
    move.w #$a55a,GuardSystem
    ifgt NG_SYSTEM_BYTES-NG_SYSTEM_USED
    move.b #$76,EtatSysteme+NG_SYSTEM_USED
    endc
    ; Une session précédente ne doit pas armer la nouvelle.
    move.l #ReleaseD,EtatExtensions+NG_RESTORE_DMA
    move.w #$5aa5,GuardExtensions
    move.b #$37,EtatSysteme+NG_SYSTEM_USED-1
    bsr NgEstSTE
    move.b d0,Machine
    lea Before,a0
    bsr Snapshot
    bsr Demarre
    lea After,a0
    bsr Snapshot
    move.w GuardSystem,CheckSystem
    move.w GuardExtensions,CheckExtensions
    move.b EtatSysteme+NG_SYSTEM_USED-1,LastByte
    ifgt NG_SYSTEM_BYTES-NG_SYSTEM_USED
    move.b EtatSysteme+NG_SYSTEM_USED,Padding
    else
    move.b #$76,Padding
    endc
    move.w (sp)+,sr
    movem.l (sp)+,d2-d7/a2-a6
    rts

Demarre
    NgEntreePAL Retour
    st Entered
    move.l #Vertical,$70.w
    ; Deux pilotes témoins sans accès matériel. Une erreur après la
    ; première acquisition ne doit pas rendre le second périphérique.
    NgRestoreBlitter ReleaseB
    ifd LOAD_ERROR
    tst.l LoadResult
    bpl.s .unexpected
    st FailedLoad
.unexpected
    bra Fin
    endc
    NgRestoreDma ReleaseD
    NgSauveMix Original,Ports
    NgAligneEcran Pixels,Base
    NgAfficheEcran
    NgRestoreIkbd Reception
    move.w #179,d7
Effect
    stop #$2300
    addq.w #1,$ffff8240.w
    tst.b Touches+1
    bne.s Escape
    dbra d7,Effect
    bra.s Normal
Escape
    st Escaped
Normal
    move.w #$2700,sr
    NgRendMix Original
Fin
    ; Déséquilibrer les trois registres STE pendant le retour masqué.
    ; Pas de lecture sur ST ni de modification lors du refus monochrome.
    tst.b Machine
    beq.s .restore
    move.b #2,$ffff820d.w
    move.b #4,$ffff820f.w
    move.b #5,$ffff8265.w
.restore
    NgSortiePAL
Retour
    rts
ReleaseD
    addq.b #1,CountD
    rts
ReleaseB
    addq.b #1,CountB
    rts
Vertical
    rte
Reception
    NgReceptionIkbd Touches,Paquet,Manche

; Liste indépendante des tables de sauvegarde. Exclure les registres
; de données des timers, les compteurs vidéo et les ports de réception.
Snapshot
    lea Vectors(pc),a1
    moveq #5,d1
.vec
    movea.w (a1)+,a2
    move.l (a2),(a0)+
    dbra d1,.vec
    lea $ffff8240.w,a2
    moveq #15,d1
.pal
    move.w (a2)+,(a0)+
    dbra d1,.pal
    moveq #10,d1
.reg
    movea.w (a1)+,a2
    move.b (a2),(a0)+
    dbra d1,.reg
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,(a0)+
    tst.b Machine
    beq.s .done
    move.b $ffff820d.w,(a0)+
    move.b $ffff820f.w,(a0)+
    move.b $ffff8265.w,(a0)+
.done
    rts
Vectors
    dc.w $68,$70,$114,$118,$120,$134
    dc.w $8201,$8203,$820a,$8260,$fa13,$fa15,$fa17,$fa07,$fa09,$fa19,$fa1b

    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
GuardSystem ds.w 1
EtatExtensions ds.b NG_RESTORE_BYTES
GuardExtensions ds.w 1
Base ds.l 1
LoadResult ds.l 1
Zone ds.b 16
Original ds.b 1
Ports ds.b 1
Touches ds.b 128
Paquet ds.b 1
Manche ds.b 1
Report
Machine ds.b 1
Entered ds.b 1
Escaped ds.b 1
FailedLoad ds.b 1
CountB ds.b 1
CountD ds.b 1
CheckSystem ds.w 1
CheckExtensions ds.w 1
LastByte ds.b 1
Padding ds.b 1
Before ds.b 72
After ds.b 72
EndReport
    section data
Prefix dc.b "RESTORE="
Hex ds.b (EndReport-Report)*2+1
    even
    section bss
Pixels ds.b 32256
