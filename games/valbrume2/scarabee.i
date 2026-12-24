; La carapace du scarabée renvoie les coups portés de face, dans les mines.
; Restent efficaces : le coup de pied bas, le plongeon, la pleine charge, la
; parade précise, le rebond et tout coup dans le dos. Il découvre aussi son
; ventre quand il se dresse pour l'annonce et pendant qu'il souffle.
; Un coup renvoyé lui fait tourner les talons, comme l'écu : Bram ne prend
; pas de dégât, et une charge en cours est rompue.
RepitCarapace equ 45         ; ronde assurée après un coup renvoyé
DureeIndice equ 75

; Fiche A2, pendant une frappe active. Z=0 si le coup est renvoyé.
; Détruit D0-D1/A0.
CoupRenvoye
    cmp.w #10,Etape
    blo .porte
    cmpa.l #Archer,a2
    beq.s .porte
    move.w Geste,d0
    cmp.w #288,d0
    beq.s .porte
    cmp.w #416,d0
    beq.s .porte
    cmp.w #320,d0            ; troisième coup du combo
    beq.s .porte
    cmp.w #336,d0
    bne.s .phase
    cmp.w #48,Puissance
    bhs.s .porte
.phase
    ; Phases impaires : dressé ou à bout de souffle.
    bsr EtatCrabe
    btst #0,1(a0)
    bne.s .porte
    ; De face, sa vitesse et son écart à Bram sont de signes contraires.
    move.w (a2),d0
    sub.w BramX,d0
    move.w 2(a2),d1
    beq.s .porte
    eor.w d1,d0
    bpl.s .porte
    neg.w 2(a2)
    move.w #RepitCarapace,6(a0)
    move.w #24,Protection
    move.w #DureeIndice,Indice
    move.w #58,Note
    move.w #12,Duree
    bsr EclatFiche
    moveq #1,d0
    rts
.porte
    moveq #0,d0
    rts

    section data
    section bss
Indice ds.w 1                ; pas restants du conseil dans la frise
    section text
