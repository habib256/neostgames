; Règles : seules les prises de risque montent le multiplicateur.
C_METRES equ 0
C_SALTOS equ 1
C_RUNES equ 2
C_MONTURES equ 3
C_FRACAS equ 4
C_FRANCS equ 5
C_CORDES equ 6
C_DOUBLES equ 7
C_COMBO equ 8
C_PROPRE equ 9
C_AVANT equ 10
C_SAISIES equ 11
C_PLANES equ 12
C_COFFRES equ 13
C_FROLES equ 14
C_ENVOLS equ 15
C_BUTS equ 16
C_SERIES equ 17
C_SOMMETS equ 18
C_SAUTS equ 19
C_LIENS equ 20
C_TRIPLE equ 21
C_AILE equ 22
NbCompteurs equ 23
TENUE equ 12                 ; 240 ms pour valider une pose

; D0 = points, D1 = compteur, D2 = runes, A0 = bandeau. Pour les figures
; et saltos, D3 = geste (1..6, arrière 7, avant 8). Conserve tout.
Exploit
    movem.l d0-d4/a0-a1,-(sp)
    add.w d2,Runes
    move.w d1,d4
    add.w d4,d4
    lea Compteurs,a1
    addq.w #1,(a1,d4.w)
    moveq #9,d4
    cmp.w #C_FROLES,d1
    beq .risque
    cmp.w #C_LIENS,d1
    beq .risque
    moveq #6,d4
    cmp.w #C_SOMMETS,d1
    beq .risque
    cmp.w #C_SALTOS,d1
    beq.s .style
    cmp.w #C_SAISIES,d1
    beq.s .style
    cmp.w #C_PLANES,d1
    beq.s .style
    cmp.w #C_COFFRES,d1
    bne .paie
    bsr Entretient
    bra .paie
.style
    move.w #1,Acrobatie
    ; Le plafond s'applique à ce gain seul, sans rabaisser une série.
    ; Pas de promotion pour le PERFECT automatique du même salto assisté.
    moveq #3,d4
    cmp.w #C_SALTOS,d1
    bne.s .pose
    cmp.w #2,Tours
    bge.s .expert
    tst.w Assiste
    bne.s .variete
.expert
    moveq #9,d4
    bra.s .geste
.pose
    tst.w Parfait
    bne.s .propre
.variete
    tst.w DernierGeste
    beq.s .geste
    cmp.w DernierGeste,d3
    beq.s .bis
.propre
    moveq #6,d4
.geste
    cmp.w DernierGeste,d3
    beq.s .bis
    move.w d3,DernierGeste
    clr.w Reprises
    bra.s .risque
.bis
    ; Même geste : moitié, puis quart des points, jusqu'au changement.
    cmp.w #2,Reprises
    bge.s .reduit
    addq.w #1,Reprises
.reduit
    move.w Reprises,d2
    lsr.w d2,d0
.risque
    bsr MonteCombo
.paie
    cmp.w #2,Combo
    blt.s .simple
    mulu Combo,d0
    ; Une longue figure multipliée peut dépasser 16 bits.
    move.l d0,d4
    swap d4
    tst.w d4
    beq.s .simple
    mulu Mult,d4
    swap d4
    add.l d4,Score
.simple
    bsr Gagne
    bsr Message
    movem.l (sp)+,d0-d4/a0-a1
    rts
; D4 = plafond du geste. Détruit D1.
MonteCombo
    move.w Combo,d1
    cmp.w d4,d1
    bge.s .plein
    addq.w #1,Combo
.plein
    bsr.s Entretient
    move.w Combo,d1
    cmp.w Compteurs+2*C_COMBO,d1
    ble.s .fin
    move.w d1,Compteurs+2*C_COMBO
.fin
    rts
Entretient
    tst.w Combo
    beq.s .fin
    move.w #150,Fenetre
.fin
    rts
; D0.W = points avant le multiplicateur de niveau. Détruit D0.
Gagne
    mulu Mult,d0
    add.l d0,Score
    rts
; Un seul bandeau : le dernier remplace l'autre. Une adresse nulle se tait.
; Conserve tout.
Message
    cmpa.l #0,a0
    beq.s .muet
    move.l a0,Annonce
    move.w #44,DureeMessage
.muet
    rts
; Un pas du bandeau et de la chaîne.
Chaine
    tst.w DureeGain
    beq.s .chaine
    subq.w #1,DureeGain
.chaine
    ; Une pose validée engage la série jusqu'au verdict à la réception.
    tst.w NbPrises
    bne.s .message
    tst.w Fenetre
    beq.s .message
    subq.w #1,Fenetre
    bne.s .message
    clr.w Combo
    clr.w DernierGeste
.message
    tst.w DureeMessage
    beq.s .fin
    subq.w #1,DureeMessage
.fin
    rts

; Premier appui après un vol : juger la réception, puis payer les figures.
; Super vitesse : D0.W pas de plus, trois cents au total. Conserve tout.
SUPER_MAX equ 300
CHARGES equ 3                 ; saltos à réussir pour une super vitesse
; D0.W tours réussis : autant de charges, trois au plus. La troisième annonce
; que Espace est prêt ; hors partie, le pilote la lance aussitôt. Conserve tout.
Charge
    movem.l d0-d1/a0,-(sp)
    move.w Souffles,d1
    cmp.w #CHARGES,d1
    bge.s .fin
    add.w d0,d1
    cmp.w #CHARGES,d1
    blt.s .range
    moveq #CHARGES,d1
.range
    move.w d1,Souffles
    cmp.w #CHARGES,d1
    blt.s .fin
    lea BanSouffle,a0
    bsr Message
    cmp.w #1,Etat
    beq.s .fin
    clr.w Souffles
    move.w #SUPER_MAX,d0
    bsr Propulse
.fin
    movem.l (sp)+,d0-d1/a0
    rts
; Front d'Espace ou seconde impulsion vers le bas, sur neige.
Declenche
    cmp.w #1,Etat
    bne.s .fin
    tst.w Chute
    bne.s .fin
    tst.w Super
    bne.s .fin
    cmp.w #CHARGES,Souffles
    blt.s .fin
    clr.w Souffles
    move.l d0,-(sp)
    move.w #SUPER_MAX,d0
    bsr Propulse
    move.l (sp)+,d0
.fin
    rts
Propulse
    movem.l d0-d3/a0-a1,-(sp)
    tst.w Joue
    beq.s .fin
    move.w Super,d1
    add.w d0,d1
    cmp.w #SUPER_MAX,d1
    ble.s .borne
    move.w #SUPER_MAX,d1
.borne
    move.w d1,Super
    lea BanSuper,a0
    bsr Message
    moveq #S_TURBO,d0
    bsr Son
.fin
    movem.l (sp)+,d0-d3/a0-a1
    rts

ANGLE_CHUTE equ 26            ; en 1/256 de tour
Reception2
    move.l Score,-(sp)        ; isoler les points de la réception
    clr.w Acrobatie
    clr.w Parfait
    moveq #S_NEIGE,d0
    bsr Son
    cmp.w #20,Vol
    blt.s .douce
    move.w #11,Tasse
.douce
    clr.w Double
    tst.w Balade
    bne .rien
    tst.w Chute
    bne .rien
    ; Lire le manche de cette image. Figure peut encore décrire la
    ; pose précédente au tout premier pas qui touche la piste.
    btst #0,Dir+1
    beq.s .debout
    cmp.w #4,Figure
    blo.s .debout
    cmp.w #12,Vol
    blt.s .debout
    bsr Tombe
    bra .rien
.debout
    cmp.w #12,Vol
    blt .figures
    ; Écart entre la planche et la pente, en 1/256 de tour.
    tst.w SurCorde
    bne .envol
    move.l PivotX,d0
    bsr Sol
    move.w d2,d0
    bsr AnglePente
    move.w d0,d2
    move.b Cap,d0
    sub.b d2,d0               ; écart le plus court, même à l'envers
    ext.w d0
    bpl.s .ecart
    neg.w d0
.ecart
    ; À plus de 36 degrés de la pente, la planche accroche : chute.
    ; Au premier niveau, 58 degrés sont permis, 36 dès les cordes.
    moveq #ANGLE_CHUTE,d1
    cmp.w #1,Etat
    bne.s .limite
    ; Un cran par piste, sans saut de difficulté au changement de famille.
    moveq #41,d1
    sub.w Etage,d1
    cmp.w #ANGLE_CHUTE,d1
    bge.s .limite
    moveq #ANGLE_CHUTE,d1
.limite
    cmp.w d1,d0
    blt.s .tient
    tst.w Tourne              ; seul le joueur peut se mettre de travers
    beq.s .tient
    bsr Tombe
    bra .rien
.tient
    cmp.w #24,Vol
    blt .figures
    cmp.w #9,d0
    bgt.s .rude
    add.w #45,Elan
    move.w #1,Parfait
    moveq #50,d0
    moveq #C_FRANCS,d1
    moveq #1,d2
    lea BanFranc,a0
    bsr Exploit
    bra.s .envol
.rude
    cmp.w #14,d0
    blt.s .envol
    ; Réception de travers : un quart de la vitesse part dans la neige.
    lea Points,a0
    moveq #2,d3
.freine
    move.l (a0),d0
    sub.l 8(a0),d0
    asr.l #2,d0
    add.l d0,8(a0)
    lea 16(a0),a0
    dbra d3,.freine
    bsr Gerbe
    tst.w Tourne
    beq.s .envol
    tst.w Repit
    bne.s .envol
    cmp.w #2,Famille
    blt.s .envol
    ; Dès la famille des rochers, elle coûte aussi un demi-cœur.
    move.w #50,Repit
    moveq #S_CHUTE,d0
    bsr Son
    move.w #1,Cause
    lea BanRude,a0
    bsr Message
    moveq #1,d0
    bsr Blesse
    tst.w Deferle
    bne .rien
.envol
    cmp.w #75,Vol
    blt.s .figures
    move.w #100,d0
    moveq #C_ENVOLS,d1
    moveq #3,d2
    lea BanEnvol,a0
    bsr Exploit
.figures
    bsr PaieFigures
.tours
    ; Tours entiers, à 80/256 près. Négatif : salto avant.
    move.w Tour,d3
    move.w d3,d0
    bpl.s .arriere
    neg.w d0
.arriere
    add.w #80,d0
    lsr.w #8,d0
    beq .prime
    add.w d0,Saltos
    move.w d0,Tours
    move.w d0,d1
    subq.w #1,d1
    add.w d1,Compteurs+2*C_SALTOS
    move.w d0,d1
    mulu #60,d1
    add.w d1,Elan
    move.w d0,d2
    mulu #3,d2
    cmp.w #1,d0
    beq.s .simple
    addq.w #1,Compteurs+2*C_DOUBLES
    lea BanDouble,a0
    cmp.w #2,d0
    beq.s .paie
    lea BanTriple,a0
    bra.s .paie
.simple
    lea BanSalto,a0
.paie
    ; 100 points, 400 pour deux tours, 900 pour trois.
    mulu d0,d0
    mulu #100,d0
    tst.w d3
    bmi.s .avant
    moveq #7,d3
    bra.s .compte
.avant
    moveq #8,d3
    addq.w #1,Compteurs+2*C_AVANT
    add.w #50,d0
    cmpa.l #BanSalto,a0
    bne.s .compte
    lea BanAvant,a0
.compte
    moveq #C_SALTOS,d1
    bsr Exploit
    moveq #S_FIGURE,d0
    bsr Son
    move.w Tours,d0
    bsr Charge
.prime
    cmp.w #3,Familles
    bne.s .parfait
    move.w #150,d0
    moveq #C_LIENS,d1
    moveq #0,d2
    suba.l a0,a0
    bsr Exploit
    moveq #S_FIGURE,d0
    bsr Son
.parfait
    tst.w Parfait
    beq.s .rien
    tst.w Acrobatie
    bne.s .bonus
    tst.w SautVoulu
    beq.s .sauve
    moveq #6,d4
    bsr MonteCombo
    bra.s .sauve
.bonus
    moveq #100,d0
    mulu Combo,d0
    bsr Gagne
.sauve
    bsr Relance
    ; Seule une réception voulue sauve Bram à la dernière seconde.
    move.w SautVoulu,d0
    or.w Acrobatie,d0
    beq.s .rien
    tst.w Deferle
    bne.s .rien
    move.l PivotX,d0
    sub.l Avalanche,d0
    cmp.l #150*256,d0
    bgt.s .rien
    sub.l #300*256,Avalanche
    move.w #100,Abri
    addq.w #1,Sauvetages
    lea BanSauve,a0
    bsr Message
.rien
    move.l Score,d0
    sub.l (sp)+,d0
    tst.w Acrobatie
    beq.s .sansGain
    cmp.w #1,Etat
    bne.s .sansGain
    bsr NoteGain
.sansGain
    cmp.w #240,Elan
    bls.s .elan
    move.w #240,Elan
.elan
    clr.w Tourne
    clr.w Vol
    bra OublieFigures
; Réception parfaite : amortir en se baissant dans les douze derniers
; pas du vol. Les trois points reçoivent ensemble la même impulsion pour
; préserver l'assiette. Détruit D0-D1 et A0.
Relance
    cmp.w #1,Etat
    bne.s .fin
    tst.w Monture
    bne.s .fin
    tst.w AppuiBas
    beq.s .fin
    btst #1,Dir+1
    beq.s .fin
    move.w Vol,d0
    sub.w AppuiBas,d0
    cmp.w #12,d0
    bhi.s .fin
    move.w #24,Lance
    add.w #60,Elan
    addq.w #1,Relances
    lea Points+8,a0
    moveq #2,d1
.pousse
    sub.l #256,(a0)
    lea 16(a0),a0
    dbra d1,.pousse
    moveq #75,d0
    bsr Gagne
    cmp.l #BanSouffle,Annonce
    beq.s .fin
    lea BanRelance,a0
    bsr Message
.fin
    rts
; Points par pas tenu, pièces, nom. Les trois du haut sont plus risquées.
Figures
    dc.w 4,3
    dc.l BanSaisie
    dc.w 5,3
    dc.l BanTrone
    dc.w 6,4
    dc.l BanMoulinet
    dc.w 8,5
    dc.l BanPlane
    dc.w 9,6
    dc.l BanPoirier
    dc.w 7,5
    dc.l BanEcart

BansChute dc.l BanChute,BanChute,BanObstacle,BanPlante
; Instantané à la première image du niveau. Le terrain déjà généré,
; le tirage aléatoire et les points sont rendus ensemble. Aucun accès disque.
MemoriseNiveau
    move.w Graine,GraineEtape
    move.w Temps,TempsEtape
    lea Variables,a0
    lea Refuge,a1
    bra.s CopieEtape
ReprendNiveau
    lea Refuge,a0
    lea Variables,a1
    bsr.s CopieEtape
    move.w GraineEtape,Graine
    move.w TempsEtape,Temps
    move.w #VIE_MAX,Vie
    move.w #100,Repit
    move.w #100,Abri
    move.w #2,RestaureBarre
    move.w Pays,Zone
    bsr OuvreVue
    move.l #-1,Sale
    lea Bordures,a0
    moveq #39,d0
.bord
    move.w #BAS,(a0)+
    dbra d0,.bord
    moveq #S_BUT,d0
    bra Son
CopieEtape
    move.w #(FinVariables-Variables)/2-1,d0
.copie
    move.w (a0)+,(a1)+
    dbra d0,.copie
    rts

BansNiveau dc.l BanNiv1,BanNiv2,BanNiv3,BanNiv4,BanNiv5,BanNiv6,BanNiv7,BanNiv8
; Une fois par image : objectif de runes, distance payée et niveau.
Regles
    bsr MesureDistance
    tst.w Joue
    beq .fin
    ; Pas de score, de défis ni de point de reprise en balade.
    tst.w Balade
    beq.s .course
    move.w Etage,d0
    addq.w #1,d0
    move.w d0,Niveau
    rts
.course
    ; Objectif de runes : une grosse prime, et l'avalanche recule d'autant
    ; qu'elle le peut. Le suivant demande dix runes de plus.
    move.w Runes,d0
    cmp.w ButRunes,d0
    blo.s .chemin
    add.w #10,PasRunes
    move.w PasRunes,d0
    add.w d0,ButRunes
    move.w #300,d0
    moveq #C_BUTS,d1
    moveq #0,d2
    lea BanBut,a0
    bsr Exploit
    sub.l #400*256,Avalanche
    moveq #S_BUT,d0
    bsr Son
.chemin
    ; Distance payée et niveaux : en partie seulement, pas en démo.
    cmp.w #1,Etat
    bne .fin
    bsr SurveilleFront
    ; Le numéro du niveau et sa famille technique sont indépendants.
    tst.l Exercice
    bne.s .meme
    move.w Etage,d0
    addq.w #1,d0
    cmp.w Niveau,d0
    beq.s .meme
    tst.w Niveau
    beq.s .premier
    bsr Soigne
.premier
    move.w d0,Niveau
    move.w d0,DernierNiveau
    move.w Famille,d0
    move.w d0,Mult
    addq.w #1,Mult
    lsl.w #2,d0
    lea BansNiveau,a0
    move.l (a0,d0.w),a0
    bsr Message
    moveq #S_BUT,d0
    bsr Son
    bsr MemoriseNiveau
.meme
    move.l Metres,d0
    sub.l Payes,d0
    ble.s .sur
    add.l d0,Payes
    bsr Gagne
.sur
    tst.l Exercice
    bne SuitExercice
    bsr Defis
.fin
    rts

; Huit pixels du monde font un mètre. D0-D1 détruits.
MesureDistance
    move.l PivotX,d0
    sub.l #Depart0*256,d0
    bpl.s .parcouru
    moveq #0,d0
.parcouru
    moveq #11,d1
    lsr.l d1,d0
    tst.l Exercice
    beq.s .lisible
    cmp.l #LONGUEUR_ECOLE,d0
    bls.s .lisible
    move.l #LONGUEUR_ECOLE,d0
.lisible
    move.l d0,Metres
    rts

; Compteur, seuil puis deux textes de 28 caractères.
TITRE_DEFI equ 4
SUIVI_DEFI equ TITRE_DEFI+28
TAILLE_DEFI equ SUIVI_DEFI+28
Defis
    lea Compteurs,a1
    move.w Runes,C_RUNES*2(a1)
    ; Seuls les objectifs, limités à trois chiffres, sont bornés.
    move.l Metres,d0
    cmp.l #65535,d0
    bls.s .total
    move.l #65535,d0
.total
    move.w d0,C_METRES*2(a1)
    move.l Metres,d0
    sub.l DerniereChute,d0
    bpl.s .positif
    moveq #0,d0
.positif
    cmp.l #65535,d0
    bls.s .propre
    move.l #65535,d0
.propre
    cmp.w C_PROPRE*2(a1),d0
    bls.s .verifie
    move.w d0,C_PROPRE*2(a1)
.verifie
    move.l ListeDefis,a2
    moveq #0,d2
    move.w Reussis,d3
.un
    btst d2,d3
    bne.s .suite
    move.w (a2),d0
    move.w (a1,d0.w),d0
    cmp.w 2(a2),d0
    blo.s .suite
    bset d2,d3
    move.w d3,Reussis
    move.w #500,d0
    bsr Gagne
    move.w #1,PrimeDefi
.suite
    lea TAILLE_DEFI(a2),a2
    addq.w #1,d2
    cmp.w #3,d2
    blo.s .un
    tst.w PrimeDefi
    beq.s .fin
    move.w DureeMessage,d0
    or.w Chute,d0
    or.w Voile,d0
    bne.s .fin
    clr.w PrimeDefi
    lea BanMission,a0
    bsr Message
.fin
    rts

; Texte 8 x 8 sur fond sombre. A0 = texte, A1 = octet d'écran, D3 = pas de
; ligne, D5 = $FF blanc ou 0 or, D7 = nombre moins un. Détruit D0-D1, D4, A2-A3.
EcritTexte
    moveq #0,d0
    move.b (a0)+,d0
    sub.w #32,d0
    lsl.w #3,d0
    lea Police,a3
    adda.w d0,a3
    move.l a1,a2
    moveq #7,d1
.ligne
    move.b (a3)+,d0
    move.b d0,d4
    not.b d4
    or.b d5,d4
    move.b d4,(a2)
    move.b d0,2(a2)
    move.b d0,6(a2)
    and.b d5,d0
    move.b d0,4(a2)
    adda.w d3,a2
    dbra d1,.ligne
    addq.l #1,a1
    move.w a1,d0
    btst #0,d0
    bne.s .pair
    addq.l #6,a1
.pair
    dbra d7,EcritTexte
    rts

; Panneau de 28 caractères, préparé une fois puis recopié tel quel.
PAN_PAS equ 112
PAN_H equ 96
; Copie le modèle A0 dans Ligne, à compléter puis écrire par PanLigne.
Modele
    lea Ligne,a1
    moveq #27,d0
.car
    move.b (a0)+,(a1)+
    dbra d0,.car
    rts
; D0.L en D1+1 chiffres, le dernier juste avant A1.
Chiffre
.un
    move.l d0,d2
    clr.w d2
    swap d2
    divu #10,d2
    move.w d2,d4
    move.w d0,d2
    divu #10,d2
    swap d4
    move.w d2,d4
    swap d2
    add.b #'0',d2
    move.b d2,-(a1)
    move.l d4,d0
    dbeq d1,.un
    bne.s .fin
    bra.s .reste
.blanc
    move.b #' ',-(a1)
.reste
    dbra d1,.blanc
.fin
    rts
PanLigne
    lea Ligne,a0
    move.l PanSuite,a1
    move.w #PAN_PAS,d3
    moveq #27,d7
    bsr EcritTexte
    add.l #PAN_PAS*9,PanSuite
    add.w #9,PanHaut
    rts
PanVide
    lea Panneau,a0
    move.w #PAN_PAS*PAN_H/8-1,d0
.v
    move.l #$ffff0000,(a0)+
    clr.l (a0)+
    dbra d0,.v
    move.l #Panneau+PAN_PAS*3,PanSuite
    move.w #5,PanHaut
    rts
; D0.L = nombre, A0 = modèle, D5 = encre. Le bilan garde aussi les millions.
PanNombre
    move.l d0,-(sp)
    bsr Modele
    move.l (sp)+,d0
    lea Ligne+19,a1
    moveq #5,d1
    cmp.l #999999,d0
    bls.s .court
    addq.l #4,a1
    moveq #9,d1
.court
    bsr Chiffre
    bra PanLigne
PanneauTitre
    movem.l d0-d7/a0-a5,-(sp)
    move.b Touches+$23,AideMenu
    bsr PanVide
    tst.w DepartLibre
    beq.s .ecole
    bsr PanLibre
    bra.s .fin
.ecole
    tst.w Choix
    beq.s .normal
    bsr PanExercice
    bra.s .fin
.normal
    tst.b AideMenu
    bne.s .aide
    moveq #0,d5
    lea ModLance,a0
    bsr LigneEcole
    bra.s .modes
.aide
    lea ModAide,a0
    bsr Modele
    moveq #0,d5
    bsr PanLigne
    st d5
    lea ModSki,a0
    bsr Modele
    bsr PanLigne
    lea ModSaut,a0
    bsr Modele
    bsr PanLigne
.modes
    st d5
    lea ModEcoleTitre,a0
    bsr LigneEcole
.fin
    movem.l (sp)+,d0-d7/a0-a5
    rts
; Réutiliser le panneau existant : dix lignes de neuf pixels, sans
; prélèvement de mémoire sur les deux écrans. Détruit D0-D7 et A0-A4.
PanneauPause
    bsr PanVide
    tst.l Exercice
    bne PanPauseEcole
    lea ModPause,a0
    bsr Modele
    moveq #0,d5
    bsr PanLigne
    st d5
    tst.w Balade
    bne PanPauseBalade
    move.l Score,d0
    lea ModScore,a0
    bsr PanNombre
    bsr PanDistance
    move.w Runes,d0
    move.w ButRunes,d6
    moveq #5,d7
    lea ModRunes,a0
    bsr PanPaire
    bsr PanDefis
    tst.w DepartLibre
    beq.s .conseils
    lea ModRetourLibre,a0
    bra LigneEcole
.conseils
    lea ModBoost,a0
    bsr Modele
    bra PanLigne

; La page visible reste immobile. Échanger le haut de la vue avec
; le panneau une fois à la pause, puis à la reprise pour le rendre intact.
; Détruit D0-D2, A0-A1.
EchangePause
    lea Panneau,a0
    move.l Face,a1
    lea 14*160+24(a1),a1
    move.w PanHaut,d1
    subq.w #1,d1
.ligne
    moveq #PAN_PAS/4-1,d0
.mot
    move.l (a1),d2
    move.l (a0),(a1)+
    move.l d2,(a0)+
    dbra d0,.mot
    lea 160-PAN_PAS(a1),a1
    dbra d1,.ligne
    rts

PanDefis
    move.l ListeDefis,a4
    moveq #0,d6
.ligne
    tst.w EnPause
    beq.s .titre
    lea SUIVI_DEFI(a4),a0
    bsr Modele
    moveq #0,d0
    move.w (a4),d1
    lea Compteurs,a0
    move.w (a0,d1.w),d0
    cmp.w 2(a4),d0
    bls.s .encours
    move.w 2(a4),d0
.encours
    lea Ligne+23,a1
    moveq #2,d1
    bsr Chiffre
    moveq #0,d0
    move.w 2(a4),d0
    lea Ligne+27,a1
    moveq #2,d1
    bsr Chiffre
    bra.s .statut
.titre
    lea TITRE_DEFI(a4),a0
    bsr Modele
.statut
    st d5
    move.w Reussis,d0
    btst d6,d0
    beq.s .vide
    move.b #'+',Ligne+1
    moveq #0,d5
    bra.s .montre
.vide
    move.b #'-',Ligne+1
.montre
    bsr PanLigne
    lea TAILLE_DEFI(a4),a4
    addq.w #1,d6
    cmp.w #3,d6
    blo .ligne
    rts
PanDistance
    lea ModDistance,a0
    bsr Modele
    move.l Metres,d0
    lea Ligne+12,a1
    moveq #5,d1
    bsr Chiffre
    bsr Meilleurs
    move.l 4(a5),d0
    lea Ligne+26,a1
    moveq #5,d1
    bsr Chiffre
    bra PanLigne

; D0.W = valeur de gauche, D6.W = valeur de droite. Le dernier champ
; occupe D7+1 chiffres. Les deux valeurs sont non signées.
PanPaire
    move.l d0,-(sp)
    bsr Modele
    move.l (sp)+,d0
    and.l #65535,d0
    lea Ligne+12,a1
    moveq #3,d1
    cmp.w #5,d7
    bne.s .court
    moveq #5,d1
.court
    bsr Chiffre
    moveq #0,d0
    move.w d6,d0
    move.w d7,d1
    lea Ligne+26,a1
    bsr Chiffre
    bra PanLigne
PanneauFin
    movem.l d0-d7/a0-a5,-(sp)
    bsr Meilleurs
    move.l Score,d0
    cmp.l (a5),d0
    bls.s .moins
    move.l d0,(a5)
.moins
    bsr PanVide
    move.l Score,d0
    lea ModScore,a0
    moveq #0,d5
    bsr PanNombre
    move.l (a5),d0
    lea ModRecord,a0
    st d5
    bsr PanNombre
    move.l Metres,d0
    cmp.l 4(a5),d0
    bls.s .distance
    move.l d0,4(a5)
.distance
    bsr PanDistance
    move.w Saltos,d0
    move.w Compteurs+2*C_FRANCS,d6
    moveq #3,d7
    lea ModFigures,a0
    bsr PanPaire
    move.w Compteurs+2*C_MONTURES,d0
    move.w Compteurs+2*C_COMBO,d6
    moveq #0,d7
    lea ModBetes,a0
    bsr PanPaire
    lea ModVictoire,a0
    tst.w Victoire
    bne.s .cause
    lea ModFin,a0
    tst.w Deferle
    beq.s .cause
    move.w Cause,d0
    mulu #28,d0
    adda.w d0,a0
.cause
    bsr Modele
    moveq #0,d5
    bsr PanLigne
    lea ModDefis,a0
    bsr Modele
    moveq #0,d5
    bsr PanLigne
    bsr PanDefis
    movem.l (sp)+,d0-d7/a0-a5
    rts
; D0 = Y à l'écran.
MontrePanneau
    mulu #160,d0
    move.l Dos,a1
    adda.l d0,a1
    lea 24(a1),a1
    lea Panneau,a0
    move.w PanHaut,d7
CopiePanneau
    subq.w #1,d7
.ligne
    movem.l (a0)+,d0-d6/a2-a4
    movem.l d0-d6/a2-a4,(a1)
    movem.l (a0)+,d0-d6/a2-a4
    movem.l d0-d6/a2-a4,40(a1)
    movem.l (a0)+,d0-d6/a2
    movem.l d0-d6/a2,80(a1)
    lea 160(a1),a1
    dbra d7,.ligne
    rts
