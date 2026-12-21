; Sept arrangements dans chaque banque, dans l'ordre de Partition.pistes.
; Une décision par noire (24 VBL). Un changement de texture conserve le
; pas courant. Un changement de forme repart sur le premier temps.
; Appelé par Ballade, D0-D4/A0-A2 libres. Les index sont pairs, les
; périodes YM en petit-boutiste se lisent par octets, même à adresse impaire.
PartitionRaid
    tst.w SousPas
    bne .lit
    move.w Mesure,d0
    and.w #7,d0
    bne.s .motifs
    bsr ChoixMusique
    cmp.w Arrangement,d0
    beq.s .motifs
    lea Musique,a0
    move.w Arrangement,d1
    move.w d0,Arrangement
    lsl.w #2,d1
    lsl.w #2,d0
    move.w 2(a0,d0.w),d2
    cmp.w 2(a0,d1.w),d2
    beq.s .motifs
    clr.w Mesure
.motifs
    lea Musique,a0
    move.w Arrangement,d0
    lsl.w #2,d0
    move.w (a0,d0.w),d1
    move.w 2(a0,d0.w),d2
    add.w Mesure,d1
    lea MotifsSon,a1
    rept 3
    move.w (a0,d1.w),d3
    lea (a0,d3.w),a2
    move.l a2,(a1)+
    add.w d2,d1
    endr
    bsr RepliqueRaid
    addq.w #2,Mesure
    cmp.w Mesure,d2
    bhi.s .lit
    clr.w Mesure
.lit
    lea MotifsSon,a2
    lea TrameSon,a0
    move.l (a2),a1
    move.b (a1)+,(a0)
    move.b (a1)+,1(a0)
    move.b (a1)+,8(a0)
    move.l a1,(a2)+
    move.l (a2),a1
    move.b (a1)+,2(a0)
    move.b (a1)+,3(a0)
    move.b (a1)+,6(a0)
    move.b (a1)+,7(a0)
    move.b (a1)+,9(a0)
    move.l a1,(a2)+
    move.l (a2),a1
    move.b (a1)+,4(a0)
    move.b (a1)+,5(a0)
    move.b (a1)+,10(a0)
    move.l a1,(a2)
    addq.w #1,SousPas
    cmp.w #6,SousPas
    blo.s .joue
    clr.w SousPas
.joue
    ifd CONTINENT
    cmp.w #4,Bilan
    bne.s .mix
    cmp.w #2,FilmMer
    blo.s .mix
    bsr Lamento
.mix
    endc
    NgYm11 Ports
    bra JoueBruit

ChoixMusique
    moveq #0,d0
    ifd CONTINENT
    cmp.w #5,Bilan
    beq.s .fin
    endc
    cmp.w #3,Bilan
    beq.s .fin
    moveq #5,d0
    cmp.w #1,Bilan
    beq.s .fin
    moveq #6,d0
    tst.w Envol
    bne.s .fin
    cmp.w #2,Bilan
    beq.s .fin
    tst.w Couronne
    beq.s .vagues
    moveq #4,d0
    tst.w RoiFurie
    bne.s .fin
    cmp.w #2,Coeurs
    bls.s .fin
    moveq #3,d0
    rts
.vagues
    moveq #1,d0
    tst.w AvanceRaid
    bne.s .fin
    tst.w Repit
    bne.s .fin
    moveq #2,d0
    cmp.w #2,Coeurs
    bls.s .fin
    moveq #0,d0
.fin
    rts

; Un seul appel en attente. La rupture de garde prime sur la série,
; la série sur la parade. Aucun registre du combat n'est emprunté.
EchoParade
    bsr PierreParade
    tst.w AppelMusical
    bne.s .fin
    move.w #1,AppelMusical
.fin
    rts
EchoSerie
    cmp.w #3,AppelMusical
    beq.s .fin
    move.w #2,AppelMusical
.fin
    rts

; À chaque double croche, remplacer au besoin le seul motif B.
; D2 conserve la longueur de la voix. Mesure vaut 32 octets par mesure.
RepliqueRaid
    move.w AppelMusical,d0
    clr.w AppelMusical
    tst.w Bilan
    bne .stop
    tst.w Envol
    bne .stop
    cmp.w #5,Arrangement
    bhs .stop
    cmp.w ReponseMusicale,d0
    bls.s .suite
    move.w d0,ReponseMusicale
    clr.w NoteReponse
.suite
    move.w ReponseMusicale,d1
    beq.s .fin
    cmp.w #4,NoteReponse
    bhs.s .stop
    lsl.w #2,d1
    add.w NoteReponse,d1
    lea Musique+24304,a0
    moveq #0,d0
    move.b (a0,d1.w),d0
    bmi.s .stop
    addq.w #1,NoteReponse
    move.w Mesure,d1
    lsr.w #4,d1
    and.w #$fffe,d1
    cmp.w #3,Arrangement
    blo.s .accord
    add.w #48,d1
.accord
    move.w 16(a0,d1.w),d1
    add.w d0,d1
    lea Musique,a0
    lea (a0,d1.w),a0
    move.l a0,MotifsSon+4
.fin
    rts
.stop
    clr.w ReponseMusicale
    clr.w NoteReponse
    rts
