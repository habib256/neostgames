; L'accueil réside dans le chargeur. L'écran et la partition occupent
; le début du tampon Programme, disponible entre deux chargements.
    include "../../sdk/asm/common/pal.i"
    include "../../sdk/asm/common/ym.i"
    include "../../sdk/asm/common/systeme.i"
    include "../../sdk/asm/common/pack.i"
Demarre
    moveq #0,d0
    NgEntreePAL RetourPortail
    NgSauveMix Mix,Ports
    bsr YmMuet
    NgAligneEcran Programme,Ecran
    move.l d0,a1
    lea 32000(a1),a1
    lea Decor(pc),a0
    move.l #FinDecor-Decor,d0
    bsr Decompacte
    bsr PeintPage
    move.l #Vertical,$70.w
    move.l Ecran,d0
    NgAfficheEcran
    NgPalette Couleurs
    clr.w Trame
BouclePortail
    stop #$2300
    move.w Trame,d0
    lsr.w #3,d0
    and.w #7,d0
    add.w d0,d0
    lea Reflets(pc),a0
    move.w (a0,d0.w),d1
    move.l #$04460446,$ffff8258.w
    move.l #$04460446,$ffff825c.w
    lea $ffff8256.w,a0
    move.w #$446,(a0)
    move.w Ligne,d2
    add.w d2,d2
    move.w d1,(a0,d2.w)
    ; Les encres 9 et 10 alternent sur la grille.
    moveq #0,d0
    move.w Trame,d0
    lsr.w #3,d0
    and.w #1,d0
    add.w d0,d0
    lea $ffff8252.w,a0
    move.l #$02030203,(a0)
    move.w #$515,(a0,d0.w)
    tst.b Muet
    bne .suite
    move.l Ecran,a0
    adda.l #40000,a0
    move.w Trame,d0
    mulu #11,d0
    adda.l d0,a0
    NgYm11 Ports
.suite
    addq.w #1,Trame
    cmp.w #768,Trame
    blo.s .lit
    clr.w Trame
.lit
    btst #0,$fffffc00.w
    beq BouclePortail
    moveq #0,d0
    move.b $fffffc02.w,d0
    cmp.b #1,d0
    beq .fin
    cmp.b #$32,d0
    bne.s .visite
    not.b Muet
    bsr YmMuet
    bra .lit
.visite
    cmp.b #$1e,d0
    beq.s .tout
    cmp.b #$10,d0             ; touche A du clavier français
    bne.s .navigation
.tout
    moveq #2,d0
    bra .fin
.navigation
    move.w Page,d2
    moveq #5,d1
    cmp.w #5,d2
    bne.s .gauche
    moveq #3,d1
    cmp.b #$1f,d0
    bne.s .gauche
    addq.w #1,Vitesse
    and.w #3,Vitesse
    bra .dessine
.gauche
    cmp.b #$4b,d0
    beq.s .precedente
    cmp.b #$4d,d0
    beq.s .suivante
    cmp.b #$48,d0
    bne.s .bas
    subq.w #1,Ligne
    bpl .lit
.precedente
    subq.w #1,d2
    bpl.s .derniere
    moveq #5,d2
.derniere
    move.w #4,Ligne
    cmp.w #5,d2
    bne.s .page
    move.w #2,Ligne
    bra.s .page
.bas
    cmp.b #$50,d0
    bne.s .valide
    addq.w #1,Ligne
    cmp.w Ligne,d1
    bhi .lit
.suivante
    addq.w #1,d2
    cmp.w #6,d2
    blo.s .premiere
    moveq #0,d2
.premiere
    clr.w Ligne
.page
    move.w d2,Page
.dessine
    bsr PeintPage
    bra BouclePortail
.valide
    cmp.b #$1c,d0
    beq.s .lance
    cmp.b #$39,d0
    beq.s .lance
    subq.b #2,d0
    cmp.b d1,d0
    bhs .lit
    move.w d0,Ligne
.lance
    move.w Page,d0
    mulu #5,d0
    add.w Ligne,d0
    addq.w #2,d0
.fin
    move.w #$2700,sr
    move.w d0,Action
    NgRendMix Mix
    NgSortiePAL
    moveq #0,d0
    move.w Action,d0
    subq.w #1,d0
RetourPortail
    rts
; Les pages sont préconverties en plans ST. L'écran visible précède
; le logo, la musique puis les six panneaux de 150 lignes.
PeintPage
    move.l Ecran,a1
    lea 32000(a1),a0
    move.w #1999,d0
.logo
    move.l (a0)+,(a1)+
    dbra d0,.logo
    move.w Page,d0
    mulu #24000,d0
    adda.l d0,a0
    adda.l #768*11,a0
.copie
    move.w #5999,d0
.ligne
    move.l (a0)+,(a1)+
    dbra d0,.ligne
    cmp.w #5,Page
    bne.s .fin
    move.l Ecran,a1
    move.w Vitesse,d0
    lsl.w #4,d0
    lea 162*160+80(a1),a1
    move.l #$ffc0ffc0,(a1,d0.w)
    move.w #$ffc0,4(a1,d0.w)
.fin
    rts
Vertical
    rte
Couleurs dc.w $002,$104,$315,$715,$742,$764,$777,$377
    dc.w $147,$203,$203,$203,$777,$446,$446,$446
Reflets dc.w $777,$677,$577,$477,$377,$477,$577,$677
Decor incbin "out/portail.bin"
FinDecor
    even
