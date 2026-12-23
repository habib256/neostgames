;  Arène du menu, à la place de l'ancienne école.
; LieuArene : numéro du lieu, de 1 (champs) à 11 (phare). À partir de 5,
;   la côte et son équipage remplacent la vallée et ses gobelins.
; FoesArene : les deux choix, un octet chacun. 0 à 5 désignent une fiche,
;   6 le hasard pour le premier, personne pour le second, 7 le hasard
;   pour le second. TirageArene reçoit la paire réellement jouée.
; VieArene : 0 normale, 1 doublée, 2 un seul point.
PersonneArene equ 6
HasardArene equ 7
VeteranArene dc.w 0
TirageArene dc.b 0,0
; Manche en cours, manches de Bram, manches des adversaires.
MancheArene dc.b 1,0,0
    even
DebutArene dc.w 0
TempsArene dc.w 0
GraineArene dc.w 0
; Meilleur temps en secondes par côté et par paire, zéro si aucun.
; Le relais du lanceur ne le transporte pas.
MeilleursArene dcb.b 2*6*8,0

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
    ; Une revanche tirée au hasard ne passe pas par le menu : le chef
    ; du match précédent ne doit pas laisser son rang au suivant.
    clr.w Capitaine
    clr.w Salut
    clr.l CoupArene-VeteranArene(a1)
    move.w HorlogeJeu,DebutArene-VeteranArene(a1)
    lea TirageArene(pc),a2
    moveq #-1,d6
    moveq #0,d5
    bsr.s .pose
    moveq #1,d6
    moveq #44,d5
    bsr.s .pose
    bra Cible
.pose
    moveq #0,d0
    move.b (a2)+,d0
    cmp.w #PersonneArene,d0
    beq .fin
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
    move.b (a0)+,d1
    move.b VieArene(pc),d0
    beq.s .vie
    subq.b #1,d0
    beq.s .double
    moveq #1,d1
    bra.s .vie
.double
    add.b d1,d1
.vie
    move.w d1,VieG(a5)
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
    bra PlaceEntree
.fin
    rts

; Début d'un match depuis le menu ou le verdict. Tire la paire, remet
; les manches à zéro. Sortie D0 = épreuve : l'arène, ou le duel du roi
; quand il sort dans la vallée. Détruit D1/D4/A0-A2.
OuvreMatch
    lea MancheArene(pc),a0
    move.b #1,(a0)+
    clr.b (a0)+
    clr.b (a0)
    lea TempsArene(pc),a0
    clr.w (a0)
    lea TirageArene(pc),a2
.essai
    move.w FoesArene(pc),(a2)
    cmp.b #PersonneArene,(a2)
    bne.s .second
    bsr.s .hasard
    move.b d0,(a2)
.second
    cmp.b #HasardArene,1(a2)
    bne.s .juge
    bsr.s .hasard
    move.b d0,1(a2)
.juge
    ; Un chef tiré en premier se bat seul. En second, on retire.
    cmp.b #5,(a2)
    bne.s .paire
    move.b #PersonneArene,1(a2)
.paire
    bsr PaireArene
    bne.s .essai
    moveq #Arene,d0
    cmp.b #5,LieuArene
    bhs.s .fin
    cmp.b #5,(a2)
    bne.s .fin
    moveq #DefiRois,d0
.fin
    rts
; D0 = 0 à 5, d'après l'horloge et les tirages précédents.
.hasard
    lea GraineArene(pc),a0
    move.w (a0),d0
    mulu #25173,d0
    ; Un incrément impair donne la période entière de 65536 : la
    ; boucle de tirage finit toujours par sortir une paire permise.
    move.w SignalVbl,d1
    or.w #1,d1
    add.w d1,d0
    move.w d0,(a0)
    lsr.w #4,d0
    and.l #$fff,d0
    divu #6,d0
    swap d0
    rts

; Fin d'une manche. Deux manches gagnées ferment le match, sinon la
; suivante repart avec la vie de Bram entière.
MancheGagnee
    moveq #0,d1
    bra.s FinManche
MancheePerdue
    moveq #1,d1
FinManche
    ; La démo enchaîne ses séquences sans manche ni verdict.
    tst.w Exhibition
    beq.s .arene
    jmp SuiteDemo
.arene
    lea MancheArene(pc),a0
    move.w HorlogeJeu,d0
    sub.w DebutArene(pc),d0
    add.w d0,TempsArene-MancheArene(a0)
    addq.b #1,1(a0,d1.w)
    cmp.b #2,1(a0,d1.w)
    beq.s .verdict
    addq.b #1,(a0)
    ; Ni marteau ni foudre gardés d'une manche à l'autre.
    clr.w Mana
    clr.w FoudrePrete
    bra NouvellePartie
.verdict
    tst.w d1
    bne.s .panneau
    ; Un match contre des adversaires à un point ne marque pas de temps.
    cmp.b #2,VieArene
    beq.s .panneau
    ; Garder le meilleur temps de la paire, plafonné à 255 secondes.
    bsr.s SecondesArene
    bsr.s CaseArene
    tst.b (a1)
    beq.s .note
    cmp.b (a1),d0
    bhs.s .panneau
.note
    move.b d0,(a1)
.panneau
    clr.w Envol
    move.l #Palette,TeinteSort
    move.w #11,Bruit
    move.w #2,Bilan
    move.w #3,Panneau
    move.w #50,DelaiFin
    bra AttendRelache
; D0 = durée du match en secondes, 255 au plus. Détruit D4.
SecondesArene
    moveq #0,d0
    move.w TempsArene(pc),d0
    moveq #50,d4
    cmp.w #30*60,SeuilDemo
    bne.s .pal
    moveq #60,d4
.pal
    divu d4,d0
    cmp.w #255,d0
    bls.s .fin
    move.w #255,d0
.fin
    rts
; A1 = case du meilleur temps de la paire tirée. Détruit D4.
CaseArene
    lea MeilleursArene(pc),a1
    cmp.b #5,LieuArene
    blo.s .val
    lea 48(a1),a1
.val
    moveq #0,d4
    move.b TirageArene(pc),d4
    lsl.w #3,d4
    add.b TirageArene+1(pc),d4
    adda.w d4,a1
    rts

; Verdict : le mot, les manches, le temps et le meilleur temps de la
; paire. Feu relance le match, Échap rend la page des choix.
FicheArene
    lea .texte(pc),a2
    lea .mots(pc),a0
    move.b MancheArene+1(pc),d0
    cmp.b #2,d0
    beq.s .mot
    addq.l #8,a0
.mot
    move.l (a0)+,8(a2)
    move.l (a0),12(a2)
    add.b #'0',d0
    move.b d0,17(a2)
    move.b MancheArene+2(pc),d0
    add.b #'0',d0
    move.b d0,21(a2)
    bsr.s SecondesArene
    lea 24+10(a2),a0
    bsr.s .chiffres
    bsr.s CaseArene
    moveq #0,d0
    move.b (a1),d0
    lea 24+21(a2),a0
    bsr.s .chiffres
    moveq #2,d4
    move.l Dos,a4
    lea 100*160+32(a4),a4
.ligne
    move.l a4,a0
    moveq #23,d7
    bsr TexteVoyage
    lea 26*160(a4),a4
    dbra d4,.ligne
    rts
; Trois chiffres finissant en A0, zéros de tête compris.
.chiffres
    and.l #$ffff,d0
    moveq #2,d1
.dec
    divu #10,d0
    swap d0
    add.b #'0',d0
    move.b d0,-(a0)
    clr.w d0
    swap d0
    dbra d1,.dec
    rts
.mots dc.b 'VICTORY ','DEFEAT  '
.texte
    dc.b '        VICTORY  0 - 0  '
    dc.b '  TIME 000   BEST 000   '
    dc.b ' FIRE REMATCH  ESC FOES '

; Deux adversaires dont les clés se recouvrent se disputent un poste.
; Le sixième de chaque lieu est un chef, qui se bat toujours seul.
ClesArene
    dc.b 0,0,1,2,2,0, 1,2,4,8,8,0

; A2 = paire à juger. Z si elle peut entrer ensemble. Le hasard convient
; toujours : le tirage le résout. Détruit D0/D4/A1.
PaireArene
    lea ClesArene(pc),a1
    cmp.b #5,LieuArene
    blo.s .val
    addq.l #6,a1
.val
    moveq #0,d0
    moveq #0,d4
    move.b (a2),d4
    move.b 1(a2),d0
    cmp.w #PersonneArene,d0
    bhs.s .oui
    cmp.w #5,d0
    beq.s .non
    cmp.w #PersonneArene,d4
    beq.s .oui
    cmp.w #5,d4
    beq.s .non
    move.b (a1,d0.w),d0
    and.b (a1,d4.w),d0
    rts
.non
    moveq #1,d0
    rts
.oui
    cmp.w d0,d0
    rts

; D1 = ligne 0 à 3, D2 = pas signé : lieu, adversaires, puis leur vie.
; L'appelant repeint le menu. Détruit D0-D1/D3-D4/A0-A2.
ChoixArene
    lea FoesArene(pc),a2
    move.l a2,a0
    tst.w d1
    bne.s .adversaire
    lea LieuArene(pc),a0
    moveq #10,d3
    subq.b #1,(a0)
    bsr.s .tourne
    addq.b #1,(a0)
    bra.s .accorde
.adversaire
    cmp.w #3,d1
    bne.s .choix
    lea VieArene(pc),a0
    moveq #2,d3
.tourne
    add.b d2,(a0)
    bpl.s .haut
    move.b d3,(a0)
.haut
    cmp.b (a0),d3
    bhs.s .fin
    clr.b (a0)
.fin
    rts
.choix
    subq.w #1,d1
    adda.w d1,a0
    moveq #PersonneArene,d3
    add.w d1,d3
.autre
    bsr.s .tourne
    tst.w d1
    beq.s .accorde
    bsr PaireArene
    bne.s .autre
    rts
    ; Le premier choix ou le lieu a changé : avancer le second
    ; jusqu'à une paire possible. Personne convient toujours.
.accorde
    bsr PaireArene
    beq.s .fin
    addq.b #1,1(a2)
    bra.s .accorde

; D4 = ligne 0 à 3. Sortie A2 = libellé de 14 lettres. Détruit D0-D1/A0.
ValeurArene
    lea ValeursMenu(pc),a2
    moveq #0,d0
    move.b LieuArene(pc),d0
    tst.w d4
    bne.s .suite
    bsr IndexNiveau
    bra.s .texte
.suite
    cmp.w #3,d4
    bne.s .nom
    ; Vie 0 normale, 1 doublée, 2 réduite : NORMAL, HARD puis EASY
    ; dans l'ordre des libellés de difficulté.
    moveq #7,d0
    add.b VieArene(pc),d0
    cmp.w #9,d0
    bne.s .texte
    moveq #6,d0
    bra.s .texte
.nom
    lea NomsArene(pc),a2
    lea FoesArene-1(pc),a0
    moveq #0,d1
    move.b (a0,d4.w),d1
    ; Six noms par côté, puis personne et le hasard. Le premier
    ; choix ne connaît que le hasard.
    cmp.w #5,d0
    shs d0
    and.w #6,d0
    add.w d1,d0
    cmp.w #PersonneArene,d1
    blo.s .texte
    moveq #12,d0
    cmp.w #2,d4
    bne.s .hasard
    cmp.w #PersonneArene,d1
    beq.s .texte
.hasard
    moveq #13,d0
.texte
    mulu #14,d0
    adda.w d0,a2
    rts
NomsArene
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
    dc.b 'NOBODY        '
    dc.b 'RANDOM        '
    even
; Le bandeau annonce la manche à la place du nom du lieu.
NomManche
    ; En démo, le cartel nomme la technique montrée.
    tst.w Exhibition
    beq.s .manche
    jsr FicheDemo
    moveq #0,d0
    move.b 4(a0),d0
    addq.w #1,d0
    bsr NomDeRang
    bra.s EcritCentre
.manche
    lea TexteManche(pc),a2
    move.b MancheArene(pc),d0
    add.b #'0',d0
    move.b d0,7(a2)
    bsr NomDuCoup
EcritCentre
    move.l Dos,a0
    lea 17*160+72(a0),a0
    moveq #9,d7
    bra TexteVoyage
TexteManche dc.b ' ROUND 1  '
    even
; Le capitaine garde son cartouche. Un coup réussi le remplace un
; instant, jamais la consigne qui dit comment ouvrir sa seconde garde.
NomChef
    lea .chef(pc),a2
    cmp.w #1,Capitaine
    beq.s .nom
    lea 10(a2),a2
    cmp.w #RondacheG,Bande+ModeG
    bne.s .nom
    lea 10(a2),a2
    cmp.w #SabreBas,Bande+PoseG
    beq.s EcritCentre
    lea 10(a2),a2
    bra.s EcritCentre
.nom
    bsr NomDuCoup
    bra.s EcritCentre
.chef dc.b 'CAPTAIN 1 ','CAPTAIN 2 ','UP FIRE   ','DOWN FIRE '

; Nom du dernier coup réussi en arène. CoupArene : 0, ou rang du nom
; dans NomsCoups à partir de 1. DelaiCoup compte les tops restants.
; Palmares ajoute CoupArene à la clé du ruban de chaque page.
CoupArene dc.w 0
DelaiCoup dc.w 0
DureeCoup equ 60
; A2 = texte par défaut, remplacé par le nom du coup. Détruit D0.
NomDuCoup
    move.w CoupArene(pc),d0
    beq.s FinNom
NomDeRang
    mulu #10,d0
    lea NomsCoups-10(pc),a2
    adda.w d0,a2
FinNom
    rts
; D0 = rang du nom. Sans effet hors de l'arène. En démo, NomManche garde
; son cartel. Tous les registres sont conservés.
NommeCoup
    cmp.w #Arene,Epreuve
    bne.s .fin
    move.w d0,CoupArene
    move.w #DureeCoup,DelaiCoup
.fin
    rts
; Le marteau touche A5, avant que le choc ne change son mode.
; Tous les registres sont conservés.
CoupPorte
    move.w d0,-(sp)
    moveq #2,d0
    cmp.w #4,Etat
    beq.s .nomme
    move.w Etat,d0
    sub.w #18,d0
    cmp.w #13,d0
    bhi.s .fin
    move.b .noms(pc,d0.w),d0
    beq.s .fin
    cmp.w #5,d0
    bne.s .vol
    ; Le pied sous une garde levée la brise.
    cmp.w #RondacheG,ModeG(a5)
    bne.s .nomme
    moveq #8,d0
.vol
    cmp.w #3,d0
    bne.s .nomme
    tst.w RiposteArc
    beq.s .nomme
    moveq #11,d0
.nomme
    bsr.s NommeCoup
.fin
    move.w (sp)+,d0
    rts
; États 18 à 31 du marteau.
.noms dc.b 5,4,7,0,0,14,0,0,0,1,1,1,3,12
; Une fois par top : effacer le nom à la fin de son délai. Détruit A0.
AgeCoup
    lea DelaiCoup(pc),a0
    tst.w (a0)
    beq.s .fin
    subq.w #1,(a0)
    bne.s .fin
    clr.w -(a0)
.fin
    rts
; Appelé par Palmares quand cette page doit changer de ruban ou de nom.
; Détruit D1/D6-D7/A0-A3.
MontreCoup
    cmp.w #Arene,Epreuve
    bne.s .fin
    move.l d0,-(sp)
    pea .rendu(pc)
    tst.w Capitaine
    bne NomChef
    bra NomManche
.rendu
    move.l (sp)+,d0
.fin
    rts
; Les treize premiers noms servent aussi aux fiches de la démo.
; Résidents : l'arène de la côte les montre après l'arrivée des quais.
NomsCoups
    dc.b '  THRUST  ','  COMBO   ','JUMP SMASH',' UPPERCUT ',' LOW KICK '
    dc.b '  SHIELD  ','  CHARGE  ','KICK GUARD',' COUNTER  ','KICK BOMB '
    dc.b '   LEAP   ',' BACKHAND ','  STORM   ',' SHOULDER '
    even
