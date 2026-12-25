; Au sommet, Bram sort dans la neige et retrouve Eira. Une fanfare, les
; trois coups de bracelet, puis la ballade. Chaque gemme de la tour ajoute
; 150 points au total du voyage.
SolAube equ 172
PointsGemme equ 150

OuvreAube
    move.w #1,FinPas
    move.w #$2700,sr
    lea AubeVue,a0
    movem.l (a0),d0-d7
    movem.l d0-d7,PaletteAube
    move.w #$2300,sr
    ; Total et record, partagés avec le reste du jeu.
    move.l Partage,a0
    move.w Butin,d0
    mulu #PointsGemme,d0
    ; 1 200 pour le sommet, 450 pour une ascension sans chute.
    add.w #1200,d0
    move.w Chutes,d1
    cmp.w #6,d1
    bhs.s .somme
    mulu #75,d1
    add.w #450,d0
    sub.w d1,d0
.somme
    add.w 2(a0),d0
    cmp.w #10000,d0
    bls.s .total
    move.w #10000,d0
.total
    move.w d0,Total
    move.w d0,2(a0)
    cmp.w 4(a0),d0
    bls.s .record
    move.w d0,4(a0)
.record
    ; Un classement distinct pour chaque point de départ.
    move.w 8(a0),d1
    bne.s .mode
    move.w #3000,d1
.mode
    move.w d1,Plafond
    move.w d0,RecordTour
    lea Departs(pc),a1
    lea 10(a0),a2
.cherche
    cmp.w (a1)+,d1
    beq.s .recordLocal
    addq.l #2,a2
    cmpi.w #0,(a1)
    bne.s .cherche
    bra.s .fini
.recordLocal
    cmp.w (a2),d0
    bhi.s .nouveau
    move.w (a2),RecordTour
    bra.s .fini
.nouveau
    move.w d0,(a2)
.fini
    st 342(a0)             ; modes bonus accessibles pour la session
    clr.w 22(a0)
    clr.w 6(a0)
    clr.w Regard
    moveq #1,d7
.page
    lea AubeVue+32,a1
    move.l Dos,a0
    move.w #32000/40-1,d6
.copie
    movem.l (a1)+,d0-d5/a2-a5
    movem.l d0-d5/a2-a5,(a0)
    lea 40(a0),a0
    dbra d6,.copie
    move.l Dos,a0
    lea 3*160+8(a0),a0
    moveq #DitFin,d0
    bsr TraceConsigne
    bsr ComposeFin
    lea Entete,a1
    move.l Dos,a0
    lea 189*160+8(a0),a0
    bsr Ecrit
    move.l Dos,d0
    move.l Face,Dos
    move.l d0,Face
    dbra d7,.page
    rts

; Deux pas de 20 ms par image.
Aube
    addq.w #2,FinPas
    bpl.s .compte
    move.w #$4000,FinPas
.compte
    ; Après les retrouvailles, afficher le record du même départ
    ; sur les deux pages. Le score de la partie reste en bas.
    cmp.w #301,FinPas
    blo.s .dessin
    cmp.w #305,FinPas
    bhs.s .dessin
    lea GabaritRecord(pc),a0
    lea Entete,a1
.copie
    move.b (a0)+,(a1)+
    bne.s .copie
    lea Entete+10,a1
    move.w RecordTour,d0
    bsr CinqChiffres
    lea Entete+24,a1
    move.w Plafond,d0
    bsr CinqChiffres
    lea Entete,a1
    move.l Dos,a0
    lea 3*160+8(a0),a0
    bsr Ecrit
.dessin
    ; Rendre le fond de Bram : cinq groupes sur soixante lignes.
    move.l Dos,a0
    lea (SolAube-56)*160+64(a0),a0
    lea AubeVue+32+(SolAube-56)*160+64,a1
    moveq #59,d7
.fond
    movem.l (a1)+,d0-d5/a2-a3
    movem.l d0-d5/a2-a3,(a0)
    move.l (a1)+,32(a0)
    move.l (a1)+,36(a0)
    lea 120(a1),a1
    lea 160(a0),a0
    dbra d7,.fond
    move.w FinPas,d0
    lsr.w #2,d0
    cmp.w #16,d0
    blo.s .victoire
    lsr.w #2,d0
    and.w #7,d0
    add.w #528,d0
    bra.s .pose
.victoire
    add.w #176,d0
.pose
    move.w #SolAube,d2
    bsr BramFixe
    ; Fanfare d'une seconde neuf, puis les trois coups de bracelet.
    lea $ffff8800.w,a0
    move.w FinPas,d0
    cmp.w #96,d0
    bhs.s .bracelets
    move.w d0,d2
    and.w #15,d2
    moveq #16,d1
    sub.w d2,d1
    lsr.w #4,d0
    add.w d0,d0
    move.w AirAube(pc,d0.w),d0
.joue
    lsr.w #1,d1
    addq.w #4,d1
    st BruitA
    clr.b (a0)
    move.b d0,2(a0)
    move.b #1,(a0)
    lsr.w #8,d0
    move.b d0,2(a0)
    move.b #8,(a0)
    move.b d1,2(a0)
    rts
.bracelets
    sub.w #96,d0
    cmp.w #3*32,d0
    bhs.s .libre
    moveq #31,d1
    and.w d0,d1
    neg.w d1
    add.w #18,d1
    ble.s .libre
    moveq #71,d0
    bra.s .joue
.libre
    clr.b BruitA
    rts
AirAube dc.w 213,169,142,126,142,106

; Rang de tout le voyage. Sans lanceur, noter la montée seule.
ComposeFin
    lea Entete,a1
    lea GabaritFin(pc),a0
.copie
    move.b (a0)+,(a1)+
    bne.s .copie
    lea Entete,a1
    moveq #'S',d1
    move.w Total,d0
    mulu #100,d0
    divu Plafond,d0
    cmp.w #85,d0
    bhs.s .rang
    moveq #'A',d1
    cmp.w #65,d0
    bhs.s .rang
    moveq #'B',d1
    cmp.w #45,d0
    bhs.s .rang
    moveq #'C',d1
.rang
    move.b d1,5(a1)
    lea 7(a1),a1
    move.w Total,d0
    bsr.s CinqChiffres
    lea Entete,a1
    move.w Butin,d0
    add.b #'0',d0
    move.b d0,19(a1)
    move.l Chrono,d0
    divu #50,d0
    and.l #$ffff,d0
    divu #60,d0
    move.l d0,d2
    lea 31(a1),a1
    bsr DeuxChiffres
    swap d2
    move.w d2,d0
    addq.l #3,a1
    bra DeuxChiffres
CinqChiffres
    and.l #$ffff,d0
    cmp.w #10000,d0
    blo.s .quatre
    move.b #'1',(a1)
    moveq #0,d0
.quatre
    divu #100,d0
    move.l d0,d2
    addq.l #1,a1
    bsr DeuxChiffres
    swap d2
    move.w d2,d0
    addq.l #2,a1
    bra DeuxChiffres
GabaritRecord dc.b "     BEST  0000  OUT OF  0000       ",0
    even
Departs dc.w 10000,8000,6750,5500,4250,3000,0
GabaritFin dc.b "RANK A  0000  GEMS 0/9   CLIMB 00:00",0
    even

    section data
AubeVue incbin "out/aube.bin"
    section bss
RecordTour ds.w 1
Plafond ds.w 1
FinPas ds.w 1
Total ds.w 1
PaletteAube ds.w 16
    section text
