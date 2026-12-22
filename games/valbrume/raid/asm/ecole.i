; Les leçons empruntent la même IA, le même arc et le même bouclier
; que les cinq niveaux. Un échec ne coûte ni coeur ni reprise.
TemoinLecon dc.w 0
AttenteLecon dc.w 0
LeconGarde equ 7
LeconChoc equ 8
LeconBombe equ 9
FinLecons equ 10

PlaceEcole
    lea Bande,a5
    moveq #1,d0
    cmp.w #5,Lecon
    blo.s .sabre
    beq.s .arc
    cmp.w #6,Lecon
    beq.s .cristaux
    cmp.w #LeconGarde,Lecon
    beq.s .sabre
    cmp.w #LeconChoc,Lecon
    beq.s .marteau
    cmp.w #LeconBombe,Lecon
    beq.s .lanceur
    jmp Cible
.lanceur
    move.w #1,Artificier
    move.w #48,Archer+TempsG
    bra.s .arc
.marteau
    ; Deux fantassins alignés laissent le temps de lire puis de charger.
    move.w #203,(a5)
    move.w #270,TailleG(a5)
    move.w #1,VieG(a5)
    move.w #1,TailleG+VieG(a5)
    move.w #300,TempsG(a5)
    move.w #300,TailleG+TempsG(a5)
    jmp Cible
.cristaux
    move.w #3,Mana
    moveq #4,d0
    bra.s .sabre
.arc
    lea Archer,a5
.sabre
    move.w d0,VieG(a5)
    move.w #-1,DirG(a5)
    jsr PlaceEntree
    jmp Cible

; Centre, garde haute, puis garde basse. Refaire le même geste
; tant qu'une vraie interception n'a pas été constatée.
BotteEcole
    lea .gestes(pc),a0
    move.b (a0,d0.w),d0
    rts
.gestes dc.b 0,0,0,2,1,0,0,0,0,0

TourEcole
    tst.w AttenteLecon
    bne .avance
    ; Seul le choc réel valide le geste. Ni une parade ni une
    ; attaque directe contre le lanceur ne peuvent passer la leçon.
    cmp.w #LeconChoc,Lecon
    bne.s .bombe
    tst.w Carambolages
    bne.s .bravo
    tst.w Bande+VieG
    bne .rate
    cmp.w #EnclumeG,Bande+ModeG
    beq .fin
    bra .encore
.bombe
    cmp.w #LeconBombe,Lecon
    bne.s .simple
    tst.w BombesJustes
    bne.s .bravo
    tst.w SouffleBombe
    bne.s .encore
    bra.s .rate
.bravo
    st TemoinLecon
    move.w #58,AttenteLecon
    rts
.simple
    tst.w TemoinLecon
    beq.s .rate
    move.w #32,AttenteLecon
    move.w #13,Bruit
    move.w #38,Protection
    cmp.w #5,Lecon
    bne.s .fini
    ; Exercice libre après la première interception. En partie seule
    ; une parade précise ouvre ce bond. Relâcher au neutre passe la suite.
    tst.w Archer+VieG
    beq.s .fini
    move.w Sens,SensBond
    move.w #180,DureeBond
    move.w #220,AttenteLecon
.fini
    rts
.rate
    ; Tuer le partenaire avant sa démonstration répète la leçon.
    move.w Bande+VieG,d0
    or.w Archer+VieG,d0
    or.w SensFleche,d0
    bne .fin
.encore
    clr.w TemoinLecon
    move.w #46,AttenteLecon
    rts
.avance
    cmp.w #5,Lecon
    bne.s .temps
    tst.w DureeBond
    bne.s .temps
    cmp.w #32,AttenteLecon
    bls.s .temps
    tst.w Rebond
    bmi.s .temps
    move.w #32,AttenteLecon
.temps
    subq.w #1,AttenteLecon
    bne.s .fin
    tst.w TemoinLecon
    beq.s .reprend
    addq.w #1,Lecon
    cmp.w #FinLecons,Lecon
    blo.s .reprend
    bhi OuvreMenu
    move.w #145,AttenteLecon
    move.w #10,Bruit
.reprend
    move.w AttenteLecon,-(sp)
    jsr NouvellePartie
    move.w (sp)+,AttenteLecon
    cmp.w #3,Lecon
    blo.s .fin
    cmp.w #5,Lecon
    bhi.s .suite
    ; Ne pas obliger à relâcher une garde correcte entre deux hauteurs.
    move.b Manche,d5
    and.b #$80,d5
    or.b Touches+$1d,d5
    beq.s .fin
    jmp LeveEcu
.suite
    cmp.w #FinLecons,Lecon
    bne.s .fin
    st TemoinLecon
.fin
    rts

Consignes
    move.w Lecon,d0
    cmp.w #LeconChoc,d0
    beq.s .choc
    cmp.w #LeconBombe,d0
    beq.s .bombe
    cmp.w #FinLecons,d0
    bne.s .arc
    moveq #8,d0
    bra .index
.choc
    moveq #13,d0
    tst.w Carambolages
    bne.s .bravo
    tst.w AttenteLecon
    bne.s .rate
    cmp.w #48,Charge
    blo.s .index
    moveq #14,d0
    bra.s .index
.bombe
    moveq #15,d0
    tst.w BombesJustes
    bne.s .bravo
    tst.w AttenteLecon
    bne.s .rate
    tst.w RenvoiBombe
    bne.s .index
    cmp.w #29,AgeBombe
    blo.s .index
    tst.w MecheBombe
    beq.s .index
    moveq #16,d0
    bra.s .index
.rate
    moveq #18,d0
    bra.s .index
.bravo
    moveq #17,d0
    bra.s .index
.arc
    cmp.w #5,d0
    bne.s .index
    tst.w TemoinLecon
    beq.s .index
    moveq #12,d0
    tst.w DureeBond
    beq.s .vol
    moveq #9,d0
.vol
    tst.w Rebond
    bpl.s .resultat
    moveq #10,d0
.resultat
    tst.w Archer+VieG
    bne.s .index
    moveq #11,d0
.index
    subq.w #1,d0
    mulu #80,d0
    lea TextesEcole,a2
    adda.w d0,a2
    move.l Dos,a0
    lea 33*160(a0),a0
    moveq #39,d7
    jsr TexteVoyage
    move.l Dos,a0
    lea 45*160(a0),a0
    moveq #39,d7
    jmp TexteVoyage
    ifd LANCEUR
    include "raid/asm/lecons.i"
    endc
