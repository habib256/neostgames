; Un coureur peut couper le signal avant l'entrée de l'escorte.
; La route reste acquise au KO. Seul l'objectif en cours est consommé.
CoursePort dc.w 0
DefiPort dc.w 0
AlertePort dc.w 0

; D0 = indice de la sortie (0 à 2). L'invite et la rencontre
; utilisent la même permutation du quartier. Détruit D1 et A0.
SortiePort
    move.w Quartier,d1
    subq.w #1,d1
    mulu #3,d1
    add.w d0,d1
    lea .ordre(pc),a0
    moveq #0,d0
    move.b (a0,d1.w),d0
    rts
.ordre dc.b 2,3,4, 3,4,2, 4,2,3, 2,4,3, 3,2,4, 4,3,2

RouteDirecte
    move.w Vague,d0
    subq.w #2,d0
    bsr.s SortiePort
    move.w d0,CoursePort
ReformeEquipe
    move.w CoursePort,d0
    beq OuvrePatrouille
    move.w d0,DefiPort
    subq.w #2,d0
    mulu #18,d0
    btst #0,Quartier+1
    bne.s .poste
    add.w #9,d0
.poste
    lea .escouades(pc),a0
    adda.w d0,a0
    move.l a0,EquipePort
    bra OuvrePatrouille
; Vie signée et délai par poste, puis type de tireur. Le mousse est
; toujours le premier renfort. Son arrivée ferme la fenêtre du défi.
.escouades
    dc.b -3,0, 3,154, -2,130, 0,0, 0
    dc.b  3,0,-3,154,  2,130, 0,0, 0
    dc.b  3,186,0,0, -2,154, -1,0, 1
    dc.b -3,186,0,0,  2,154,  1,0, 1
    dc.b  4,160,0,0, -3,128, -1,0, 0
    dc.b -4,160,0,0,  3,128,  1,0, 0

; Appelé après la mêlée et les projectiles. Le premier marin ferme
; sa garde une seule fois. Le signal ne rappelle jamais des ennemis
; déjà visibles. D0/A5 libres avant EspaceG et Cible.
SurveilleDefi
    tst.w Eclaireur+TempsG
    beq .tard
    cmp.w #3,DefiPort
    beq.s .bombe
    bhi.s .arc
    btst #0,PrimesVague+1
    bne.s .coupe
    lea Bande,a5
    cmp.w #1,ModeG(a5)
    beq .tard
    tst.w ModeG(a5)
    bne .fin
    tst.w VieG(a5)
    beq .tard
    tst.w ChoixG(a5)
    bne .fin
    move.w #1,ChoixG(a5)
    jmp LeveRondache
.bombe
    tst.w RenvoiBombe
    bne.s .coupe
    rts
.arc
    tst.w DureeBond
    beq.s .fin
.coupe
    clr.l Eclaireur+VieG
    cmp.w #2,DefiPort
    bne.s .marin
    clr.l Bande+TailleG+VieG
    bra.s .gagne
.marin
    clr.l Bande+VieG
.gagne
    cmp.w #1,Quartier
    bne.s .paie
    addq.w #1,Alarmes
    cmp.w #3,Alarmes
    bne.s .paie
    move.w #1,FaitLieu
    jsr VieCoffre              ; prime immédiate à la troisième interception
.paie
    ; L'interception est payée avant le dernier adversaire.
    jsr PrimeAdresse
    move.w #4,Bruit
    move.w #1,AlertePort
    bra.s .change
.tard
    move.w #2,AlertePort
.change
    clr.w DefiPort
    clr.l Scores
    clr.l Scores+4
.fin
    rts

; Dix caractères entre les deux séries de gemmes. La ligne est
; restaurée sur les quatre pages par la clé du bandeau.
ConsignePort
    move.w DefiPort,d0
    beq.s .bilan
    subq.w #2,d0
    bra.s .texte
.bilan
    move.w AlertePort,d0
    cmp.w #1,d0
    beq NomDuLieu
    addq.w #1,d0
.texte
    mulu #10,d0
    lea .titres(pc),a2
    adda.w d0,a2
    move.l Dos,a0
    lea 1*160+72(a0),a0
    moveq #9,d7
    jmp TexteVoyage
.titres dc.b ' KICK LOW ','KICK BOMB ','PARRY BOW ',' BACKUP!  '
    dc.b ' THUNDER  ',' CREW LATE',' NO BOMBS ',' ROCKFALL ',' GATE SHUT',' THUNDER  '
    dc.b ' NO FUSES ',' HOT STEEL',' ICE STORM',' GATE SHUT',' FIRE OUT ','CLEAR RUN '

; Ligne 13 sous la consigne. Deux tops par pixel. Les derniers
; seize pixels changent de couleur. Le délai de l'IA gère aussi le gel.
DelaiEscorte
    move.w Eclaireur+TempsG,d0
    tst.w ChronoQuai
    beq.s .temps
    move.w ChronoQuai,d0
    lsr.w #2,d0
.temps
    move.w d0,d3
    addq.w #1,d0
    lsr.w #1,d0
    move.l Dos,a0
    lea 13*160+72(a0),a0
    moveq #4,d7
.groupe
    moveq #0,d1
    tst.w d0
    ble.s .trace
    moveq #-1,d1
    moveq #16,d2
    sub.w d0,d2
    ble.s .trace
    lsl.w d2,d1
.trace
    move.w d1,-156(a0)
    move.w d1,-154(a0)
    move.w d1,4(a0)
    move.w d1,6(a0)
    sub.w #16,d0
    addq.l #8,a0
    dbra d7,.groupe
    cmp.w #32,d3
    bhi.s .fin
    clr.w -196(a0)
    clr.w -36(a0)
.fin
    rts
