    ifd NG_STRIPS_FULL
    ifd NG_STRIPS_UNROLL
    fail "Choose NG_STRIPS_FULL or NG_STRIPS_UNROLL"
    endc
NgStripsHeight equ NG_STRIPS_FULL
    ifd NG_STRIPS_SAVE
NgStripsStep equ 152
    else
; D3 porte l'indice de saut, D2 le pas de ligne jusqu'en fin de colonne.
NgStripsDirect equ 1
    endc
    else
    ifd NG_STRIPS_UNROLL
NgStripsHeight equ NG_STRIPS_UNROLL
    endc
    endc
    ifd NgStripsHeight
    iflt NgStripsHeight-1
    fail "Strip unroll count must be in 1..32"
    endc
    ifgt NgStripsHeight-32
    fail "Strip unroll count exceeds the PC-relative jump range"
    endc
    endc
    ifd NG_STRIPS_COMPACT
; Seul cet en-tête reste utile après NgStripsInit. Les pointeurs
; absolus sont dans la réserve. Le jeu peut recycler la suite.
NG_STRIPS_HEADER equ 8
    ifd NG_STRIPS_CACHE
    fail "Choose NG_STRIPS_COMPACT or NG_STRIPS_CACHE"
    endc
    ifd NG_SPRITE_PAIRS
NgStripsShift equ 5
    else
NgStripsShift equ 6
    endc
    endc
; A1 = banque de tools/strips.rb en RAM, A0 = réserve de StripBytes.
; Construire les phases contiguës avant la boucle de jeu. Détruit
; D0-D7/A2-A6 et CCR. A0 pointe juste après la réserve au retour.
NgStripsInit
    ifd NG_STRIPS_FULL
    ; Refuser une banque plus haute que le code déroulé. Ne jamais
    ; utiliser un indice négatif pour entrer dans le corps du dessin.
    cmp.w #10*NgStripsHeight,8(a1)
    bls.s .fits
    clr.w (a1)
    rts
.fits
    endc
    move.l a0,4(a1)
    ifd NG_STRIPS_CACHE
    ; Deux couples (clé, adresse). Le numéro de pose $ffff est interdit.
    moveq #0,d0
    move.w 10(a1),d0
    lea 16(a0),a2
    rept 2
    move.l #-1,(a0)+
    move.l a2,(a0)+
    adda.l d0,a2
    endr
    movea.l a2,a0
    rts

; Préparer le prochain X (D0.W + D2.W) et la pose prévue D1.W.
; Un seul décalage par appel. La phase courante reste disponible.
NgStripsPredict
    add.w d2,d0
    cmp.w (a1),d1
    blo.s NgStripsFetch
    rts
NgStripsFetch
    move.w d1,d2
    swap d2
    move.w d0,d2
    ifd NG_SPRITE_PAIRS
    and.w #14,d2
    else
    and.w #15,d2
    endc
    movea.l 4(a1),a3
    cmp.l (a3),d2
    beq.s .found
    cmp.l 8(a3),d2
    bne.s .miss
.promote
    movem.l (a3),d2-d3
    move.l 8(a3),(a3)
    move.l 12(a3),4(a3)
    movem.l d2-d3,8(a3)
.found
    movea.l 4(a3),a2
    rts
.miss
    move.l d2,8(a3)
    movem.l d0-d1/d5-d7/a0/a3-a6,-(sp)
    movea.l 12(a3),a0
    move.w d2,d0
    moveq #0,d3
    move.w d1,d3
    lsl.l #3,d3
    movea.l a1,a2
    adda.l 16(a1,d3.l),a2
    move.w 2(a1),d4
    addq.w #1,d4
    ifnd NG_SPRITE_PAIRS
    add.w d4,d4
    endc
    mulu d0,d4
    adda.w d4,a2
    movea.l a1,a6
    adda.l 12(a1),a6
    move.l a6,d7
    adda.l 20(a1,d3.l),a6
    move.w 8(a1),d4
    bsr.s .phase
    movem.l (sp)+,d0-d1/d5-d7/a0/a3-a6
    bra.s .promote
    else
    move.w 8(a1),d4
    move.w 10(a1),d6
    movea.l a1,a6
    adda.l 12(a1),a6
    move.l a6,d7
    moveq #0,d0
    move.w (a1),d0
    ifd NG_STRIPS_COMPACT
    ; Réserver les pointeurs absolus en début de BSS. Pendant le
    ; dépliage, 4(A1) est le curseur d'écriture dans cette table.
    move.l a0,-(sp)
    lsl.l #NgStripsShift,d0
    adda.l d0,a0
    lea 16(a1),a2
.frame
    moveq #0,d0
    move.w (a2)+,d0
    beq.s .phase
    ; Une pose répétée ne fait que recopier les pointeurs de sa source.
    lsl.l #NgStripsShift,d0
    movea.l 4(a1),a4
    movea.l a4,a5
    suba.l d0,a5
    moveq #(1<<(NgStripsShift-2))-1,d0
.repeat
    move.l (a5)+,(a4)+
    dbra d0,.repeat
    move.l a4,4(a1)
    dbra d6,.frame
    bra .done
    else
    ifd NG_SPRITE_PAIRS
    lsl.l #5,d0
    else
    lsl.l #6,d0
    endc
    lea 16(a1,d0.l),a2
.frame
    moveq #0,d0
    endc
    endc
.phase
    ifd NG_STRIPS_COMPACT
    movea.l 4(a1),a4
    move.l a0,(a4)+
    move.l a4,4(a1)
    endc
    movea.l a6,a3
    move.w 2(a1),d5
.column
    moveq #0,d3
    move.b (a2)+,d3
    moveq #0,d1
    ifd NG_STRIPS_FULL
    moveq #-1,d2
    endc
    move.b (a2)+,d1
    ifd NG_STRIPS_FULL
    beq.s .span
    ; Préparer le déplacement dans le code une seule fois par colonne.
    ; Le dessin entre directement à la première ligne utile.
    ifd NG_STRIPS_SAVE
    moveq #3*NgStripsHeight,d2
    sub.w d1,d2
    sub.w d1,d2
    sub.w d1,d2
    lsl.w #3,d2
    else
    moveq #NgStripsHeight,d2
    sub.w d1,d2
    mulu #20,d2
    endc
    subq.w #1,d1
.span
    move.w d2,(a0)+
    else
    subq.w #1,d1
    move.w d1,(a0)+
    endc
    bmi.s .empty
    ifd NgStripsDirect
    ; Décalage de la première ligne dans la colonne source, en octets.
    move.w d3,d2
    add.w d3,d3
    add.w d3,d3
    add.w d2,d3
    add.w d3,d3
    else
    mulu #10,d3
    endc
    lea (a3,d3.w),a4
    lea (a4,d4.w),a5
    ; Aux deux bords, remplacer la colonne absente par le même vide.
    cmp.w 2(a1),d5
    bne.s .right
    movea.l d7,a4
    adda.w d3,a4
.right
    tst.w d5
    bne.s .address
    movea.l d7,a5
    adda.w d3,a5
.address
    lsl.w #4,d3
    move.w d3,(a0)+
.row
    ; Concaténer le mot de gauche et son voisin avant le décalage.
    ; Un seul masque dupliqué sert aux deux paires de plans.
    move.w (a4)+,d2
    swap d2
    move.w (a5)+,d2
    lsr.l d0,d2
    move.w d2,(a0)+
    move.w d2,(a0)+
    rept 4
    move.w (a4)+,d2
    swap d2
    move.w (a5)+,d2
    lsr.l d0,d2
    move.w d2,(a0)+
    endr
    dbra d1,.row
.empty
    adda.w d4,a3
    dbra d5,.column
    ifnd NG_STRIPS_CACHE
    ifd NG_SPRITE_PAIRS
    addq.w #2,d0
    else
    addq.w #1,d0
    endc
    cmp.w #16,d0
    iflt *-.phase-127
    blo.s .phase
    else
    blo .phase
    endc
    ; A6 précède d'une colonne les pixels de la prochaine pose.
    movea.l a3,a6
    suba.w d4,a6
    dbra d6,.frame
    ifd NG_STRIPS_COMPACT
.done
    move.l (sp)+,4(a1)
    endc
    endc
    rts

NgStripsRow macro
    move.l (a2)+,d3
    rept 2
    move.l (a3),d4
    ifd NG_STRIPS_SAVE
    move.l d4,(a4)+
    endc
    and.l d3,d4
    or.l (a2)+,d4
    move.l d4,(a3)+
    endr
    ifd NgStripsStep
    adda.w d5,a3
    else
    ifd NG_STRIPS_FULL
    adda.w d2,a3
    else
    lea 152(a3),a3
    endc
    endc
    endm

; A0 = ligne de destination, A1 = banque initialisée. D0.W = X signé,
; D1.W = pose. L'appelant assure le cadrage vertical. Avec NG_STRIPS_SAVE,
; A4 avance dans le tampon de la page, D5 est aussi détruit.
NgStrips
    cmp.w (a1),d1
    bhs .end
    cmp.w #320,d0
    bge .end
    ifd NG_STRIPS_CACHE
    bsr NgStripsFetch
    else
    moveq #0,d2
    move.w d1,d2
    ifd NG_SPRITE_PAIRS
    lsl.l #5,d2
    moveq #14,d3
    and.w d0,d3
    add.w d3,d3
    else
    lsl.l #6,d2
    moveq #15,d3
    and.w d0,d3
    lsl.w #2,d3
    endc
    add.w d3,d2
    movea.l 4(a1),a2
    ifd NG_STRIPS_COMPACT
    movea.l (a2,d2.l),a2
    else
    adda.l 16(a1,d2.l),a2
    endc
    endc
    move.w 2(a1),d1
    and.w #$fff0,d0
    asr.w #1,d0
    ifd NgStripsStep
    move.w #NgStripsStep,d5
    endc
.column
    ifd NgStripsDirect
    move.w (a2)+,d3
    else
    move.w (a2)+,d2
    endc
    bmi .next
    cmp.w #160,d0
    bhs .skip
    lea (a0,d0.w),a3
    adda.w (a2)+,a3
    ifd NG_STRIPS_FULL
    ifd NG_STRIPS_SAVE
    jmp .rows(pc,d2.w)
    else
    move.w #152,d2
    jmp .rows(pc,d3.w)
    endc
.rows
    NgStripsRow
.second
    ifd NG_STRIPS_SAVE
    ifne .second-.rows-24
    fail "Strip drawing row must be 24 bytes"
    endc
    else
    ifne .second-.rows-20
    fail "Strip drawing row must be 20 bytes"
    endc
    endc
    rept NgStripsHeight-1
    NgStripsRow
    endr
    else
    ifd NG_STRIPS_SAVE
    move.w d2,d5
    endc
    ifd NG_STRIPS_UNROLL
    ; Entrer à la bonne hauteur. Les colonnes plus grandes gardent
    ; la boucle courte, sans imposer de limite aux données du jeu.
    cmp.w #NG_STRIPS_UNROLL,d2
    bhs.s .row
    add.w d2,d2
    move.w .jumps(pc,d2.w),d3
    jmp .rows(pc,d3.w)
    endc
.row
    NgStripsRow
.rowEnd
    dbra d2,.row
    ifd NG_STRIPS_UNROLL
    bra .done
.jumps
NgStripsCount set NG_STRIPS_UNROLL
    rept NG_STRIPS_UNROLL
NgStripsCount set NgStripsCount-1
    dc.w NgStripsCount*(.rowEnd-.row)
    endr
.rows
    rept NG_STRIPS_UNROLL
    NgStripsRow
    endr
.done
    endc
    endc
    ifd NG_STRIPS_SAVE
    move.l a3,(a4)+
    ifd NG_STRIPS_FULL
    ; 24 octets de dessin pour 6 octets de restauration.
    lsr.w #2,d2
    move.w d2,(a4)+
    else
    move.w d5,(a4)+
    endc
    endc
.next
    addq.w #8,d0
    dbra d1,.column
.end
    rts
.skip
    ifd NG_STRIPS_FULL
    ifd NG_STRIPS_SAVE
    lsr.w #1,d2
    suba.w d2,a2
    else
    ; Convertir 20 octets de code en 12 de données. Le produit haut
    ; avec 39322 = plafond(65536 * 12/20) est exact de 0 à 32 lignes.
    mulu #39322,d3
    swap d3
    suba.w d3,a2
    endc
    lea 2+12*NgStripsHeight(a2),a2
    else
    mulu #12,d2
    lea 14(a2,d2.w),a2
    endc
    bra.s .next

    ifd NG_STRIPS_SAVE
; Une sentinelle -1 précède les enregistrements de chaque page.
; Dépiler en ordre inverse pour défaire aussi les superpositions.
; A4 revient juste après la sentinelle. Détruit D0/A3 et CCR,
; ainsi que D1 lorsque la copie est déroulée.
NgStripsUndoRow macro
    ifd NG_STRIPS_FULL
    suba.w d1,a3
    else
    lea -152(a3),a3
    endc
    move.l -(a4),-(a3)
    move.l -(a4),-(a3)
    endm
NgStripsRestore
    ifd NG_STRIPS_FULL
    move.w #NgStripsStep,d1
    ; Tester la sentinelle en bas du corps déroulé pour ne faire
    ; qu'un branchement par colonne, y compris avec des superpositions.
    iflt NgStripsHeight-21
    bra.s .next
    else
    bra .next
    endc
    else
    ifd NG_STRIPS_UNROLL
    bra .next
    else
    bra.s .next
    endc
    endc
.column
    movea.l -(a4),a3
    ifd NG_STRIPS_FULL
    jmp .rows(pc,d0.w)
    else
    ifd NG_STRIPS_UNROLL
    moveq #NG_STRIPS_UNROLL-1,d1
    sub.w d0,d1
    bcs.s .row
    lsl.w #3,d1
    jmp .rows(pc,d1.w)
    endc
.row
    NgStripsUndoRow
    dbra d0,.row
    ifd NG_STRIPS_UNROLL
    bra .next
    endc
    endc
    ifd NgStripsHeight
.rows
    rept NgStripsHeight
    NgStripsUndoRow
    endr
    ifd NG_STRIPS_FULL
    ifne *-.rows-6*NgStripsHeight
    fail "Strip restore row must be 6 bytes"
    endc
    endc
    endc
.next
    move.w -(a4),d0
    iflt *-.column-126
    bpl.s .column
    else
    bpl .column
    endc
    addq.l #2,a4
    rts
    endc
