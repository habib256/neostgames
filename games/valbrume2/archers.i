; Un seul tireur par salle. Positions et vitesses au seizième de pixel.
; Réutiliser la mêlée, le rebond et les temps de retrait des patrouilles.
; La flèche déjà partie continue même si le tireur est neutralisé.
Guette
    lea Archer,a2
    bsr Patrouille
    bsr AvanceTrait
    tst.w 8(a2)
    beq.s .absent
    tst.w 10(a2)
    beq.s .veille
.absent
    clr.w Tension
    rts
.veille
    tst.w Recharge
    beq.s .pret
    subq.w #1,Recharge
    rts
.pret
    tst.w Tension
    bne.s .bande
    ; Garder le sens du tir jusqu'à la sortie du trait, même quand
    ; la recharge de l'archer est déjà terminée.
    tst.w FlecheX
    bne.s .fin
    bsr OrienteArc
    ; Ne pas viser un autre étage, un joueur encore sur l'échelle
    ; ou trop près pour avoir le temps d'esquiver.
    tst.w Sol
    beq.s .fin
    tst.w Protection
    bne.s .fin
    cmp.w #48*16,d0
    blo.s .fin
    move.w BramY,d0
    sub.w 8(a2),d0
    add.w #14*16,d0
    cmp.w #28*16,d0
    bhi.s .fin
    move.w #360,Note
    move.w #5,Duree
.bande
    ; Visée verrouillée dès le début du geste. L'encoche brille
    ; pendant les dix dernières trames avant le lâcher.
    addq.w #1,Tension
    cmp.w #46,Tension
    beq.s .tire
    cmp.w #64,Tension
    blo.s .fin
    clr.w Tension
    move.w #48,Recharge
.fin
    rts
.tire
    moveq #-44,d0
    move.w #-18*16,d1
    tst.w SensArc
    beq.s .lache
    neg.w d0
    neg.w d1
.lache
    move.w d0,VitesseTrait
    add.w (a2),d1
    move.w d1,FlecheX
    move.w 8(a2),d0
    move.w d0,PiedTrait
    clr.w Renvoi
    sub.w #24*16,d0
    move.w d0,FlecheY
    move.w #106,Note
    move.w #7,Duree
    rts

; D0 = distance à Bram en valeur absolue. Zéro pour le profil gauche.
OrienteArc
    clr.w SensArc
    move.w Archer,d0
    sub.w BramX,d0
    bpl.s .fin
    neg.w d0
    move.w #1,SensArc
.fin
    rts

; Le trait part de l'arc à 24 pixels au-dessus des planches. Sur 256
; pixels de portée, il s'élève encore de 8 pixels avant de redescendre.
; Le dessin et le test de contact partagent la même ordonnée Q12.4.
; A2 pointe sur l'archer. La parade doit faire face au projectile.
AvanceTrait
    move.w FlecheX,d0
    beq .fin
    add.w VitesseTrait,d0
    cmp.w #8*16,d0
    blo .sort
    cmp.w #311*16,d0
    bhi .sort
    move.w d0,FlecheX
    move.w d0,d1
    sub.w (a2),d1
    bpl.s .distance
    neg.w d1
.distance
    lsr.w #4,d1
    sub.w #18,d1
    tst.w Renvoi
    beq.s .aller
    tst.w d1
    ble .revient
.aller
    cmp.w #256,d1
    bhi .sort
    move.w #256,d2
    sub.w d1,d2
    mulu d1,d2
    lsr.w #7,d2
    neg.w d2
    add.w PiedTrait,d2
    sub.w #24*16,d2
    move.w d2,FlecheY
    tst.w Renvoi
    bne .fin
    tst.w Abri
    bne .fin
    tst.w Protection
    bne .fin
    sub.w BramX,d0
    add.w #15*16,d0
    cmp.w #30*16,d0
    bhi.s .fin
    move.w BramY,d0
    sub.w FlecheY,d0
    sub.w #7*16,d0
    cmp.w #30*16,d0
    bhi.s .fin
    tst.w Accroupi
    bne.s .fin
    bsr FaceAuTrait
    bne.s .touche
    bsr PareJuste
    beq.s .garde
    ; La courbe ne dépend que de la distance à l'archer : inverser la
    ; vitesse suffit pour refaire le même chemin.
    neg.w VitesseTrait
    st Renvoi
    move.w #50,AvisParade
    bsr ImpactTrait
    bra TinteEcu
.touche
    clr.w FlecheX
    bra Blesse
.garde
    tst.w Garde
    beq.s .touche
    bsr EclatTrait
    clr.w FlecheX
    move.w #20,AvisParade
    move.w #71,Note
    move.w #10,Duree
.fin
    rts
.revient
    ; Un archer étourdi est caché, le trait se perd sans l'atteindre.
    clr.w FlecheX
    tst.w 8(a2)
    beq.s .fin
    tst.w 10(a2)
    bne.s .fin
    bra Elimine
.sort
    clr.w FlecheX
    rts

; Z=1 si l'écu fait face au tireur. Regard vaut 1 ou un octet à $ff.
; Détruit D0-D1. Même côté pour le conseil et le contact.
FaceAuTrait
    tst.w Regard
    sne d0
    tst.w SensArc
    sne d1
    cmp.b d0,d1
    rts

; Suivre le trait même si l'archer est tombé.
; À l'encoche, inclure le temps avant le lâcher. Le sens est déjà
; verrouillé. La jauge estime le délai si Bram reste sur place.
; D0 = axe vers le tir (4 ou 8), zéro hors danger. D1 = délai en pas.
; Détruit D2. Aucun effet sur la frise pendant la lecture du manche.
MenaceArc
    tst.w Sol
    beq .non
    move.w Protection,d0
    or.w Abri,d0
    bne .non
    moveq #0,d1
    move.w FlecheX,d0
    beq.s .encoche
    tst.w Renvoi
    bne .non
    move.w BramY,d2
    sub.w FlecheY,d2
    sub.w #7*16,d2
    cmp.w #30*16,d2
    bhi .non
    bra.s .distance
.encoche
    move.w Tension,d2
    beq .non
    moveq #46,d1
    sub.w d2,d1
    ble .non
    move.w BramY,d2
    sub.w Archer+8,d2
    add.w #14*16,d2
    cmp.w #28*16,d2
    bhi.s .non
    move.w Archer,d0
    sub.w BramX,d0
    tst.w SensArc
    beq.s .devant
    neg.w d0
.devant
    sub.w #18*16,d0
    bra.s .delai
.distance
    sub.w BramX,d0
    tst.w SensArc
    beq.s .delai
    neg.w d0
.delai
    ; Quinze pixels de portée de part et d'autre du casque.
    cmp.w #-15*16,d0
    blt.s .non
    sub.w #15*16,d0
    ble.s .proche
    and.l #$ffff,d0
    divu #44,d0
    add.w d0,d1
.proche
    cmp.w #48,d1
    bhs.s .non
    addq.w #1,d1
    tst.w SensArc
    bne.s .gauche
    moveq #8,d0
    rts
.gauche
    moveq #4,d0
    rts
.non
    moveq #0,d0
    rts

; Z=0, A1 = douze lettres, D0-D2 détruits.
AlerteArc
    bsr MenaceArc
    beq.s .fin
    move.w d1,TempsAide
    tst.w Garde
    beq.s .approche
    bsr FaceAuTrait
    bne.s .oriente
    lea ArcGarde(pc),a1
    bra.s .oui
.approche
    cmp.w #18,d1
    bls.s .baisse
    cmp.w #34,d1
    bls.s .oriente
    lea ArcDroite(pc),a1
    tst.w SensArc
    beq.s .oui
    lea ArcGauche(pc),a1
    bra.s .oui
.oriente
    lea PareDroite(pc),a1
    tst.w SensArc
    beq.s .oui
    lea PareGauche(pc),a1
    bra.s .oui
.baisse
    lea ArcBaisse(pc),a1
    move.w #2,ManetteAide
.oui
    moveq #1,d0
.fin
    rts

ArcGauche dc.b " ARROW LEFT "
ArcDroite dc.b "ARROW RIGHT "
PareDroite dc.b "FIRE + RIGHT"
PareGauche dc.b "FIRE + LEFT "
ArcGarde dc.b " HOLD SHIELD"
ArcBaisse dc.b "  DUCK NOW  "

; Déplier une fois le profil droit au chargement. A0 et A1 parcourent
; deux banques contiguës, un masque et quatre plans par motif.
MiroirArc
    lea Vallee+BaseArc+TableArc,a0
    lea ProfilArc(a0),a1
    lea Miroir,a2
    moveq #0,d0
    move.w #ProfilArc/2-1,d7
.mot
    move.b (a0)+,d0
    move.b (a2,d0.w),d1
    move.b (a0)+,d0
    move.b (a2,d0.w),(a1)+
    move.b d1,(a1)+
    dbra d7,.mot
    rts

; Cadres de 64 x 48, pivot (32,44) comme Bram. A1 parcourt les quatre
; indices des lignes 2..44. A3 précède le premier motif de dix octets.
ColonneArc macro
    move.w (a1)+,d0
    beq.s .vide\@
    lea (a3,d0.w),a2
    lea \1(a0),a4
    move.w (a2)+,d0
    swap d0
    move.w -2(a2),d0
    rept 2
    move.l (a4),d1
    and.l d0,d1
    or.l (a2)+,d1
    move.l d1,(a4)+
    endr
.vide\@
    endm

DessineArcher
    tst.w Archer+8
    beq .trait
    move.w Archer+10,d0
    beq.s .present
    bsr Clignote
    bne .trait
.present
    move.w Tension,d0
    lsr.w #1,d0
    lea CycleArc(pc),a0
    move.b (a0,d0.w),d0
    mulu #43*8,d0
    lea Vallee+BaseArc,a1
    lea TableArc-10(a1),a3
    adda.w d0,a1
    move.w Archer+8,d0
    lsr.w #4,d0
    sub.w #42,d0
    mulu #160,d0
    move.w Archer,d1
    lsr.w #5,d1
    sub.w #16,d1
    add.w d1,d0
    lea (a6,d0.w),a0
    bset #15,d0
    move.l Efface,a2
    move.w d0,(a2)+
    move.l a2,Efface
    moveq #42,d7
    tst.w SensArc
    bne .droite
.ligne
    ColonneArc 0
    ColonneArc 8
    ColonneArc 16
    ColonneArc 24
    lea 160(a0),a0
    dbra d7,.ligne
    bra .trait
.droite
    lea ProfilArc(a3),a3
.retour
    ColonneArc 24
    ColonneArc 16
    ColonneArc 8
    ColonneArc 0
    lea 160(a0),a0
    dbra d7,.retour
.trait
    move.w FlecheX,d0
    beq.s .fin
    lsr.w #4,d0
    move.w FlecheY,d1
    lsr.w #4,d1
    subq.w #5,d1
    lea Traits,a1
    tst.w VitesseTrait
    bmi PetitActeur
    lea 120(a1),a1
    bra PetitActeur
.fin
    rts

CycleArc dc.b 0,1,1,1,2,2,2,3,3,3,4,4,4,5,5,5
         dc.b 5,5,6,6,6,6,6,7,7,7,8,8,8,9,9,9
