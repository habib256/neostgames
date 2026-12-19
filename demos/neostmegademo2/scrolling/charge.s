; Un seul espace de travail partagé par les cinq programmes.
    section text
Menu
    clr.w Index
    bsr Charge
    tst.w d0
    ble Sortie
    cmp.w #4,d0
    bhi Sortie
    move.w d0,Index
    bsr Charge
    bra Menu
Sortie
    clr.w -(sp)
    trap #1
Charge
    pea Attente(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    lea Fichiers(pc),a0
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
    lea Limite,a0
    ; Aligner le tampon de lecture même pour un bloc de taille impaire.
    move.l Taille,d1
    addq.l #1,d1
    and.l #$fffffffe,d1
    suba.l d1,a0
    move.l a0,Flux
    move.l a0,-(sp)
    move.l Taille,-(sp)
    move.w d0,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    move.l d0,Lu
    move.w Canal,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    move.l Lu,d0
    cmp.l Taille,d0
    bne Erreur
    ; Bloc LZ4 brut, produit et vérifié par le constructeur du disque.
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
.litteral
    move.b (a0)+,(a1)+
    subq.l #1,d0
    bne.s .litteral
    cmpa.l a4,a0
    beq.s Reloge
.distance
    moveq #0,d1
    move.b 1(a0),d1
    lsl.w #8,d1
    move.b (a0),d1
    addq.l #2,a0
    move.l a1,a2
    suba.l d1,a2
    moveq #15,d0
    and.w d2,d0
    bsr Longueur
    addq.l #4,d0
.copie
    move.b (a2)+,(a1)+
    subq.l #1,d0
    bne.s .copie
    bra.s .suite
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
    move.l 2(a1),-(sp)
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    rts
Erreur
    pea Message(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    bra Sortie
Attente dc.b 27,69,"  SCROLLING  /  Loading...",0
Message dc.b 13,10,"Scrolling disk read error",13,10,0
    even
    include "out/catalogue.i"
    section bss
Index ds.w 1
Canal ds.w 1
Taille ds.l 1
Flux ds.l 1
Lu ds.l 1
Programme ds.b 916000
Limite ds.w 1
    end
