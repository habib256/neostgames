; Le roi seul utilise ces séquences. Les poses restent dans 0..15.
; Phase 0 souffle, 1 anticipation, 2 frappe, 5 genou à terre.
DuelRoyal
    cmp.w #5,RoiPhase
    beq .genou
    cmp.w #2,RoiPhase
    beq .frappe
    tst.w RoiPhase
    bne .arme
    subq.w #1,RoiPause
    bgt .fin
    move.w RoiChoix,d0
    addq.w #1,RoiChoix
    and.w #7,d0
    cmp.w #12,RoiVie
    bhi.s .choix
    addq.w #8,d0
    cmp.w #5,RoiVie
    bhi.s .choix
    addq.w #8,d0
.choix
    lea ToursRoi(pc),a0
    moveq #0,d1
    move.b (a0,d0.w),d1
    move.w d1,RoiStyle
    clr.w RoiSuite
    cmp.w #3,d1
    beq.s .double
    tst.w RoiFurie
    beq.s .debut
    cmp.w #5,d1
    bhs.s .debut
.double
    move.w #1,RoiSuite
.debut
    move.w #1,RoiPhase
    clr.w RoiPas
    clr.w RoiRetard
    cmp.w #7,RoiStyle
    bne .fin
    move.w #19,RoiRetard
    rts
.arme
    ; Une feinte suspend la masse avant les quatre dernières poses.
    cmp.w #12,RoiPas
    bne.s .tempo
    tst.w RoiRetard
    beq.s .tempo
    subq.w #1,RoiRetard
    rts
.tempo
    tst.w RoiFurie
    bne.s .vite
    btst #0,RoiTemps+1
    beq .fin
.vite
    addq.w #1,RoiPas
    cmp.w #16,RoiPas
    blo .fin
    clr.w RoiPas
    move.w #2,RoiPhase
    rts
.frappe
    addq.w #1,RoiPas
    cmp.w #7,RoiPas
    beq ImpactRoyal
    cmp.w #16,RoiPas
    blo .fin
    clr.w RoiPas
    tst.w RoiSuite
    beq.s .souffle
    clr.w RoiSuite
    move.w #1,RoiPhase
    move.w #6,RoiPas
    rts
.souffle
    clr.w RoiPhase
    move.w #42,RoiPause
    tst.w RoiFurie
    beq.s .fin
    move.w #65,RoiPause
    rts
.genou
    cmp.w #15,RoiPas
    bhs.s .attend
    addq.w #1,RoiPas
.attend
    subq.w #1,RoiPause
    bgt.s .fin
    move.w #6,GardeFer
    bra.s .souffle
.fin
    rts

; Écrasement, balayage, charge, double, pied, onde, hache, feinte.
ToursRoi
    dc.b 0,1,6,4,5,2,3,7
    dc.b 7,3,2,6,1,5,4,0
    dc.b 2,5,3,1,7,0,6,4
SeuilRoi dc.b 126,108,84,124,145,0,0,120
ImpactRoyal
    move.w #9,Bruit
    move.w #5,RoiChoc
    move.w RoiStyle,d0
    cmp.w #6,d0
    beq.s .hache
    cmp.w #5,d0
    beq.s .vague
    move.w #3,Gel
    lea SeuilRoi(pc),a0
    moveq #0,d1
    move.b (a0,d0.w),d1
    cmp.w X,d1
    bgt.s .fin
    cmp.w #10,Hauteur
    bhs.s .fin
    bra.s DefenseRoyale
.hache
    move.w #1,RoiHache
    move.w #168,OndeRoi
    cmp.w #155,X
    blt.s .fin
    ; À portée de la main, la hache rencontre directement le bouclier.
    clr.w OndeRoi
    cmp.w #26,Hauteur
    blo DefenseRoyale
    rts
.vague
    clr.w RoiHache
    move.w #156,OndeRoi
    cmp.w #143,X
    blt.s .fin
    clr.w OndeRoi
    cmp.w #10,Hauteur
    blo DefenseRoyale
.fin
    rts

; Même ordre que SeuilRoi. Les tirs en vol gardent leur hauteur
; même si le roi a déjà armé une autre attaque.
HauteursRoi dc.b 1,-1,0,1,0,-1,1,1
DefenseProjectile
    tst.w RoiHache
    beq.s .onde
    bsr PareHaut
    bra.s .teste
.onde
    bsr PareBas
.teste
    bne ContreRoyal
    rts

; L'écu protège sans limite. Bas juste avant le choc provoque
; un contre automatique, sans téléporter le héros vers un projectile.
DefenseRoyale
    tst.w Protection
    bne .fin
    cmp.w #24,Action
    beq .fin
    cmp.w #25,Action
    beq .fin
    moveq #-1,d2
    move.w RoiStyle,d0
    lea HauteursRoi(pc),a0
    tst.b (a0,d0.w)
    bmi.s .bas
    bne.s .haut
    bsr PareDeFace
    bra.s .resultat
.haut
    bsr PareHaut
    bra.s .resultat
.bas
    bsr PareBas
.resultat
    beq .fin
    bra.s ContreRoyal
.fin
    rts
ContreRoyal
    tst.b Contre
    beq.s .blesse
    tst.b Bas
    beq.s .blesse
    tst.w Action
    bne.s .blesse
    bsr ChocEcu
    bsr EchoParade
    clr.b Contre
    move.w #4,Bruit
    move.w #5,Gel
    move.w #4,Ruban
    move.w #32,DelaiRuban
    move.w #250,d0
    bsr Renom
    moveq #3,d1
    bsr UseGarde
    moveq #27,d1
    clr.w Puissance
    jmp Lance
.blesse
    bsr BlesseNain
    tst.w Coeurs
    beq.s .fin
    tst.w RoiStyle
    bne.s .fin
    subq.w #1,Coeurs
.fin
    rts

; D0 = dégâts de vie. Une garde intacte amortit les frappes légères.
HeurteArmure
    tst.w GardeFer
    beq.s .ouvert
    moveq #1,d1
    tst.w Orbe
    bne.s .distance
    cmp.w #20,Etat
    beq.s .charge
    cmp.w #30,Etat
    beq.s .charge
    cmp.w #23,Etat
    beq.s .fort
    cmp.w #4,Etat
    bne.s .court
.fort
    moveq #2,d1
.court
    moveq #1,d0
    bra.s UseGarde
.distance
    moveq #2,d0
    bra.s UseGarde
.charge
    moveq #4,d1
    moveq #2,d0
    ifd CONTINENT
    ; Pleine, la charge traverse la garde sans la faire tomber seule :
    ; quatre segments sur six, comme les charges plus courtes.
    cmp.w #48,Puissance
    blo.s .garde
    moveq #4,d0
.garde
    endc
    bra.s UseGarde
.ouvert
    cmp.w #20,Etat
    bne.s .fin
    tst.w Orbe
    bne.s .fin
    ; Coup de grâce sous la couronne : éclair, arrêt et gerbe d'étincelles.
    move.w #12,Bruit
    move.w #210,Abscisse
    move.w #12,Foudre
    move.w #8,Gel
    move.w #9,Eclat
    addq.w #4,d0
    ; Huit points au plus : le roi garde ses trois séquences.
    cmp.w #8,d0
    bls.s .fin
    moveq #8,d0
.fin
    rts
UseGarde
    tst.w GardeFer
    beq.s .fin
    sub.w d1,GardeFer
    bgt.s .fin
    clr.w GardeFer
    clr.w RoiPas
    clr.w OndeRoi
    move.w #3,AppelMusical
    move.w #5,RoiPhase
    move.w #101,RoiPause
    move.w #7,Bruit
    move.w #5,Gel
.fin
    rts

; Six segments sur le bandeau sous la couronne. Trois par mot de plan.
JaugeRoyale
    tst.w Couronne
    beq.s .fin
    tst.w Port
    bne.s .fin
    tst.w Bilan
    bne.s .fin
    move.l Dos,a0
    lea 29*160+88(a0),a0
    move.w GardeFer,d0
    lsl.w #2,d0
    lea .masques(pc),a1
    move.l (a1,d0.w),d0
    moveq #1,d1
.ligne
    swap d0
    move.w d0,(a0)
    clr.w 2(a0)
    clr.w 4(a0)
    move.w d0,6(a0)
    swap d0
    move.w d0,8(a0)
    clr.w 10(a0)
    clr.w 12(a0)
    move.w d0,14(a0)
    lea 160(a0),a0
    dbra d1,.ligne
.fin
    rts
.masques
    dc.l 0,$78000000,$7bc00000,$7bde0000,$7bde7800,$7bde7bc0,$7bde7bde
