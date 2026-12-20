; Une fois le menu quitté, les phases des arches, du village et
; des berges sont disponibles jusqu'au prochain pont. Conserver les
; phases zéro du village et des berges pour le retour aux arches.
; D1.l = phases à produire, 0..15 avant-plan, 16..31 plan médian.
; Faire deux lignes par appel dans le temps qui reste avant la VBL.
AnticipeCourse
    moveq #0,d2
.suivante
    btst d2,d1
    bne.s .choix
    addq.w #1,d2
    bra.s .suivante
.choix
    cmp.w PhaseCourse,d2
    beq.s .ligne
    move.w d2,PhaseCourse
    clr.w LigneCourse
.ligne
    bsr.s AdressePhase
    move.w LigneCourse,d3
    addq.w #2,LigneCourse
    addq.w #1,d7
    cmp.w LigneCourse,d7
    bne.s .suite
    move.l d1,MilieuxManquants
    clr.w LigneCourse
.suite
    move.w d3,d0
    lsl.w #7,d0
    adda.w d0,a1
    lsl.w #3,d3
    add.w d3,d0
    adda.w d0,a2
    moveq #1,d7
    bra.s DecaleCourse

; Si la caméra atteint une phase encore absente, finir le bloc
; immédiatement. L'écriture de la clé suit toujours le dernier mot.
PrepareCourse
    bsr.s AdressePhase
    bsr.s DecaleCourse
    move.l d1,MilieuxManquants
    rts
AdressePhase
    bclr d2,d1
    move.l SourceCourse,a2
    btst #4,d2
    bne.s .milieu
    move.w d2,d0
    ror.w #5,d0
    lea Arches,a1
    adda.w d0,a1
    lea 5644(a2),a2
    moveq #15,d7
    rts
.milieu
    and.w #15,d2
    lea 1020(a2),a2
    moveq #23,d7
; D2 = phase de 0 à 15. A1 = première ligne de 128 octets.
AdresseMilieu
    move.w d2,d3
    lea MilieuA,a1
    cmp.w #10,d3
    blo.s .position
    sub.w #10,d3
    lea MilieuB,a1
.position
    mulu #3072,d3
    adda.w d3,a1
    rts
DecaleCourse
    moveq #15,d6
.mot
    rept 4
    move.w (a2)+,d0
    swap d0
    move.w 6(a2),d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a1)+
    endr
    dbra d6,.mot
    lea 8(a2),a2
    dbra d7,DecaleCourse
    rts

; Une période de 64 pixels par ligne. Le dernier bloc de 8 Kio du pont
; reste disponible aussi bien au titre qu'en démo et au combat.
CheminChamps
    tst.b CheminPret
    bne.s .pret
    lea CacheChemin,a2
    moveq #0,d2
.phase
    lea SentierChamps,a1
    moveq #15,d7
.ligne
    moveq #15,d6
.mot
    move.w (a1)+,d0
    swap d0
    move.w 6(a1),d0
    lsl.l d2,d0
    swap d0
    move.w d0,(a2)+
    dbra d6,.mot
    lea 40(a1),a1
    dbra d7,.ligne
    addq.w #1,d2
    cmp.w #16,d2
    blo.s .phase
    st CheminPret
.pret
    move.w Camera+2,d2
    move.w d2,d0
    and.w #15,d2
    ror.w #7,d2
    lea CacheChemin,a1
    adda.w d2,a1
    and.w #48,d0
    lsr.w #3,d0
    lea PasChemin(pc),a2
    move.w (a2,d0.w),d0
    moveq #15,d7
    jmp (a2,d0.w)
PasChemin
    dc.w Pas0-PasChemin,Pas1-PasChemin,Pas2-PasChemin,Pas3-PasChemin

; Faire la rotation des quatre groupes au chargement des registres.
RepetePas macro
    movem.l d0-d6/a2,(a0)
    movem.l d0-d6/a2,32(a0)
    movem.l d0-d6/a2,64(a0)
    movem.l d0-d6/a2,96(a0)
    movem.l d0-d6/a2,128(a0)
    lea 160(a0),a0
    dbra d7,Pas\1
    rts
    endm
Pas0
    movem.l (a1)+,d0-d6/a2
    RepetePas 0
Pas1
    movem.l (a1)+,d6/a2
    movem.l (a1)+,d0-d5
    RepetePas 1
Pas2
    movem.l (a1)+,d4-d6/a2
    movem.l (a1)+,d0-d3
    RepetePas 2
Pas3
    movem.l (a1)+,d2-d6/a2
    movem.l (a1)+,d0-d1
    RepetePas 3

    include "raid/asm/pignons.i"
