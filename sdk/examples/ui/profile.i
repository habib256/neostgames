; Le menu conserve ses trois réglages et ses deux podiums. Le fichier
; ne contient ni adresse, ni indice de ressource ou de ligne de menu.
CoastStart
    ; Reprendre les valeurs initiales de la page compilée.
    lea SettingsPage,a0
    lea Settings,a2
    moveq #0,d0
    bsr NgMenuInit
    move.l Settings+NgMenuValues+4,Preferences
    move.w Settings+NgMenuValues+8,Preferences+4
    lea CoastSpec(pc),a0
    lea Profile,a2
    bsr NgSaveLoad
    pea Demarre
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    ; Le bureau et ses vecteurs sont rétablis avant tout accès disque.
    lea Profile,a2
    bsr NgSaveCommit
    tst.l d0
    bpl.s .exit
    pea SaveError(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
.exit
    clr.w -(sp)
    trap #1
CoastSpec
    dc.l CoastSlotA,CoastSlotB,CoastCheck,'CRAD'
    dc.w 1
CoastSlotA dc.b 'COAST1.SAV',0
CoastSlotB dc.b 'COAST2.SAV',0
SaveError dc.b 'Coastal Radio: profile not saved.',13,10,0
    even
SceneKeys incbin "keys.bin"
EndKeys

; D6.W clé stable, D3.L numéro affiché (0 si inconnu). Détruit A3.
CoastSceneNumber
    lea SceneKeys(pc),a3
    moveq #0,d3
.next
    addq.w #1,d3
    cmp.w (a3)+,d6
    beq.s .done
    cmp.w #(EndKeys-SceneKeys)/2,d3
    blo.s .next
    moveq #0,d3
.done
    rts

; A0 = données candidates. Le validateur ne touche jamais au menu actif.
CoastCheck
    cmp.w #1,(a0)+
    bhi.s .bad
    cmp.w #5,(a0)+
    bhi.s .bad
    cmp.w #1,(a0)+
    bhi.s .bad
    movem.l d3-d6/a3,-(sp)
    moveq #1,d5
.table
    move.w (a0)+,d4
    cmp.w #3,d4
    bhi.s .invalid
    moveq #2,d2
    moveq #0,d1
    tst.w d5
    beq.s .row
    move.w #7500,d1
.row
    move.w (a0)+,d0
    move.w (a0)+,d6
    tst.w d4
    beq.s .unused
    tst.w d0
    beq.s .invalid
    tst.w d5
    beq.s .time
    cmp.w d1,d0
    bhi.s .invalid
    bra.s .key
.time
    cmp.w d1,d0
    blo.s .invalid
.key
    move.w d0,d1
    bsr CoastSceneNumber
    tst.w d3
    beq.s .invalid
    subq.w #1,d4
    bra.s .next
.unused
    or.w d6,d0
    bne.s .invalid
.next
    dbra d2,.row
    dbra d5,.table
    movem.l (sp)+,d3-d6/a3
    moveq #0,d0
    rts
.invalid
    movem.l (sp)+,d3-d6/a3
.bad
    moveq #-1,d0
    rts
