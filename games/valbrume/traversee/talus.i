; Les maisons se répètent sur 256 pixels. Produire au lancement
; les seize décalages de leur partie opaque, sans masque.
    ifnd RAID
PrepareTalus
    lea Talus,a0
    moveq #0,d1
.phase
    lea Maisons,a1
    moveq #19,d7
.ligne
    moveq #63,d3
.mot
    move.w (a1),d2
    swap d2
    move.w 8(a1),d2
    lsl.l d1,d2
    swap d2
    move.w d2,(a0)+
    addq.l #2,a1
    dbra d3,.mot
    lea 288(a1),a1
    dbra d7,.ligne
    addq.w #1,d1
    cmp.w #16,d1
    blo.s .phase
    rts

    endc
AfficheTalus
    move.w d0,d1
    and.w #15,d1
    ifd RAID
    lsr.w #1,d1
    mulu #5120,d1
    lea Village,a1
    else
    mulu #2560,d1
    lea Talus,a1
    endc
    and.w #240,d0
    lsr.w #1,d0
    adda.l d1,a1
    adda.w d0,a1
CopieTalus
    ifd RAID
    movem.l d4/a4,-(sp)
    endc
    lea PortsTalus(pc),a2
    lsr.w #2,d0
    move.w (a2,d0.w),d0
    jmp (a2,d0.w)
PortsTalus
    dc.w T0-PortsTalus,T1-PortsTalus,T2-PortsTalus,T3-PortsTalus,T4-PortsTalus,T5-PortsTalus,T6-PortsTalus,T7-PortsTalus,T8-PortsTalus,T9-PortsTalus,T10-PortsTalus,T11-PortsTalus,T12-PortsTalus,T13-PortsTalus,T14-PortsTalus,T15-PortsTalus

    ifd RAID
; Lire chaque groupe de 64 pixels une seule fois. La largeur visible
; reprend les 64 premiers pixels après la période de 256. Au raccord,
; les deux MOVEM remplissent des registres complémentaires.
QuartTalus macro
    ifle n-96
    movem.l n-origine(a1),d0-d5/a3-a4
    endc
    ifeq n-104
    movem.l 104-origine(a1),d0-d5
    movem.l -origine(a1),a3-a4
    endc
    ifeq n-112
    movem.l 112-origine(a1),d0-d3
    movem.l -origine(a1),d4-d5/a3-a4
    endc
    ifeq n-120
    movem.l 120-origine(a1),d0-d1
    movem.l -origine(a1),d2-d5/a3-a4
    endc
    movem.l d0-d5/a3-a4,\1(a0)
    ifeq \1
    movem.l d0-d5/a3-a4,128(a0)
    endc
n set n+32
    ifge n-128
n set n-128
    endc
    endm
    endc
Toiture macro
T\1
n set 0
    ifd RAID
origine set \1*8
    ; A1 désigne déjà le premier pixel. Les débordements sont
    ; calculés vis-à-vis du début de la ligne.
n set origine
    QuartTalus 0
    QuartTalus 32
    QuartTalus 64
    QuartTalus 96
    lea 160(a0),a0
    else
    rept 20
    move.l n(a1),(a0)+
    move.l n+4(a1),(a0)+
n set n+8
    ifeq n+\1*8-128
n set n-128
    endc
    endr
    endc
    lea 128(a1),a1
    dbra d7,T\1
    ifd RAID
    movem.l (sp)+,d4/a4
    endc
    rts
    endm
    Toiture 0
    Toiture 1
    Toiture 2
    Toiture 3
    Toiture 4
    Toiture 5
    Toiture 6
    Toiture 7
    Toiture 8
    Toiture 9
    Toiture 10
    Toiture 11
    Toiture 12
    Toiture 13
    Toiture 14
    Toiture 15

; Les roseaux gardent leurs 512 pixels d'origine et toutes les phases.
    ifnd RAID
PrepareRive
    lea Berges,a0
    moveq #0,d1
.phase
    lea Roseaux,a1
    moveq #12,d7
.ligne
    moveq #127,d3
.mot
    move.w (a1),d2
    swap d2
    move.w 8(a1),d2
    lsl.l d1,d2
    swap d2
    move.w d2,(a0)+
    addq.l #2,a1
    dbra d3,.mot
    lea 160(a1),a1
    dbra d7,.ligne
    addq.w #1,d1
    cmp.w #16,d1
    blo.s .phase
    rts

    endc
AfficheRive
    move.w d0,d1
    and.w #15,d1
    ifd RAID
    lsr.w #1,d1
    endc
    mulu #3328,d1
    and.w #496,d0
    lsr.w #1,d0
    lea Berges,a1
    adda.l d1,a1
    adda.w d0,a1
    move.w #256,d2
    sub.w d0,d2
    cmp.w #160,d2
    bls.s .partage
    move.w #160,d2
.partage
    move.w #160,d3
    sub.w d2,d3
    ; Une instruction de deux octets copie un long de quatre octets.
    lsr.w #1,d2
    neg.w d2
    lsr.w #1,d3
    neg.w d3
    lea FinPremier(pc),a2
    lea FinSecond(pc),a3
    moveq #12,d7
RangRive
    move.l a1,a4
    jmp (a2,d2.w)
    rept 40
    move.l (a4)+,(a0)+
    endr
FinPremier
    lea -256(a4),a4
    jmp (a3,d3.w)
    rept 40
    move.l (a4)+,(a0)+
    endr
FinSecond
    lea 256(a1),a1
    dbra d7,RangRive
    rts

; Les maisons font 16 groupes. À partir du décalage d'entrée,
; peindre la fin du motif, puis le début, puis quatre autres groupes.
    ifnd RAID
Tuile macro
    move.w (a1)+,d1
    swap d1
    move.w -2(a1),d1
    rept 2
    move.l (a2)+,d0
    and.l d1,d0
    or.l (a1)+,d0
    move.l d0,(a0)+
    endr
    endm

DessineToits
    move.w d0,d1
    and.w #15,d1
    mulu #3200,d1
    adda.l d1,a1
    lsr.w #4,d0
    and.w #15,d0
    move.w d0,d3
    mulu #10,d3
    adda.w d3,a1
    add.w d0,d0
    lea Bouts(pc),a3
    move.w (a3,d0.w),d3
    move.w 32(a3,d0.w),d4
    move.w 64(a3,d0.w),d5
    moveq #19,d7
LigneToit
    jmp (a3,d3.w)
Depart0 Tuile
Depart1 Tuile
Depart2 Tuile
Depart3 Tuile
Depart4 Tuile
Depart5 Tuile
Depart6 Tuile
Depart7 Tuile
Depart8 Tuile
Depart9 Tuile
Depart10 Tuile
Depart11 Tuile
Depart12 Tuile
Depart13 Tuile
Depart14 Tuile
Depart15 Tuile
    lea -160(a1),a1
    jmp (a3,d4.w)
Suite16 Tuile
Suite15 Tuile
Suite14 Tuile
Suite13 Tuile
Suite12 Tuile
Suite11 Tuile
Suite10 Tuile
Suite9 Tuile
Suite8 Tuile
Suite7 Tuile
Suite6 Tuile
Suite5 Tuile
Suite4 Tuile
Suite3 Tuile
Suite2 Tuile
Suite1 Tuile
    jmp (a3,d5.w)
Deborde3 lea -160(a1),a1
    bra.s Dernier3
Deborde2 lea -160(a1),a1
    bra.s Dernier2
Deborde1 lea -160(a1),a1
    bra.s Dernier1
Dernier3 Tuile
Dernier2 Tuile
Dernier1 Tuile
    lea 160(a1),a1
Deborde0 lea 120(a1),a1
    dbra d7,LigneToit
    rts
Bouts
    dc.w Depart0-Bouts,Depart1-Bouts,Depart2-Bouts,Depart3-Bouts,Depart4-Bouts,Depart5-Bouts,Depart6-Bouts,Depart7-Bouts,Depart8-Bouts,Depart9-Bouts,Depart10-Bouts,Depart11-Bouts,Depart12-Bouts,Depart13-Bouts,Depart14-Bouts,Depart15-Bouts
    dc.w Suite4-Bouts,Suite5-Bouts,Suite6-Bouts,Suite7-Bouts,Suite8-Bouts,Suite9-Bouts,Suite10-Bouts,Suite11-Bouts,Suite12-Bouts,Suite13-Bouts,Suite14-Bouts,Suite15-Bouts,Suite16-Bouts,Suite16-Bouts,Suite16-Bouts,Suite16-Bouts
    dc.w Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde0-Bouts,Deborde1-Bouts,Deborde2-Bouts,Deborde3-Bouts

    endc
