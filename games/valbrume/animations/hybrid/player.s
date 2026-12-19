    include "../../sdk/asm/common/pal.i"
    section text
    include "../../sdk/asm/common/systeme.i"
Demarre
    NgEntreePAL Retour
    NgAligneEcran Ecran,Dos
    move.l d0,a0
    lea Cadre,a1
    move.w #7999,d1
.fond
    move.l (a1)+,(a0)+
    dbra d1,.fond
    NgAfficheEcran
    NgPalette Palette
    NgInstalleRaster Top,Vertical
    moveq #0,d0
    bra Choix
Boucle
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    btst #0,$fffffc00.w
    beq Avance
    moveq #0,d0
    move.b $fffffc02.w,d0
    cmp.b #1,d0
    beq Fin
    ; F démarre une prise manuelle, le relâchement lance la frappe.
    cmp.b #$21,d0
    bne.s .relache
    moveq #3,d0
    st Charge
    bra Prise
.relache
    cmp.b #$a1,d0
    bne.s .espace
    tst.b Charge
    beq Avance
    ; Même une impulsion conserve le début de l'armé.
    move.b #1,Charge
    cmp.w #3,Pose
    blo Avance
.frappe
    clr.b Charge
    cmp.w #5,Pose
    bhi Avance
    move.w #6,Pose
    bra Image
.espace
    cmp.b #$39,d0
    bne.s .pas
    not.b Pause
    bra Boucle
.pas
    cmp.b #$4d,d0
    bne.s .recule
    st Pause
    bra Suivante
.recule
    cmp.b #$4b,d0
    bne.s .chiffre
    st Pause
    tst.w Pose
    bne.s .moins
    move.w Nombre,Pose
.moins
    subq.w #1,Pose
    bra Image
.chiffre
    subq.w #2,d0
    cmp.w #4,d0
    bls Choix
Avance
    tst.b Pause
    bne Boucle
    cmp.b #$ff,Charge
    bne.s .temps
    cmp.w #5,Pose
    beq Boucle
.temps
    subq.w #1,Temps
    bgt Boucle
Suivante
    cmp.b #1,Charge
    bne.s .suite
    cmp.w #3,Pose
    bne.s .suite
    clr.b Charge
    move.w #5,Pose
.suite
    addq.w #1,Pose
    move.w Pose,d0
    cmp.w Nombre,d0
    blo.s Image
    clr.w Pose
    bra.s Image
Choix
    clr.b Charge
Prise
    clr.w Pose
    clr.b Pause
    move.w d0,d1
    lsl.w #2,d1
    lea Table,a0
    move.w (a0,d1.w),Base
    move.w 2(a0,d1.w),Nombre
    mulu #2560,d0
    lea Titres,a0
    adda.l d0,a0
    move.l Dos,a1
    lea 162*160(a1),a1
    move.w #639,d1
.copie
    move.l (a0)+,(a1)+
    dbra d1,.copie
Image
    move.w Base,d0
    add.w Pose,d0
    move.w d0,d1
    add.w d1,d1
    lea Table+20,a1
    move.w (a1,d1.w),Temps
    mulu #240,d0
    lea Indices,a0
    adda.l d0,a0
    lea Lignes,a2
    move.l Dos,a1
    lea 38*160+8(a1),a1
    bsr Panneau
    move.l Dos,a1
    lea 38*160+88(a1),a1
    bsr Panneau
    bra Boucle
; A0 avance de 60 indices. A1 pointe sur le panneau, A2 sur la banque.
Panneau
    moveq #59,d7
.ligne
    moveq #0,d0
    move.w (a0)+,d0
    lsl.l #6,d0
    lea (a2,d0.l),a3
decal set 0
    rept 4
    movem.l (a3)+,d1-d4
    movem.l d1-d4,decal(a1)
    movem.l d1-d4,160+decal(a1)
decal set decal+16
    endr
    lea 320(a1),a1
    dbra d7,.ligne
    rts
Vertical
    NgArmeRaster 181
    rte
Top
    NgSignaleRaster Pret
Fin
    move.w #$2700,sr
    NgStopRaster
    NgSortiePAL
Retour
    rts
    section data
Palette dc.w $000,$101,$112,$223,$345,$567,$210,$421,$632,$753,$776,$710,$121,$241,$452,$673
Table incbin "out/h-meta"
Titres incbin "out/h-titles"
Cadre incbin "out/h-frame"
Indices incbin "out/h-index"
Lignes incbin "out/h-rows"
    section bss
EtatSysteme ds.b 64
Dos ds.l 1
Base ds.w 1
Nombre ds.w 1
Pose ds.w 1
Temps ds.w 1
Pause ds.b 1
Pret ds.b 1
Charge ds.b 1
    even
Ecran ds.b 32256
    end
