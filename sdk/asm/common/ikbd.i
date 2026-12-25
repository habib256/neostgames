; Entrées clavier et joystick 1 sur IRQ ACIA. Dépend de systeme.i.
; Après NgEntreePAL et installation de la VBL, avec la souris désactivée.
; NgBrancheIkbd ancienVecteur,ancienMasque,gestionnaire
NgBrancheIkbd macro
    move.l $118.w,\1
    move.b $fffffa15.w,\2
    move.l #\3,$118.w
    bset #6,$fffffa15.w
    bset #6,$fffffa09.w
    ; Une touche frappée depuis CoupeIkbd tient déjà la ligne basse.
    bsr VideAcia
    move.w #$2300,sr
    moveq #$14,d0
    bsr EnvoieIkbd
    ifd NG_IKBD_ETAT
    ; Demander aussi les directions déjà maintenues au démarrage.
    moveq #$16,d0
    bsr EnvoieIkbd
    endc
    endm

; SR=$2700. NgSortiePAL restaure ensuite les autorisations du MFP.
NgDebrancheIkbd macro
    move.l \1,$118.w
    move.b \2,$fffffa15.w
    endm

; NgReceptionIkbd touches[128],paquet,manche[,frontFeu[,decodeTouche[,manche0[,decodeManche]]]]
; Les octets de travail persistent entre deux interruptions. Un paquet
; peut arriver en plusieurs passages. Les touches valent $FF ou zéro.
NgReceptionIkbd macro
    movem.l d0/a0,-(sp)
    ifnd NG_IKBD_COMPACT
    lea \1,a0
    endc
.lit\@
    btst #0,$fffffc00.w
    beq.s .midi\@
    moveq #0,d0
    move.b $fffffc02.w,d0
    tst.b \2
    beq.s .entete\@
    ifd NG_IKBD_ETAT
    cmp.b #$fd,\2
    bne.s .evenement\@
    ; Réponse à $16, port zéro puis port un.
    ifnb \6
    move.b d0,\6
    endc
    move.b #$ff,\2
    bra.s .lit\@
.evenement\@
    endc
    cmp.b #$ff,\2
    ifnb \6
    beq.s .portUn\@
    move.b d0,\6
    bra.s .ignore\@
.portUn\@
    else
    bne.s .ignore\@
    endc
    ifnb \4
    tst.b d0
    bpl.s .manche\@
    tst.b \3
    bmi.s .manche\@
    move.b d0,\4
.manche\@
    endc
    ifnb \7
    ; Comme le décodeur clavier, ce rappel reçoit D0.W et A0. Il assure
    ; lui-même l'écriture du nouvel état du port 1.
    ifd NG_IKBD_COMPACT
    lea \1,a0
    endc
    bsr \7
    else
    move.b d0,\3
    endc
.ignore\@
    clr.b \2
    bra.s .lit\@
.entete\@
    ifd NG_IKBD_ETAT
    cmp.b #$fd,d0
    else
    cmp.b #$fe,d0
    endc
    blo.s .touche\@
    move.b d0,\2
    bra.s .lit\@
.touche\@
    ifnb \5
    ; Décodage personnalisé du code brut D0.W. Préserver A0 et D1-D7/A1-A6.
    lea \1,a0
    bsr \5
    else
    ifd NG_IKBD_COMPACT
    lea \1,a0
    bclr #7,d0
    seq (a0,d0.w)
    else
    tst.b d0
    bmi.s .relache\@
    st (a0,d0.w)
    bra.s .lit\@
.relache\@
    and.w #127,d0
    clr.b (a0,d0.w)
    endc
    endc
    ; Avec deux ports, le front feu et $16, le retour peut dépasser
    ; les 128 octets d'un saut court (PC après l'instruction).
    ifgt *-.lit\@-126
    bra.w .lit\@
    else
    bra.s .lit\@
    endc
.midi\@
    ; Le MIDI partage cette ligne : un octet laissé là la garderait basse.
    btst #0,$fffffc04.w
    beq.s .fin\@
    tst.b $fffffc06.w
    bra .lit\@
.fin\@
    bclr #6,$fffffa11.w
    movem.l (sp)+,d0/a0
    rte
    endm

; NgLisManche manche[,frontFeu] : D6.B reçoit l'état. Si un front a été
; mémorisé, le consommer une fois sans perdre un nouvel événement.
NgLisManche macro
    ifnb \2
    move.w sr,-(sp)
    ori.w #$0700,sr
    move.b \2,d6
    clr.b \2
    tst.b d6
    bne.s .lu\@
    endc
    move.b \1,d6
    ifnb \2
.lu\@
    move.w (sp)+,sr
    endc
    endm
