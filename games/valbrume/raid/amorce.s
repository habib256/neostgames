; Amorce des essais. Placée dans le dossier AUTO d'une disquette vide,
; elle lance C:\RAID.PRG avant le bureau : le programme dispose alors de
; la mémoire d'une machine de 1 Mo sans GEM, comme sur la disquette du
; jeu où le lanceur part lui aussi d'AUTO. Rien d'autre ne change.
debut
    move.l 4(sp),a5
    lea pile(pc),sp
    ; Ne garder que cette amorce : le reste de la mémoire va au jeu.
    move.l #256+fin-debut,-(sp)
    move.l a5,-(sp)
    clr.w -(sp)
    move.w #$4a,-(sp)
    trap #1
    lea 12(sp),sp
    move.w #2,-(sp)
    move.w #$0e,-(sp)
    trap #1
    addq.l #4,sp
    pea racine(pc)
    move.w #$3b,-(sp)
    trap #1
    addq.l #6,sp
    pea vide(pc)
    pea vide(pc)
    pea nom(pc)
    clr.w -(sp)
    move.w #$4b,-(sp)
    trap #1
    lea 16(sp),sp
    clr.w -(sp)
    trap #1
nom dc.b 'C:\RAID.PRG',0
racine dc.b '\',0
vide dc.b 0,0
    even
    ds.b 256
pile
fin
