; Les leçons empruntent la même IA, le même arc et le même bouclier
; que les cinq niveaux. Un échec ne coûte ni coeur ni reprise.
TemoinLecon dc.w 0
AttenteLecon dc.w 0
LeconGarde equ 7
FinLecons equ LeconGarde+1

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
.gestes dc.b 0,0,0,2,1,0,0,0

TourEcole
    tst.w AttenteLecon
    bne.s .avance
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
    dc.b '       1/7   LAND A DAGGER THRUST       '
    dc.b '         CLOSE IN AND TAP FIRE          '
    dc.b '      2/7   BLOCK AT CHEST HEIGHT       '
    dc.b '      HOLD BACK + FIRE THEN CENTER      '
    dc.b '      3/7   STOP THE OVERHEAD BLOW      '
    dc.b '       KEEP FIRE HELD AND MOVE UP       '
    dc.b '         4/7   COVER YOUR LEGS          '
    dc.b '      KEEP FIRE HELD AND MOVE DOWN      '
    dc.b '   5/7   CATCH AN ARROW ON THE SHIELD   '
    dc.b '    HOLD FIRE AND CENTER YOUR SHIELD    '
    dc.b '  6/7   CAST THE STORM WITH 3 CRYSTALS  '
    dc.b '  DOWN THEN BACK AND FIRE   OR PRESS M  '
    dc.b '      7/7   BREAK THE GOBLIN GUARD      '
    dc.b '      DOWN + FIRE   OR   UP + FIRE      '
    dc.b '           TRAINING COMPLETE            '
    dc.b '       BRAM IS READY FOR THE RAID       '
    dc.b '  PUSH RIGHT AND RELEASE FIRE TO LEAP   '
    dc.b '        THEN TAP FIRE IN THE AIR        '
    dc.b '           STRIKE THE ARCHER            '
    dc.b '        TAP FIRE BEFORE YOU LAND        '
    dc.b '              COUNTER HIT               '
    dc.b '   IN BATTLE BLOCK JUST BEFORE IMPACT   '
    dc.b '             ARROW BLOCKED              '
    dc.b '    TIME THE BLOCK TO LEAP IN BATTLE    '
    ifne *-TextesEcole-12*80
    fail "Invalid training text width"
    endc
