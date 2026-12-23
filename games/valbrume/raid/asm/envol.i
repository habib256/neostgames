PerdVie
    move.w #7,Bruit
    clr.w Ruban
    clr.w Protection
    clr.w Gel
    clr.w OndeRoi
    clr.w Eclat
    clr.w Orbe
    clr.w SensFleche
    clr.w ChuteFleche
    ifd CONTINENT
    clr.w MecheBombe
    clr.w SouffleBombe
    endc
    move.w #1,Envol
    rts

FinEnvol
    cmp.w #54,Envol
    bhs.s .perdu
    addq.w #1,Envol
    rts
.perdu
    ifd CONTINENT
    bra BilanVie
    else
    move.w #11,Bruit
    clr.b FrontFeu
    move.w #2,Bilan
    move.b Manche,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    move.b d0,Feu
    rts
    endc

; Les corps passent devant le parapet. Réutiliser les zones des acteurs
; normaux, y compris si plusieurs corps sont en vol dans la même image.
Sorties
    tst.w Couronne
    bne.s .roi
    cmp.w #2,Port
    beq.s .heros
    lea Bande,a5
    moveq #4,d4
    bsr.s VictimeG
    lea Bande+TailleG,a5
    moveq #8,d4
    bsr.s VictimeG
    lea Eclaireur,a5
    moveq #12,d4
    bsr.s VictimeG
    lea Archer,a5
    moveq #16,d4
    bsr.s VictimeG
    ifnd CONTINENT
    bra.s .heros
    endc
.roi
    ifnd CONTINENT
    ; Le Kraken s'affaisse sur le pont. Seul le roi éjecte un pilote.
    ; MER.PAK ne contient pas les dix poses de marins de PORT.PAK.
    tst.w EnMer
    bne.s .heros
    tst.w ChuteRoi
    beq.s .heros
    move.w ChuteRoi,d3
    subq.w #1,d3
    move.w #230,d1
    moveq #-1,d2
    moveq #8,d4
    bsr Cabrioles
    endc
.heros
    move.w Envol,d3
    beq.s .fin
    subq.w #1,d3
    move.w X,d1
    move.w Sens,d2
    moveq #0,d4
    bra Cabrioles
.fin
    rts
VictimeG
    cmp.w #3,ModeG(a5)
    bne.s .fin
    move.w TempsG(a5),d3
    move.w (a5),d1
    move.w DirG(a5),d2
    bra.s Cabrioles
.fin
    rts

; d1 origine, d2 orientation, d3 âge, d4 index de zone en octets.
Cabrioles
    cmp.w #44,d3
    bhs .fin
    move.w d3,d0
    subq.w #3,d0
    ble.s .ancre
    muls d2,d0
    sub.w d0,d1
.ancre
    sub.w #30,d1
    bpl.s .droite
    moveq #0,d1
.droite
    cmp.w #240,d1
    ble.s .borne
    move.w #240,d1
.borne
    move.w d1,d6
    and.w #15,d6
    lsr.w #4,d1
    lsl.w #3,d1
    lsl.w #2,d3
    lea Trajectoire,a1
    move.w (a1,d3.w),d0
    tst.w Couronne
    beq.s .bas
    tst.w d4
    beq.s .bas
    ; Le pilote jaillit du col de sa cuirasse puis rejoint la parabole.
    move.w #88,d5
    sub.w d3,d5
    ble.s .bas
    mulu #30,d5
    sub.w d5,d0
.bas
    cmp.w #32000,d0
    bhs .fin
    add.w d1,d0
    move.l Dos,a0
    adda.w d0,a0
    move.w Page,d5
    lsl.w #4,d5
    add.w d4,d5
    lea Zones,a2
    adda.w d5,a2
    move.w d0,(a2)
    ; Le tireur lâche son arc en tombant. Même zone et même ancre que
    ; son corps, donc aucun rectangle de plus sur les quatre pages.
    cmp.w #16,d4
    bne.s .corps
    move.w #2,2(a2)
    ifd CONTINENT
    tst.w Artificier
    bne.s .corps
    endc
    movem.l d2-d4/d6/a0-a2,-(sp)
    move.w d3,d0
    lsr.w #4,d0
    and.w #3,d0
    add.w #10,d0
    bsr TraitEnVol
    movem.l (sp)+,d2-d4/d6/a0-a2
.corps
    move.w 2(a1,d3.w),d0
    tst.w d4
    bne.s .ennemi
    lsr.w #8,d0
    bra.s .nain
.ennemi
    and.w #255,d0
    add.w #10,d0
    tst.w Port
    beq.s .nain
    ifd CONTINENT
    cmp.w #16,d4
    bne.s .pince
    ; Au port, le quatrième poste conserve son corps de gobelin.
    add.w #20,d0
    bra.s .nain
.pince
    endc
    cmp.w #8,d4
    bne.s .nain
    add.w #10,d0
.nain
    add.w d0,d0
    cmp.w #16,d4
    beq .trace
    lea CadresChutes,a1
    ; Les dix premières fiches du héros sont communes aux deux banques.
    cmp.w #20,d0
    blo.s .cadre
    tst.w Port
    beq.s .cadre
    lea 40(a1),a1
.cadre
    adda.w d0,a1
    adda.w d0,a1
    moveq #0,d4
    move.b 2(a1),d4
    mulu #160,d4
    add.w (a2),d4
    cmp.w #32000,d4
    bhs .fin
    moveq #0,d7
    move.b 3(a1),d7
    cmp.w #152*160,d4
    blo.s .entier
    moveq #0,d3
    move.w #31999,d3
    sub.w d4,d3
    divu #160,d3
    cmp.w d7,d3
    bhs.s .entier
    move.w d3,d7
.entier
    move.w (a1),d1
    tst.w d2
    bpl.s .marges
    ror.w #8,d1
.marges
    moveq #63,d3
    sub.b d1,d3
    lsr.w #8,d1
    add.w d6,d1
    add.w d6,d3
    lsr.w #4,d1
    lsr.w #4,d3
    sub.w d1,d3
    lsl.w #3,d1
    add.w d1,d4
    lsl.w #6,d3
    add.w #192,d3
    add.w d7,d3
    move.w d4,(a2)
    move.w d3,2(a2)
.trace
    lea BlocsChutes,a4
    moveq #0,d5
    tst.w d2
    bpl.s .face
    ; 160 est multiple de 32. Inverser les deux bits de colonne
    ; permute les quatre groupes sans changer le rang de la ligne.
    moveq #24,d5
.face
    ; D3 et D4 séparent sur deux plans les pixels qui restent dans le
    ; groupe et ceux qui débordent. ROR.L décale les deux plans d'un
    ; coup. SWAP remet les bits de débordement dans leur plan d'origine.
    lea Chutes,a1
    adda.w (a1,d0.w),a1
    ifd CONTINENT
    cmp.w #16,d4
    bne PeintVol
    tst.w Artificier
    beq PeintVol
    ; Restaurer la visière au premier plan, sur la même zone que la tête.
    movem.l d2/d6/a0,-(sp)
    bsr PeintVol
    movem.l (sp)+,d2/d6/a0
    moveq #14,d0
    bra TraitEnVol
    else
    bra.s PeintVol
    endc
.fin
    rts
; Le dictionnaire d'origine réserve 20 octets par paire. La banque
; résidente n'en garde que dix. RefletsRares est libre hors du nain.
BlocVol macro
    move.w (a1)+,d1
    lsr.w #1,d1
    lea (a4,d1.w),a3
    tst.w d5
    beq.s .pret\@
    ifd MiroirsRaid
    ; Le dictionnaire du port et les flèches ont leurs propres indices.
    cmpa.l #BlocsChutes,a4
    bne.s .inverse\@
    tst.w Port
    bne.s .inverse\@
    cmp.w #Arcade-BlocsChutes-6140,d1
    blo.s .inverse\@
    lea RefletsVol-(Arcade-BlocsChutes-6140),a3
    adda.w d1,a3
    bra.s .pret\@
.inverse\@
    endc
    bsr MiroirVol
.pret\@
    endm
MiroirVol
    lea RefletsRares,a6
    moveq #0,d0
    lea Inverse,a5
    rept 5
    move.b (a3)+,d0
    move.b (a5,d0.w),1(a6)
    move.b (a3)+,d0
    move.b (a5,d0.w),(a6)
    addq.l #2,a6
    endr
    lea -10(a6),a3
    move.l Dos,a5
    lea 32000(a5),a5
    rts
PeintVol
    moveq #-1,d3
    lsr.w d6,d3
    move.w d3,d4
    swap d3
    move.w d4,d3
    move.l d3,d4
    not.l d4
    move.l Dos,a5
    lea 32000(a5),a5
    tst.w d6
    beq .aligne
.bloc
    move.w (a1)+,d1
    bmi .fin
    eor.w d5,d1
    lea (a0,d1.w),a2
    cmpa.l a5,a2
    bhs .fin
    BlocVol
    move.w (a3)+,d0
    ror.w d6,d0
    move.w d0,d2
    swap d0
    move.w d2,d0
    move.l d0,d2
    and.l d3,d0
    beq.s .seulDroit
    not.l d0
    and.l d4,d2
    beq.s .seulGauche
    not.l d2
    rept 2
    move.l (a3)+,d1
    ror.l d6,d1
    move.l d1,d7
    and.l d3,d7
    and.l d0,(a2)
    or.l d7,(a2)
    swap d1
    and.l d4,d1
    and.l d2,8(a2)
    or.l d1,8(a2)
    addq.l #4,a2
    endr
    bra .bloc
    ; Les pixels hors masque valent zéro. Si un seul groupe est touché,
    ; la rotation suffit et il est inutile de lire l'autre groupe écran.
.seulDroit
    not.l d2
    addq.l #8,a2
    rept 2
    move.l (a3)+,d1
    ror.l d6,d1
    swap d1
    and.l d2,(a2)
    or.l d1,(a2)+
    endr
    bra .bloc
.seulGauche
    rept 2
    move.l (a3)+,d1
    ror.l d6,d1
    and.l d0,(a2)
    or.l d1,(a2)+
    endr
    bra .bloc
.aligne
    move.w (a1)+,d1
    bmi.s .fin
    eor.w d5,d1
    lea (a0,d1.w),a2
    cmpa.l a5,a2
    bhs.s .fin
    BlocVol
    move.w (a3)+,d0
    not.w d0
    move.w d0,d1
    swap d0
    move.w d1,d0
    rept 2
    move.l (a2),d1
    and.l d0,d1
    or.l (a3)+,d1
    move.l d1,(a2)+
    endr
    bra.s .aligne
.fin
    rts
