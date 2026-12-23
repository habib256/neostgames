; Enregistrer la cible à l'instant du contact. GX change dès que le
; premier adversaire tombe. Garder aussi le décalage de la caméra.
ChocEnnemi
    move.w (a5),ChocX
    move.w #160,ChocY
    cmp.w #2,Port
    bne.s .hauteur
    move.w AltitudeG(a5),d1
    sub.w d1,ChocY
.hauteur
    cmp.w #18,Etat
    bne.s .haut
    move.w #175,ChocY
.haut
    cmp.w #19,Etat
    bne.s .or
    subq.w #8,ChocY
.or
    move.w #13,TeinteChoc
    bra.s NoteChoc
ChocBram
    move.w X,ChocX
    move.w #160,ChocY
    move.w Hauteur,d1
    sub.w d1,ChocY
    move.w #15,TeinteChoc
    bra.s NoteChoc
ChocEcu
    move.w X,ChocX
    move.w #161,ChocY
    movem.l d0-d1,-(sp)
    move.w Sens,d0
    muls #17,d0
    add.w d0,ChocX
    move.w HauteurEcu,d1
    muls #12,d1
    sub.w d1,ChocY
    ifd CONTINENT
    moveq #6,d0
    bsr NommeCoup
    endc
    movem.l (sp)+,d0-d1
    move.w #6,TeinteChoc
NoteChoc
    move.w Camera+2,CameraChoc
    move.w #9,DureeChoc
    rts

; La gerbe a sa propre zone, même quand un orbe reste à l'écran
; si le combattant a été projeté ailleurs ou a disparu entre-temps.
DessineChoc
    tst.w DureeChoc
    beq .fin
    move.w CameraChoc,d1
    sub.w Camera+2,d1
    add.w ChocX,d1
    addq.w #8,d1
    and.w #$fff0,d1
    cmp.w #16,d1
    blo .fin
    cmp.w #304,d1
    bhi .fin
    sub.w #16,d1
    lsr.w #1,d1
    move.w ChocY,d0
    sub.w #11,d0
    cmp.w #84,d0
    blo .fin
    cmp.w #176,d0
    bhi .fin
    mulu #160,d0
    add.w d1,d0
    Marque 6,5
    move.l Dos,a0
    adda.w d0,a0
    lea Gerbe,a1
    moveq #0,d0
    ifd CONTINENT
    ; Au gros impact ouvrir les rayons dès la deuxième image.
    cmp.w #13,TeinteChoc
    bne.s .simple
    cmp.w #4,Gel
    blo.s .simple
    cmp.w #9,DureeChoc
    beq.s .dessin
    moveq #2,d0
    bra.s .dessin
.simple
    endc
    cmp.w #6,DureeChoc
    bhi.s .dessin
    moveq #2,d0
    cmp.w #3,DureeChoc
    bhi.s .dessin
    moveq #4,d0
.dessin
    move.w TeinteChoc,d5
    ifd CONTINENT
    cmp.w #5,d5
    bne.s .rayons
    lea NuagesSol,a1
    moveq #0,d0
    cmp.w #3,DureeChoc
    bhi.s .rayons
    moveq #2,d0
.rayons
    endc
    adda.w (a1,d0.w),a1
.mot
    move.w (a1)+,d0
    bmi.s .fin
    lea (a0,d0.w),a2
    move.l (a1)+,d0
    ; Plans 2 et 3 = tous les pixels, puis les rayons. Les plans
    ; 0 et 1 s'en déduisent par échange et choix du centre blanc.
    move.l (a1)+,d2
    move.l d2,d1
    swap d1
    cmp.w #13,d5
    blo.s .blanc
    bhi.s .rouge
    move.w (a1)+,d1
    bra.s .pose
.blanc
    clr.w d2
    move.l d2,d1
    swap d1
.rouge
    addq.l #2,a1
.pose
    move.l (a2),d3
    and.l d0,d3
    or.l d1,d3
    move.l d3,(a2)+
    move.l (a2),d3
    and.l d0,d3
    or.l d2,d3
    move.l d3,(a2)
    bra.s .mot
.fin
    rts
    ifnd CONTINENT
Gerbe incbin "out/impacts.dat"
    endc
