; Mot nul en lecture libre, sinon nombre de VBL avant le tableau suivant.
; Espace avance dans la visite, Échap l'interrompt.
Commande
    tst.w Duree
    beq LitClavier
    subq.w #1,Duree
    bne.s .lit
.suite
    move.w #1,Duree
    rts
.lit
    btst #0,$fffffc00.w
    beq.s .rien
    move.b $fffffc02.w,d0
    cmp.b #$39,d0
    beq.s .suite
    cmp.b #1,d0
    bne.s .lit
    clr.w Duree
    moveq #1,d0
    rts
.rien
    moveq #0,d0
    rts
    dc.b "MDII"
Duree dc.w 0
