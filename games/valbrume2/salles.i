; Neuf variations de terrain. Le minuteur local est remis à zéro par
; RazTerre. Les sols d'origine sont en lecture seule.
PiegesPas
    move.w Etape,d0
    cmp.w #2,d0
    beq PontFragile
    cmp.w #8,d0
    beq PontFragile
    cmp.w #3,d0
    beq ChuteEau
    cmp.w #4,d0
    beq Ossements
    cmp.w #13,d0
    beq Ecluse
    cmp.w #14,d0
    beq Sentinelle
    cmp.w #18,d0
    beq Brasier
    rts

PontFragile
    move.l Solides,a0
    addq.l #6,a0
    tst.w TempsPiege
    bne.s .usure
    move.w Sol,d0
    cmp.w 4(a0),d0
    bne.s .fin
    move.w BramX,d0
    cmp.w (a0),d0
    blo.s .fin
    cmp.w 2(a0),d0
    bhi.s .fin
    move.w #172,TempsPiege
    cmp.w #8,Etape
    bne.s .craque
    move.w #152,TempsPiege
.craque
    move.w #540,Note
    move.w #6,Duree
    rts
.usure
    subq.w #1,TempsPiege
    bne.s .casse
    clr.l PontCasse
    rts
.casse
    cmp.w #100,TempsPiege
    bne.s .fin
    move.l a0,PontCasse
    cmp.w #2,Etape
    bne.s .fracas
    clr.w Crabes+8           ; le crabe tombe avec les rondins
.fracas
    move.w #1250,Note
    move.w #12,Duree
.fin
    rts

ChuteEau
    cmp.w #156*16,Sol
    bne.s .fin
    move.w BramX,d0
    sub.w #142*16,d0
    cmp.w #18*16,d0
    bhi.s .fin
    subq.w #5,BramX
.fin
    rts

; Le crabe de la corniche fait tomber la barricade au bout de sa ronde.
; S'il est assommé, Bram peut aussi la franchir ou la briser lui-même.
Ossements
    tst.w TempsPiege
    bne.s .fin
    tst.w Crabes+8
    beq.s .bram
    tst.w Crabes+10
    bne.s .bram
    cmp.w #173*16,Crabes
    bhs.s .brise
.bram
    cmp.w #94*16,Sol
    bne.s .fin
    move.w BramX,d0
    sub.w #150*16,d0
    cmp.w #60*16,d0
    bhi.s .fin
    bsr FrappeActive
    bne.s .brise
    cmp.w #174*16,BramX
    blo.s .fin
    cmp.w #194*16,BramX
    bhi.s .fin
    move.w #174*16,BramX
    clr.w Elan
.fin
    rts
.brise
    st TempsPiege
    move.w #980,Note
    move.w #10,Duree
    rts

; La vanne ralentit ou rend le courant au pied de la ville. Une frappe
; continue ne peut basculer le levier qu'une fois.
Ecluse
    tst.w Lave
    bne.s .levier
    move.w #158,Lave
.levier
    bsr FrappeActive
    bne.s .action
    clr.w VerrouVanne
    bra.s .niveau
.action
    tst.w VerrouVanne
    bne.s .niveau
    cmp.w #176*16,Sol
    bne.s .niveau
    move.w BramX,d0
    sub.w #240*16,d0
    cmp.w #54*16,d0
    bhi.s .niveau
    st VerrouVanne
    not.w VanneBasse
    move.w #290,Note
    move.w #10,Duree
.niveau
    btst #0,TempsPlage+1
    bne.s .fin
    tst.w VanneBasse
    beq.s .monte
    cmp.w #182,Lave
    bhs.s .fin
    addq.w #1,Lave
    bra.s .eau
.monte
    cmp.w #158,Lave
    bls.s .eau
    subq.w #1,Lave
.eau
    cmp.w #176,Lave
    bhs.s .fin
    cmp.w #176*16,Sol
    bne.s .fin
    tst.w Elan
    ble.s .fin
    subq.w #6,BramX
.fin
    rts

Sentinelle
    tst.w TempsPiege
    bmi.s .fin
    beq.s .veille
    subq.w #1,TempsPiege
    beq.s .fin
.veille
    move.w BramX,d0
    sub.w #104*16,d0
    cmp.w #66*16,d0
    bhi.s .fin
    cmp.w #105*16,Sol
    bne.s .fin
    bsr FrappeActive
    beq.s .reveil
    st TempsPiege
    rts
.reveil
    tst.w TempsPiege
    bne.s .choc
    move.w #102,TempsPiege
    move.w #630,Note
    move.w #10,Duree
    rts
.choc
    move.w TempsPiege,d0
    sub.w #42,d0
    cmp.w #10,d0
    blo Danger
.fin
    rts

; Le dragon éclaire d'abord sa gueule. Le jet horizontal passe par-dessus
; le casque de Bram accroupi et l'écu peut l'arrêter.
Brasier
    move.w TempsPlage,d0
    and.w #255,d0
    cmp.w #208,d0
    blo.s .fin
    move.w BramY,d0
    sub.w #117*16,d0
    cmp.w #18*16,d0
    bhi.s .fin
    move.w BramX,d0
    sub.w #52*16,d0
    cmp.w #64*16,d0
    bhi.s .fin
    move.w Accroupi,d0
    or.w Garde,d0
    beq.s Danger
.fin
    rts
Danger
    move.w Protection,d0
    or.w Abri,d0
    bne.s .fin
    tst.l Echelle
    bne.s .fin
    bra Blesse
.fin
    rts

; Toujours après l'empreinte de Bram. Les mobiles de 16x12 passent
; par PetitActeur, les décors fixes repartent du fond sur chaque page.
PiegesDessine
    move.w Etape,d0
    cmp.w #2,d0
    beq PontDessine
    cmp.w #8,d0
    beq PontDessine
    cmp.w #7,d0
    beq NuitDessine
    cmp.w #3,d0
    beq ChutesDessine
    cmp.w #4,d0
    beq MurDessine
    cmp.w #13,d0
    beq VanneDessine
    cmp.w #14,d0
    beq StatueDessine
    cmp.w #17,d0
    beq PilonsDessine
    cmp.w #18,d0
    beq DragonDessine
    rts

PontDessine
    move.w #176*160+56,d0
    cmp.w #2,Etape
    beq.s .fond
    move.w #92*160+56,d0
.fond
    bsr Bois
    tst.w TempsPiege
    beq.s .fin
    tst.l PontCasse
    bne.s .vide
    moveq #1,d7
    cmp.w #130,TempsPiege
    bhi.s .fente
    moveq #3,d7
.fente
    move.l a0,a1
    move.w #$0300,d1
    moveq #6,d6
.ouvre
    or.w d1,(a1)
    or.w d1,2(a1)
    or.w d1,4(a1)
    ror.w #1,d1
    cmp.w #4,d6
    bne.s .suite
    rol.w #3,d1
.suite
    lea 160(a1),a1
    dbra d6,.ouvre
    addq.l #8,a0
    dbra d7,.fente
.fin
    rts
.vide
    moveq #8,d7
.ligne
    rept 4
    move.l #$ffff0000,(a0)+
    clr.l (a0)+
    endr
    lea 128(a0),a0
    dbra d7,.ligne
    rts
Bois
    lea Vallee,a1
    adda.w d0,a1
    lea (a6,d0.w),a0
    move.l a0,a2
    moveq #8,d7
.ligne
    movem.l (a1),d0-d6/a3
    movem.l d0-d6/a3,(a2)
    lea 160(a2),a2
    lea 160(a1),a1
    dbra d7,.ligne
    rts

NuitDessine
    move.w #134*160+72,d0
    bsr Bois
    bsr.s .ombre
    move.w #92*160+64,d0
    bsr Bois
.ombre
    btst #7,TempsPlage+1
    bne.s .fin
    move.l #$11111111,d0
    moveq #7,d7
.ligne
    lea 160(a0),a0
    rept 8
    and.l d0,(a0)+
    endr
    ror.l #1,d0
    lea -32(a0),a0
    dbra d7,.ligne
.fin
    rts

ChutesDessine
    lea 120*160+72(a6),a0
    move.w TempsPlage,d0
    move.w #$3264,d1
    ror.w d0,d1
    moveq #35,d7
.chute
    move.w d1,(a0)
    move.w #$ffff,2(a0)
    clr.w 4(a0)
    move.w d1,6(a0)
    ror.w #5,d1
    lea 160(a0),a0
    dbra d7,.chute
    rts
MurDessine
    tst.w TempsPiege
    bne.s FinPiege
    lea MurOs(pc),a1
    move.w #184,d0
    moveq #82,d1
    bra PetitActeur
FinPiege
    rts
VanneDessine
    lea Vanne(pc),a1
    tst.w VanneBasse
    beq.s .pose
    lea 120(a1),a1
.pose
    move.w #267,d0
    move.w #164,d1
    bra PetitActeur

StatueDessine
    lea Vallee+104*160+56,a1
    lea 104*160+56(a6),a0
    movem.l (a1),d0-d5
    movem.l d0-d5,(a0)
    move.w TempsPiege,d2
    bmi.s FinPiege
    lea Statue(pc),a1
    cmp.w #42,d2
    blo.s .pose
    lea 120(a1),a1
    cmp.w #52,d2
    bhs.s .pose
    lea 104*160+56(a6),a0
    move.l #$ffffffff,(a0)
    move.l #$ffffffff,8(a0)
    move.l #$ffffffff,16(a0)
.pose
    move.w #144,d0
    moveq #93,d1
    bra PetitActeur

PilonsDessine
    lea Plaques(pc),a5
    moveq #2,d6
.plaque
    move.w TempsMeca,d2
    add.w 8(a5),d2
    and.w #255,d2
    cmp.w #ForgeAnnonce,d2
    blo.s .suite
    move.w 6(a5),d1
    lsr.w #4,d1
    sub.w #12,d1
    move.w #ForgeBrule,d3
    sub.w d2,d3
    ble.s .pose
    cmp.w #24,d3
    bls.s .descend
    moveq #24,d3
.descend
    sub.w d3,d1
.pose
    move.w 2(a5),d0
    lsr.w #4,d0
    add.w #24,d0
    lea Pilon(pc),a1
    bsr PetitActeur
.suite
    lea 10(a5),a5
    dbra d6,.plaque
    rts

DragonDessine
    move.w TempsPlage,d0
    and.w #255,d0
    cmp.w #150,d0
    blo.s FinDragon
    cmp.w #208,d0
    bhs.s .feu
    lea Souffle(pc),a1
    moveq #43,d0
    moveq #98,d1
    bra PetitActeur
.feu
    moveq #3,d6
.flamme
    lea Souffle(pc),a1
    move.w d6,d0
    lsl.w #4,d0
    add.w #60,d0
    moveq #100,d1
    btst #2,TempsPlage+1
    beq.s .pose
    addq.w #2,d1
.pose
    bsr PetitActeur
    dbra d6,.flamme
FinDragon
    rts

; Les consignes sont liées à la menace et s'effacent dès qu'elle passe.
AlerteSalle
    tst.w RangMontre
    bne .non
    move.w Etape,d0
    cmp.w #2,d0
    beq.s .pont
    cmp.w #8,d0
    beq.s .pont
    cmp.w #13,d0
    beq.s .vanne
    cmp.w #14,d0
    beq.s .pierre
    cmp.w #18,d0
    bne .non
    cmp.w #133*16,Sol
    bne .non
    cmp.w #154*16,BramX
    bhi.s .non
    move.w TempsPlage,d0
    and.w #255,d0
    cmp.w #150,d0
    blo.s .non
    lea GardeFeu(pc),a1
    bra.s .oui
.pont
    cmp.w #100,TempsPiege
    bls.s .non
    move.l Solides,a0
    move.w 10(a0),d0
    cmp.w Sol,d0
    bne .non
    lea GarePont(pc),a1
    bra.s .oui
.vanne
    tst.w VanneBasse
    bne .non
    cmp.w #176*16,Sol
    bne .non
    cmp.w #220*16,BramX
    blo.s .non
    lea OuvreVanne(pc),a1
    bra.s .oui
.pierre
    cmp.w #42,TempsPiege
    blt.s .non
    lea GarePierre(pc),a1
.oui
    moveq #1,d0
    rts
.non
    moveq #0,d0
    rts
GardeFeu dc.b " DUCK FIRE  "
GarePont dc.b " JUMP NOW   "
OuvreVanne dc.b " HIT LEVER  "
GarePierre dc.b " HIT STATUE "
