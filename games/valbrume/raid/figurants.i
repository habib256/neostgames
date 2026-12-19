; Figurants du banc. Les abscisses, multiple de quatre, restent fixes.
; On mesure chaque masque et la restauration de ses cinq groupes.
    ifd EXTRA
    ifgt EXTRA-6
    fail "Maximum six extra sprites"
    endc
Figurants
    dc.w 44,276,84,236,124,196
EffaceFigurants
    lea Figurants(pc),a4
    moveq #EXTRA-1,d7
.suivant
    move.w (a4)+,d0
    lsr.w #4,d0
    lsl.w #3,d0
    move.l Dos,a0
    lea 140*160-16(a0),a0
    adda.w d0,a0
    lea Intact+56*160-16,a1
    adda.w d0,a1
    moveq #47,d6
.ligne
    movem.l (a1),d0-d5/a2-a3/a5-a6
    movem.l d0-d5/a2-a3/a5-a6,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d6,.ligne
    dbra d7,.suivant
    rts
PeintFigurants
    lea SilhouetteTest,a5
    move.w #1,VieG(a5)
    moveq #EXTRA-1,d6
.suivant
    lea Figurants(pc),a2
    move.w d6,d4
    add.w d4,d4
    move.w (a2,d4.w),(a5)
    move.w #1,DirG(a5)
    btst #0,d6
    beq.s .pose
    neg.w DirG(a5)
.pose
    add.w HorlogeJeu,d4
    lsr.w #2,d4
    and.w #7,d4
    addq.w #4,d4
    move.w d4,PoseG(a5)
    bsr PeintG
    dbra d6,.suivant
    rts
    endc
