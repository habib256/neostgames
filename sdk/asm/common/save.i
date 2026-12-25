; Deux fichiers GEMDOS, hors IRQ et hors prise de contrôle du matériel.
; A2 = contexte pair. Le jeu initialise NG_SAVE_DATA avec ses valeurs
; par défaut, puis ne modifie que ces NG_SAVE_PAYLOAD octets.
    iflt NG_SAVE_PAYLOAD-2
    fail "NG_SAVE_PAYLOAD must be at least 2 bytes"
    endc
    ifgt NG_SAVE_PAYLOAD-16368
    fail "NG_SAVE_PAYLOAD exceeds signed indexing range"
    endc
    ifne NG_SAVE_PAYLOAD&1
    fail "NG_SAVE_PAYLOAD must be even"
    endc
NG_SAVE_NEXT       equ 4
NG_SAVE_LOCKED     equ 6
NG_SAVE_GENERATION equ 8
NG_SAVE_DATA       equ 12
NG_SAVE_FRAME      equ NG_SAVE_DATA+NG_SAVE_PAYLOAD
NG_SAVE_LENGTH     equ 16+NG_SAVE_PAYLOAD
NG_SAVE_BYTES      equ NG_SAVE_FRAME+NG_SAVE_LENGTH+2

; A0 = descripteur constant (deux noms ASCIIZ par adresse, adresse du
; validateur, signature longue du jeu et version sur un mot).
; D0.L = 1 si chargé, 0 si valeurs par défaut. Un fichier incompatible
; ou inaccessible interdit l'écriture, mais pas la lecture de l'autre.
NgSaveLoad
    movem.l d3-d7/a2-a4,-(sp)
    move.l a0,(a2)
    movea.l a0,a3
    lea NG_SAVE_FRAME(a2),a4
    clr.l NG_SAVE_NEXT(a2)
    clr.l NG_SAVE_GENERATION(a2)
    moveq #0,d5
    moveq #0,d6
    bsr NgSaveReadSlot
    moveq #4,d6
    bsr NgSaveReadSlot
    ; Réutiliser le tampon de lecture pour repérer les changements.
    lea NG_SAVE_DATA(a2),a0
    lea 12(a4),a1
    bsr NgSaveCopy
    move.l d5,d0
    movem.l (sp)+,d3-d7/a2-a4
    rts

NgSaveReadSlot
    clr.w -(sp)
    move.l (a3,d6.w),-(sp)
    move.w #$3d,-(sp)
    trap #1
    addq.l #8,sp
    cmp.l #-33,d0              ; fichier absent
    beq .skip
    tst.l d0
    bmi .lock
    move.w d0,d7
    move.l a4,-(sp)
    move.l #NG_SAVE_LENGTH+1,-(sp)
    move.w d7,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    move.l d0,d4
    bsr NgSaveClose
    tst.l d0
    bmi .lock
    tst.l d4
    bmi .lock
    ; Un début tronqué du bon en-tête peut être remplacé. Protéger
    ; toute signature ou version étrangère, même partielle.
    lea 12(a3),a0
    movea.l a4,a1
    moveq #5,d1
.identity
    tst.l d4
    beq.s .skip
    cmpm.b (a0)+,(a1)+
    bne.s .lock
    subq.l #1,d4
    dbra d1,.identity
    cmp.l #NG_SAVE_LENGTH-6,d4
    bne.s .skip
    cmp.w #NG_SAVE_LENGTH,6(a4)
    bne.s .skip
    movea.l a4,a0
    bsr NgSaveCrc
    cmp.l (a0),d0
    bne.s .skip
    lea 12(a4),a0
    movea.l 8(a3),a1
    jsr (a1)
    tst.l d0
    bne.s .skip
    tst.l d5
    beq.s .take
    ; Ordre modulo 2^32, priorité au premier fichier en cas d'égalité.
    move.l 8(a4),d0
    sub.l NG_SAVE_GENERATION(a2),d0
    tst.l d0
    ble.s .skip
.take
    moveq #1,d5
    move.w d6,NG_SAVE_NEXT(a2)
    eor.w #4,NG_SAVE_NEXT(a2)
    move.l 8(a4),NG_SAVE_GENERATION(a2)
    lea 12(a4),a0
    lea NG_SAVE_DATA(a2),a1
    bra NgSaveCopy
.lock
    move.w #-1,NG_SAVE_LOCKED(a2)
.skip
    rts

; D0.L = 0 inchangé, 1 enregistré, -1 refus ou erreur. La dernière
; copie valide n'est jamais la cible. Une erreur disque impose une
; nouvelle lecture avant toute autre tentative.
NgSaveCommit
    movem.l d3-d7/a2-a4,-(sp)
    tst.w NG_SAVE_LOCKED(a2)
    bne .refused
    movea.l (a2),a3
    lea NG_SAVE_FRAME(a2),a4
    lea NG_SAVE_DATA(a2),a0
    lea 12(a4),a1
    move.w #NG_SAVE_PAYLOAD/2-1,d1
.compare
    cmpm.w (a0)+,(a1)+
    dbne d1,.compare
    bne.s .changed
    moveq #0,d0
    bra .done
.changed
    lea NG_SAVE_DATA(a2),a0
    movea.l 8(a3),a1
    jsr (a1)
    tst.l d0
    bne .refused
    move.l 12(a3),(a4)
    move.w 16(a3),4(a4)
    move.w #NG_SAVE_LENGTH,6(a4)
    move.l NG_SAVE_GENERATION(a2),8(a4)
    addq.l #1,8(a4)
    lea NG_SAVE_DATA(a2),a0
    lea 12(a4),a1
    bsr NgSaveCopy
    movea.l a4,a0
    bsr NgSaveCrc
    move.l d0,(a0)
    move.w NG_SAVE_NEXT(a2),d6
    clr.w -(sp)
    move.l (a3,d6.w),-(sp)
    move.w #$3c,-(sp)
    trap #1
    addq.l #8,sp
    tst.l d0
    bmi.s .error
    move.w d0,d7
    move.l a4,-(sp)
    move.l #NG_SAVE_LENGTH,-(sp)
    move.w d7,-(sp)
    move.w #$40,-(sp)
    trap #1
    lea 12(sp),sp
    move.l d0,d4
    bsr NgSaveClose
    tst.l d0
    bmi.s .error
    cmp.l #NG_SAVE_LENGTH,d4
    bne.s .error
    move.l 8(a4),NG_SAVE_GENERATION(a2)
    eor.w #4,NG_SAVE_NEXT(a2)
    moveq #1,d0
    bra.s .done
.error
    move.w #-1,NG_SAVE_LOCKED(a2)
.refused
    moveq #-1,d0
.done
    movem.l (sp)+,d3-d7/a2-a4
    rts

NgSaveClose
    move.w d7,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    rts

NgSaveCopy
    move.w #NG_SAVE_PAYLOAD/2-1,d1
.word
    move.w (a0)+,(a1)+
    dbra d1,.word
    rts

; CRC32 IEEE de l'en-tête et des données, sans table.
NgSaveCrc
    moveq #-1,d0
    move.w #NG_SAVE_LENGTH-5,d1
.byte
    move.b (a0)+,d2
    eor.b d2,d0
    moveq #7,d3
.bit
    lsr.l #1,d0
    bcc.s .next
    eor.l #$edb88320,d0
.next
    dbra d3,.bit
    dbra d1,.byte
    not.l d0
    rts
