; Défis de la session. La sauvegarde du voyage et les records restent
; dans le lanceur. Décalages 342, 344..363, 364..403, 404, 406.
; 1 salle libre, 2 chrono, 3 les deux rois, 4 expert de la crique au trône.
; Sauvegarder le rectangle entier pour que les trois lignes restent
; lisibles même sur le pont du navire et devant les portes. TraceLigne
; peut réutiliser Dessous, la restauration est commune aux trois lignes.
Fenetre
    st Suspendu
    move.l Face,a1
    lea 79*160(a1),a1
    lea FondDefis,a2
    move.w #41*40-1,d0
.fond
    move.l (a1),(a2)+
    clr.l (a1)+
    dbra d0,.fond
    move.l Face,a1
    lea 79*160(a1),a1
    moveq #19,d0
.bord
    move.l #$ffffffff,2(a1)
    move.l #$ffffffff,40*160+2(a1)
    addq.l #8,a1
    dbra d0,.bord
    move.l Face,a1
    lea 82*160(a1),a1
    lea Dessous,a2
    bsr TraceLigne
    lea LigneChoix,a0
    bsr TracePause
    move.l Face,a1
    lea 110*160(a1),a1
    lea Dessous,a2
    move.l Legende,a0
    bra TraceLigne
FermeFenetre
    move.l Face,a1
    lea 79*160(a1),a1
    lea FondDefis,a2
    move.w #41*40-1,d0
.rend
    move.l (a2)+,(a1)+
    dbra d0,.rend
    clr.w Suspendu
    bra VideTouches

; Même objectif pendant le voyage que pour la salle choisie dans
; les défis. Etape et Numero peuvent différer, ne jamais changer le choix.
PauseSalle
    lea EtatPause(pc),a0
    lea EnteteDefi,a1
    bsr CopieTexte
    move.w Etape,d0
    addq.w #1,d0
    lea EnteteDefi+8,a1
    moveq #1,d1
    bsr EcritNombre
    move.w RangTemps,d0
    lea EnteteDefi+16,a1
    bsr TempsChoix
    lea ActionsPause(pc),a0
    lea LigneChoix,a1
    bsr CopieTexte
    move.l #ConseilRois,Legende
    cmp.w #3,Defi
    bne.s .objectif
    clr.b EnteteDefi+23
    bra.s .montre
.objectif
    move.l CodePause,CodeSalle
    move.l #ConseilPause,Legende
    lea EnteteDefi+32,a1
    move.w Etape,d0
    bsr ObjectifSalle
.montre
    lea EnteteDefi,a0
    bra Fenetre

EtatPause dc.b " ROOM 00   TIME 0000S00   *GOAL 0000S00",0
ActionsPause dc.b "   PAUSE  P PLAY   R RETRY   ESC MENU",0
ConseilRois dc.b "  BOSS RUSH   PARRY TO REFLECT A SHOT",0
    even
ConseilPause dc.b "  H OR REST 2S FOR A HINT    CODE "
CodeSalle dc.b "    ",0
    even

; D0 = masque des trois récompenses. A1 = trois cases ASCII.
ChiffreInsignes
    moveq #2,d1
.une
    move.b #' ',(a1)
    lsr.w #1,d0
    bcc.s .suite
    move.b #'*',(a1)
.suite
    addq.l #1,a1
    dbra d1,.une
    rts

; Les médailles s'ajoutent entre les essais, le bilan montre cet essai.
Medailles
    movem.l d0-d2/a0,-(sp)
    moveq #1,d0
    tst.w RangChocs
    bne.s .temps
    addq.w #2,d0
.temps
    move.w Etape,d1
    add.w d1,d1
    lea TempsEtoile(pc),a0
    move.w (a0,d1.w),d2
    cmp.w RangTemps,d2
    blo.s .note
    addq.w #4,d0
.note
    move.w d0,Insignes
    cmp.w #3,Defi
    beq.s .fin
    move.l Partage,a0
    move.w Etape,d1
    lea 344(a0),a0
    or.b d0,(a0,d1.w)
.fin
    movem.l (sp)+,d0-d2/a0
    rts

; Pas de 20 ms. Viser 10 % de marge sur les trajets PAL de référence,
; arrondis à la demi-seconde, sans durcir les anciennes étoiles.
; Les barèmes de rang de l'aventure restent indépendants.
TempsEtoile
    dc.w 1050,550,750,700,975,1600,600,900,1600,1500
    dc.w 850,1500,775,1150,825,925,1750,1325,925,3075

; A1 = dix cases du nom du mode.
NomDefi
    move.w ModeChoisi,d0
    mulu #10,d0
    lea Titres(pc),a0
    adda.w d0,a0
    moveq #9,d1
.nom
    move.b (a0)+,(a1)+
    dbra d1,.nom
    rts

TableauDefis
    jsr YmMuet
    clr.w Attente
    bsr RelacheChoix
.affiche
    lea ModeTexte(pc),a0
    lea LigneChoix,a1
    bsr CopieTexte
    lea LigneChoix,a1
    bsr NomDefi
    move.l Partage,a0
    cmp.w #2,ModeChoisi
    bhs.s .special
    move.w Numero,d0
    addq.w #1,d0
    lea LigneChoix+14,a1
    moveq #1,d1
    bsr EcritNombre
    move.w Numero,d1
    lea 344(a0),a0
    move.b (a0,d1.w),d0
    lea LigneChoix+16,a1
    bsr ChiffreInsignes
    move.w Numero,d0
    add.w d0,d0
    move.w 20(a0,d0.w),d0
    bra.s .chrono
.special
    move.l #'    ',LigneChoix+10
    move.w 404(a0),d0
    cmp.w #3,ModeChoisi
    bne.s .chrono
    move.w 406(a0),d0
    beq.s .vide
    lea LigneChoix+32,a1
    moveq #3,d1
    bsr EcritNombre
    move.l #' PTS',LigneChoix+32
    bra.s .haut
.chrono
    tst.w d0
    beq.s .vide
    lea LigneChoix+27,a1
    bsr TempsChoix
    bra.s .haut
.vide
    lea SansRecord(pc),a0
    lea LigneChoix+21,a1
    bsr CopieTexte
.haut
    move.l #AideModes,Legende
    lea VerrouModes(pc),a0
    move.l Partage,a1
    tst.w 342(a1)
    beq.s .montre
    lea Choisir(pc),a0
    cmp.w #2,ModeChoisi
    bhs.s .montre
    lea ChoisirSalle(pc),a0
    lea EnteteDefi,a1
    bsr CopieTexte
    lea EnteteDefi+20,a1
    bsr ObjectifChoix
    lea EnteteDefi,a0
.montre
    bsr Fenetre
    bsr AttendsChoix
    move.w d0,d6
    bsr RelacheChoix
    bsr FermeFenetre
    btst #5,d6
    bne .fin
    btst #7,d6
    bne.s .joue
    btst #2,d6
    beq.s .droite
    subq.w #1,ModeChoisi
    bra.s .mode
.droite
    btst #3,d6
    beq.s .salle
    addq.w #1,ModeChoisi
.mode
    and.w #3,ModeChoisi
    bra .affiche
.salle
    cmp.w #2,ModeChoisi
    bhs .affiche
    moveq #1,d0
    btst #0,d6
    beq.s .descend
    moveq #19,d0
.descend
    add.w d0,Numero
    cmp.w #20,Numero
    blo .affiche
    sub.w #20,Numero
    bra .affiche
.joue
    move.l Partage,a0
    tst.w 342(a0)
    beq.s .fin
    move.w Reprise,AncienneSalle
    move.w RangTotal,AncienTotal
    move.w Maximum,AncienMax
    bra.s LanceDefi
.fin
    rts

; Un nouvel essai réutilise le choix sans sauver le score du défi
; par-dessus le voyage. Effacer aussi la sortie 22 avant la crique.
LanceDefi
    bsr RangNeuf
    clr.w Suite
    clr.w TempsDuel
    clr.w AncienRecord
    move.w ModeChoisi,d0
    addq.w #1,d0
    move.w d0,Defi
    cmp.w #3,d0
    bhi.s .crique
    moveq #9,d1
    cmp.w #3,d0
    beq.s .depart
    move.w Numero,d1
.depart
    move.w d1,Suite
    bne .fin
.crique
    st DepartCrique
.fin
    rts

; A1 = première des sept cases. Reprendre exactement le seuil de
; Medailles sur le panneau de sélection et dans le bilan.
ObjectifChoix
    move.w Numero,d0
ObjectifSalle
    add.w d0,d0
    lea TempsEtoile(pc),a0
    move.w (a0,d0.w),d0
; D0 = pas de 20 ms. EcritNombre rend A1 sur le premier chiffre.
TempsChoix
    and.l #$ffff,d0
    divu #50,d0
    move.l d0,d2
    addq.l #4,a1
    moveq #3,d1
    bsr EcritNombre
    move.l d2,d0
    swap d0
    add.w d0,d0
    move.b #'S',4(a1)
    addq.l #7,a1
    moveq #1,d1
    bra EcritNombre

AttendsChoix
    stop #$2300
    bsr.s LisChoix
    beq.s AttendsChoix
    rts
RelacheChoix
    stop #$2300
    bsr.s LisChoix
    bne.s RelacheChoix
    clr.b Appui
    rts
LisChoix
    moveq #0,d0
    move.b Manche,d0
    and.w #$8f,d0
ToucheMode macro
    tst.b Touches+\1
    beq.s .non\@
    bset #\2,d0
.non\@
    endm
    ToucheMode $48,0
    ToucheMode $50,1
    ToucheMode $4b,2
    ToucheMode $4d,3
    ToucheMode 1,5
    ToucheMode $39,7
    ToucheMode $1d,7
    ToucheMode $1c,7
    tst.w d0
    rts

; Appelé une fois par salle, avant Pointeurs. Conserve A0.
PrepareDefi
    cmp.w #3,Defi
    bne.s .expert
    move.w #7,Butin
    move.w #3,VagueNo
    clr.w Archer
    clr.w Archer+8
    clr.w Crabes+8
    clr.w Crabes+20
    move.w #252*16,BramX
    move.w BramX,SauveX
    move.w #92*16,BramY
    move.w BramY,SauveY
    move.w BramY,Sol
    clr.w Regard
    rts
.expert
    cmp.w #4,Defi
    bne .fin
    ; Deux postes inversés, patrouilles accélérées sans déplacer les
    ; butées ni traverser les paliers d'accueil.
    lea Crabes,a1
    bsr.s .garde
    lea Crabes+12,a1
.garde
    tst.w 8(a1)
    beq.s .fin
    move.w 6(a1),d0
    sub.w (a1),d0
    add.w 4(a1),d0
    move.w d0,(a1)
    move.w 2(a1),d0
    asr.w #2,d0
    add.w d0,2(a1)
    neg.w 2(a1)
.fin
    rts

SortieDefi
    tst.w Defi
    beq .fin
    move.l Partage,a0
    cmp.w #4,Defi
    bne.s .duel
    move.w RangTemps,d0
    add.w d0,TempsDuel
    bcc.s .test
    move.w #-1,TempsDuel
.test
    cmp.w #19,Etape
    beq.s .score
    cmp.w #9,Etape
    bne .fin
    move.w #10,Suite
    rts
.score
    move.w 406(a0),AncienRecord
    move.w RangTotal,d0
    cmp.w AncienRecord,d0
    bls .bilan
    move.w d0,406(a0)
    bra.s .bilan
.duel
    cmp.w #3,Defi
    bne.s .salle
    move.w RangTemps,d0
    add.w d0,TempsDuel
    bcc.s .suivant
    move.w #-1,TempsDuel
.suivant
    cmp.w #19,Etape
    beq.s .final
    move.w TempsDuel,TempsPremier
    move.w #19,Suite
    rts
.final
    lea 404(a0),a1
    move.w TempsDuel,d0
    bra.s .compare
.salle
    move.w RangTemps,d0
    move.w d0,TempsDuel
    cmp.w #2,Defi
    bne.s .bilan
    move.w Etape,d1
    add.w d1,d1
    lea 364(a0),a1
    adda.w d1,a1
.compare
    move.w (a1),AncienRecord
    beq.s .bat
    cmp.w (a1),d0
    bhs.s .bilan
.bat
    move.w d0,(a1)
.bilan
    move.w #22,Suite
.fin
    rts

BilanDefi
    lea EnteteTemps(pc),a0
    lea EnteteDefi,a1
    bsr CopieTexte
    lea EnteteDefi,a1
    bsr NomDefi
    move.w TempsDuel,d0
    lea EnteteDefi+16,a1
    bsr TempsChoix
    cmp.w #3,Defi
    beq .rois
    bhi .expert
    move.w Numero,d0
    addq.w #1,d0
    lea EnteteDefi+13,a1
    moveq #1,d1
    bsr EcritNombre
    lea EtoilesSalle(pc),a0
    lea LigneChoix,a1
    bsr CopieTexte
    lea LigneChoix+30,a1
    bsr ObjectifChoix
    move.w Insignes,d0
    btst #0,d0
    beq.s .propre
    move.b #'*',LigneChoix
.propre
    btst #1,d0
    beq.s .vite
    move.b #'*',LigneChoix+7
.vite
    btst #2,d0
    beq.s .mode
    move.b #'*',LigneChoix+16
.mode
    cmp.w #2,Defi
    beq.s .chrono
    lea PointsDefi(pc),a0
    lea EnteteDefi+26,a1
    bsr CopieTexte
    move.w RangTotal,d0
    lea EnteteDefi+30,a1
    bra .points
.rois
    lea TempsRois(pc),a0
    lea LigneChoix,a1
    bsr CopieTexte
    move.w TempsPremier,d0
    lea LigneChoix+12,a1
    bsr TempsChoix
    move.w RangTemps,d0
    lea LigneChoix+28,a1
    bsr TempsChoix
.chrono
    move.w TempsDuel,d0
    tst.w AncienRecord
    beq.s .record
    sub.w AncienRecord,d0
    blo.s .record
    beq.s .egal
    lea Retard(pc),a0
    lea EnteteDefi+26,a1
    bsr CopieTexte
    lea EnteteDefi+31,a1
    bsr TempsChoix
    bra.s .montre
.expert
    lea TempsExpert(pc),a0
    lea LigneChoix,a1
    bsr CopieTexte
    move.w TempsDuel,d0
    lea LigneChoix+30,a1
    bsr TempsChoix
    lea PointsExpert(pc),a0
    lea EnteteDefi+16,a1
    bsr CopieTexte
    move.w RangTotal,d0
    lea EnteteDefi+20,a1
    moveq #3,d1
    bsr EcritNombre
    move.w AncienRecord,d0
    sub.w RangTotal,d0
    bhi.s .manque
    beq.s .egal
.record
    lea NouveauRecord(pc),a0
    bra.s .annonce
.egal
    lea Egalite(pc),a0
.annonce
    lea EnteteDefi+26,a1
    bsr CopieTexte
    bra.s .montre
.manque
    lea EnteteDefi+36,a1
.points
    moveq #3,d1
    bsr EcritNombre
.montre
    move.l #FinModes,Legende
    lea EnteteDefi,a0
    bsr Fenetre
    ; Relâcher le manche de la sortie avant d'accepter un choix.
    bsr RelacheChoix
.encore
    bsr AttendsChoix
    and.w #$a2,d0
    beq.s .encore
    move.w d0,d6
    bsr RelacheChoix
    bsr FermeFenetre
    btst #5,d6
    bne.s .titre
    btst #1,d6
    beq.s .rejoue
    bsr QuitteDefi
    bsr TableauDefis
    tst.w Defi
    bne.s .joue
.titre
    jsr Accueil
    jmp Boucle
.rejoue
    bsr LanceDefi
.joue
    jmp Boucle

QuitteDefi
    tst.w Defi
    beq.s .fin
    clr.w Defi
    move.w AncienTotal,RangTotal
    move.w AncienneSalle,Reprise
    move.w AncienMax,Maximum
    clr.w RangMontre
.fin
    rts

Titres dc.b "PRACTICE  ","TIME TRIAL","BOSS RUSH ","EXPERT    "
ModeTexte dc.b "            00       BEST  0000S00    ",0
AideModes dc.b " LEFT RIGHT MODE   UP DOWN ROOM   ESC",0
VerrouModes dc.b "    FINISH THE CLIMB TO UNLOCK MODES",0
Choisir dc.b "          CHALLENGES   FIRE TO PLAY",0
ChoisirSalle dc.b " CHALLENGES   *TIME 0000S00    FIRE PLAY",0
SansRecord dc.b "NO RECORD",0
EnteteTemps dc.b "                0000S00   ",0
EtoilesSalle dc.b " LOOT   NO HIT   TIME    GOAL 0000S00",0
PointsDefi dc.b "0000 PTS",0
TempsRois dc.b "  KINGSGATE 0000S00  THRONE 0000S00",0
TempsExpert dc.b "  ALL 20 ROOMS     TOTAL TIME 0000S00",0
PointsExpert dc.b "0000 PTS  SHORT 0000 PTS",0
Retard dc.b "LATE 0000S00",0
NouveauRecord dc.b "NEW BEST",0
Egalite dc.b "BEST TIED",0
FinModes dc.b " FIRE RETRY    DOWN MODES    ESC TITLE",0
    even
    section bss
Legende ds.l 1
LigneChoix ds.b 42
EnteteDefi ds.b 42
FondDefis ds.b 41*160
Numero ds.w 1
ModeChoisi ds.w 1
Defi ds.w 1
Insignes ds.w 1
AncienneSalle ds.w 1
AncienTotal ds.w 1
AncienMax ds.w 1
TempsDuel ds.w 1
TempsPremier ds.w 1
AncienRecord ds.w 1
    section text
