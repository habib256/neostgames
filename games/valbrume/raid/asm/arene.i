; LieuArene : 1 (champs) à 11 (phare). À partir de 5, l'équipage de
; la côte remplace les gobelins. TirageArene garde les deux fiches du
; match (0 à 5), ou 6 en seconde position quand le chef entre seul.
PersonneArene equ 6
VeteranArene dc.w 0
TirageArene dc.b 0,0
; Manche en cours, victoires de Bram et du camp adverse (de J1 et J2 en duo).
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
    bsr.s PoseArene
    cmp.w #DeuxJoueurs,EnArene
    bne.s .ensemble
    move.w #1,RangDuo
    st GesteDuo
    clr.w ReserveDuo
    bra Cible
.ensemble
    moveq #1,d6
    moveq #44,d5
    bsr.s PoseArene
    bra Cible
    ; Le suivant part du bord le plus éloigné de Bram. Sa fiche
    ; est distincte de celle du vaincu qui finit encore sa chute.
ReleveDuo
    move.w #2,RangDuo
    clr.w ReserveDuo
    lea VeteranArene(pc),a1
    lea TirageArene+1(pc),a2
    moveq #0,d5
    moveq #-1,d6
    cmp.w #160,X
    blo.s PoseArene
    moveq #1,d6
PoseArene
    moveq #0,d0
    move.b (a2)+,d0
    cmp.w #PersonneArene,d0
    beq .fin
    tst.w Port
    beq.s .val
    addq.w #6,d0
.val
    lsl.w #2,d0
    lea FichesArene(pc),a0
    adda.w d0,a0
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
    tst.b VieDoubleDemo
    beq.s .vie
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
    cmp.w #DeuxJoueurs,EnArene
    bne.s .essai
    ; Sabreur et vétéran, ou marin et mousse sur la côte. Même ordre
    ; pendant tout le match, y compris après l'échange des rôles.
    bsr .hasard
    move.w #$0002,(a2)
    btst #0,d0
    beq .match
    move.w #$0200,(a2)
    bra .match
.essai
    bsr.s .hasard
    move.b d0,(a2)
    cmp.b #5,d0
    bne.s .second
    ; Le capitaine combat seul, le roi garde son duel dans la vallée.
    move.b #PersonneArene,1(a2)
    cmp.w #5,LieuArene
    bhs.s .match
    moveq #DefiRois,d0
    rts
.second
    bsr.s .hasard
    cmp.b #5,d0
    beq.s .essai
    move.b d0,1(a2)
    ; Une clé par fiche. Deux clés qui partagent un bit réclament
    ; le même poste, notamment les deux tireurs.
    lea ClesArene(pc),a1
    cmp.w #5,LieuArene
    blo.s .val
    addq.l #5,a1
.val
    moveq #0,d4
    move.b (a2),d4
    move.b (a1,d0.w),d0
    and.b (a1,d4.w),d0
    bne.s .essai
.match
    moveq #Arene,d0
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
    ; Le deuxième joueur est Bram à la manche paire. D1 désigne
    ; désormais le joueur qui marque, quel que soit son personnage.
    cmp.w #DeuxJoueurs,EnArene
    bne.s .compte
    cmp.b #2,(a0)
    bne.s .compte
    eori.w #1,d1
.compte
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
    cmp.w #DeuxJoueurs,EnArene
    beq.s .panneau
    tst.w d1
    bne.s .panneau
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
    cmp.w #5,LieuArene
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
; paire. Feu relance le match, Échap revient sur Arena.
FicheArene
    cmp.w #DeuxJoueurs,EnArene
    bne.s .solo
    bsr VerdictDuo
    bra.s .affiche
.solo
    lea .texte(pc),a2
    lea .mots(pc),a0
    move.b MancheArene+1(pc),d0
    cmp.b #2,d0
    beq.s .mot
    addq.l #8,a0
.mot
    ; Inclure l'espace avant le verdict pour garder les deux écritures
    ; longues à des adresses paires sur 68000.
    move.l (a0)+,4(a2)
    move.l (a0),8(a2)
    add.b #'0',d0
    move.b d0,14(a2)
    move.b MancheArene+2(pc),d0
    add.b #'0',d0
    move.b d0,18(a2)
    bsr SecondesArene
    lea 24+10(a2),a0
    bsr.s .chiffres
    bsr.s CaseArene
    moveq #0,d0
    move.b (a1),d0
    lea 24+22(a2),a0
    bsr.s .chiffres
.affiche
    moveq #2,d4
    move.l Dos,a4
    ; Centrer les trois lignes de 24 signes dans les rangées 64 à 173.
    ; Chaque glyphe occupe sept pixels à partir de la troisième rangée.
    lea 87*160+32(a4),a4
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
.mots dc.b ' VICTORY',' DEFEAT '
.texte
    dc.b '     VICTORY  0 - 0     '
    dc.b '  TIME 000    BEST 000  '
    dc.b ' FIRE REMATCH  ESC MENU '

; Sabreur, lancier, vétéran, archer, artificier, puis leurs équivalents
; de la côte. Les deux premiers gobelins peuvent partager les deux postes.
ClesArene
    dc.b 0,0,1,2,2, 1,2,4,8,8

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
    dc.b '   LEAP   ',' BACKHAND ','  STORM   ',' SHOULDER ',' HOME RUN '
    even
