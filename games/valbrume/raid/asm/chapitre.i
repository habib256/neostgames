; Six raccords dans le récit. L'horloge de combat reste suspendue,
; la VBL continue de jouer la musique et de lire le clavier.
OuvreChapitre
    tst.w Epreuve
    bne.s .fin
    cmp.w #1,Vague
    bne.s .fin
    ifd CONTINENT
    move.w Quartier,d0
    beq.s .vallee
    addq.w #5,d0
    bra.s .val
.vallee
    endc
    cmp.w #1,Secteur
    bls.s .fin
    cmp.w #4,Secteur
    bhi.s .fin
    cmp.w #1,Port
    beq.s .fin
    move.w Secteur,d0
    subq.w #2,d0
    tst.w Port
    beq.s .val
    addq.w #3,d0
.val
    mulu #94,d0
    move.w d0,PageRecit
    clr.w EtatRecit
    move.w #200,PauseRecit
    clr.b FrontFeu
    st Feu
    move.w #19,Bruit
.fin
    rts

; Une fenêtre panoramique sur la prochaine étape. Les deux portraits
; entrent en scène avec le texte, puis Bram donne la réplique.
ImageChapitre
    move.w Paysage,d0
    bsr CielVue
    bsr DessineEtape
    move.l Dos,a0
    lea 124*160(a0),a0
    moveq #0,d0
    move.w #3039,d7
.noir
    move.l d0,(a0)+
    dbra d7,.noir
    move.l Dos,a0
    bsr BordRecit
    move.l Dos,a0
    lea 124*160(a0),a0
    bsr BordRecit
    move.l Dos,a0
    lea 196*160(a0),a0
    bsr BordRecit
    lea Dialogue(pc),a2
    ifd CONTINENT
    ; Les trois raccords du second acte ne sont pas embarqués : les
    ; escales, comptées à partir de la page six, suivent ceux de la vallée.
    tst.w Quartier
    beq.s .page
    lea -3*94(a2),a2
.page
    endc
    adda.w PageRecit,a2
    lea Portraits,a1
    move.l Dos,a0
    lea 132*160(a0),a0
    bsr Portrait
    lea Portraits,a1
    adda.w (a2)+,a1
    move.l Dos,a0
    lea 132*160+128(a0),a0
    bsr Portrait
    move.l Dos,a0
    lea 2*160(a0),a0
    ifd CONTINENT
    move.w #1039,d7
    else
    move.w #559,d7
    endc
.noirHaut
    clr.l (a0)+
    dbra d7,.noirHaut
    move.l Dos,a0
    lea 2*160+40(a0),a0
    moveq #19,d7
    bsr TexteVoyage
    move.l Dos,a0
    ifd CONTINENT
    move.l a2,-(sp)
    jsr ButActuel
    lea 14*160+40(a0),a0
    moveq #19,d7
    bsr TexteVoyage
    movea.l (sp)+,a2
    move.l Dos,a0
    endc
    lea 134*160+32(a0),a0
    moveq #23,d7
    bsr TexteVoyage
    move.l Dos,a0
    lea 146*160+32(a0),a0
    moveq #23,d7
    bsr TexteVoyage
    cmp.w #2,EtatRecit
    bne.s .fin
    move.l Dos,a0
    lea 173*160+32(a0),a0
    moveq #23,d7
    bra TexteVoyage
.fin
    rts
Portrait
    moveq #59,d7
.ligne
    movem.l (a1)+,d0-d6/a3
    movem.l d0-d6/a3,(a0)
    lea 160(a0),a0
    dbra d7,.ligne
    rts
BordRecit
    moveq #19,d7
.ligne
    move.l #$ffffffff,(a0)
    move.l #$0000ffff,4(a0)
    move.l #$0000ffff,160(a0)
    move.l #$ffffffff,164(a0)
    move.l #$ffff0000,320(a0)
    move.l #$ffffffff,324(a0)
    move.l #$0000ffff,480(a0)
    move.l #$0000ffff,484(a0)
    addq.l #8,a0
    dbra d7,.ligne
    rts
Dialogue
    ifd CONTINENT
    incbin "out/recits.dat",0,3*94
    incbin "out/escales-port.dat"
    else
    incbin "out/recits.dat"
    endc
