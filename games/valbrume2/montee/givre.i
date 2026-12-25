; La neige gagne la tour pendant que Bram traverse une porte. Avancer
; par séries de quatre vues puis vérifier la position du faisceau PAL.
; Une porte reprise vers le bas ne change rien.
GivreMot macro
    beq.s .vide\@             ; Z du dernier MOVE ou OR
    move.w d0,d1
    swap d1
    move.w d0,d1
    ; D1 = masque sur les deux plans. Conserver les pixels de pierre.
    rept 2
    move.l (a3)+,d3
    move.l (a2),d4
    eor.l d4,d3
    and.l d1,d3
    eor.l d4,d3
    move.l d3,(a2)+
    endr
    bra.s .suite\@
.vide\@
    addq.l #8,a3
    addq.l #8,a2
.suite\@
    endm

; Les dalles et le niveau changent pendant le demi-tour. Le givre du
; pilier, purement visuel, peut continuer après la sortie de Bram.
Gele
    move.l PasseSuite,d0
    beq.s .depart
    bsr TempsNeige
    blo.s .passes
    rts
.depart
    cmp.w #13,Porte
    blo .fin
    bsr PalierNeige
    blo .fin
    addq.w #1,Niveau
    move.w Niveau,d1
    bsr GeleDalles
    subq.w #2,d1
    add.w d1,d1
    lea DebutsPasses(pc),a0
    move.w (a0,d1.w),d1
    lea Passes,a0
    adda.w d1,a0
    move.l a0,PasseSuite
    clr.w VueNeige
    rts
.passes
    move.l d0,a5
.une
    move.w (a5)+,d0
    bmi .fini
    lea Pilier,a4
    adda.w d0,a4
    lea Tons,a6
    adda.w (a5)+,a6
    move.l (a5)+,d0
    move.l (a5)+,d1
    tst.w VueNeige
    bne.s .reprend
    move.l d0,d2
    and.l d1,d2
    addq.l #1,d2
    beq .entiere
    bsr Fenetres
.reprend
    move.w VueNeige,d0
    lea Etalon,a1
    adda.w d0,a1
    adda.w d0,a1
    mulu #2*Marche*80,d0
    adda.l d0,a4
.serie
    moveq #3,d7
.image
    move.l a4,a2
    move.l a6,a3
    include "out/givre.i"
    addq.l #2,a1
    lea 2*Marche*80(a4),a4
    dbra d7,.image
    addq.w #4,VueNeige
    cmp.w #64,VueNeige
    beq.s .ligne
    bsr TempsNeige
    blo .serie
.fin
    rts
.ligne
    clr.w VueNeige
    bra.s .suivante
.entiere
    moveq #1,d7             ; moitié gauche, puis droite
.moitie
    movem.l (a6)+,d0-d5/a0-a3
    move.l a4,-(sp)
    moveq #63,d6
.copie
    movem.l d0-d5/a0-a3,(a4)
    lea 2*Marche*80(a4),a4
    dbra d6,.copie
    move.l (sp)+,a4
    lea 40(a4),a4
    dbra d7,.moitie
.suivante
    tst.w (a5)
    bmi.s .fini
    move.l a5,PasseSuite
    bsr TempsNeige
    blo .une
    rts
.fini
    clr.l PasseSuite
    rts
; C si le niveau de neige est déjà suffisant à cette altitude.
; Niveau va de 1 à 5. Détruit D1-D2/A0.
PalierNeige
    move.w Niveau,d1
    add.w d1,d1
    lea Paliers-2(pc),a0
    move.w Cote,d2
    cmp.w (a0,d1.w),d2
    rts
Paliers dc.w 5*384,9*384,15*384,21*384,$7fff
    include "out/passes.i"

; C si une série peut encore tenir avant la présentation. Le compteur
; vidéo avance de 160 octets par ligne. Face est alignée sur 256 octets,
; la différence des octets médians suffit, même à cheval sur 64 Kio.
; Réserver la fin du balayage et la bordure basse. À la reprise avant
; l'installation de la VBL, Trames est nul et les passes s'enchaînent.
TempsNeige
    move.w Trames,d2
    cmp.w #1,d2
    bne.s .fin
    move.b $ffff8207.w,d2
    sub.b Face+2,d2
    cmp.b #120,d2
.fin
    rts

; D0/D1 = 64 bits de neige. Pour chacun des 64 départs, produire le mot
; des seize colonnes suivantes. Doubler la table pour le tour du pilier.
; Le décalage d'une colonne est une rotation des quatre couples de mots
; AB, BC, CD, DA. Détruit D0-D4/A0. A4-A6 désignent encore la passe.
Fenetres
    move.l d1,d2
    move.w d0,d2
    move.l d0,d3
    move.w d1,d3
    swap d0
    swap d1
    lea Etalon,a0
    moveq #15,d4
.un
    move.w d0,(a0)
    move.w d0,128(a0)
    move.w d2,32(a0)
    move.w d2,160(a0)
    move.w d1,64(a0)
    move.w d1,192(a0)
    move.w d3,96(a0)
    move.w d3,224(a0)
    rol.l #1,d0
    rol.l #1,d2
    rol.l #1,d1
    rol.l #1,d3
    addq.l #2,a0
    dbra d4,.un
    rts

; Les dalles empruntent, ligne à ligne, à la banque enneigée. Les runes et
; les fissures, plus bas, restent visibles. Conserve D1.
GeleDalles
    movem.l d1/d7,-(sp)
    subq.w #2,d1
    add.w d1,d1
    lea LotsDalles(pc),a5
    adda.w (a5,d1.w),a5
.lot
    move.b (a5)+,d0          ; style
    bmi.s .fin
    ext.w d0
    mulu #16*Epaisseur*112,d0
    moveq #0,d1
    move.b (a5)+,d1          ; ligne
    mulu #112,d1
    lea Dalles,a1
    lea 0(a1,d1.l),a0
    adda.l #3*16*Epaisseur*112,a0
    adda.l d1,a1
    adda.l d0,a1
    moveq #15,d7
.cran
    rept 28
    move.l (a0)+,(a1)+
    endr
    lea Epaisseur*112-112(a0),a0
    lea Epaisseur*112-112(a1),a1
    dbra d7,.cran
    bra.s .lot
.fin
    movem.l (sp)+,d1/d7
    rts
; 0 bronze, 1 fragile, 4 braise, 5 quartz, 6 monte-charge.
LotsDalles dc.w .deux-LotsDalles,.trois-LotsDalles,.quatre-LotsDalles,.cinq-LotsDalles
.deux   dc.b 0,0,1,0,-1
.trois  dc.b 0,1,1,1,4,0,5,0,6,0,-1
.quatre dc.b 0,2,0,8,0,9,1,8,1,9,4,8,4,9,5,8,5,9,-1
.cinq   dc.b 0,3,0,7,6,8,6,9,-1
    even

    section data
Passes incbin "out/passes.bin"
    even
Tons   incbin "out/tons.bin"
    section bss
PasseSuite ds.l 1
VueNeige ds.w 1
Etalon ds.w 128
    section text
