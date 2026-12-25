; Somme tournante sur 0 à 524287 octets, même à une adresse impaire.
; A1 source, D0.L taille. Sortie D1.L, A1 après les données.
; Détruit D0/D2-D3 et CCR. Aucun arrondi ni lecture en fin de tampon.
NgChecksum
    moveq #0,d1
    moveq #0,d2
    moveq #7,d3
    and.w d0,d3
    lsr.l #3,d0
    bra.s .group
.many
    rept 8
    rol.l #1,d1
    move.b (a1)+,d2
    add.l d2,d1
    endr
.group
    dbra d0,.many
    bra.s .rest
.single
    rol.l #1,d1
    move.b (a1)+,d2
    add.l d2,d1
.rest
    dbra d3,.single
    rts
