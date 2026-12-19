; Diagnostic du port 1 et du clavier sur un ST couleur PAL.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_IKBD equ 1
NG_IKBD_ETAT equ 1
    section text
    include "include/asm/neost.i"

; Une touche du pavé de contrôle occupe 16 x 16 pixels.
Carre macro
    lea (\1/2+\2*160)(a0),a1
    moveq #15,d1
.ligne\@
    move.l #\3,(a1)
    move.l #\4,4(a1)
    lea 160(a1),a1
    dbra d1,.ligne\@
    endm

Demarre
    NgEntreePAL Retour
    NgAligneEcran Pixels,Base
    movea.l d0,a0
    Carre 112,68,$ffff0000,0
    Carre 112,116,$0000ffff,0
    Carre 80,92,$ffffffff,0
    Carre 144,92,0,$ffff0000
    Carre 208,92,$ffff0000,$ffff0000
    NgAfficheEcran
    NgPalette Palette
    move.l #Vertical,$70.w
    NgBrancheIkbd Vecteur,Masque,Reception
Boucle
    stop #$2300
    tst.b Touches+1
    bne Fin
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    NgLisManche Manche,Front
    lea $ffff8242.w,a0
    lea Touches,a1
    lea Codes(pc),a2
    moveq #0,d1
    moveq #0,d2
.sens
    move.b (a2)+,d2
    move.w #$234,d0
    btst d1,d6
    bne.s .actif
    tst.b (a1,d2.w)
    beq.s .couleur
.actif
    move.w #$077,d0
.couleur
    move.w d0,(a0)+
    addq.w #1,d1
    cmp.w #4,d1
    blo.s .sens
    move.w #$321,d0
    tst.b d6
    bmi.s .feu
    tst.b Touches+$39
    beq.s .bouton
.feu
    move.w #$750,d0
.bouton
    move.w d0,(a0)
    bra Boucle
Fin
    move.w #$2700,sr
    NgDebrancheIkbd Vecteur,Masque
    NgSortiePAL
Retour
    rts
Reception
    NgReceptionIkbd Touches,Paquet,Manche,Front
Vertical
    ; Lecture à 6,25 Hz pour rendre visible un appui très court.
    addq.b #1,Temps
    cmp.b #8,Temps
    blo.s .fin
    clr.b Temps
    st Pret
.fin
    rte
Codes dc.b $48,$50,$4b,$4d
Palette dc.w $001,$234,$234,$234,$234,$321
    dcb.w 10,0
    section bss
EtatSysteme ds.b 64
Base ds.l 1
Vecteur ds.l 1
Touches ds.b 128
Paquet ds.b 1
Manche ds.b 1
Front ds.b 1
Masque ds.b 1
Temps ds.b 1
Pret ds.b 1
Pixels ds.b 32255
    end
