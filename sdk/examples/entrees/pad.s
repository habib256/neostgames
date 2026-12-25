; Diagnostic du port 1 et du clavier sur un ST couleur PAL.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_IKBD equ 1
NG_INPUT equ 1
NG_RESTORE equ 1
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
    lea Touches,a0
    lea Codes(pc),a1
    moveq #(CodesEnd-Codes)/2,d0
    bsr NgInputInit
    tst.l d0
    bmi Fin
    move.l #Vertical,$70.w
    NgRestoreIkbd Reception
Boucle
    stop #$2300
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    lea Touches,a0
    bsr NgInputRead
    move.b d1,d6
    or.b d2,d6
    btst #6,d6
    bne Fin
    lea $ffff8242.w,a0
    moveq #0,d1
.sens
    move.w #$234,d0
    btst d1,d6
    beq.s .couleur
    move.w #$077,d0
.couleur
    move.w d0,(a0)+
    addq.w #1,d1
    cmp.w #4,d1
    blo.s .sens
    move.w #$321,d0
    tst.b d6
    bpl.s .bouton
    move.w #$750,d0
.bouton
    move.w d0,(a0)
    bra Boucle
Fin
    move.w #$2700,sr
    NgSortiePAL
Retour
    rts
Reception
    NgInputReceive Touches
Vertical
    ; Lecture à 6,25 Hz pour rendre visible un appui très court.
    addq.b #1,Temps
    cmp.b #8,Temps
    blo.s .fin
    clr.b Temps
    st Pret
.fin
    rte
Codes dc.b $48,0,$50,1,$4b,2,$4d,3,$39,7,$1c,7,1,6
CodesEnd
Palette dc.w $001,$234,$234,$234,$234,$321
    dcb.w 10,0
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Base ds.l 1
EtatExtensions ds.b NG_RESTORE_BYTES
    even
Touches ds.b NG_INPUT_BYTES
Temps ds.b 1
Pret ds.b 1
    even
Pixels ds.b 32255
    end
