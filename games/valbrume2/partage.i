; Mémoire commune du lanceur : demande, total, meilleur total, reprise.
; Il est le père du programme. Sans lui, écrire dans une copie muette.
; Détruit D0/A0.
CherchePartage
    move.l #PartageMuet,Partage
    lea Depart,a0
    move.l $24-256(a0),d0
    beq.s .fin
    move.l d0,a0
    lea 256(a0),a0
    cmp.l #'VLB2',4(a0)
    bne.s .fin
    addq.l #8,a0
    move.l a0,Partage
.fin
    rts
    section bss
Partage ds.l 1
PartageMuet ds.w 11
    ds.b 320
    ds.b 80
    section text
