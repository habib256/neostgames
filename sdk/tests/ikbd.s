; Réception IKBD après une longue préparation, IRQ masquées.
; Fond rouge : préparation. Noir : prêt. Magenta : direction ou feu tenu.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_IKBD equ 1
    ifd RESTAURE
NG_RESTORE equ 1
NG_IKBD_ETAT equ 1
    else
NG_IKBD_COMPACT equ 1
    endc
    section text
    include "include/asm/neost.i"

Demarre
    NgEntreePAL Retour
    NgAligneEcran Pixels,Base
    NgAfficheEcran
    NgPalette Palette
    ; Environ une demi-seconde, comme la fabrication d'un décor.
    moveq #5,d1
.long
    move.w #$ffff,d0
.court
    dbra d0,.court
    dbra d1,.long
    clr.w $ffff8240.w
    move.l #Vertical,$70.w
    ifd RESTAURE
    NgRestoreIkbd Reception
    else
    NgBrancheIkbd Vecteur,Masque,Reception
    endc
Boucle
    stop #$2300
    NgLisManche Manche
    moveq #0,d0
    tst.b d6
    beq.s .neutre
    move.w #$707,d0
.neutre
    move.w d0,$ffff8240.w
    tst.b Touches+1
    beq.s Boucle
    move.w #$2700,sr
    ifnd RESTAURE
    NgDebrancheIkbd Vecteur,Masque
    endc
    NgSortiePAL
Retour
    rts
Reception
    NgReceptionIkbd Touches,Paquet,Manche
Vertical
    rte
Palette dc.w $700
    dcb.w 15,0
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Base ds.l 1
    ifd RESTAURE
EtatExtensions ds.b NG_RESTORE_BYTES
    endc
Vecteur ds.l 1
Masque ds.b 1
Paquet ds.b 1
Manche ds.b 1
Touches ds.b 128
    even
Pixels ds.b 32255
    end
