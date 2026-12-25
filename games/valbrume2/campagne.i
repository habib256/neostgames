; 0 = crique verticale, 1..9 = littoral, 10..19 = mines.
; Les cartes 20 et 21 sont les deux panoramas du col et des retrouvailles.
; Seul le tableau actif est déplié, dans une zone partagée par ces 21 vues.
ReserveDense equ 5408
Memoire equ 1024+ReserveDense
    include "../../sdk/asm/common/dense.i"

; Restituer les deux calques de l'eau au titre, avant le premier dessin.
; Les tables du décodeur ne touchent que les 34 lignes repeintes par Peint.
RechargeEau
    lea EauDense,a0
    lea Clapot,a1
    move.l Dos,a6
    lea 16*160(a6),a6
    bsr Decompacte
    lea CoteMer,a0
    bsr DeplieHoule
    clr.w EauEcrasee
    rts

RazTerre
    bsr ImpactDebut
    clr.b DemiManche
    lea TempsPlage,a0
    move.w #(Pixels-TempsPlage)/2-1,d0
.raz
    clr.w (a0)+
    dbra d0,.raz
    rts

; En pause, R demande la salle active (Suite = Etape = 0 pour la
; crique). Seul l'état 4 garantit que Vallee contient encore ce décor.
; Les deux pages et les acteurs seront réinitialisés comme à l'entrée.
PlanResident
    st EauEcrasee
    bsr MusiqueCharge
    clr.b MemeSalle
    cmp.w #4,Etat
    bne.s .fin
    move.w Suite,d0
    cmp.w Etape,d0
    seq MemeSalle
.fin
    tst.b MemeSalle
    rts

ChargeEtape
    bsr.s PlanResident
    bne EtapePrete
    move.w Suite,d0
    subq.w #1,d0
    lsl.w #2,d0
    lea Cartes,a0
    move.l (a0,d0.w),a0
    lea Vallee,a1
    ; Pendant la transition la page de travail ne passe pas au Shifter.
    ; Elle héberge les tables du décodeur puis sera entièrement repeinte.
    move.l Dos,a6
    bsr Decompacte
    move.w #32000/8-1,d7
    cmp.w #20,Suite
    bhs.s .convertit
    move.w #(187*160+16*(24+32))/8-1,d7
.convertit
    bsr Convertit
    bra EtapePrete

NG_PAIRS_WIDE equ 1
    include "../../sdk/asm/common/pairs.i"

; D7.W+1 groupes de seize pixels, sur place dans Vallee (adresse paire).
; Dos est invisible et pair. Réutiliser ses 4096 premiers octets après
; Decompacte. Détruit D0-D3/D7 et A0-A3. NgPairs sauve A3-A5 sur la pile.
Convertit
    move.l Dos,a2
    bsr NgPairsInit
    lea Vallee,a0
    move.l a0,a1
    bra NgPairs

EtapePrete
    bsr RazTerre
    clr.w Trames
    move.w Suite,d0
    clr.w Suite
    move.w #$c0,Direction
    move.w #7,Butin
    cmp.w #20,d0
    blo.s .salle
    lea Rivage+32,a0
    move.l a0,EncresTerre
    move.w #5,Etat
    rts
.salle
    clr.w Butin
    clr.w Direction
    move.w #4,Etat
    move.w d0,Etape
    subq.w #1,d0
    lsl.w #2,d0
    lea Reperes,a0
    move.l (a0,d0.w),a0
    move.l a0,EncresTerre
    lea 32(a0),a0
    move.w (a0)+,BramX
    move.w (a0)+,BramY
    move.w BramX,SauveX
    move.w BramY,SauveY
    move.w BramY,Sol
    cmp.w #160*16,BramX
    blo.s .droite
    move.w #1,Regard
.droite
    move.w (a0)+,PorteX
    move.w (a0)+,PorteY
    move.w (a0)+,CoffreX
    move.w (a0)+,CoffreY
    move.w (a0)+,PlaceCoffre
    bne.s .ferme
    st CoffreOuvert
.ferme
    move.w (a0)+,PlaceGrille
    lea Crabes,a1
    moveq #5,d0
.gardes
    move.l (a0)+,(a1)+
    dbra d0,.gardes
    move.w (a0)+,Archer
    move.w (a0)+,Archer+8
    beq.s .pret
    move.w Archer,Archer+4
    move.w Archer,Archer+6
    bsr OrienteArc
    tst.b MemeSalle
    bne.s .pret
    ; Les 187 lignes et les deux calques du coffre occupent 30816 octets.
    ; Charger les poses du profil gauche à leur suite.
    move.l a0,-(sp)
    lea Guetteurs,a0
    lea Vallee+BaseArc,a1
    move.l Dos,a6
    bsr Decompacte
    bsr MiroirArc
    move.l (sp)+,a0
    clr.w Trames
.pret
    bsr DebutSalle
    jsr PrepareDefi
    move.w #142,Note
    move.w #10,Duree
    bra Pointeurs

; Même entrée pour la crique et les salles fixes. Ces états vivent
; hors du bloc de RazTerre. En particulier, une clé oubliée masquerait
; le troisième coquillage après un changement de défi. Conserve A0.
DebutSalle
    clr.w EcuPrecis
    clr.w ReposEcu
    clr.w Renvoi
    bsr RangDebut
    bsr ReactionDebut
    bsr MecaDebut
    bsr RouagesDebut
    bsr VagueDebut
    bsr RoiDebut
    bsr RetourDebut
    bsr EiraDebut
    bra EnigmeDebut

; A6 est la page en cours de composition. Restaurer les sept lignes
; de chaque reflet avant de redessiner les objets mobiles et le héros.
Lumiere
    move.w Etape,d0
    beq .fin
    subq.w #1,d0
    mulu #18,d0
    lea Lueurs,a2
    adda.w d0,a2
    move.w (a2)+,d5
    move.w TempsPlage,d6
    lsr.w #1,d6
    moveq #7,d7
.suivante
    move.w (a2)+,d0
    move.w d0,d4
    and.w #15,d4
    lsr.w #4,d0
    lsl.w #3,d0
    lea Vallee-3*160,a1
    adda.w d0,a1
    lea -3*160(a6),a0
    adda.w d0,a0
    rept 7
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    lea 152(a1),a1
    lea 152(a0),a0
    endr
    add.w #19,d6
    move.w d6,d3
    and.w #63,d3
    cmp.w #16,d3
    bhs .suite
    lea -4*160(a0),a0
    move.w #$8000,d0
    lsr.w d4,d0
    cmp.w #1,d5
    beq.s .poussiere
    ; Brève apparition, croissance, puis extinction.
    cmp.w #8,d3
    blo.s .eclat
    neg.w d3
    add.w #15,d3
.eclat
    cmp.w #2,d3
    blo.s .point
    move.w d0,d1
    tst.w d5
    beq.s .onde
    cmp.w #5,d3
    blo.s .onde
    or.w d1,-160(a0)
    or.w d1,-160+2(a0)
    or.w d1,-160+4(a0)
    or.w d1,160(a0)
    or.w d1,160+2(a0)
    or.w d1,160+4(a0)
.onde
    lsl.w #1,d1
    or.w d1,d0
    lsr.w #2,d1
    or.w d1,d0
    tst.w d5
    bne.s .point
    cmp.w #5,d3
    blo.s .point
    move.w d0,d1
    lsr.w #2,d1
    or.w d1,d0
    lsl.w #4,d1
    or.w d1,d0
    bra.s .point
.poussiere
    lsr.w #1,d3
    cmp.w #7,d3
    beq.s .suite
    mulu #160,d3
    lea 480(a0),a0
    suba.w d3,a0
    btst #2,d6
    beq.s .point
    lsl.w #1,d0
.point
    or.w d0,(a0)
    or.w d0,2(a0)
    or.w d0,4(a0)
    not.w d0
    and.w d0,6(a0)
.suite
    dbra d7,.suivante
.fin
    rts
