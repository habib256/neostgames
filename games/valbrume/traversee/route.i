    include "traversee/defile.i"
    include "traversee/aligne.i"
    include "../../sdk/asm/common/silhouette.i"

; La caméra suit le bassin hors de la zone centrale. Le projectile
; conserve sa position dans le monde lorsque le héros repart.
Suivi
    ifd RAID
    tst.w Couronne
    beq.s .suivi
    jmp AreneRoi
.suivi
    ifd CONTINENT
    ; La course de la démo reprend l'écran titre : Bram y garde sa place
    ; à gauche et le sol avance seul. Ne pas le recentrer.
    tst.w Exhibition
    beq.s .centre
    tst.w PhaseDemo
    bne.s .centre
    rts
.centre
    endc
    endc
    move.w X,d0
    sub.w #189,d0
    bgt.s .avance
    add.w #59,d0
    blt.s .avance
    rts
.avance
    sub.w d0,X
    ifd RAID
    sub.w d0,Bande
    sub.w d0,Bande+TailleG
    sub.w d0,Eclaireur
    sub.w d0,Archer
    ifd CONTINENT
    sub.w d0,FlaconX
    sub.w d0,ObstacleX
    move.w NbPieges,d1
    beq.s .sansPiege
    lea Pieges,a0
.translate
    sub.w d0,(a0)
    addq.l #4,a0
    subq.w #1,d1
    bne.s .translate
.sansPiege
    sub.w d0,BombeX
    sub.w d0,DepartBombe
    sub.w d0,CibleBombe
    endc
    tst.w SensFleche
    beq.s .sansTrait
    sub.w d0,FlecheX
.sansTrait
    tst.w TirMine
    beq.s .fixe
    sub.w d0,TirMine
.fixe
    endc
    ext.l d0
    add.l d0,Camera
    bpl.s .positif
    add.l #73728,Camera
.positif
    cmp.l #73728,Camera
    blo.s .sort
    sub.l #73728,Camera
.sort
    tst.w Orbe
    beq.s .fin
    sub.w d0,Orbe
    cmp.w #16,Orbe
    blt.s .perdu
    cmp.w #303,Orbe
    ble.s .fin
.perdu
    clr.w Orbe
.fin
    rts

Brasero
    ifd RAID
    cmp.w #1,Bilan
    beq.s .fin
    cmp.w #3,Bilan
    bne.s .jeu
.fin
    rts
.jeu
    tst.w Paysage
    bne.s .fin
    cmp.w #2,Port
    beq Cendres
    ifd CONTINENT
    ; Seuls les obstacles jouables occupent le premier plan.
    jmp Grain
    else
    jsr Grain
    endc
    endc
    ifnd CONTINENT
    move.l Dos,a0
    lea 170*160(a0),a0
    lea Vasque,a1
    move.w Camera+2,d0
    neg.w d0
    add.w #270,d0
    moveq #2,d1
    moveq #30,d2
    bra Silhouette
    endc

    ifd CONTINENT
EncresVal dc.w 0
CielsVal incbin "out/ciels.pal"
    endc
Ballade
    movem.l d0-d7/a0-a2,-(sp)
    addq.l #1,HorlogeRoute
    cmp.l #73728,HorlogeRoute
    blo.s .joue
    clr.l HorlogeRoute
.joue
    ifd CONTINENT
    tst.w Generique
    bne .musique
    cmp.w #2,FilmMer
    bhs .musique
    tst.w Tempete
    bne .musique
    ; Le décor du menu ne reprend ni la furie du roi ni le ciel du défi.
    tst.w Panneau
    bne .musique
    endc
    move.w HorlogeRoute+2,d0
    lsr.w #1,d0
    and.w #14,d0
    lea Flamme(pc),a1
    move.w 0(a1,d0.w),$ffff825e.w
    move.w HorlogeRoute+2,d0
    lsr.w #2,d0
    and.w #14,d0
    lea Eau(pc),a1
    ifd RAID
    ; Le jour décline au fil des embuscades. Conserver lisibles le
    ; métal, la peau du nain et les teintes des inscriptions.
    move.w #$546,$ffff8248.w
    move.w #$665,$ffff824a.w
    move.w #$335,$ffff8246.w
    tst.w Port
    beq.s .val
    cmp.w #2,Port
    bne.s .marin
    tst.w Paysage
    bne .jour
    bsr Fusion
    bra .jour
.marin
    cmp.w #2,VoileVisible
    bne.s .voile
    move.w #$247,$ffff825e.w
    bra.s .bleu
.voile
    cmp.w #1,VoileVisible
    bne.s .bleu
    move.w #$712,$ffff825e.w
.bleu
    ifd CONTINENT
    tst.w Quartier
    beq.s .lune
    jsr CielQuartier
    bra .jour
.lune
    endc
    move.w #$246,$ffff8246.w
    move.w #$467,$ffff8248.w
    move.w #$677,$ffff824a.w
    bra .jour
.val
    ifd CONTINENT
    ; Les encres changent avec le rideau, pas dès le compte du plan :
    ; l'ancienne vue reste à l'écran pendant la lecture de la suivante.
    move.w PlanEncres,d0
    sub.w #20,d0
    ble.s .sansPort
    jsr EncresPort
    bra.s .jour
.sansPort
    endc
    cmp.w #13,PlanEncres
    bne.s .vallee
    move.w #$712,$ffff825e.w
    bra.s .bleu
.vallee
    ifd CONTINENT
    move.w Secteur,d0
    subq.w #1,d0
    cmp.w #3,d0
    bhi.s .jour
    mulu #18,d0
    cmp.w #3,Vague
    blo.s .teinte
    addq.w #6,d0
    cmp.w #5,Vague
    blo.s .teinte
    addq.w #6,d0
.teinte
    ; Pendant la première moitié d'un rideau, l'ancienne vue occupe
    ; encore le ciel : garder ses encres, puis passer aux nouvelles.
    tst.w EffetDemo
    beq.s .fraiches
    bmi.s .gardees
    cmp.w #250,EffetDemo
    bhs.s .fraiches
.gardees
    move.w EncresVal(pc),d0
    bra.s .posees
.fraiches
    lea EncresVal(pc),a1
    move.w d0,(a1)
.posees
    lea CielsVal(pc),a1
    move.w (a1,d0.w),$ffff8246.w
    move.l 2(a1,d0.w),$ffff8248.w
    else
    cmp.w #3,Vague
    blo.s .jour
    move.w #$534,$ffff8248.w
    move.w #$755,$ffff824a.w
    cmp.w #5,Vague
    blo.s .jour
    move.w #$325,$ffff8248.w
    move.w #$557,$ffff824a.w
    move.w #$236,$ffff8246.w
    endc
.jour
    move.w #$362,$ffff8252.w
    cmp.w #3,Bilan
    bne.s .combat
    move.w #$353,$ffff8252.w
    bra.s .chant
.combat
    tst.w Couronne
    beq.s .chant
    tst.w RoiFurie
    beq.s .impact
    move.w #$731,$ffff8252.w
    move.w #$721,$ffff825e.w
.impact
    tst.w RoiChoc
    beq.s .chant
    move.w #$775,$ffff8252.w
    move.w #$777,$ffff825e.w
.chant
    ; Pendant la blessure, réserver l'encre de flamme au rouge vif.
    tst.w DureeChoc
    beq.s .ciel
    cmp.w #15,TeinteChoc
    bne.s .ciel
    move.w #$710,$ffff825e.w
.ciel
    jsr CielEpreuve
    else
    move.w (a1,d0.w),$ffff8252.w
    endc
    ifd RAID
.musique
    jsr PartitionRaid
    else
    move.w Mesure,d0
    mulu #11,d0
    lea Musique,a0
    adda.w d0,a0
    NgYm11 Ports
    addq.w #1,Mesure
    cmp.w #2304,Mesure
    blo.s .fin
    clr.w Mesure
.fin
    endc
    movem.l (sp)+,d0-d7/a0-a2
    rts
    ifd CONTINENT
    ; L'encre 13 du titre vaut $753. Garder l'éclat distinct à chaque VBL.
Flamme dc.w $742,$752,$763,$752,$742,$763,$752,$732
    else
Flamme dc.w $742,$752,$763,$753,$742,$763,$752,$732
    endc
Eau dc.w $123,$234,$235,$346,$235,$224,$124,$123

    ifd RAID
    include "raid/asm/braises.i"
    endc
