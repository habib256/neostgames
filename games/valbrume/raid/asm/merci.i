; Un seul rouleau pour le phare et la visite. La musique en cours reste
; active. 6 unités PAL ou 5 NTSC, 12 unités par pixel, soit 25 pixels/s.
Generique dc.w 0
PasMerci dc.w 0
MerciDemo
    moveq #1,d0
    bra.s DebutMerci
MerciFin
    moveq #2,d0
DebutMerci
    move.w d0,Generique
    clr.w PasMerci
    move.l #NuitMerci,TeinteSort
    clr.b FrontFeu
    st Feu
    rts

TourMerci
    moveq #6,d0
    cmp.w #1800,SeuilDemo
    bne.s .avance
    moveq #5,d0
.avance
    add.w d0,PasMerci
    move.b Feu,d1
    move.b Manche,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    or.b Touches+$1c,d0
    move.b d0,Feu
    clr.b FrontFeu
    tst.b Touches+1
    bne.s .sort
    tst.b d0
    beq.s .attend
    tst.b d1
    bne.s .attend
    clr.w Generique
    ; Depuis la visite, passer par Relance pour préserver le cache du titre.
    cmp.w #3,Bilan
    bne.s .menu
    clr.b Feu
    jmp Relance
.attend
    cmp.w #1,Generique
    bne.s .temps
    move.b Manche,d0
    and.b #15,d0
    bne.s .sort
.temps
    cmp.w #FinMerci*12,PasMerci
    blo.s .fin
.sort
    clr.w Generique
    cmp.w #3,Bilan
    bne.s .menu
    move.l #Palette,TeinteSort
    clr.w DelaiDemo
    clr.l CielDemo
    clr.l CielDemo+4
    clr.l ConseilVu
    clr.l ConseilVu+4
.fin
    rts

.menu
    jmp OuvreMenu
NuitMerci
    dc.w $001,$457,$776,$123,$234,$345,$567,$777
    dc.w $753,$210,$321,$432,$543,$654,$764,$777

; Trois pages pendant la visite, quatre après le phare. Ne pas emprunter
; la banque des panoramas. Les glyphes font huit pixels sur un seul plan.
PeintMerci
    ; Avec trois pages, celle-ci peut encore être balayée tant que la
    ; précédente attend sa bascule. Attendre, comme la visite du port.
    jsr AttendPage
    move.l Dos,a0
    moveq #0,d0
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    moveq #0,d5
    moveq #0,d6
    moveq #0,d7
    movea.l d0,a1
    movea.l d0,a2
    move.w #199,d7
    movea.l d0,a3
    lea 32000(a0),a0
.fond
    rept 4
    movem.l d0-d6/a1-a3,-(a0)
    endr
    dbra d7,.fond
    lea .astres(pc),a1
    moveq #15,d7
.etoile
    move.w (a1)+,d1
    move.w #$0100,(a0,d1.w)
    dbra d7,.etoile
    cmp.w #2,Generique
    bne.s .visite
    bsr TitreBilan
    bra.s .cadre
.visite
    lea 9*160+64(a0),a0
    lea .titre(pc),a2
    moveq #7,d7
    bsr TexteVoyage
.cadre
    move.l Dos,a0
    lea 25*160+8(a0),a0
    bsr .filet
    move.l Dos,a0
    lea 181*160+8(a0),a0
    bsr .filet
    cmp.w #2,Generique
    bne.s .noms
    bsr MontreBilan
.noms
    moveq #0,d5
    move.w PasMerci,d5
    divu #12,d5
    neg.w d5
    add.w #170,d5
    lea NomsMerci(pc),a2
.ligne
    moveq #0,d0
    move.b (a2)+,d0
    bmi.s .fin
    add.w d0,d5
    cmp.w #170,d5
    bgt.s .fin
    moveq #0,d4
    move.b (a2)+,d4
    moveq #0,d7
    move.b (a2)+,d7
    cmp.w #30,d5
    bge.s .visible
    adda.w d7,a2
    bra.s .ligne
.fin
    rts
.visible
    cmp.w #40,d5
    blt.s .ombre
    cmp.w #160,d5
    ble.s .teinte
.ombre
    moveq #4,d4
.teinte
    move.w d5,d0
    mulu #160,d0
    add.w d4,d0
    moveq #40,d1
    sub.w d7,d1
    lsr.w #1,d1
    move.w d1,d2
    and.w #1,d2
    sub.w d2,d1
    lsl.w #2,d1
    add.w d1,d0
    add.w d2,d0
    move.l Dos,a0
    adda.w d0,a0
    ; Une longueur impaire tombe entre deux colonnes : décaler alors
    ; chaque lettre de quatre pixels pour que tout soit centré.
    move.w d7,d4
    and.w #1,d4
    beq.s .pair
rang set 0
    rept 8
    clr.b rang*160(a0)
rang set rang+1
    endr
.pair
    subq.w #1,d7
.lettre
    moveq #0,d0
    move.b (a2)+,d0
    sub.w #' ',d0
    lsl.w #3,d0
    lea AlphabetRaid,a1
    adda.w d0,a1
    tst.w d4
    bne.s .decale
rang set 0
    rept 8
    move.b (a1)+,rang*160(a0)
rang set rang+1
    endr
    bra .avance
.decale
    lea 1(a0),a3
    tst.w d2
    beq.s .voisin
    addq.l #6,a3
.voisin
rang set 0
    rept 8
    move.b (a1)+,d0
    move.b d0,d1
    lsr.b #4,d1
    or.b d1,rang*160(a0)
    lsl.b #4,d0
    move.b d0,rang*160(a3)
rang set rang+1
    endr
.avance
    addq.l #1,a0
    eori.w #1,d2
    bne.s .suite
    addq.l #6,a0
.suite
    dbra d7,.lettre
    bra .ligne
.filet
    moveq #17,d7
.trait
    move.w #-1,4(a0)
    addq.l #8,a0
    dbra d7,.trait
    lea -80(a0),a0
    move.w #$0001,-320+6(a0)
    move.w #$0003,-160+6(a0)
    move.w #$0007,6(a0)
    move.w #$0003,160+6(a0)
    move.w #$0001,320+6(a0)
    move.w #$8000,-320+14(a0)
    move.w #$c000,-160+14(a0)
    move.w #$e000,14(a0)
    move.w #$c000,160+14(a0)
    move.w #$8000,320+14(a0)
    rts
.titre dc.b 'VALBRUME'
.astres
    dc.w 13*160+32,15*160+120,34*160+8,46*160+136
    dc.w 69*160+16,88*160+144,100*160+8,129*160+16
    dc.w 150*160+144,158*160+24,174*160+8,114*160+136
    dc.w 191*160+48,189*160+96,61*160+152,18*160+8

; Espacement, décalage du plan de couleur, longueur, texte.
NomsMerci
    dc.b 0,0,9,'A GAME BY'
    dc.b 16,6,15,'ARNAUD VERHILLE'
    dc.b 16,2,22,'COPYRIGHT 2026 - GPL-3'
    dc.b 38,0,14,'SPECIAL THANKS'
    dc.b 18,6,14,'RESERVOIR GODS'
    dc.b 16,2,10,'FOR GODLIB'
    dc.b 15,0,19,'AND THE INSPIRATION'
    dc.b 36,0,14,'VASM ASSEMBLER'
    dc.b 16,2,18,'VOLKER BARTHELMANN'
    dc.b 15,2,11,'FRANK WILLE'
    dc.b 34,0,23,'DEVELOPMENT AND TESTING'
    dc.b 16,2,28,'NEOST AND THE NEOSTGAMES SDK'
    dc.b 32,0,13,'ARTWORK TOOLS'
    dc.b 16,2,11,'IMAGEMAGICK'
    dc.b 34,0,11,'AI WAS USED'
    dc.b 16,0,21,'IN THE MAKING PROCESS'
    dc.b 34,0,11,'BUILD TOOLS'
    dc.b 16,2,15,'RUBY AND MTOOLS'
    dc.b 34,0,23,'TO THE MAKERS OF THE ST'
    dc.b 16,6,27,'FOR A MACHINE WE STILL LOVE'
    dc.b 34,0,25,'TO THE ATARI ST COMMUNITY'
    dc.b 16,6,9,'THANK YOU'
    dc.b 38,2,10,'AND TO YOU'
    dc.b 16,6,21,'THANK YOU FOR PLAYING'
    dc.b -1
    even
FinMerci equ 696
