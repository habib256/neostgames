; Un seul espace de travail partagé par tous les programmes.
    section text
    ifd COLLECTION
    ifd CONTROLE
    move.w #1,Index
    bra Charge
Horloge
    move.l $466.w,d0
    rts
Chrono
    pea Horloge(pc)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    rts
Releve dc.b "CHRONO68"
    dc.l Programme
DebutLecture dc.l 0
FinLecture dc.l 0
FinLZ dc.l 0
FinFiltre dc.l 0
    endc
Accueil
    pea Demarre
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    tst.w d0
    beq Sortie
    subq.w #1,d0
    ; Un seul catalogue. Chaque ligne donne le programme et son paramètre.
    beq Spectacle
    subq.w #1,d0
    add.w d0,d0
    lea Catalogue(pc),a0
    moveq #0,d1
    move.b (a0,d0.w),d1
    move.w d1,Index
    move.b 1(a0,d0.w),d1
    cmp.w #7,Index
    bne.s .lance
    move.w Vitesse,d1
.lance
    move.w d1,Parametre
    bsr Charge
    bra Accueil
Catalogue
    include "out/choix.i"
Spectacle
    ; -1 demande un seul passage. Un retour nul interrompt la visite.
    move.w #-1,Parametre
    move.w #5,Index
    bsr Charge
    tst.w d0
    beq Accueil
    move.w #6,Index
    bsr Charge
    tst.w d0
    beq Accueil
    bra Visite
    else
Menu
    clr.w Parametre
    clr.w Index
    bsr Charge
    tst.w d0
    ble Sortie
    cmp.w #5,d0
    beq.s Visite
    cmp.w #4,d0
    bhi Sortie
    move.w d0,Index
    bsr Charge
    bra Menu
    endc
Visite
    move.w #1536,Parametre
    move.w #1,Index
.suite
    bsr Charge
    tst.w d0
    beq.s .fin
    addq.w #1,Index
    cmp.w #4,Index
    bls.s .suite
.fin
    ifd COLLECTION
    bra Accueil
    else
    bra Menu
    endc
Sortie
    clr.w -(sp)
    trap #1
Charge
    ifnd COLLECTION
    pea Attente(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    endc
    lea Fichiers,a0
    move.w Index,d0
    lsl.w #3,d0
    adda.w d0,a0
    move.l (a0)+,a1
    move.l (a0),Taille
    clr.w -(sp)
    move.l a1,-(sp)
    move.w #$3d,-(sp)
    trap #1
    addq.l #8,sp
    tst.l d0
    bmi Erreur
    move.w d0,Canal
    ifd COLLECTION
    bsr AfficheCourse
    ifd CONTROLE
    bsr Chrono
    move.l d0,DebutLecture
    endc
    endc
    lea Limite,a0
    ; Aligner le tampon de lecture même pour un bloc de taille impaire.
    move.l Taille,d1
    addq.l #1,d1
    and.l #$fffffffe,d1
    suba.l d1,a0
    move.l a0,Flux
    ifd COLLECTION
    ; Quatre lectures alignées sur des secteurs, la dernière prend le reste.
    ; Une case n'est validée qu'après la lecture complète de son bloc.
    move.l Taille,d1
    lsr.l #2,d1
    and.l #$fffffe00,d1
    move.l d1,Bloc
    clr.l Lu
    move.w #3,Restants
.lecture
    tst.w Restants
    bne.s .lit
    move.l Taille,d1
    sub.l Lu,d1
    move.l d1,Bloc
.lit
    move.l Flux,d1
    add.l Lu,d1
    move.l d1,-(sp)
    move.l Bloc,-(sp)
    move.w Canal,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    cmp.l Bloc,d0
    bne.s .ferme
    add.l d0,Lu
    bsr Progression
    bsr Progression
    subq.w #1,Restants
    bpl.s .lecture
.ferme
    else
    move.l a0,-(sp)
    move.l Taille,-(sp)
    move.w d0,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    move.l d0,Lu
    endc
    move.w Canal,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    move.l Lu,d0
    cmp.l Taille,d0
    bne Erreur
    ifd CONTROLE
    bsr Chrono
    move.l d0,FinLecture
    endc
    ifd COLLECTION
    ; Pack68, adresses paires et disjointes. Le code peut détruire
    ; D0-D7/A0-A6. Les huit octets de garde suivent le tampon de lecture.
    lea Limite,a0
    clr.l (a0)+
    clr.l (a0)
    lea Decodeurs,a2
    move.w Index,d0
    lsl.w #2,d0
    move.l (a2,d0.w),a2
    move.l Flux,a0
    lea Programme,a1
    move.l Taille,d0
    jsr (a2)
    else
    ; Scrolling autonome garde son décodeur LZ4 compact.
    move.l Flux,a0
    move.l a0,a4
    adda.l Taille,a4
    lea Programme,a1
.suite
    moveq #0,d2
    move.b (a0)+,d2
    move.l d2,d0
    lsr.w #4,d0
    bsr Longueur
    tst.l d0
    beq.s .distance
    subq.l #1,d0
.litteral
    move.b (a0)+,(a1)+
    dbra d0,.litteral
    sub.l #65536,d0
    bpl.s .litteral
    cmpa.l a4,a0
    beq Deplie
.distance
    moveq #0,d1
    move.b 1(a0),d1
    lsl.w #8,d1
    move.b (a0),d1
    addq.l #2,a0
    move.l a1,a2
    suba.l d1,a2
    move.l d1,d4
    moveq #15,d0
    and.w d2,d0
    bsr Longueur
    ; Les prédictions exactes engendrent de longues plages nulles.
    ; Des écritures longues accélèrent la répétition d'un octet nul.
    cmp.w #1,d4
    bne.s .ordinaire
    tst.b (a2)
    bne.s .ordinaire
    cmp.l #32,d0
    blo.s .ordinaire
    addq.l #4,d0
    move.l a1,d1
    btst #0,d1
    beq.s .aligne
    clr.b (a1)+
    subq.l #1,d0
.aligne
    move.l d0,d1
    lsr.l #4,d1
    subq.w #1,d1
    moveq #0,d3
.zeros
    move.l d3,(a1)+
    move.l d3,(a1)+
    move.l d3,(a1)+
    move.l d3,(a1)+
    dbra d1,.zeros
    and.w #15,d0
    beq .suite
    subq.w #1,d0
.reste
    move.b d3,(a1)+
    dbra d0,.reste
    bra .suite
.ordinaire
    ; DBRA compte sur 16 bits. Une plage uniforme peut dépasser 64 Kio.
    addq.l #3,d0
.copie
    move.b (a2)+,(a1)+
    dbra d0,.copie
    sub.l #65536,d0
    bpl.s .copie
    bra .suite
Longueur
    cmp.w #15,d0
    bne.s .fin
    moveq #0,d1
.plus
    move.b (a0)+,d1
    add.l d1,d0
    cmp.b #255,d1
    beq.s .plus
.fin
    rts
Deplie
    endc
    ifd CONTROLE
    bsr Chrono
    move.l d0,FinLZ
    endc
    ifd COLLECTION
    bsr Progression
    lea Filtres,a0
    move.w Index,d0
    lsl.w #2,d0
    move.l (a0,d0.w),a0
    lea Programme,a1
    bsr NgRestaurePredictions
    bsr Progression
    ifd CONTROLE
    bsr Chrono
    move.l d0,FinFiltre
.attend
    bra.s .attend
    endc
    endc
Reloge
    lea Programme,a0
    lea 28(a0),a1
    move.l a1,d3
    move.l a1,a2
    adda.l 2(a0),a2
    adda.l 6(a0),a2
    move.l a2,a3
    move.l (a2)+,d0
    beq.s .bss
    move.l a1,a4
    adda.l d0,a4
.corrige
    add.l d3,(a4)
.suivant
    moveq #0,d0
    move.b (a2)+,d0
    beq.s .bss
    cmp.b #1,d0
    bne.s .court
    lea 254(a4),a4
    bra.s .suivant
.court
    adda.w d0,a4
    bra.s .corrige
.bss
    move.l 10(a0),d0
    lsr.l #1,d0
.zero
    clr.w (a3)+
    subq.l #1,d0
    bne.s .zero
    ; Reprendre l’adresse du PEA Demarre de systeme.i. L’appel revient
    ; au chargeur au lieu de terminer le processus avec Pterm0.
    ifd COLLECTION
    move.l a1,-(sp)
    pea ArreteCourse
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    move.l (sp)+,a1
    endc
    move.l 2(a1),a0
    tst.w Index
    beq.s .appel
    ; Chaque programme sauf le menu réserve un mot juste avant son entrée.
    cmp.l #$4d444949,-6(a0)
    bne Erreur
    move.w Parametre,-2(a0)
.appel
    move.l a0,-(sp)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    ifd COLLECTION
    move.l d0,-(sp)
    bsr MasqueCourse
    move.l (sp)+,d0
    endc
    rts
Erreur
    ifd COLLECTION
    tst.l Jauge
    beq.s .message
    bsr MasqueCourse
.message
    endc
    pea Message
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    bra Sortie
    ifd COLLECTION
    include "portail.i"
    include "attente.i"
    include "../../sdk/asm/common/prediction.i"
Message dc.b 13,10,"Megademo II disk read error",13,10,0
    even
    ifd CONTROLE
    include "mesure.i"
    else
    include "out/collection.i"
    endc
    even
DeplieLZ4 incbin "out/mega/lz4-fastest.bin"
DeplieZX0 incbin "out/mega/zx0.bin"
    else
Attente dc.b 27,69,"  SCROLLING  /  Loading...",0
Message dc.b 13,10,"Scrolling disk read error",13,10,0
    even
    include "out/catalogue.i"
    endc
    section bss
    ifd COLLECTION
Jauge ds.l 1
SauvePalette ds.w 16
Bloc ds.l 1
Restants ds.w 1
EtatSysteme ds.b 64
Ecran ds.l 1
Page ds.w 1
Ligne ds.w 1
Vitesse ds.w 1
Action ds.w 1
Trame ds.w 1
Mix ds.b 1
Ports ds.b 1
Muet ds.w 1
    endc
Parametre ds.w 1
Index ds.w 1
Canal ds.w 1
Taille ds.l 1
Flux ds.l 1
Lu ds.l 1
Programme ds.b 916000
    ifd COLLECTION
Limite ds.b 8
    else
Limite ds.w 1
    endc
    end
