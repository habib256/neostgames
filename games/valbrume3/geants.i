; Deux passages par niveau, sans toucher à la graine ni aux objets.
; La première rencontre alterne entre les trois espèces. À la seconde
; c'est la suivante qui rejoint le joueur. Pas de visite dans la démo.
; Les compteurs de rencontre font partie de l'instantané du niveau.
Geants
    cmp.w #1,Etat
    bne .fin
    tst.l Exercice
    beq.s .piste
    cmp.w #1,Course
    bne.s .vol
    move.w Choix,d0
    subq.w #8,d0
    blo .fin
    lea GeantsEcole,a0
    move.b (a0,d0.w),d0
    move.w d0,Visiteur
    bra MonteGeant
.piste
    tst.w Visiteur
    beq.s .nouveau
    subq.w #1,Passage
    bne.s .vol
    clr.w Visiteur
    bra.s .vol
.nouveau
    moveq #0,d0
    move.w Etage,d0
    cmp.w #26*50,PasNiveau
    beq.s .arrive
    cmp.w #60*50,PasNiveau
    bne.s .vol
    addq.w #1,d0
.arrive
    divu #3,d0
    swap d0
    addq.w #M_OURS,d0
    move.w d0,Visiteur
    move.w #DUREE_PASSAGE,Passage
.vol
    cmp.w #M_DRAGON,Monture
    bne.s .fin
    cmp.l #100*256,Altitude
    blt.s .bas
    cmp.w #50,HauteVoie
    bhs.s .fin
    addq.w #1,HauteVoie
    cmp.w #50,HauteVoie
    bne.s .fin
    move.w #150,d0
    moveq #C_AILE,d1
    moveq #4,d2
    lea BanCiel,a0
    bra Exploit
.bas
    clr.w HauteVoie
.fin
    rts
GeantsEcole dc.b M_OURS,M_LIEVRE,M_DRAGON
    even

; Une impulsion vers le bas quand les deux skieurs sont côte à côte.
; La pression qui monte en selle ne peut pas déclencher le turbo.
MonteGeant
    move.w Visiteur,d0
    move.w d0,Monture
    clr.w Visiteur
    clr.w Passage
    clr.w HauteVoie
    clr.w Demande
    clr.w DelaiBas
    clr.w SignalSaut
    clr.w Double
    clr.w Schuss
    clr.w Tour
    clr.w Tourne
    clr.w Manuel
    clr.w Lueur
    bsr OublieFigures
    subq.w #M_OURS,d0
    lsl.w #2,d0
    lea NomsGeants,a0
    move.l (a0,d0.w),a0
    ; Toute la balade est protégée des échanges de monture involontaires.
    move.w #15*50,Selle
    move.w Selle,DureeSelle
    move.w Selle,Protection
    move.w #100,d0
    moveq #C_MONTURES,d1
    moveq #2,d2
    bsr Exploit
    moveq #S_MONTURE,d0
    bra Son
NomsGeants dc.l BanOurs,BanDragon,BanLievre
AppelsGeants dc.l BanAppelOurs,BanAppelDragon,BanAppelLievre

; D2 = accélération verticale des trois points en 24.8. Détruit D0-D1.
; L'erreur de hauteur donne une vitesse de montée ou de descente bornée.
; Sa dérivée tient compte de la pente. Amortir la correction pour éviter
; un bond quand le relief se dérobe. Rendre la main avant la fin du vol.
PortanceDragon
    move.l #56*256,d2
    cmp.w #100,Selle
    bls.s .plonge
    btst #1,Dir+1
    bne.s .plonge
    tst.b Tenu
    bne.s .monte
    btst #0,Dir+1
    beq.s .cible
.monte
    move.l #174*256,d2
    bra.s .cible
.plonge
    moveq #0,d2
.cible
    sub.l Altitude,d2
    asr.l #4,d2
    cmp.l #1100,d2
    ble.s .bas
    move.l #1100,d2
.bas
    cmp.l #-1500,d2
    bge.s .vitesse
    move.l #-1500,d2
.vitesse
    move.l Altitude,d0
    sub.l AltitudeAvant,d0
    sub.l d2,d0
    asr.l #3,d0
    moveq #90,d2
    cmp.l d2,d0
    bgt.s .fin
    moveq #-84,d2
    cmp.l d2,d0
    blt.s .fin
    move.w d0,d2
.fin
    rts

; D0 = pose montée. Trois assiettes par foulée. Le dragon incline
; sa tête vers la trajectoire, les deux autres suivent les patins.
CadreGeant
    moveq #0,d0
    move.w Temps,d0
    lsr.w #2,d0
    divu #6,d0
    swap d0
    mulu #3,d0
    cmp.w #M_DRAGON,Monture
    beq.s .aile
    add.w #PoseOurs,d0
    cmp.w #M_OURS,Monture
    beq.s .neige
    add.w #PoseLievre-PoseOurs,d0
.neige
    ext.w d1
    cmp.w #3,d1
    blt.s .fin
    addq.w #1,d0
    cmp.w #16,d1
    blt.s .fin
    addq.w #1,d0
.fin
    rts
.aile
    add.w #PoseDragon,d0
    move.l Altitude,d1
    sub.l AltitudeAvant,d1
    cmp.l #256,d1
    bgt.s .fin
    addq.w #1,d0
    cmp.l #-256,d1
    bge.s .fin
    addq.w #1,d0
    rts

; La grande silhouette se tient derrière Bram et laisse la piste libre.
; D0-D5 et A0-A4 libres. L'abscisse avance par pas de quatre pixels.
DessineVisiteur
    move.w Visiteur,d0
    beq .fin
    move.w Passage,d3
    cmp.w #DUREE_PASSAGE/2,d3
    bls.s .vient
    neg.w d3
    add.w #DUREE_PASSAGE,d3
.vient
    cmp.w #80,d3
    bls.s .position
    moveq #80,d3
.position
    sub.w #48,d3
    and.w #$fffc,d3
    move.w d3,d2
    sub.w #BRAM_X,d2
    muls #3*256,d2
    add.l MilieuX,d2
    move.l d2,d0
    move.w d3,-(sp)
    bsr Sol
    move.w (sp)+,d3
    sub.l VueMY,d1
    asr.l #4,d1
    muls #21845,d1
    swap d1
    asr.w #4,d1
    cmp.w #M_DRAGON,Visiteur
    bne.s .phase
    sub.w #16,d1
.phase
    move.w Visiteur,d0
    subq.w #M_OURS,d0
    add.w d0,d0
    lea Libres,a1
    move.w (a1,d0.w),d0
    moveq #12,d2
    and.w d3,d2
    beq.s .galop
    lsr.w #2,d2
    addq.w #3,d2
    bra.s .pose
.galop
    move.w Temps,d2
    lsr.w #2,d2
    and.w #3,d2
.pose
    add.w d2,d0
    lea Bram,a1
    lsl.w #2,d0
    adda.l (a1,d0.w),a1
    move.w (a1)+,d0
    and.w #$fff0,d3
    add.w d3,d0
    sub.w #48,d0
    add.w (a1)+,d1
    movem.w (a1)+,d4-d5
    bra TracePose
.fin
    rts
Libres dc.w PoseLibreOurs,PoseLibreDragon,PoseLibreLievre
