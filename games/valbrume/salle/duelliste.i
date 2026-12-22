; Se tourner vers le partenaire sans inverser la vitesse de déplacement.
Oriente
    tst.b Solo
    bne.s .fin
    move.w GX,d0
    cmp.w X,d0
    beq.s .fin
    blt.s .gauche
    move.w #1,Sens
    rts
.gauche
    move.w #-1,Sens
.fin
    rts

; Les pas de garde dépendent du sol parcouru, y compris à reculons.
PasGarde
    move.w #1,Etat
    clr.b Amorti
    move.w X,d0
    ifd ROUTE
    ; Suivi recentre X après le pas. La période de la caméra (73728)
    ; est multiple des 16 pixels du cycle, y compris au retour à zéro.
    add.w Camera+2,d0
    endc
    muls Sens,d0
    asr.w #1,d0
    and.w #7,d0
    add.w #352,d0
    move.w d0,Pose
    rts

; Pas glissé en garde basse. La phase dépend de la distance parcourue.
PasBas
    clr.w Elan
    clr.b Amorti
    move.w #5,Etat
    move.w #8,Temps
    tst.b Solo
    beq.s .pas
    move.w d0,Sens
.pas
    bsr Limites
    move.w X,d0
    ifd ROUTE
    ; Suivi recentre X après le pas. La période de la caméra (73728)
    ; est multiple des 16 pixels du cycle, y compris au retour à zéro.
    add.w Camera+2,d0
    endc
    muls Sens,d0
    asr.w #1,d0
    and.w #7,d0
    add.w #280,d0
    move.w d0,Pose
    rts

; Deux impulsions séparées par un retour au neutre.
Esquive
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    move.w MancheAvant,d1
    move.w d0,MancheAvant
    ifd CONTINENT
    ; Mémoriser l'arrière avant que la marche libre ne retourne Bram.
    ; Le même geste peut arriver en deux paquets du joystick ou du clavier.
    cmp.w d1,d0
    beq.s .memeAxe
    clr.w ArriereRecent
    tst.w d0
    beq.s .verrou
    cmp.w Sens,d0
    beq.s .verrou
    move.w #4,ArriereRecent
    bra.s .verrou
.memeAxe
    tst.w ArriereRecent
    beq.s .verrou
    subq.w #1,ArriereRecent
.verrou
    endc
    ; Un maintien seul ne déclenche jamais la course. Le verrou
    ; tombe au neutre, à l'inversion ou si la cible passe derrière.
    cmp.w d1,d0
    bne.s .stop
    tst.b Solo
    bne.s .armes
    cmp.w Sens,d0
    beq.s .armes
.stop
    clr.w Elan
.armes
    move.w Charge,d2
    or.w Echelle,d2
    or.w Duree,d2
    or.b Haut,d2
    ifd CONTINENT
    or.b $2a(a0),d2
    else
    or.b $39(a0),d2
    endc
    or.b $1d(a0),d2
    or.b $1c(a0),d2
    tst.w d2
    bne .annule
    btst #7,d6
    bne .annule
    tst.w Delai
    beq.s .front
    subq.w #1,Delai
.front
    tst.w d1
    bne .fin
    tst.w d0
    beq.s .fin
    tst.w Delai
    beq.s .premier
    cmp.w Appui,d0
    bne.s .premier
    clr.w Delai
    tst.b Solo
    bne.s .avant
    cmp.w Sens,d0
    bne.s .retrait
.avant
    tst.b Bas
    bne.s .basse
    move.w #1,Elan
    rts
.basse
    moveq #25,d1
    bra.s .lance
.retrait
    moveq #24,d1
.lance
    tst.w Action
    bne.s .fin
    clr.w Elan
    bra Lance
.premier
    tst.b Bas
    bne.s .annule
    move.w d0,Appui
    move.w #12,Delai
    rts
.annule
    clr.w Delai
.fin
    rts

; Huit poses par technique. Les exercices se jouent à demi-vitesse.
Technique
    clr.w Hauteur
    clr.b Amorti
    move.w Action,d3
    move.w d3,Etat
    move.w Temps,d5
    addq.w #1,Temps
    lsr.w #1,d5
    cmp.w #32,d3
    blo.s .combat
    lsr.w #1,d5
    cmp.w #32,Temps
    bra.s .duree
.combat
    cmp.w #16,Temps
.duree
    blo.s .pas
    clr.w Action
.pas
    cmp.w #23,d3
    blo.s .pose
    cmp.w #28,d3
    bhi.s .pose
    move.w d3,d0
    sub.w #23,d0
    lsl.w #3,d0
    add.w d5,d0
    lea Poussees(pc),a1
    move.b (a1,d0.w),d0
    ext.w d0
    muls Sens,d0
    bsr Limites
.pose
    lsl.w #3,d3
    add.w #176,d3
    add.w d5,d3
    move.w d3,Pose
    rts
Poussees dc.b 1,2,4,4,3,1,0,0
    dc.b 0,-1,-3,-4,-3,-2,-1,0
    dc.b 0,1,3,4,3,2,1,0
    dc.b 0,-1,-2,-1,1,2,1,0
    dc.b 0,0,0,0,0,0,0,0
    dc.b 0,0,1,1,0,0,0,0

; Laisser Vol intégrer le manche. Déclencher la frappe au ras du sol.
Plongeon
    tst.w Plonge
    beq .fin
    ; Rétablir l'écart progressivement si le saut a déjà franchi
    ; la verticale du garde avant la demande de frappe.
    tst.b Solo
    bne.s .frappe
    move.w GX,d0
    sub.w X,d0
    muls Sens,d0
    tst.w d0
    bmi.s .frappe
    cmp.w #30,d0
    bge.s .frappe
    sub.w #30,d0
    cmp.w #-4,d0
    bge.s .ecarte
    moveq #-4,d0
.ecarte
    muls Sens,d0
    bsr Limites
.frappe
    move.w #30,Etat
    move.w Plonge,d0
    ; Le même compteur continue au sol si le bouton arrive tard.
    ; Deux tops par pose, fer abaissé jusqu'au contact des semelles.
    tst.w Action
    beq.s .reception
    ifd CONTINENT
    ; Au début du bond garder le marteau armé, puis lancer l'arc
    ; assez près du tireur pour que le fer termine sa course sur lui.
    tst.w Rebond
    bpl.s .tourne
    cmp.w #12,Temps
    blo.s .arme
.tourne
    endc
    cmp.w #10,d0
    bhs.s .arme
    addq.w #1,Plonge
    bra.s .arme
.reception
    clr.w Plonge
    clr.b Amorti
    move.w #30,Action
    move.w d0,Temps
    addq.w #1,Temps
.arme
    lsr.w #1,d0
    add.w #416,d0
    move.w d0,Pose
.fin
    rts
