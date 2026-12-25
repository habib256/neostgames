; Une idée de jeu dans quatre salles. Windmills : rafales. Ice Bridge :
; sol glissant. The Winch : plateau mobile. Great Forge : plaques chaudes.
; MecaPas précède le déplacement de Bram. MecaDessine reçoit A6 = page
; de travail, après la restauration du fond et avant les acteurs.
    include "out/mecas.i"
SalleMoulins equ 5
SalleGlace equ 8
SalleTreuil equ 12
SalleForge equ 17
; Cycles de 256 pas, soit 5,12 s en PAL. L'annonce précède toujours l'effet.
VentAnnonce equ 128
VentSouffle equ 176
ForgeAnnonce equ 144
ForgeBrule equ 208
Manche_Y equ 48*160+192/2

; Conserve A0, encore attendu par Pointeurs. Remet en place les données de
; la salle du treuil, modifiées par une visite précédente.
MecaDebut
    move.l a0,-(sp)
    lea DebutMeca,a0
    moveq #(FinMeca-DebutMeca)/2-1,d0
.raz
    clr.w (a0)+
    dbra d0,.raz
    move.w #TreuilDepart*16,TreuilSol
    move.w #TreuilDepart-27,TreuilTresor
    move.w #-16,SensTreuil
    move.w #TreuilDepart,TracesMeca
    move.w #TreuilDepart,TracesMeca+TailleTrace
    cmp.w #SalleTreuil,Etape
    beq.s .fin
    clr.w TracesMeca
    clr.w TracesMeca+TailleTrace
.fin
    move.l (sp)+,a0
    rts

; Un pas de 20 ms. Détruit D0-D3/A0-A1.
MecaPas
    cmp.w #4,Etat
    bne.s .fin
    addq.w #1,TempsMeca
    move.w Etape,d0
    cmp.w #SalleTreuil,d0
    beq PasTreuil
    cmp.w #SalleForge,d0
    beq PasForge
    cmp.w #SalleMoulins,d0
    beq PasVent
.fin
    rts

; Un pixel par image, arrêt d'une demi-seconde aux deux bouts. Le sol, le
; trésor et Bram se déplacent ensemble. Le plateau reste traversable par
; dessous comme les autres, donc il ne peut coincer personne.
PasTreuil
    tst.w PauseTreuil
    beq.s .bouge
    subq.w #1,PauseTreuil
    rts
.bouge
    btst #0,TempsMeca+1
    beq .fin
    move.w TreuilSol,d0
    move.w SensTreuil,d1
    move.w d0,d2
    add.w d1,d2
    move.w d2,TreuilSol
    move.w d1,d3
    asr.w #4,d3
    add.w d3,TreuilTresor
    cmp.w #TreuilHaut*16,d2
    beq.s .bout
    cmp.w #TreuilBas*16,d2
    bne.s .porte
.bout
    neg.w SensTreuil
    move.w #24,PauseTreuil
.porte
    tst.l Echelle
    bne .fin
    move.w BramX,d3
    cmp.w #(TreuilX-3)*16,d3
    blt.s .fin
    cmp.w #(TreuilX+66)*16,d3
    bgt.s .fin
    tst.w Sol
    beq.s .vol
    cmp.w Sol,d0
    bne .fin
    move.w d2,Sol
    move.w d2,BramY
    rts
.vol
    ; Le plateau remonte sous des pieds qui tombent. Sans cette reprise,
    ; il les dépasserait entre deux balayages.
    tst.w Chute
    bmi.s .fin
    move.w BramY,d3
    cmp.w d0,d3
    bgt.s .fin
    cmp.w d2,d3
    ble.s .fin
    move.w d2,BramY
.fin
    rts

; La plaque ne blesse que des semelles posées, jamais un saut.
PasForge
    lea Plaques(pc),a0
    moveq #2,d3
.plaque
    move.w TempsMeca,d0
    add.w 8(a0),d0
    and.w #255,d0
    cmp.w #ForgeBrule,d0
    blo.s .suite
    bne.s .chaude
    tst.w Duree
    bne.s .chaude
    move.w #1400,Note
    move.w #6,Duree
.chaude
    tst.w Protection
    bne.s .suite
    move.w Sol,d0
    cmp.w 6(a0),d0
    bne.s .suite
    move.w BramX,d0
    cmp.w 2(a0),d0
    blt.s .suite
    cmp.w 4(a0),d0
    bgt.s .suite
    bra Blesse
.suite
    lea 10(a0),a0
    dbra d3,.plaque
    rts
; Adresse écran du bord haut, limites et hauteur en seizièmes, décalage.
Plaques
    dc.w 175*160+96/2,96*16,143*16,176*16,0
    dc.w 175*160+176/2,176*16,223*16,176*16,128
    dc.w 91*160+128/2,128*16,175*16,92*16,64

; Le vent porte ou retient un bond déjà lancé, d'un demi-pixel par pas.
; Un saut vertical, une échelle et la marche n'en dépendent pas.
; Le sens alterne à chaque cycle.
PasVent
    move.w TempsMeca,d0
    move.w d0,d1
    and.w #255,d0
    cmp.w #VentSouffle,d0
    blo.s .fin
    bne.s .souffle
    tst.w Duree
    bne.s .souffle
    move.w #900,Note
    move.w #8,Duree
.souffle
    tst.w Sol
    bne.s .fin
    tst.l Echelle
    bne.s .fin
    tst.w Accoste
    bne.s .fin
    tst.w Elan
    beq.s .fin
    moveq #8,d2
    btst #8,d1
    beq.s .pousse
    neg.w d2
.pousse
    add.w d2,BramX
.fin
    rts

; D0 = vitesse visée, D2 = variation maximale. Sur la glace, garder le
; départ habituel mais freiner et tourner plus doucement. Le sable et le
; vol gardent leur adhérence. Conserve D0, détruit D1.
MecaAdherence
    clr.w Derape
    cmp.w #SalleGlace,Etape
    bne.s .fin
    move.w Sol,d1
    beq.s .fin
    cmp.w #176*16,d1
    beq.s .fin
    move.w Elan,d1
    beq.s .fin
    tst.w d0
    beq.s .neutre
    eor.w d0,d1
    bpl.s .fin
    moveq #3,d2
    st Derape
    rts
.neutre
    moveq #1,d2
    st Derape
    tst.w d1
    bpl.s .allure
    neg.w d1
.allure
    cmp.w #10,d1
    blo.s .fin
    ; Garder la pose de freinage tant que les semelles dérapent.
    move.w #9,Freinage
.fin
    rts

; Freiner sur la glace ou avancer accroupi permet d'atteindre le bord
; sans le franchir. Le tapis et le courant gardent leur poussée, les
; planches cassées restent traversables. Détruit D0-D1/A0.
MecaRebord
    tst.w Derape
    bne.s .verifie
    tst.w Accroupi
    beq.s .fin
    tst.w Elan
    beq.s .fin
.verifie
    move.l Solides,a0
    move.w BramX,d0
.troncon
    tst.w (a0)
    beq.s .fin
    move.w 4(a0),d1
    cmp.w Sol,d1
    bne.s .autre
    cmp.w (a0),d0
    blt.s .autre
    cmp.w 2(a0),d0
    bgt.s .autre
    add.w Elan,d0
    cmp.w (a0),d0
    blt.s .arrete
    cmp.w 2(a0),d0
    ble.s .fin
.arrete
    clr.w Elan
.fin
    rts
.autre
    addq.l #6,a0
    bra.s .troncon

; Chaque page garde ses propres traces. Conserve A6.
MecaDessine
    lea TracesMeca,a2
    tst.w PagePlage
    beq.s .page
    lea TailleTrace(a2),a2
.page
    move.w Etape,d0
    cmp.w #SalleTreuil,d0
    beq DessineTreuil
    cmp.w #SalleForge,d0
    beq DessineForge
    cmp.w #SalleMoulins,d0
    beq DessineVent
    rts

; Quatre groupes opaques sur treize lignes.
DessineTreuil
    move.w (a2),d0
    move.w TreuilSol,d1
    lsr.w #4,d1
    move.w d1,(a2)
    cmp.w d0,d1
    beq.s .pose
    subq.w #1,d0
    mulu #160,d0
    add.w #TreuilX/2,d0
    lea Vallee,a1
    adda.l d0,a1
    lea (a6,d0.l),a0
    moveq #12,d7
.fond
    movem.l (a1),d0/d2-d6/a3-a4
    movem.l d0/d2-d6/a3-a4,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.fond
.pose
    subq.w #1,d1
    mulu #160,d1
    lea TreuilX/2(a6,d1.l),a0
    lea Plateau,a1
    moveq #12,d7
.ligne
    movem.l (a1)+,d0-d6/a3
    movem.l d0-d6/a3,(a0)
    lea 160(a0),a0
    dbra d7,.ligne
    rts

; Par plaque et par page : 0 froide, 1 annoncée, 2 brûlante. Une plaque
; froide n'est repeinte qu'une fois par page.
DessineForge
    lea Plaques(pc),a5
    moveq #2,d6
.plaque
    move.w TempsMeca,d5
    add.w 8(a5),d5
    and.w #255,d5
    moveq #0,d4
    cmp.w #ForgeAnnonce,d5
    blo.s .etat
    moveq #1,d4
    cmp.w #ForgeBrule,d5
    blo.s .etat
    moveq #2,d4
.etat
    move.w (a2),d3
    move.w d4,(a2)+
    move.w d3,d0
    or.w d4,d0
    beq .suite
    moveq #0,d0
    move.w (a5),d0
    lea (a6,d0.l),a0
    lea Vallee,a1
    adda.l d0,a1
    or.w d4,d3
    btst #1,d3
    beq.s .metal
    ; Les huit lignes des flammes, au-dessus de la plaque.
    lea -8*160(a0),a3
    lea -8*160(a1),a4
    moveq #7,d7
.air
    movem.l (a4)+,d0-d3
    movem.l d0-d3,(a3)
    move.l (a4)+,16(a3)
    move.l (a4)+,20(a3)
    lea 136(a4),a4
    lea 160(a3),a3
    dbra d7,.air
.metal
    move.w #136,d3
    tst.w d4
    beq.s .peint
    btst #1,d4
    bne.s .ardente
    ; Clignoter de plus en plus vite avant la brûlure.
    moveq #3,d0
    cmp.w #ForgeBrule-24,d5
    blo.s .battement
    moveq #2,d0
.battement
    btst d0,d5
    beq.s .peint
    lea Tiede,a1
    moveq #0,d3
    bra.s .peint
.ardente
    lea Ardente,a1
    moveq #0,d3
.peint
    move.l a0,a3
    moveq #11,d7
.ligne
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)+
    adda.w d3,a1
    lea 136(a3),a3
    dbra d7,.ligne
    btst #1,d4
    beq.s .suite
    lea -8*160(a0),a0
    lea Flammes,a1
    btst #2,d5
    beq.s .flamme
    lea 80(a1),a1
.flamme
    moveq #7,d7
.langue
    move.w (a1)+,d0
    swap d0
    move.w -2(a1),d0
    move.l (a1)+,d1
    move.l (a1)+,d2
    rept 3
    and.l d0,(a0)
    or.l d1,(a0)+
    and.l d0,(a0)
    or.l d2,(a0)+
    endr
    lea 136(a0),a0
    dbra d7,.langue
.suite
    lea 10(a5),a5
    dbra d6,.plaque
    rts

; La manche à air annonce le sens. Des traits clairs filent ensuite avec le
; vent. Les traits évitent la grille, dont la restauration est à part.
DessineVent
    move.w TempsMeca,d6
    move.w d6,d5
    and.w #255,d5
    moveq #0,d4
    cmp.w #VentAnnonce,d5
    blo.s .manche
    moveq #1,d4
.manche
    ; Numéro de vue : 0 au repos, puis 1 à 4. Ne la recopier que si elle
    ; change, ou si Bram ou une flèche ont pu rétablir le fond dessous.
    tst.w d4
    beq.s .vue
    btst #4,d6
    beq.s .sens
    addq.w #1,d4
.sens
    btst #8,d6
    beq.s .vue
    addq.w #2,d4
.vue
    move.w (a2),d3
    move.w d4,(a2)+
    tst.w FlecheX
    bne.s .couverte
    cmp.w #150*16,BramX
    blo.s .libre
    cmp.w #115*16,BramY
    bhi.s .libre
.couverte
    move.w #4,Couverte
.libre
    cmp.w d3,d4
    bne.s .change
    tst.w Couverte
    beq .posee
    tst.w d4
    beq .posee
.change
    lea Manche_Y(a6),a0
    lea Vallee+Manche_Y,a1
    move.w #136,d3
    move.w d4,d0
    beq.s .copie
    moveq #0,d3
    subq.w #1,d0
    mulu #14*24,d0
    lea VentDroite0,a1
    adda.w d0,a1
.copie
    moveq #13,d7
.toile
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    adda.w d3,a1
    lea 136(a0),a0
    dbra d7,.toile
    ; Répartir le travail : sur l'image où la manche vient de battre, les
    ; traits de cette page attendent la suivante.
    tst.w Couverte
    bne.s .posee
    tst.w d4
    bne .fin
.posee
    tst.w Couverte
    beq.s .decouverte
    subq.w #1,Couverte
.decouverte
    ; Effacer les anciens traits, deux groupes sur une ligne.
    move.l a2,a3
    moveq #NbTraits-1,d7
.efface
    move.w (a3)+,d0
    beq.s .rien
    lea Vallee,a1
    adda.w d0,a1
    lea (a6,d0.w),a0
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
.rien
    clr.w -2(a3)
    dbra d7,.efface
    tst.w d4
    beq .fin
    ; Deux traits pendant l'annonce, tous pendant la rafale.
    moveq #1,d7
    cmp.w #VentSouffle,d5
    blo.s .traits
    moveq #NbTraits-1,d7
.traits
    lea Filees(pc),a3
.trait
    move.w d6,d0
    lsl.w #2,d0
    btst #8,d6
    beq.s .avance
    neg.w d0
.avance
    add.w (a3)+,d0
    and.w #255,d0
    move.w d0,d1
    and.w #15,d1
    lsr.w #4,d0
    lsl.w #3,d0
    add.w (a3)+,d0
    move.w d0,(a2)+
    lea (a6,d0.w),a0
    move.l #$ffff0000,d2
    lsr.l d1,d2
    move.w d2,d1
    swap d2
    or.w d2,(a0)+
    or.w d2,(a0)+
    or.w d2,(a0)+
    not.w d2
    and.w d2,(a0)+
    or.w d1,(a0)+
    or.w d1,(a0)+
    or.w d1,(a0)+
    not.w d1
    and.w d1,(a0)
    dbra d7,.trait
.fin
    rts
; Décalage de départ, adresse de ligne. Aucun rang de la manche à air.
NbTraits equ 6
Filees
    dc.w 20,78*160,150,116*160,90,152*160,210,30*160
    dc.w 60,68*160,180,104*160

    section data
Mecas incbin "out/mecas.bin"
    section bss
DebutMeca
TempsMeca ds.w 1
SensTreuil ds.w 1            ; plus ou moins un pixel, en seizièmes
PauseTreuil ds.w 1
Derape ds.w 1                ; freinage ou demi-tour sur la glace
Couverte ds.w 1              ; pages à repeindre sous la manche à air
TracesMeca ds.w 2*(1+NbTraits)        ; par page : hauteur, état ou traits du vent
TailleTrace equ 2*(1+NbTraits)
FinMeca
    section text
