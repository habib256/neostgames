; Impacts à terre : gel bref, recul de l'adversaire et éclat au contact.
; Le jeu montre une image tous les deux pas. Geler deux pas ne répète qu'une
; image, ce que font déjà les poses de repos. Quatre pas en répètent deux,
; soit 80 ms : le coup s'arrête sans que la commande semble en retard.
; Réservé aux parades précises, éliminations et coups chargés.
PasGel equ 4
DureeRecul equ 12            ; huit pas de glissade, puis disparition
DureeEclat equ 10
Reflue equ $8000+32          ; pose sur le dos, au-dessus du frétillement
FinRecul equ Reflue-DureeRecul
FinChute equ Reflue-30       ; l'archer saute, puis tombe sous sa planche

; Entrée de salle. Conserve tous les registres.
ImpactDebut
    movem.l d0/a0,-(sp)
    lea ImpactVars,a0
    moveq #(FinImpact-ImpactVars)/2-1,d0
.efface
    clr.w (a0)+
    dbra d0,.efface
    movem.l (sp)+,d0/a0
    rts

; Début de chaque pas. Z=0 : pas gelé, ne rien simuler. Les entrées restent
; lues à chaque pas et leurs fronts s'accumulent. La note en cours, décomptée
; par EntreesTerre, continue aussi. Seul l'éclat s'anime pendant le gel.
PasImpact
    tst.w Eclat+4
    beq.s .gel
    subq.w #1,Eclat+4
.gel
    tst.w Gel
    beq.s .reculs
    subq.w #1,Gel
    bsr EntreesTerre
    move.w Front,d0
    or.w d0,Appuis
    moveq #1,d0
    rts
.reculs
    lea Fantomes,a0
    moveq #2,d1
.fiche
    tst.w 10(a0)
    beq.s .suivante
    subq.w #1,10(a0)
    move.w #FinRecul,d0
    tst.w d1                 ; la dernière fiche est l'archer, qui tombe
    bne.s .duree
    move.w #FinChute,d0
.duree
    cmp.w 10(a0),d0
    blo.s .glisse
    clr.w 10(a0)
    bra.s .suivante
.glisse
    cmp.w #Reflue-8,10(a0)
    blo.s .suivante
    move.w 2(a0),d0
    bsr.s Glissade
.suivante
    lea 12(a0),a0
    dbra d1,.fiche
    moveq #0,d0
    rts

; Avancer la fiche A0 de D0, sans dépasser ses butées 4(a0) et 6(a0).
; Elles tiennent dans la plateforme. Détruit D0.
Glissade
    add.w (a0),d0
    cmp.w 4(a0),d0
    blt.s .fin
    cmp.w 6(a0),d0
    bgt.s .fin
    move.w d0,(a0)
.fin
    rts

; Après EntreesTerre, au premier pas actif : rendre les appuis donnés
; pendant le gel. Un appui déjà relâché vaut un appui d'un pas. Un sens
; tenu l'emporte sur l'autre, tapoté pendant le gel. Détruit D0.
RendAppuis
    move.w Appuis,d0
    beq.s .fin
    clr.w Appuis
    or.w d0,Front
    move.w d0,-(sp)
    move.w Direction,d0
    and.w #12,d0
    beq.s .libre
    and.w #$f3,(sp)
.libre
    move.w (sp)+,d0
    or.w d0,Direction
.fin
    rts

; Le crabe retourné reste dans sa fiche. Le faire glisser huit pas, en
; s'éloignant de Bram. A2 = fiche, 10(a2) vient d'être décompté.
ReculDos
    cmp.w #$8000+DureeDos-8,10(a2)
    blo.s .fin
    move.l a0,-(sp)
    move.l a2,a0
    bsr SensRecul
    bsr.s Glissade
    move.l (sp)+,a0
.fin
    rts

; D0 = un pixel, vers le côté opposé à Bram.
SensRecul
    moveq #16,d0
    move.w (a2),-(sp)
    move.w BramX,-(sp)
    cmpm.w (sp)+,(sp)+
    bge.s .fin
    neg.w d0
.fin
    rts

; Coup reçu par la fiche A2, avant toute remise à zéro. L'image du recul vit
; dans une copie : les fiches réécrites par une vague restent intactes.
; Conserve tous les registres.
ImpactFort
    move.w #PasGel,Gel
ImpactFiche
    movem.l d0-d2/a0-a1,-(sp)
    lea Fantomes,a0
    move.l a2,d1
    sub.l #Crabes,d1
    adda.w d1,a0
    ; Un coup chargé étourdit puis élimine dans le même pas : une copie suffit.
    cmp.w #Reflue,10(a0)
    beq.s .fin
    cmpa.l #Archer,a2
    beq.s .copie
    tst.w 10(a2)
    bmi.s .copie
    move.l a0,-(sp)
    bsr RenverseCrabe        ; déjà prêt si le crabe était sur le dos
    move.l (sp)+,a0
.copie
    move.w (a2),(a0)
    bsr SensRecul
    move.w d0,2(a0)
    move.w 4(a2),4(a0)
    move.w 6(a2),6(a0)
    move.w 8(a2),8(a0)
    move.w #Reflue,10(a0)
    bsr.s EclatFiche
.fin
    movem.l (sp)+,d0-d2/a0-a1
    rts

; Parade du crabe A2 : il glisse lui-même. Conserve tous les registres.
ImpactParade
    movem.l d0-d1,-(sp)
    move.w #PasGel,Gel
    bsr.s EclatFiche
    movem.l (sp)+,d0-d1
    rts

; Seul le renvoi gèle le jeu. Une garde tenue produit le même
; éclat au contact, sans interrompre le déplacement.
ImpactTrait
    move.w #PasGel,Gel
EclatTrait
    move.w FlecheX,Eclat
    move.w FlecheY,Eclat+2
    move.w #DureeEclat,Eclat+4
    rts

; L'éclat se place entre Bram et sa cible. Détruit D0-D1.
EclatFiche
    bsr SensRecul
    lsl.w #3,d0
    neg.w d0
    add.w (a2),d0
    move.w d0,Eclat
    move.w 8(a2),d1
    sub.w #11*16,d1
    cmpa.l #Archer,a2
    bne.s .pose
    sub.w #13*16,d1
.pose
    move.w d1,Eclat+2
    move.w #DureeEclat,Eclat+4
    rts

; Quatre empreintes par page, distinctes de la liste commune : trois reculs
; puis l'éclat. Zéro si l'emplacement est vide. A2 = celles de la page.
MesTraces
    lea TracesImpact,a2
    tst.w PagePlage
    beq.s .fin
    addq.l #8,a2
.fin
    rts

; Restaurer le fond avant les acteurs. A1 = paysage, A6 = page.
; Même codage que la liste commune. Conserve A1, A2, A5 et A6.
ImpactEfface
    movem.l a2/a5,-(sp)
    bsr MesTraces
    move.l a2,a5
    moveq #3,d7
.trace
    move.w (a5),d0
    beq.s .suivante
    clr.w (a5)
    moveq #15,d6             ; éclat ou scarabée : deux groupes
    bclr #0,d0
    bne.s .crabe
    bclr #15,d0
    bne.s .archer
    moveq #11,d6
    lea (a1,d0.w),a3
    lea (a6,d0.w),a0
.petit
    movem.l (a3),d1-d4
    movem.l d1-d4,(a0)
    lea 160(a3),a3
    lea 160(a0),a0
    dbra d6,.petit
    bra.s .suivante
.crabe
    moveq #25,d6
    bra.s .large
.archer
    moveq #42,d6
.large
    lea (a1,d0.w),a3
    lea (a6,d0.w),a0
.ligne
    movem.l (a3)+,d0-d5/a2/a4
    movem.l d0-d5/a2/a4,(a0)
    move.l (a3)+,32(a0)
    move.l (a3)+,36(a0)
    lea 120(a3),a3
    lea 160(a0),a0
    dbra d6,.ligne
.suivante
    addq.l #2,a5
    dbra d7,.trace
    movem.l (sp)+,a2/a5
    rts

; Dessiner les reculs avant Bram. Le dessin d'origine reçoit la copie et
; note son empreinte dans notre liste. Détruit D0-D7/A0-A4.
ImpactDessine
    move.l Efface,-(sp)
    bsr MesTraces
    move.l a2,a4
    lea Fantomes,a2
    moveq #2,d7
.fiche
    move.w 10(a2),d0
    beq .suivante
    tst.w d7
    beq.s .montre
    ; Un clignotement d'une image sur deux pendant les six derniers pas.
    cmp.w #FinRecul+6,d0
    bhs.s .montre
    btst #1,d0
    beq .suivante
.montre
    move.l a4,Efface
    movem.l d7/a2/a4,-(sp)
    tst.w d7
    beq.s .archer
    bsr DessineCrabe
    bra.s .fait
.archer
    ; L'archer est aligné sur seize pixels. Il saute, arc baissé, puis
    ; tombe sous sa planche. La flèche est dessinée par l'appel normal.
    movem.l Archer,d1-d3
    movem.l d1-d3,-(sp)
    move.w Tension,-(sp)
    move.w FlecheX,-(sp)
    movem.l (a2),d1-d3
    movem.l d1-d3,Archer
    clr.w Archer+10
    ; Pas t de la chute : t*t/4 - 3*t pixels, jusqu'au bas du décor.
    move.w #Reflue,d0
    sub.w 10(a2),d0
    move.w d0,d1
    mulu d1,d1
    lsl.w #2,d1
    mulu #48,d0
    sub.w d0,d1
    add.w d1,Archer+8
    cmp.w #186*16,Archer+8
    ble.s .visible
    move.w #186*16,Archer+8
.visible
    clr.w Tension
    clr.w FlecheX
    bsr DessineArcher
    move.w (sp)+,FlecheX
    move.w (sp)+,Tension
    movem.l (sp)+,d1-d3
    movem.l d1-d3,Archer
.fait
    movem.l (sp)+,d7/a2/a4
.suivante
    addq.l #2,a4
    lea 12(a2),a2
    dbra d7,.fiche
    move.l (sp)+,Efface
    rts

; Étoile de seize pixels sur douze lignes, par-dessus Bram. Encre des
; reflets de Lumiere, commune aux vingt palettes. Détruit D0-D7/A0-A2.
EclatDessine
    move.w Eclat+4,d0
    beq .fin
    lea Etoiles(pc),a1
    cmp.w #7,d0
    bhs.s .petite
    cmp.w #3,d0
    blo.s .petite
    lea 24(a1),a1
.petite
    move.w Eclat,d0
    asr.w #4,d0
    subq.w #8,d0
    bmi.s .fin
    cmp.w #303,d0
    bhi.s .fin
    move.w Eclat+2,d1
    asr.w #4,d1
    add.w Camera,d1
    subq.w #6,d1
    cmp.w #14,d1
    blt.s .fin
    cmp.w #175,d1
    bgt.s .fin
    move.w d0,d2
    and.w #15,d2
    sub.w d2,d0
    lsr.w #1,d0
    mulu #160,d1
    add.w d0,d1
    lea (a6,d1.w),a0
    bsr MesTraces
    move.w d1,6(a2)
    moveq #11,d7
.ligne
    moveq #0,d0
    move.w (a1)+,d0
    swap d0
    lsr.l d2,d0
    move.w d0,d1
    swap d0
    or.w d0,(a0)
    or.w d0,2(a0)
    or.w d0,4(a0)
    or.w d1,8(a0)
    or.w d1,10(a0)
    or.w d1,12(a0)
    not.w d0
    not.w d1
    and.w d0,6(a0)
    and.w d1,14(a0)
    lea 160(a0),a0
    dbra d7,.ligne
.fin
    rts
Etoiles
    dc.w $0000,$0000,$0100,$0100,$0540,$0380,$1ff0,$0380,$0540,$0100,$0100,$0000
    dc.w $0100,$2108,$1110,$0920,$0540,$0000,$f83e,$0540,$0920,$1110,$2108,$0100

    section data
    section bss
ImpactVars
Gel ds.w 1
Appuis ds.w 1                ; fronts reçus pendant le gel
Eclat ds.w 3                 ; x et y au seizième, pas restants
Fantomes ds.w 3*6            ; x, vitesse, butées, pied, pose et durée
TracesImpact ds.w 2*4
FinImpact
    section text
