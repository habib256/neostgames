; Arène du menu, à la place de l'ancienne école. FoesArene garde les deux
; adversaires, un octet chacun, et LieuArene le lieu : zéro pour la
; vallée, sinon les quais.
PersonneArene equ 6
VeteranArene dc.w 0

; Poste depuis Bande, vie, rôle (1 lance, 2 poudre, 3 capitaine,
; 4 vétéran), enchaînement. Six lignes pour la vallée, six pour les quais.
; Le roi de la vallée garde son propre duel et n'a pas de fiche.
FichesArene
    dc.b TailleG,3,0,0, TailleG,3,1,2, 0,5,4,1
    dc.b 3*TailleG,1,0,0, 3*TailleG,1,2,0, 0,0,0,0
    dc.b 0,4,0,0, TailleG,3,0,0, 2*TailleG,3,0,0
    dc.b 3*TailleG,1,0,0, 3*TailleG,1,2,0, 0,5,3,0

; Les quatre fiches sont vides. Le premier entre à droite, le second
; à gauche un peu plus tard. Détruit D0-D1/D5-D6/A0-A2/A5.
PlaceArene
    lea VeteranArene(pc),a1
    clr.w (a1)
    lea FoesArene(pc),a2
    moveq #-1,d6
    moveq #0,d5
    bsr.s .pose
    moveq #1,d6
    moveq #44,d5
    bsr.s .pose
    jmp Cible
.pose
    moveq #0,d0
    move.b (a2)+,d0
    cmp.w #PersonneArene,d0
    beq.s .fin
    tst.w Port
    beq.s .val
    addq.w #6,d0
.val
    lsl.w #2,d0
    lea FichesArene(pc,d0.w),a0
    moveq #0,d1
    move.b (a0)+,d1
    lea Bande,a5
    adda.w d1,a5
    ; Deux sabres de même espèce : le second prend le premier poste.
    tst.w VieG(a5)
    beq.s .libre
    lea -TailleG(a5),a5
.libre
    move.b (a0)+,VieG+1(a5)
    move.w d6,DirG(a5)
    move.w d5,TempsG(a5)
    move.b (a0)+,d1
    move.b (a0),ChoixG+1(a5)
    subq.b #1,d1
    bmi.s .entre
    bne.s .poudre
    move.l a5,d0
    sub.l #Bande,d0
    lsr.w #4,d0
    bset d0,Assauts
    bra.s .entre
.poudre
    subq.b #1,d1
    bne.s .chef
    move.w #1,Artificier
    bra.s .entre
.chef
    subq.b #1,d1
    bne.s .veteran
    move.w #1,Capitaine
    move.w #43,Salut
    bra.s .entre
.veteran
    addq.w #1,(a1)
.entre
    jmp PlaceEntree
.fin
    rts

; Deux adversaires dont les clés se recouvrent se disputent un poste.
; Le sixième de chaque lieu est un chef, qui se bat toujours seul.
ClesArene
    dc.b 0,0,1,2,2,0, 1,2,4,8,8,0

; Z si la paire choisie peut entrer ensemble. Détruit D0/D4/A1.
PaireArene
    lea ClesArene(pc),a1
    move.b LieuArene(pc),d0
    beq.s .val
    addq.l #6,a1
.val
    move.w FoesArene(pc),d4
    moveq #0,d0
    move.b d4,d0
    lsr.w #8,d4
    cmp.w #PersonneArene,d0
    beq.s .fin
    cmp.w #5,d0
    beq.s .non
    cmp.w #5,d4
    beq.s .non
    move.b (a1,d0.w),d0
    and.b (a1,d4.w),d0
    rts
.non
    moveq #1,d0
.fin
    rts

; D1 = ligne 0 à 2, D2 = pas signé. La ligne 0 change d'arène.
; L'appelant repeint le menu. Détruit D0-D1/D3-D4/A0-A1.
ChoixArene
    lea FoesArene(pc),a0
    tst.w d1
    bne.s .adversaire
    not.b LieuArene-FoesArene(a0)
    bra.s .accorde
.adversaire
    subq.w #1,d1
    adda.w d1,a0
    moveq #5,d3
    add.w d1,d3
.autre
    add.b d2,(a0)
    bpl.s .haut
    move.b d3,(a0)
.haut
    cmp.b (a0),d3
    bhs.s .teste
    clr.b (a0)
.teste
    tst.w d1
    beq.s .accorde
    bsr.s PaireArene
    bne.s .autre
    rts
    ; Le premier choix ou le lieu a changé : avancer le second
    ; jusqu'à une paire possible. Personne convient toujours.
.accorde
    lea FoesArene+1(pc),a0
.pousse
    bsr.s PaireArene
    beq.s .fin
    addq.b #1,(a0)
    bra.s .pousse
.fin
    rts

; D4 = ligne 0 à 2. Sortie A2 = libellé de 14 lettres, D0 = 0.
; Détruit D1/A0.
ValeurArene
    lea NomsArene(pc),a2
    moveq #0,d0
    move.b LieuArene(pc),d1
    beq.s .val
    moveq #1,d0
.val
    tst.w d4
    beq.s .texte
    lea FoesArene-1(pc),a0
    moveq #0,d1
    move.b (a0,d4.w),d1
    mulu #6,d0
    add.w d1,d0
    addq.w #3,d0
    cmp.w #PersonneArene,d1
    bne.s .texte
    moveq #2,d0
.texte
    mulu #14,d0
    adda.w d0,a2
    moveq #0,d0
    rts
NomsArene
    dc.b 'VALE          '
    dc.b 'HARBOR        '
    dc.b 'NOBODY        '
    dc.b 'SWORDSMAN     '
    dc.b 'LANCER        '
    dc.b 'VETERAN       '
    dc.b 'ARCHER        '
    dc.b 'BOMBER        '
    dc.b 'GOBLIN KING   '
    dc.b 'SAILOR        '
    dc.b 'CRAB          '
    dc.b 'CABIN BOY     '
    dc.b 'ARCHER        '
    dc.b 'BOMBER        '
    dc.b 'CAPTAIN       '
; La septième ligne reprend la liste ordinaire à TITLE SCREEN.
LignesArene
    dc.b 'PLACE         '
    dc.b 'FIRST FOE     '
    dc.b 'SECOND FOE    '
    dc.b 'DIFFICULTY    '
    dc.b 'RUNE          '
    dc.b 'MAIN MENU     '
RetourArene
    dc.b 'BACK          '
AideArene
    dc.b ' LEFT RIGHT / CHOOSE   FIRE / FIGHT '
    even
