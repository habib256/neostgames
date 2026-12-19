; Recadrage logiciel basse résolution, quatre plans entrelacés.
; a0 source, a1 cible distincte, d0.w x, d1.w pas source en octets,
; d2.w hauteur (1..200). Pas multiple de 8 et assez large pour x + 320.
; Modifie a0-a1,d0-d4 et CCR. Aucun accès aux registres vidéo.
NgScrollST
    move.w d0,d3
    and.w #$fff0,d3
    lsr.w #1,d3
    adda.w d3,a0
    sub.w #160,d1
    subq.w #1,d2
    and.w #15,d0
    beq .aligne
.ligne
    ; Deux mots du même plan, issus de groupes voisins. Le premier
    ; disparaît par la gauche, le second fournit les nouveaux pixels.
    moveq #19,d4
.groupe
    rept 4
    move.w (a0),d3
    swap d3
    move.w 8(a0),d3
    lsl.l d0,d3
    swap d3
    move.w d3,(a1)+
    addq.l #2,a0
    endr
    dbra d4,.groupe
    adda.w d1,a0
    dbra d2,.ligne
    rts
.aligne
    ; Surtout ne pas lire après le dernier groupe de la dernière ligne.
    rept 40
    move.l (a0)+,(a1)+
    endr
    adda.w d1,a0
    dbra d2,.aligne
    rts
