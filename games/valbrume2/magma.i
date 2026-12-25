; Magma Vein se parcourt maintenant de bas en haut. Six secondes
; d'avance, puis une ligne tous les dix pas. Le dernier étage est sûr.
MagmaPas
    cmp.w #15,Etape
    bne.s .fin
    cmp.w #1150,TempsLave
    bhs.s .niveau
    addq.w #1,TempsLave
.niveau
    move.w #182,d1
    moveq #0,d0
    move.w TempsLave,d0
    sub.w #310,d0
    bls.s .trace
    divu #10,d0
    sub.w d0,d1
.trace
    move.w d1,Lave
    lsl.w #4,d1
    cmp.w BramY,d1
    bgt.s .fin
    ; Redonner du temps pour les trésors restés à l'étage inférieur.
    clr.w TempsLave
    move.w #182,Lave
    bra Reprend
.fin
    rts

; Seule la crête est animée. Restaurer son ancienne position sur la
; bonne page avant les effets et la redessiner devant les plateformes.
MagmaEfface
    cmp.w #13,Etape
    beq.s .efface
    cmp.w #15,Etape
    bne.s .fin
.efface
    lea LigneLave,a2
    tst.w PagePlage
    beq.s .page
    addq.l #2,a2
.page
    move.w (a2),d0
    beq.s .fin
    lea Vallee,a1
    adda.w d0,a1
    lea (a6,d0.w),a0
    moveq #79,d7
.ligne
    move.l (a1)+,(a0)+
    move.l (a1)+,(a0)+
    dbra d7,.ligne
.fin
    rts
MagmaDessine
    cmp.w #13,Etape
    beq.s .montre
    cmp.w #15,Etape
    bne .fin
.montre
    move.w Lave,d0
    beq .fin
    mulu #160,d0
    lea LigneLave,a2
    tst.w PagePlage
    beq.s .page
    addq.l #2,a2
.page
    move.w d0,(a2)
    lea (a6,d0.w),a0
    move.w TempsPlage,d0
    lsr.w #2,d0
    move.w #$0fc0,d1
    ror.w d0,d1
    move.w #$ffff,d2
    moveq #19,d7
    cmp.w #13,Etape
    beq.s .ecume
.bulles
    move.w d1,(a0)
    move.w d1,2(a0)
    move.w d2,4(a0)
    clr.w 6(a0)
    rol.w #5,d1
    move.w d2,160(a0)
    move.w d1,162(a0)
    move.w d1,164(a0)
    move.w d2,166(a0)
    move.l #$ffffffff,320(a0)
    move.w d1,324(a0)
    move.w d2,326(a0)
    move.w d1,480(a0)
    move.l #$ffffffff,482(a0)
    move.w d2,486(a0)
    addq.l #8,a0
    dbra d7,.bulles
    rts
.ecume
    move.w d1,(a0)
    move.w d2,2(a0)
    move.w d1,4(a0)
    move.w d2,6(a0)
    rol.w #5,d1
    clr.w 160(a0)
    move.w d2,162(a0)
    move.w d1,164(a0)
    move.w d1,166(a0)
    addq.l #8,a0
    dbra d7,.ecume
.fin
    rts

; Bone Reef : le coquillage du haut déverrouille le coffre du milieu.
IndiceSalle
    lea TexteLave(pc),a1
    cmp.w #15,Etape
    beq.s .lave
    cmp.w #4,Etape
    bne.s .non
    lea TexteHaut(pc),a1
    btst #0,Butin+1
    beq.s .oui
    lea TexteMilieu(pc),a1
    tst.w CoffreOuvert
    beq.s .oui
.non
    moveq #0,d0
    rts
.lave
    cmp.w #7,Butin
    beq.s .non
    tst.w Sol
    beq.s .oui
    move.w Sol,d0
    cmp.w CoffreY,d0
    beq.s .non
.oui
    moveq #1,d0
    rts
TexteLave dc.b " RISING LAVA"
TexteHaut dc.b " HIGH SHELL "
TexteMilieu dc.b " OPEN CHEST "
