; Une liste par page 320 x 200, initialisée à zéro.
; Compteur signé (-1 = page entière), puis offset, groupes, lignes.
    ifnd NG_TRACE_MAX
NG_TRACE_MAX equ 64
    endc
    iflt NG_TRACE_MAX-1
    fail "NG_TRACE_MAX must be positive"
    endc
    ifgt NG_TRACE_MAX-5461
    fail "NG_TRACE_MAX exceeds signed indexing range"
    endc
NG_TRACE_BYTES equ 2+6*NG_TRACE_MAX

; A2 = liste. D0/D1 = X/Y signés, D2/D3 = largeur/hauteur positives.
; Borner avant d'additionner, y compris si l'origine est très négative.
NgTrace
    move.w (a2),d4
    bmi.s .vide
    cmp.w #320,d0
    bge.s .vide
    cmp.w #200,d1
    bge.s .vide
    subq.w #1,d2
    cmp.w #319,d2
    bhi.s .vide
    subq.w #1,d3
    cmp.w #199,d3
    bhi.s .vide
    add.w d0,d2
    bmi.s .vide
    add.w d1,d3
    bpl.s .droite
.vide
    rts
.droite
    cmp.w #319,d2
    ble.s .bas
    move.w #319,d2
.bas
    cmp.w #199,d3
    ble.s .gauche
    move.w #199,d3
.gauche
    tst.w d0
    bpl.s .haut
    moveq #0,d0
.haut
    tst.w d1
    bpl.s .aligne
    moveq #0,d1
.aligne
    ; Conserver le bord gauche en pixels pour calculer la largeur,
    ; puis passer directement à l'adresse (deux pixels par octet).
    and.w #$fff0,d0
    sub.w d0,d2
    lsr.w #4,d2
    addq.w #1,d2
    sub.w d1,d3
    addq.w #1,d3
    mulu #160,d1
    lsr.w #1,d0
    add.w d1,d0
    cmp.w #NG_TRACE_MAX,d4
    bhi.s .plein
    ; Six octets par entrée. A3 pointe sur la hauteur précédente.
    move.w d4,d5
    add.w d4,d4
    add.w d5,d4
    add.w d4,d4
    lea (a2,d4.w),a3
    ; Fusion en temps constant avec la dernière trace si même bande.
    beq.s .ajoute
    cmp.w (a3),d3
    bne.s .ajoute
    move.w -4(a3),d4
    sub.w d1,d4
    cmp.w #160,d4
    bhs.s .ajoute
    move.w d0,d4
    sub.w -4(a3),d4
    asr.w #3,d4
    cmp.w -2(a3),d4
    bgt.s .ajoute
    move.w d4,d5
    add.w d2,d5
    bmi.s .ajoute
    cmp.w -2(a3),d5
    ble.s .debut
    move.w d5,-2(a3)
.debut
    tst.w d4
    bpl.s .fin
    move.w d0,-4(a3)
    sub.w d4,-2(a3)
    rts
.ajoute
    cmp.w #NG_TRACE_MAX,(a2)
    bhs.s .plein
    addq.w #1,(a2)
    movem.w d0/d2-d3,2(a3)
.fin
    rts
.plein
    move.w #-1,(a2)
    rts

; A0 = page de travail, A1 = fond, A2 = liste de cette page.
; Ne pas modifier le fond entre l'enregistrement et la restauration.
NgRestaureTraces
    move.w (a2),d0
    ifd NG_TRACE_UNROLL
    beq .fin
    else
    beq.s .fin
    endc
    clr.w (a2)
    cmp.w #NG_TRACE_MAX,d0
    ifd NG_TRACE_UNROLL
    bhi .tout
    else
    bhi.s .tout
    endc
    lea 2(a2),a3
    subq.w #1,d0
.rect
    move.w (a3)+,d1
    lea (a0,d1.w),a4
    lea (a1,d1.w),a5
    move.w (a3)+,d2
    move.w (a3)+,d3
    moveq #20,d4
    sub.w d2,d4
    ifd NG_TRACE_UNROLL
    ; Entrer dans la copie au premier groupe utile. Chaque groupe
    ; occupe quatre octets de code et huit octets de la ligne écran.
    cmp.w #19,d4
    bhi.s .tout
    lsl.w #2,d4
    move.w d4,d1
    add.w d4,d4
    subq.w #1,d3
.ligne
    jmp .groupes(pc,d1.w)
.groupes
    rept 20
    move.l (a5)+,(a4)+
    move.l (a5)+,(a4)+
    endr
    else
    lsl.w #3,d4
    subq.w #1,d2
    subq.w #1,d3
.ligne
    move.w d2,d1
.groupe
    move.l (a5)+,(a4)+
    move.l (a5)+,(a4)+
    dbra d1,.groupe
    endc
    adda.w d4,a4
    adda.w d4,a5
    dbra d3,.ligne
    dbra d0,.rect
.fin
    rts
.tout
    ; 250 blocs de 128 octets. Trois MOVEM de 48, 48 et 32 octets
    ; par bloc. Les blocs peuvent traverser une fin de ligne.
    movem.l d5-d7/a0-a2/a6,-(sp)
    move.w #249,d7
.copie
    movem.l (a1)+,d0-d6/a2-a6
    movem.l d0-d6/a2-a6,(a0)
    movem.l (a1)+,d0-d6/a2-a6
    movem.l d0-d6/a2-a6,48(a0)
    movem.l (a1)+,d0-d6/a2
    movem.l d0-d6/a2,96(a0)
    lea 128(a0),a0
    dbra d7,.copie
    movem.l (sp)+,d5-d7/a0-a2/a6
    rts
