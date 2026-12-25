; Une fois le menu quitté, les phases des arches, du village et
; des berges sont disponibles jusqu'au prochain pont. Conserver les
; phases zéro du village et des berges pour le retour aux arches.
;
; Le dernier mouvement de caméra donne le sens, même à l'arrêt.
; D0 libre, D1 conserve la liste des phases à produire.
SuitCamera
    move.w Camera+2,d0
    cmp.w DerniereCamera,d0
    beq.s .fin
    smi ReculCamera
    move.w d0,DerniereCamera
.fin
    rts

; D1.l non nul, bits 0..15 avant-plan, 16..31 plan médian.
; Sortie D2, détruit D0 et D3. Le pont présente seulement les bits bas.
; Terminer la tranche entamée. Sinon, dans les 32 prochaines positions
; de l'avant-plan, les deux plans passent par toutes leurs phases.
ProchainePhase
    tst.w LigneCourse
    beq.s .cherche
    move.w PhaseCourse,d2
    btst d2,d1
    bne.s .fin
.cherche
    move.w Camera+2,d0
    lsr.w #1,d0
    moveq #1,d3
    tst.b ReculCamera
    beq.s .suivante
    moveq #-1,d3
.suivante
    add.w d3,d0
    moveq #15,d2
    and.w d0,d2
    btst d2,d1
    bne.s .choix
    move.w d0,d2
    lsr.w #1,d2
    and.w #15,d2
    add.w #16,d2
    btst d2,d1
    beq.s .suivante
.choix
    move.w d2,PhaseCourse
    clr.w LigneCourse
.fin
    rts

; Faire deux lignes par appel dans le temps qui reste avant la VBL.
AnticipeCourse
    bsr.s ProchainePhase
    bsr.s AdressePhase
    move.w LigneCourse,d3
    addq.w #2,LigneCourse
    addq.w #1,d7
    cmp.w LigneCourse,d7
    bne.s .suite
    move.l d1,MilieuxManquants
    clr.w LigneCourse
.suite
    moveq #1,d7
ReprendCourse
    move.w d3,d0
    lsl.w #7,d0
    adda.w d0,a1
    lsl.w #3,d3
    add.w d3,d0
    adda.w d0,a2
    bra DecaleCourse

; Si la caméra atteint une phase encore absente, finir le bloc
; immédiatement. L'écriture de la clé suit toujours le dernier mot.
PrepareCourse
    cmp.w PhaseCourse,d2
    bne.s .entier
    move.w LigneCourse,d0
    beq.s .entier
    bsr.s AdressePhase
    move.w LigneCourse,d3
    clr.w LigneCourse
    sub.w d3,d7
    bsr.s ReprendCourse
    bra.s .fini
.entier
    bsr.s AdressePhase
    bsr.s DecaleCourse
.fini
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
    exg a0,a1
    exg a1,a2
    moveq #15,d3
    bsr DecaleAvecRaccord
    exg a1,a2
    exg a0,a1
    rts

; Les arches, les deux frises et le sentier ont tous un groupe de
; raccord à droite. D3 = nombre de groupes utiles moins un, D2 conservé.
BoucleRaccord macro
.ligne\@
    move.w d3,d6
.mot\@
    rept 4
    ifeq \1
    GlissePlan 0,d2,(a1)+,8(a1),d0
    else
    GlissePlan 1,d2,(a1)+,6(a1),d0
    endc
    move.w d0,(a0)+
    endr
    dbra d6,.mot\@
    addq.l #8,a1
    dbra d7,.ligne\@
    endm
DecaleAvecRaccord
    cmp.w #8,d2
    bhi.s .droite
    BoucleRaccord 0
    rts
.droite
    move.w d2,-(sp)
    neg.w d2
    add.w #16,d2
    BoucleRaccord 1
    move.w (sp)+,d2
    rts

; Une période de 64 pixels par ligne. Le dernier bloc de 8 Kio du pont
; reste disponible aussi bien au titre qu'en démo et au combat.
CheminChamps
    tst.b CheminPret
    bne.s .pret
    move.l a0,-(sp)
    lea CacheChemin,a0
    moveq #0,d2
    moveq #3,d3
.phase
    lea SentierChamps,a1
    moveq #15,d7
    bsr DecaleAvecRaccord
    addq.w #1,d2
    cmp.w #16,d2
    blo.s .phase
    move.l (sp)+,a0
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
