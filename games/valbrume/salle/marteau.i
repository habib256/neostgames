; La pression seule prépare le marteau. Bas au départ réserve le bouton
; au coup rasant et au sélecteur. Entrée conserve l'accès au menu.
Armer
    bsr Quart
    move.b d6,d5
    and.b #$80,d5
    or.b $1d(a0),d5
    move.b Feu,d3
    move.b d5,Feu
    tst.w Fenetre
    beq.s .etat
    subq.w #1,Fenetre
.etat
    ifd RAID
    ; La touche de garde protège sans simuler un front de Feu en pleine attaque.
    ; Attendre la fin du geste et ne jamais armer le revers bref.
    ifd CONTINENT
    jsr EssaieMagie
    bne .fin
    tst.b $2a(a0)
    else
    tst.b $39(a0)
    endc
    beq.s .ordinaireEcu
    cmp.w #6,Action
    bne.s .attendEcu
    st d5
    ifd CONTINENT
    clr.w ReversPossible
    endc
    jmp MaintienEcu
.attendEcu
    tst.w Action
    bne.s .ordinaireEcu
    tst.w Echelle
    bne.s .ordinaireEcu
    clr.b Suivant
    clr.b Finale
    clr.w DureeReserve
    st d5
    jmp LeveEcu
.ordinaireEcu
    ; Quatre tops vidéo, quelle que soit la vitesse de l'animation.
    ; Le premier top libre peut encore consommer le quatrième.
    tst.w DureeReserve
    beq.s .garde
    tst.w Action
    beq.s .garde
    subq.w #1,DureeReserve
.garde
    cmp.w #6,Action
    bne.s .sansEcu
    jmp MaintienEcu
.sansEcu
    ifd CONTINENT
    ; Avec arrière + Feu pendant une frappe, laisser finir l'animation,
    ; puis protéger au premier top libre si Feu est toujours enfoncé.
    ; Un appui bref conserve le geste déjà enregistré dans la série.
    tst.b d5
    bne.s .soutenu
    clr.w ArriereReserve
    bra.s .sansGarde
.soutenu
    tst.w Action
    bne.s .anticipe
    tst.w ArriereReserve
    beq.s .sansGarde
    jmp GardeReservee
.anticipe
    cmp.w #3,Action
    beq.s .sansGarde
    tst.w ArriereReserve
    bne.s .confirme
    tst.w ArriereRecent
    beq.s .sansGarde
    move.b Haut,d0
    or.b Bas,d0
    bne.s .sansGarde
    move.w MancheAvant,ArriereReserve
    bra.s .sansGarde
.confirme
    tst.w ArriereRecent
    bne.s .sansGarde
    clr.b Suivant
    clr.b Finale
    clr.w DureeReserve
.sansGarde
    endc
    endc
    tst.w Echelle
    bne .fin
    tst.w Action
    beq .dispo
    ; Tolérance pour les diagonales : haut peut arriver quelques
    ; trames avant le bouton et lancer le début du saut.
    cmp.w #3,Action
    bne .enchaine
    tst.b d5
    beq .fin
    tst.b d3
    bne .fin
    tst.w Plonge
    bne .fin
    ifd RAID
    move.w MancheAvant,d0
    beq.s .temps
    move.w d0,Sens
    move.w d0,Traverse
.temps
    endc
    ifd CONTINENT
    ; Même une impulsion au décollage du contre est un coup en vol,
    ; jamais le raccourci haut + Feu depuis le sol.
    tst.w Rebond
    bpl.s .ordinaire
    move.w #1,RiposteArc
    bra.s .aerien
.ordinaire
    endc
    cmp.w #3,Temps
    blo .haut
.aerien
    ; Raccorder le bras à sa position actuelle, y compris si le fer
    ; a déjà commencé à revenir devant Bram en fin de descente.
    moveq #1,d0
    cmp.w #57,Pose
    blo.s .arc
    moveq #2,d0
    cmp.w #58,Pose
    blo.s .arc
    moveq #4,d0
    cmp.w #59,Pose
    blo.s .arc
    moveq #8,d0
.arc
    move.w d0,Plonge
    ifd CONTINENT
    move.w #23,Bruit
    endc
    ifd CONTINENT
    tst.w Rebond
    bpl.s .pique
    cmp.w #12,Temps
    blo.s .elan
.pique
    endc
    move.w #-48,VitesseY
.elan
    move.w #32,Puissance
    ifd CONTINENT
    ; Le plongeon tire sa force de la chute. Un sautillement de quelques
    ; pixels ne donne qu'un coup ordinaire, sauf sur le bond du contre.
    tst.w Rebond
    bmi.s .force
    cmp.w #19,Hauteur
    bhs.s .force
    clr.w Puissance
.force
    endc
    clr.b Touche
    clr.w Fenetre
    rts
.enchaine
    tst.b d5
    beq .fin
    tst.b d3
    bne .fin
    ; Chaque impulsion conserve la hauteur demandée, même si le
    ; manche revient au neutre avant la fin du geste précédent.
    cmp.w #27,Action
    beq.s .poing
    cmp.w #28,Action
    ifd RAID
    beq.s .deux
    ; La série 27, 28, 4 conserve sa saisie anticipée. Pour les autres
    ; gestes, seule la pression la plus récente compte.
    cmp.w #31,Action
    bhi .fin
    moveq #27,d1
    move.w MancheAvant,d0
    beq.s .vise
    moveq #29,d1
    cmp.w Sens,d0
    beq.s .vise
    moveq #31,d1
    bra.s .vise
.deux
    else
    bne .fin
    endc
    tst.b Suivant
    bne .fin
    moveq #4,d1
    bra.s .vise
.poing
    moveq #28,d1
    tst.b Suivant
    beq.s .vise
    cmp.b #28,Suivant
    bne .fin
    tst.b Finale
    bne .fin
    moveq #4,d1
.vise
    tst.b Haut
    beq.s .tibia
    moveq #19,d1
    clr.b MemoSaut
.tibia
    tst.b Bas
    beq.s .range
    moveq #18,d1
.range
    ifd RAID
    cmp.w #27,Action
    beq.s .serie
    cmp.w #28,Action
    beq.s .serie
    move.b d1,GesteReserve
    move.b MancheAvant+1,SensReserve
    move.w #4,DureeReserve
    rts
.serie
    endc
    tst.b Suivant
    bne.s .dernier
    ifd RAID
    move.b MancheAvant+1,ViseeSuivante
    endc
    move.b d1,Suivant
    rts
.dernier
    ifd RAID
    move.b MancheAvant+1,ViseeFinale
    endc
    move.b d1,Finale
    rts
.dispo
    moveq #0,d1
    move.b Suivant,d1
    beq.s .reserve
    move.b Finale,Suivant
    clr.b Finale
    ifd RAID
    move.b ViseeSuivante,d0
    move.b ViseeFinale,ViseeSuivante
    clr.b ViseeFinale
    bra.s .execute
.reserve
    tst.w DureeReserve
    beq.s .choix
    clr.w DureeReserve
    tst.b d5
    beq.s .reprend
    tst.b d3
    beq.s .choix
.reprend
    move.b GesteReserve,d1
    move.b SensReserve,d0
.execute
    ext.w d0
    beq .part
    move.w d0,Sens
    bra .part
    else
    bra .lance
.reserve
    endc
.choix
    ifnd RAID
    tst.w Canal
    bne Concentre
    endc
    tst.w Duree
    bne Menu
    tst.w Charge
    bne .charge
    ifnd RAID
    tst.b $39(a0)
    bne Sort
    endc
    tst.b $1c(a0)
    bne Menu
    tst.b d5
    beq .fin
    tst.b d3
    bne .fin
    cmp.w #2,Etape
    ifd RAID
    blo.s .armeLibre
    jmp LeveEcu
.armeLibre
    else
    bhs Sort
    endc
    tst.b Bas
    beq.s .vertical
    move.b Gauche,d0
    or.b Droite,d0
    beq Menu
.bas
    moveq #18,d1
    bra .lance
.vertical
    tst.b Haut
    beq.s .depart
.haut
    st Verrou
    moveq #19,d1
    bra .lance
.depart
    ifd CONTINENT
    ; La magie et les frappes verticales ont déjà eu la priorité.
    move.w MancheAvant,d0
    beq .charge
    jsr TenteRenvoi
    bne .fin
    tst.w ArriereRecent
    beq.s .devant
    jmp GardeRapide
.devant
    else
    move.b Droite,d0
    sub.b Gauche,d0
    beq.s .charge
    ext.w d0
    neg.w d0
    endc
    tst.b Solo
    beq.s .direction
    move.w d0,Sens
.direction
    ifd CONTINENT
    ; Avant + Feu devant un fût engage le pied, même en pleine course.
    cmp.w #6,ObjetPort
    bne.s .estoc
    tst.w RetourFut
    bne.s .estoc
    tst.w d0
    bmi.s .estoc
    move.w ObstacleX,d1
    sub.w X,d1
    cmp.w #64,d1
    bls .bas
.estoc
    endc
    moveq #31,d1
    cmp.w Sens,d0
    bne .lance
    moveq #29,d1
    cmp.w #2,Etat
    beq.s .epaule
    ifd RAID
    ; En duel contre le roi, la course d’élan est facultative.
    tst.w Port
    bne .lance
    tst.w Couronne
    beq .lance
    else
    bra .lance
    endc
.epaule
    moveq #23,d1
    bra .lance
.charge
    ; Feu déjà tenu au neutre puis Haut convertit la charge en garde haute.
    ; Haut et Feu simultanés sont traités plus haut par le remontant.
    tst.w Charge
    beq.s .hauteur
    tst.b d5
    beq.s .hauteur
    tst.b Haut
    ifd CONTINENT
    bne.s .ecu
    else
    bne.s .hauteur
    endc
    tst.b Bas
    bne.s .hauteur
    move.b Gauche,d0
    sub.b Droite,d0
    ext.w d0
    beq.s .hauteur
    ifd RAID
.ecu
    ; Pousser après avoir armé au neutre déploie aussi l'écu vers l'avant.
    jmp LeveEcu
    else
    tst.b Solo
    bne Sort
    cmp.w Sens,d0
    beq Sort
    endc
.hauteur
    cmp.w #10,Charge
    bhs.s .maintien
    tst.b Haut
    bne .redirige
    tst.b Bas
    bne .redirige
.maintien
    tst.b d5
    beq.s .lache
    cmp.w #50,Charge
    bhs .fin
    addq.w #1,Charge
    ifd RAID
    jsr ForgeCharge
    cmp.w #48,Charge
    bne .fin
    ifd CONTINENT
    move.w #24,Bruit
    else
    move.w #14,Bruit
    endc
    endc
    bra .fin
.lache
    ifd RAID
    bsr.s .oriente
    endc
    move.w Charge,d0
    clr.w Charge
    cmp.w #10,d0
    blo.s .rapide
    move.w d0,Puissance
    moveq #20,d1
    bsr Lance
    move.w #12,Temps
    rts
.redirige
    clr.w Charge
    tst.b Bas
    bne .bas
    bra .haut
.rapide
    ifd CONTINENT
    ; Au neutre, attendre le relâchement pour laisser le choix de charger.
    move.w MancheAvant,d0
    jsr TenteRenvoi
    bne.s .fin
    endc
    moveq #27,d1
    tst.w Fenetre
    beq.s .lance
    cmp.w #27,Dernier
    bne.s .second
    moveq #28,d1
    bra.s .lance
.second
    cmp.w #28,Dernier
    bne.s .lance
    moveq #4,d1
.lance
    ifd RAID
    bsr.s .oriente
.part
    endc
    clr.w Puissance
    bra.s Lance
    ifd RAID
.oriente
    move.w MancheAvant,d0
    beq.s .fin
    move.w d0,Sens
    endc
.fin
    rts

Lance
    ifd CONTINENT
    clr.w RiposteArc
    clr.w RenvoiActif
    endc
    ifd RAID
    cmp.w #24,d1
    beq.s .sans
    cmp.w #42,d1
    beq.s .sans
    cmp.w #27,d1
    beq.s .lame
    cmp.w #28,d1
    bne.s .lourd
.lame
    move.w #18,Bruit
    bra.s .sans
.lourd
    move.w #2,Bruit
.sans
    endc
    clr.b MemoSaut
    move.w d1,Dernier
    move.w #44,Fenetre
    move.w d1,Action
    move.w d1,Etat
    clr.w Temps
    clr.b Touche
    rts

; La pose d'armé est suivie directement par l'abattement au relâchement.
Arme
    clr.w Hauteur
    clr.w Etat
    move.w Charge,d0
    cmp.w #10,d0
    blo.s .dessin
    move.w #20,Etat
.dessin
    ifd RAID
    ; Une impulsion brève va chercher la lame à la ceinture. Garder la
    ; masse au harnais pendant ces cinq tops évite un faux départ.
    cmp.w #5,d0
    bhi.s .marteau
    move.w #528,Pose
    rts
.marteau
    ; Dissocier la préparation visuelle du seuil de puissance (10 tops).
    ; La main se lève plus lentement et se fixe au bout de 17 tops.
    cmp.w #17,d0
    bhs.s .max
    lea .tempsArme(pc),a1
    move.b (a1,d0.w),d0
    bra.s .pose
.tempsArme dc.b 0,0,0,1,1,1,2,2,2,3,3,3,3,4,4,4,4
    even
    else
    lsr.w #1,d0
    cmp.w #5,d0
    bls.s .pose
    endc
.max
    ifd CONTINENT
    ; Fléchir sous le poids, puis redresser le bras au signal sonore.
    cmp.w #32,d0
    blo.s .leve
    cmp.w #48,d0
    bhs.s .leve
    moveq #4,d0
    bra.s .pose
.leve
    endc
    moveq #5,d0
.pose
    add.w #336,d0
    move.w d0,Pose
    rts

; Les coups courts passent plus vite sur les poses de préparation.
Tempo
    cmp.w #4,d3
    beq.s .vif
    cmp.w #18,d3
    blo .fin
    cmp.w #20,d3
    beq.s .fin
.vif
    cmp.w #14,Temps
    bhs.s .retour
    addq.w #1,Temps
    rts
.retour
    cmp.w #30,Temps
    bhs.s .fin
    cmp.w #22,Temps
    blo .fin
    addq.w #1,Temps
.fin
    rts

; Avancée du bassin lors de la détente, limitée par les corps et les murs.
Fente
    ifd CONTINENT
    cmp.w #4,Etat
    bne.s .charge
    tst.w RenvoiActif
    beq .fin
    tst.b Touche
    bne .fin
    cmp.w #19,Temps
    bhi .fin
    move.w PasRenvoi,d0
    jmp Limites
.charge
    endc
    cmp.w #20,Etat
    bne .fin
    tst.w Charge
    bne .fin
    cmp.w #10,Puissance
    blo .fin
    cmp.w #13,Temps
    blo .fin
    cmp.w #18,Temps
    bhi .fin
    move.w Puissance,d0
    lsr.w #4,d0
    addq.w #1,d0
    move.w X,d1
    move.w GX,d2
    tst.b Solo
    beq.s .face
    move.w X,d2
.face
    tst.w Sens
    bmi.s .gauche
    add.w d0,d1
    cmp.w X,d2
    ble.s .libre
    sub.w #38,d2
    cmp.w X,d2
    blt .fin
    cmp.w d2,d1
    ble.s .libre
    move.w d2,d1
    bra.s .libre
.gauche
    sub.w d0,d1
    cmp.w X,d2
    bge.s .libre
    add.w #38,d2
    cmp.w X,d2
    bgt .fin
    cmp.w d2,d1
    bge.s .libre
    move.w d2,d1
.libre
    cmp.w #35,d1
    blt .fin
    cmp.w #284,d1
    bgt .fin
    move.w d1,X
.fin
    rts

; Projection temporaire du corps dans la direction de l'estoc.
; D0 = pixels disponibles jusqu'au bord, D4 détruit. X reste le pivot
; du retour, même après un gel d'impact ou une interruption du combo.
Allonge
    move.w Pose,d4
    and.w #7,d4
    moveq #0,d0
    move.b PasEstoc(pc,d4.w),d0
    move.w #284,d4
    sub.w X,d4
    tst.w Sens
    bpl.s .borne
    move.w X,d4
    sub.w #35,d4
.borne
    cmp.w d4,d0
    ble.s .fin
    move.w d4,d0
    bpl.s .fin
    moveq #0,d0
.fin
    rts
PasEstoc dc.b 0,0,1,5,10,10,5,0

; Distance entre le fer et la rondache. Un seul choc par geste.
; d1 = distance entre les deux personnages. Ne pas altérer d2 (sens).
Contact
    tst.b Touche
    bne .fin
    move.w PhaseCoup,d3
    cmp.w #8,d3
    blo .fin
    cmp.w #11,d3
    bhi .fin
    move.w Etat,d4
    cmp.w #4,d4
    beq.s .fer
    cmp.w #22,d4
    blo.s .ancien
    lsr.w #1,d3
    cmp.w #23,d4
    bne.s .nouveau
    moveq #32,d4
.nouveau
    sub.w #19,d4
    lsl.w #3,d4
    add.w d4,d3
    bra.s .fer
.ancien
    cmp.w #20,d4
    bne.s .vertical
    cmp.w #10,Puissance
    blo.s .vertical
    lea FerLourd,a0
    bra.s .mesure
.vertical
    sub.w #17,d4
    lsl.w #4,d4
    add.w d4,d3
.fer
    lea Fers,a0
.mesure
    add.w d3,d3
    moveq #0,d4
    move.b (a0,d3.w),d4
    sub.w #29,d4
    add.w #15,d4
    sub.w d1,d4
    ; La portée de l'estoc est déjà bornée par Allonge avant Contact.
    ; À bout portant le tranchant reste actif pendant la projection.
    cmp.w #27,Etat
    beq.s .lame
    cmp.w #-13,d4
    blt .fin
    bra.s .manche
.lame
    cmp.w #27,d4
    bra.s .limite
.manche
    ifd RAID
    ; L'intérieur du marteau touche aussi à bout portant.
    cmp.w #30,Etat
    bne.s .ordinaire
    cmp.w #26,d4
    bra.s .limite
.ordinaire
    cmp.w #20,d4
    else
    cmp.w #15,d4
    endc
.limite
    bgt .fin
    moveq #0,d4
    move.b 1(a0,d3.w),d4
    sub.w Hauteur,d4
    ; Le remontant ne touche que lorsque le fer atteint le visage.
    cmp.w #19,Etat
    bne.s .rasant
    cmp.w #18,d4
    bhi .fin
.rasant
    cmp.w #18,Etat
    bne.s .hauteur
    cmp.w #32,d4
    blo .fin
.hauteur
    cmp.w #12,d4
    blo .fin
    cmp.w #38,d4
    bhi .fin
    st Touche
    move.w d4,PointY
    move.w Puissance,d4
    lsr.w #3,d4
    move.w d4,Gel
    addq.w #1,Gel
    add.w d4,d4
    addq.w #2,d4
    move.w d4,Poussee
    move.w #5,Eclat
    cmp.w #23,Etat
    beq.s .lourd
    cmp.w #30,Etat
    beq.s .lourd
    cmp.w #20,Etat
    bne .fin
.lourd
    addq.w #3,Poussee
    addq.w #2,Gel
.fin
    rts

ReculG
    tst.w Poussee
    beq.s .fin
    subq.w #1,Poussee
    move.w Face,d0
    add.w d0,d0
    move.w GX,d1
    sub.w d0,d1
    cmp.w #36,d1
    blt .fin
    cmp.w #284,d1
    bgt .fin
    move.w d1,GX
.fin
    rts

; Gerbe centrée sur la partie de la rondache touchée. Limiter les
; particules à l'empreinte qui sera restaurée sur la même page.
Etincelles
    tst.w Eclat
    beq .fin
    subq.w #1,Eclat
    move.w PhaseCoup,d2
    cmp.w #8,d2
    blo .fin
    moveq #6,d5
    sub.w Eclat,d5
    move.w GX,d6
    move.w Face,d0
    muls #15,d0
    add.w d0,d6
    move.w PointY,d7
    add.w #SolNain,d7
    lea Rayons(pc),a1
    moveq #7,d4
.rayon
    move.w (a1)+,d0
    muls d5,d0
    add.w d6,d0
    move.w (a1)+,d1
    muls d5,d1
    add.w d7,d1
    cmp.w #SolNain,d1
    blo.s .suite
    move.w d1,d2
    add.w Hauteur,d2
    cmp.w #SolNain+48,d2
    bhs.s .suite
    move.w d0,d2
    sub.w X,d2
    cmp.w #-28,d2
    blt.s .suite
    cmp.w #28,d2
    bgt.s .suite
    mulu #160,d1
    move.w d0,d2
    and.w #15,d2
    lsr.w #4,d0
    lsl.w #3,d0
    add.w d0,d1
    move.l Dos,a0
    adda.w d1,a0
    move.w #$c000,d3
    lsr.w d2,d3
    or.w d3,6(a0)
    or.w d3,2(a0)
    not.w d3
    and.w d3,(a0)
    and.w d3,4(a0)
.suite
    dbra d4,.rayon
.fin
    rts
Rayons dc.w -2,-1,-1,-2,0,-1,1,-2,2,1,-1,2,-2,1,1,1
