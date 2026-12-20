; Les leçons empruntent la même IA, le même arc et le même bouclier
; que les cinq niveaux. Un échec ne coûte ni coeur ni reprise.
TemoinLecon dc.w 0
AttenteLecon dc.w 0

PlaceEcole
    lea Bande,a5
    moveq #1,d0
    cmp.w #5,Lecon
    blo.s .sabre
    beq.s .arc
    cmp.w #6,Lecon
    bne Cible
    move.w #3,Mana
    moveq #4,d0
    bra.s .sabre
.arc
    lea Archer,a5
.sabre
    move.w d0,VieG(a5)
    move.w #-1,DirG(a5)
    bsr PlaceEntree
    bra Cible

; Centre, garde haute, puis garde basse. Refaire le même geste
; tant qu'une vraie interception n'a pas été constatée.
BotteEcole
    lea .gestes(pc),a0
    move.b (a0,d0.w),d0
    rts
.gestes dc.b 0,0,0,2,1,0,0,0

TourEcole
    tst.w AttenteLecon
    bne.s .avance
    tst.w TemoinLecon
    beq.s .rate
    move.w #32,AttenteLecon
    move.w #13,Bruit
    move.w #38,Protection
    rts
.rate
    ; Tuer le partenaire avant sa démonstration répète la leçon.
    move.w Bande+VieG,d0
    or.w Archer+VieG,d0
    or.w SensFleche,d0
    bne .fin
    move.w #46,AttenteLecon
    rts
.avance
    subq.w #1,AttenteLecon
    bne.s .fin
    tst.w TemoinLecon
    beq.s .reprend
    addq.w #1,Lecon
    cmp.w #7,Lecon
    blo.s .reprend
    bhi OuvreMenu
    move.w #145,AttenteLecon
    move.w #10,Bruit
.reprend
    move.w AttenteLecon,-(sp)
    bsr NouvellePartie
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
    cmp.w #7,Lecon
    bne.s .fin
    st TemoinLecon
.fin
    rts

Consignes
    move.w Lecon,d0
    subq.w #1,d0
    mulu #80,d0
    lea TextesEcole(pc),a2
    adda.w d0,a2
    move.l Dos,a0
    lea 33*160(a0),a0
    moveq #39,d7
    jsr TexteVoyage
    move.l Dos,a0
    lea 45*160(a0),a0
    moveq #39,d7
    jmp TexteVoyage
TextesEcole
    dc.b '      1/6   STRIKE WITH THE HAMMER      '
    dc.b '         CLOSE IN AND TAP FIRE          '
    dc.b '      2/6   BLOCK AT CHEST HEIGHT       '
    dc.b '  HOLD FIRE THEN PULL BACK AND CENTER   '
    dc.b '      3/6   STOP THE OVERHEAD BLOW      '
    dc.b '      HOLD FIRE THEN BACK THEN UP       '
    dc.b '         4/6   COVER YOUR LEGS          '
    dc.b '     HOLD FIRE THEN BACK THEN DOWN      '
    dc.b '   5/6   CATCH AN ARROW ON THE SHIELD   '
    dc.b '     HOLD FIRE THEN BACK AND CENTER     '
    dc.b '  6/6   CAST THE STORM WITH 3 CRYSTALS  '
    dc.b '  DOWN THEN BACK AND FIRE   OR PRESS M  '
    dc.b '           TRAINING COMPLETE            '
    dc.b '       BRAM IS READY FOR THE RAID       '
