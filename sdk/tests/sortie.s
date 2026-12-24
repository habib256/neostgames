; Le TOS doit relire le clavier après NgSortiePAL, même si une touche est
; arrivée pendant un programme sans IRQ clavier. Rapport sur la console.
NG_SYSTEME equ 1
NG_PAL equ 1
    section text
    pea Demarre
    move.w #38,-(sp)          ; XBIOS Supexec
    trap #14
    addq.l #6,sp
    tst.w Code
    bne.s .lu
    pea Aucun
    bra.s .dit
.lu
    pea Echap
.dit
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    ; Vider ce que le TOS avait reçu avant la prise en main.
.reste
    bsr Attendue
    beq.s .pret
    move.w #7,-(sp)
    trap #1
    addq.l #2,sp
    bra.s .reste
.pret
    pea Pret
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    ; Laisser cinq secondes environ à une nouvelle touche.
    move.w #250,d7
.tour
    move.w #37,-(sp)          ; XBIOS Vsync
    trap #14
    addq.l #2,sp
    bsr Attendue
    bne.s .vivant
    dbra d7,.tour
    pea Sourd
    bra.s .fin
.vivant
    pea Vivant
.fin
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    clr.w -(sp)
    trap #1
Attendue
    move.w #11,-(sp)          ; GEMDOS Cconis
    trap #1
    addq.l #2,sp
    tst.w d0
    rts
Aucun dc.b 'CODE=NONE',13,10,0
Echap dc.b 'CODE=ESC',13,10,0
Pret dc.b 'READY',13,10,0
Vivant dc.b 'TOS=ALIVE',13,10,0
Sourd dc.b 'TOS=DEAF',13,10,0
    even
    include "include/asm/neost.i"

; Fond rouge pendant environ une seconde. Avec LECTURE, Échap sort avant.
Demarre
    NgEntreePAL Retour
    move.w #$700,$ffff8240.w
    moveq #100,d1
.long
    ifd LECTURE
    ; Le mot haut sale prouve que la macro rend un mot entier.
    move.l #$12345678,d0
    NgLitTouche .vide
    cmp.w #1,d0
    bne.s .vide
    move.w d0,Code
    bra.s .sort
.vide
    endc
    move.w #7999,d0
.court
    dbra d0,.court
    dbra d1,.long
.sort
    move.w #$2700,sr
    NgSortiePAL
Retour
    rts
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
Code ds.w 1
    end
