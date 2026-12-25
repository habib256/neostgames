; Compte à rebours facultatif vers la porte, dès que la herse se lève.
; Le générateur retour.rb donne pour chaque sol la meilleure issue et le
; temps qui la sépare de la porte. Un pas par pixel couvre le trajet
; jusqu'à cette issue : une fois et demie la marche ordinaire.
RetourDebut
    clr.w Rebours
    clr.w ReboursPris
    clr.w ReboursPages
    rts

; Un pas de 20 ms. Le compte attend que Bram ait les pieds posés.
; Conserve D7 et A3-A6. Détruit D0-D3/A0-A2.
RetourPas
    tst.w Etape
    beq .fin
    tst.w Levee
    beq .fin
    ; La clé ouvre la porte sur place : pas de course dans une énigme.
    tst.l Enigme
    bne .fin
    tst.w ReboursPris
    bne .compte
    move.w Sol,d1
    beq .fin
    ; Retrouver le sol dans la liste du plan, dans l'ordre du générateur.
    lea DepartsRetour(pc),a0
    lea TempsRetour(pc),a1
    move.w Etape,d2
    subq.w #1,d2
    moveq #0,d3
    bra.s .avance
.salle
    move.b (a0)+,d0
    ext.w d0
    add.w d0,d3
.avance
    dbra d2,.salle
    add.w d3,d3
    adda.w d3,a1
    move.l Solides,a2
    move.w BramX,d2
.sol
    tst.w (a2)
    beq .fin
    cmp.w 4(a2),d1
    bne.s .autre
    cmp.w (a2),d2
    blt.s .autre
    cmp.w 2(a2),d2
    ble.s .trouve
.autre
    addq.l #6,a2
    addq.l #2,a1
    bra.s .sol
.trouve
    st ReboursPris
    lsr.w #4,d2
    moveq #0,d0
    move.b (a1)+,d0
    add.w d0,d0
    sub.w d0,d2
    bpl.s .distance
    neg.w d2
.distance
    moveq #0,d0
    move.b (a1),d0
    lsl.w #2,d0
    add.w d2,d0
    ; Dernier trésor presque sur le seuil : aucun compte.
    cmp.w #72,d0
    blo.s .fin
    move.w d0,Rebours
    move.w d0,ReboursTotal
    move.w #2,ReboursPages
    rts
.compte
    tst.w Rebours
    beq.s .fin
    subq.w #1,Rebours
    ; Un tic par seconde, deux pendant les deux dernières. Les coups,
    ; les chocs et la réserve de marteau gardent la voix A.
    moveq #0,d0
    move.w Rebours,d0
    beq.s .fin
    moveq #50,d1
    cmp.w #100,d0
    bhi.s .cadence
    moveq #25,d1
.cadence
    divu d1,d0
    swap d0
    tst.w d0
    bne.s .fin
    move.w Duree,d0
    or.w Tintement,d0
    bne.s .fin
    move.w #178,Note
    move.w #2,Duree
.fin
    rts

; Porte franchie à temps : 25 points et jusqu'à 75 de plus selon le
; temps restant. Conserve tous les registres.
RetourPorte
    tst.w Rebours
    beq.s .fin
    movem.l d0-d1,-(sp)
    move.w Rebours,d0
    mulu #75,d0
    divu ReboursTotal,d0
    add.w #25,d0
    bsr RangBonus
    clr.w Rebours
    movem.l (sp)+,d0-d1
.fin
    rts

; A6 = page de travail. Les secondes remplacent le mot SHELLS ou GEMS,
; colonnes 208 à 255 et lignes 3 à 9. Le contre-la-montre occupe
; les mêmes cases dès le départ, jusqu'à la limite de 1 200 secondes.
; Détruit D0-D7/A0-A5.
PlaceRebours equ 3*160+104
RetourDessine
    cmp.w #2,Defi
    bne.s .normal
    lea PlaceRebours(a6),a0
    moveq #0,d0
    move.w RangTemps,d0
    bra.s .secondes
.normal
    tst.w ReboursPages
    beq .fin
    lea PlaceRebours(a6),a0
    tst.w Rebours
    bne.s .chiffres
    ; Rendre le mot d'origine à chacune des deux pages, une seule fois.
    subq.w #1,ReboursPages
    lea Vallee+PlaceRebours,a1
    moveq #6,d7
.rend
    movem.l (a1),d0-d5
    movem.l d0-d5,(a0)
    lea 160(a1),a1
    lea 160(a0),a0
    dbra d7,.rend
.fin
    rts
.chiffres
    moveq #0,d0
    move.w Rebours,d0
.secondes
    divu #5,d0
    and.l #$ffff,d0
    divu #10,d0
    move.l d0,d1
    swap d1                 ; dixièmes
    and.l #$ffff,d0
    divu #10,d0
    move.l d0,d2
    swap d2                 ; unités, dizaines dans D0
    lea Chiffres,a1
    move.l a1,a2
    move.l a1,a3
    lea ChiffreVide(pc),a4
    move.l a4,a5
    cmp.w #10,d0
    blo.s .court
    ; Au-delà de 99 s, le zéro des dizaines reste visible.
    and.l #$ffff,d0
    divu #10,d0
    move.w d0,d4
    swap d0
    cmp.w #10,d4
    blo.s .centaines
    lea 7(a1),a5
    sub.w #10,d4
.centaines
    mulu #7,d4
    lea (a1,d4.w),a4
    mulu #7,d0
    bra.s .dizaines
.court
    mulu #7,d0
    beq.s .unites
.dizaines
    adda.w d0,a1
    bra.s .place
.unites
    lea ChiffreVide(pc),a1
.place
    mulu #7,d2
    adda.w d2,a2
    mulu #7,d1
    lea 70(a3),a3
    adda.w d1,a3
    moveq #0,d3
    moveq #6,d7
.ligne
    ; Encre 6, comme les autres mots du bandeau, sur fond noir.
    clr.w (a0)
    moveq #0,d1
    move.b (a5)+,d1
    move.w d1,2(a0)
    move.w d1,4(a0)
    clr.w 6(a0)
    clr.w 8(a0)
    move.b (a4)+,d1
    lsl.w #8,d1
    move.b (a1)+,d1
    move.w d1,10(a0)
    move.w d1,12(a0)
    move.l d3,14(a0)
    move.b (a2)+,d1
    lsl.w #8,d1
    move.b (a3)+,d1
    move.w d1,18(a0)
    move.w d1,20(a0)
    move.w d3,22(a0)
    lea 160(a0),a0
    dbra d7,.ligne
    ; Point entre les secondes et les dixièmes.
    or.w #$80,-160+18(a0)
    or.w #$80,-160+20(a0)
    rts

ChiffreVide ds.b 8
    include "out/retour.i"

    ; Nommer data avant bss : les tests numérotent les sections dans cet ordre.
    section data
    section bss
Rebours ds.w 1               ; pas restants, zéro sans compte
ReboursTotal ds.w 1
ReboursPris ds.w 1           ; un seul compte par salle
ReboursPages ds.w 1          ; pages dont le mot reste à rendre
    section text
