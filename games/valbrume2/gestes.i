; Même disposition que le premier épisode. Haut saute, sauf devant
; une échelle. Espace reste disponible pour sauter au pied des barreaux.
    include "out/gestes.i"
    include "out/aide.i"
ToucheTerre macro
    move.b Touches+\1,d0
    or.b Touches+\2,d0
    beq.s .non\@
    bset #\3,d6
.non\@
    endm

EntreesTerre
    moveq #0,d6
    bsr LisManche
    and.w #$8f,d6
    ToucheTerre $48,$17,0
    ToucheTerre $50,$25,1
    ToucheTerre $4b,$24,2
    ToucheTerre $4d,$26,3
    ToucheTerre $2a,$36,4
    ToucheTerre $1c,$72,5
    ToucheTerre $39,$39,6
    ToucheTerre $1d,$10,7
    ; Pavé de feu commun aux Valbrume, au même endroit en AZERTY et QWERTY.
    ToucheTerre $11,$1e,7
    ToucheTerre $1f,$2c,7
    ToucheTerre $2d,$2d,7
    move.w Direction,d0
    not.w d0
    and.w d6,d0
    move.w d0,Front
    move.w d6,Direction
    tst.w Duree
    beq.s .fin
    subq.w #1,Duree
.fin
    rts

CommandesBram
    bsr PasEcu
    tst.w DelaiCombo
    beq.s .freine
    subq.w #1,DelaiCombo
.freine
    tst.w Freinage
    beq.s .combat
    subq.w #1,Freinage
.combat
    tst.w Combat
    beq.s .amorti
    subq.w #1,Combat
.amorti
    tst.w Amorti
    beq.s .tampon
    subq.w #1,Amorti
.tampon
    ; La fenêtre du double appui continue de se fermer en l'air
    ; et pendant un geste. Un ancien pas ne doit pas armer un sprint.
    tst.w DoublePas
    beq.s .sautEnAttente
    subq.w #1,DoublePas
.sautEnAttente
    tst.w Demande
    beq.s .geste
    subq.w #1,Demande
.geste
    tst.w Geste
    beq .libre
    ; En fin de frappe, mémoriser le saut sans couper le geste ni
    ; transformer un haut + feu en saut. Un choc interdit la préparation.
    cmp.w #208,Geste
    beq.s .tempo
    move.w Front,d0
    and.w #$41,d0
    beq.s .tempo
    btst #7,Direction+1
    bne.s .tempo
    move.w #6,Demande
.tempo
    ; Un feu donné pendant la fin d'un coup part dès que Bram est libre.
    btst #7,Front+1
    beq.s .botteBasse
    move.w FinGeste,d0
    sub.w TempsGeste,d0
    cmp.w #14,d0
    bhi.s .botteBasse
    st FeuRetenu
.botteBasse
    ; Tempo de la botte basse de Valbrume : préparation et retour
    ; rapides, semelle au contact pendant les phases 8 à 11.
    cmp.w #288,Geste
    bne.s .avance
    cmp.w #14,TempsGeste
    blo.s .vite
    cmp.w #22,TempsGeste
    blo.s .avance
.vite
    addq.w #1,TempsGeste
.avance
    addq.w #1,TempsGeste
    move.w TempsGeste,d0
    cmp.w FinGeste,d0
    blo .fin
    clr.w Geste
.libre
    move.w Direction,d6
    move.w Front,d7
    tst.w FeuRetenu
    beq.s .pose
    clr.w FeuRetenu
    tst.w Sol
    beq.s .pose
    btst #7,d6
    beq .coup
    bset #7,d7
.pose
    tst.w Sol
    beq .air
    btst #5,d6
    beq.s .relache
    ; La sélection reste sur la passerelle, sans arrêter le décor.
    st Catalogue
    clr.w Charge
    clr.w Garde
    clr.w Demande
    btst #2,d7
    beq.s .suivant
    subq.w #1,ChoixGeste
    bpl.s .finChoix
    move.w #NbGestes-1,ChoixGeste
.suivant
    btst #3,d7
    beq.s .finChoix
    addq.w #1,ChoixGeste
    cmp.w #NbGestes,ChoixGeste
    blo.s .finChoix
    clr.w ChoixGeste
.finChoix
    rts
.relache
    tst.w Catalogue
    beq.s .pas
    clr.w Catalogue
    bsr ChoixPose
    move.w (a0)+,d0
    move.w (a0),d1
    clr.w ChoixGeste
    bra JoueGeste
.pas
    move.w d6,d0
    and.w #12,d0
    bne.s .direction
    tst.w Course
    beq.s .defense
    move.w #16,Freinage
    clr.w Course
    bra.s .defense
.direction
    clr.w Freinage
    move.w d7,d1
    and.w #12,d1
    beq.s .defense
    clr.w Course
    cmp.w DernierPas,d0
    bne.s .premier
    tst.w DoublePas
    beq.s .premier
    st Course
.premier
    move.w d0,DernierPas
    move.w #15,DoublePas
.defense
    btst #4,d6
    bne .ecu
    tst.w Garde
    beq.s .arme
    btst #7,d6
    bne .ecu
    clr.w Garde
    ; Arrière et feu relâchés aussitôt donnent le revers.
    tst.w ReversBref
    beq.s .arme
    clr.w ReversBref
    move.w #424,d0
    bra Court
.arme
    tst.w Charge
    beq .nouveau
    ; Au début de l'armé, tolérer un léger retard du manche sur
    ; le bouton. Après quatre pas, haut reprend sa fonction de garde.
    cmp.w #5,Charge
    bhs.s .bas
    btst #7,d6
    beq.s .bas
    btst #0,d6
    bne .remontant
.bas
    btst #1,d6
    beq.s .tient
    cmp.w #10,Charge
    blo .botte
.tient
    btst #7,d6
    beq .frappe
    ; Feu tenu, puis une direction : l'écu sort du côté demandé.
    move.w d6,d0
    and.w #15,d0
    beq.s .maintient
    bsr TourneEcu
    bra .ecu
.maintient
    cmp.w #50,Charge
    bhs .fin
    addq.w #1,Charge
    cmp.w #48,Charge
    bne .fin
    move.w #8,Tintement
    rts
.recule
    move.w #DelaiRevers,ReversBref
.ecu
    tst.w Garde
    bne.s .oriente
    bsr LeveEcu
    bra.s .leve
.oriente
    ; Écu déjà levé, un nouveau feu donne le revers.
    btst #7,d7
    bne .revers
    ; Chaque nouvelle direction choisit le côté défendu.
    move.w d7,d0
    and.w #12,d0
    beq.s .compte
    bsr TourneEcu
    clr.w ReversBref
.compte
    tst.w ReversBref
    beq.s .leve
    subq.w #1,ReversBref
.leve
    st Garde
    clr.w Charge
    clr.w Course
    clr.w Demande
    ; Avec Maj, feu donne le revers sans attendre.
    btst #4,d6
    beq .fin
    btst #7,d7
    beq .fin
.revers
    move.w #424,d0
    bra Court
.frappe
    cmp.w #10,Charge
    bhs.s .abat
.coup
    ; Trois feux de suite : marteau, revers, puis abattement.
    moveq #0,d0
    tst.w DelaiCombo
    beq.s .premierCoup
    move.w Combo,d0
.premierCoup
    lea Enchaine(pc),a0
    adda.w d0,a0
    addq.w #4,d0
    cmp.w #12,d0
    blo.s .rang
    moveq #0,d0
.rang
    move.w d0,Combo
    move.w (a0)+,d0
    move.w (a0),d1
    move.w d1,DelaiCombo
    add.w #20,DelaiCombo
    bra JoueGeste
.abat
    ; Comme dans la campagne d'origine, passer directement de l'armé
    ; à la sixième pose de l'abattement sans rebobiner le geste.
    move.w Charge,-(sp)
    move.w #336,d0
    bsr Long
    move.w (sp)+,Puissance
    move.w #12,TempsGeste
    move.w #550,Note
    move.w #14,Duree
    rts
.nouveau
    btst #7,d7
    beq.s .saut
    btst #0,d6
    beq.s .pied
.remontant
    move.w #304,d0
    bra Long
.pied
    btst #1,d6
    beq.s .elan
.botte
    move.w #288,d0
    bra Long
.elan
    move.w #360,d0
    tst.w Course
    bne Court
    move.w d6,d1
    and.w #12,d1
    beq.s .prepare
    ; Arrière et feu simultanés lèvent l'écu avant le demi-tour.
    btst #2,d6
    beq.s .droite
    tst.w Regard
    beq .recule
    bra.s .estoc
.droite
    tst.w Regard
    bne .recule
.estoc
    move.w #392,d0
    bra Court
.prepare
    move.w #1,Charge
    clr.w Demande
    rts
.air
    btst #7,d7
    beq.s .saut
    move.w #416,d0
    bra Court
.saut
    and.w #$41,d7
    beq.s .fin
    move.w #8,Demande
.fin
    rts

Enchaine dc.w 64,32,424,16,320,32
DelaiRevers equ 6

; Tourner Bram vers la direction D6. Au neutre, rien ne change.
TourneEcu
    btst #2,d6
    beq.s .droite
    st Regard
    rts
.droite
    btst #3,d6
    beq.s .fin
    clr.w Regard
.fin
    rts

Court
    moveq #16,d1
    bra.s JoueGeste
Long
    moveq #32,d1
JoueGeste
    move.w d0,Geste
    move.w d1,FinGeste
    clr.w TempsGeste
    clr.w Puissance
    clr.w Demande
    clr.w Garde
    clr.w Charge
    clr.w Accroupi
    clr.w Course
    move.w #84,Combat
    move.w #350,Note
    move.w #9,Duree
    rts

; Vitesse en seizièmes de pixel par pas. Le bras et la botte suivent
; le sens du dernier appui, même en retraite derrière le bouclier.
AllureBram
    moveq #0,d0
    tst.w Catalogue
    bne .fin
    tst.w Charge
    bne .fin
    tst.w Geste
    beq.s .pieds
    cmp.w #336,Geste
    beq Fente
    cmp.w #416,Geste
    beq.s .pieds
    cmp.w #360,Geste
    beq.s .rush
    cmp.w #376,Geste
    beq.s .rush
    cmp.w #368,Geste
    bne .fin
    moveq #-16,d0
    bra.s .oriente
.rush
    moveq #32,d0
.oriente
    tst.w Regard
    beq.s .fin
    neg.w d0
    rts
.pieds
    moveq #24,d1
    tst.w Course
    beq.s .bas
    moveq #40,d1
.bas
    tst.w Sol
    beq.s .debout
    btst #1,d6
    beq.s .debout
    moveq #10,d1
    cmp.w #8,Accroupi
    bhs.s .avance
    addq.w #2,Accroupi
    bra.s .avance
.debout
    clr.w Accroupi
.avance
    tst.w Garde
    beq.s .direction
    ; Pendant la parade précise, Bram tient sa place : reculer le mettrait
    ; hors de portée du coup qu'il veut renvoyer.
    moveq #0,d1
    tst.w EcuPrecis
    bne.s .direction
    moveq #10,d1
.direction
    btst #2,d6
    beq.s .droite
    move.w d1,d0
    neg.w d0
    tst.w Garde
    bne.s .fin
    st Regard
    rts
.droite
    btst #3,d6
    beq.s .fin
    move.w d1,d0
    tst.w Garde
    bne.s .fin
    clr.w Regard
.fin
    rts

; Le chemin de la caméra dépend des appuis. Les sauts ne déplacent
; pas le décor. La marge basse protège l'affichage en cas de chute.
SuiviBram
    move.w RaccordX,d0
    beq.s .repos
    ; Rapprocher d'un quart de la distance restante, vers zéro des deux côtés.
    move.w d0,d1
    add.w d0,d0
    add.w d1,d0
    bpl.s .centre
    addq.w #3,d0
.centre
    asr.w #2,d0
    move.w d0,RaccordX
.repos
    tst.w Geste
    bne.s .actif
    tst.w Sol
    beq.s .actif
    tst.w Direction
    bne.s .actif
    addq.w #1,Repos
    cmp.w #520,Repos
    blo.s .camera
    move.w #392,Repos
    bra.s .camera
.actif
    clr.w Repos
.camera
    tst.w Etape
    bne.s .fin
    move.w BramY,d0
    asr.w #4,d0
    move.w Camera,d1
    add.w d0,d1
    cmp.w #178,d1
    ble.s .appui
    move.w #178,d1
    sub.w d0,d1
    bpl.s .borne
    moveq #0,d1
.borne
    move.w d1,Camera
    rts
.appui
    tst.w Sol
    bne.s .suit
    tst.l Echelle
    beq.s .fin
.suit
    bsr.s CibleCamera
    cmp.w Camera,d0
    beq.s .fin
    blt.s .descend
    addq.w #1,Camera
    rts
.descend
    subq.w #1,Camera
.fin
    rts
RecaleCamera
    tst.w Etape
    bne.s .fin
    bsr.s CibleCamera
    move.w d0,Camera
.fin
    rts
CibleCamera
    moveq #112,d0
    move.w BramY,d1
    asr.w #4,d1
    sub.w d1,d0
    bpl.s .haut
    moveq #0,d0
.haut
    cmp.w #88,d0
    ble.s .fin
    moveq #88,d0
.fin
    rts

; La poussée de la masse dure six pas. Garder les semelles de Bram
; sur sa planche même si l'attaque part du bord, dans les deux sens.
Fente
    tst.w Puissance
    beq.s .fin
    cmp.w #13,TempsGeste
    blo.s .fin
    cmp.w #18,TempsGeste
    bhi.s .fin
    move.w Puissance,d1
    lsr.w #4,d1
    addq.w #1,d1
    lsl.w #4,d1
    tst.w Regard
    beq.s .cible
    neg.w d1
.cible
    add.w BramX,d1
    move.l Solides,a0
    move.w Sol,d2
.troncon
    tst.w (a0)
    beq.s .fin
    cmp.w 4(a0),d2
    bne.s .autre
    cmp.w (a0),d1
    blt.s .autre
    cmp.w 2(a0),d1
    bgt.s .autre
    move.w d1,BramX
    rts
.autre
    lea 6(a0),a0
    bra.s .troncon
.fin
    rts

; Fenêtres de frappe actives au milieu des cycles. L'écu protège
; uniquement du côté où il est tourné. Une frappe en vol peut rebondir.
ContactBram
    move.w 8(a2),d0
    sub.w BramY,d0
    cmp.w #18*16,d0
    bhi .fin
    move.w (a2),d0
    sub.w BramX,d0
    tst.w Regard
    beq.s .sens
    neg.w d0
.sens
    cmp.w #288,Geste
    bne.s .marteau
    cmp.w #42*16,d0
    bhi .fin
    bra.s .attaque
.marteau
    add.w #3*16,d0
    cmp.w #336,Geste
    bne.s .normal
    cmp.w #48,Puissance
    blo.s .normal
    cmp.w #51*16,d0
    bhi .fin
    bra.s .attaque
.normal
    cmp.w #36*16,d0
    bhi .fin
    tst.w 10(a2)
    bmi.s .attaque
    cmp.w #22*16,d0
    bhi.s .tardive
    cmpa.l #Archer,a2
    beq.s .tardive
    bsr PareJuste
    bne Retourne
.tardive
    tst.w Garde
    beq.s .attaque
    cmp.w #22*16,d0
    bhi .fin
    neg.w 2(a2)
    move.w #12,Protection
    rts
.attaque
    bsr FrappeActive
    beq .fin
    tst.w 10(a2)
    bpl.s .etourdit
    ; Le coup d'écu qui retourne le crabe ne l'achève pas lui-même.
    cmp.w #$8000+DureeDos-RepitDos,10(a2)
    bhi.s .fin
    bsr Elimine
    bra.s .plonge
.etourdit
    bsr CoupRenvoye
    bne.s .fin
    bsr ImpactFiche
    bsr Assomme
    move.w #170,Note
    move.w #14,Duree
    cmp.w #336,Geste
    bne.s .plonge
    move.w #PasGel,Gel
    cmp.w #48,Puissance
    blo.s .fin
    bra Elimine
.plonge
    cmp.w #416,Geste
    bne.s .fin
    move.w #-40,Chute
    clr.w Geste
.fin
    rts
; Un crabe touché se retire quatre secondes. Un archer tombe pour de bon.
Assomme
    move.w #200,10(a2)
    cmpa.l #Archer,a2
    bne.s .fin
    clr.w 8(a2)
    clr.w 10(a2)
.fin
    rts

; Retourne Z=0 au milieu d'une attaque, Z=1 sinon. Détruit D0/D1/A0.
FrappeActive
    move.w Geste,d1
    beq.s .non
    cmp.w #288,d1
    beq.s .contact
    cmp.w #336,d1
    bne.s .ordinaire
.contact
    move.w TempsGeste,d1
    sub.w #16,d1
    cmp.w #8,d1
    blo.s .oui
    bra.s .non
.ordinaire
    lea CoupsBram(pc),a0
.suite
    tst.w (a0)
    beq.s .non
    cmp.w (a0)+,d1
    bne.s .suite
    move.w FinGeste,d0
    lsr.w #2,d0
    move.w TempsGeste,d1
    cmp.w d0,d1
    blo.s .non
    mulu #3,d0
    cmp.w d0,d1
    bhi.s .non
.oui
    moveq #-1,d0
    rts
.non
    moveq #0,d0
    rts
CoupsBram dc.w 64,304,320,360,392,400,408,416,424,504,512,0

; D0 est toujours l'indice de la banque d'origine. Le cycle de marche
; et celui de course intercalent exactement les deux moitiés de la salle.
AnimeBram
    move.w Geste,d0
    beq.s .libre
    move.w TempsGeste,d1
    lsr.w #1,d1
    add.w d1,d0
    rts
.libre
    tst.l Echelle
    beq.s .pied
    move.l Echelle,a0
    move.w 2(a0),d0
    sub.w BramY,d0
    lsr.w #5,d0
    and.w #15,d0
    add.w #224,d0
    rts
.pied
    tst.w Sol
    bne.s .sol
    move.w Chute,d0
    add.w #54,d0
    bpl.s .monte
    moveq #0,d0
.monte
    lsr.w #3,d0
    cmp.w #11,d0
    bls.s .arc
    moveq #11,d0
.arc
    tst.w SautArme
    beq.s .libreVol
    add.w #48,d0
    rts
.libreVol
    add.w #560,d0
    rts
.sol
    tst.w Charge
    beq .ecu
    move.w Charge,d1
    move.w #528,d0
    cmp.w #5,d1
    bls.s .arme
    move.w #338,d0
    cmp.w #9,d1
    blo.s .arme
    addq.w #1,d0
    cmp.w #13,d1
    blo.s .arme
    addq.w #1,d0
    cmp.w #17,d1
    blo.s .arme
    cmp.w #32,d1
    blo.s .leve
    cmp.w #48,d1
    blo.s .arme
.leve
    addq.w #1,d0
.arme
    rts
.ecu
    tst.w Garde
    beq.s .bas
    tst.w Elan
    beq.s .fixe
    move.w MarchePas,d0
    lsr.w #2,d0
    and.w #7,d0
    move.w Elan,d1
    tst.w Regard
    beq.s .sens
    neg.w d1
.sens
    tst.w d1
    bpl.s .avance
    eor.w #7,d0
.avance
    add.w #352,d0
    rts
.fixe
    moveq #100,d0
    btst #0,Direction+1
    beq.s .basse
    moveq #108,d0
.basse
    tst.w Accroupi
    beq.s .finEcu
    move.w #451,d0
.finEcu
    rts
.bas
    move.w Accroupi,d0
    beq.s .reception
    tst.w Elan
    bne.s .rampe
    add.w #80,d0
    rts
.rampe
    move.w MarchePas,d0
    lsr.w #2,d0
    and.w #7,d0
    add.w #280,d0
    rts
.reception
    move.w Amorti,d0
    beq.s .pas
    neg.w d0
    addq.w #8,d0
    lsr.w #1,d0
    tst.w SautArme
    beq.s .pose
    add.w #60,d0
    rts
.pose
    add.w #572,d0
    rts
.pas
    move.w Freinage,d0
    beq.s .foulee
    neg.w d0
    add.w #16,d0
    lsr.w #1,d0
    add.w #272,d0
    rts
.foulee
    move.w MarchePas,d0
    tst.w Elan
    beq.s .repos
    ; Un pas de dessin toutes les deux VBL, sans sauter les impaires.
    lsr.w #1,d0
    and.w #31,d0
    moveq #16,d1
    tst.w Course
    beq.s .marche
    moveq #32,d1
.marche
    lsr.w #1,d0
    bcc.s .pair
    add.w #224,d1
.pair
    add.w d1,d0
    rts
.repos
    tst.w Combat
    beq.s .souffle
    move.w TempsPlage,d0
    lsr.w #3,d0
    and.w #15,d0
    rts
.souffle
    move.w Repos,d0
    cmp.w #200,d0
    blo.s .attend
    cmp.w #392,d0
    bhs.s .attend
    sub.w #200,d0
    lsr.w #3,d0
    add.w #536,d0
    rts
.attend
    lsr.w #4,d0
    and.w #7,d0
    add.w #528,d0
    rts

ChoixPose
    lea NomsGestes,a0
    move.w ChoixGeste,d0
    lsl.w #4,d0
    adda.w d0,a0
    rts
; La frise conseille le joueur sur la corniche et au portail. Le
; catalogue a priorité. Chaque page vidéo restaure ensuite son aide.
AfficheGeste
    tst.w Catalogue
    beq.s .corniche
    bsr ChoixPose
    lea 4(a0),a1
    lea 190*160+56(a6),a2
    moveq #11,d6
    bra .dessine
.corniche
    bsr TexteFrise
    beq.s .conseils
    lea 190*160+56(a6),a2
    moveq #11,d6
    bra .dessine
.conseils
    tst.w Etape
    beq.s .crique
    lea Conseils+AideGrille,a1
    cmp.w #32,Levee
    beq .indice
    tst.w CoffreOuvert
    bne .retour
    move.w Sol,d0
    cmp.w CoffreY,d0
    bne .retour
    move.w BramX,d0
    sub.w CoffreX,d0
    add.w #44*16,d0
    cmp.w #88*16,d0
    bhi .retour
    lea Conseils+AideFrappe,a1
    bra .indice
.crique
    cmp.w #74*16,Sol
    bne.s .sommet
    cmp.w #105*16,BramX
    bhi .retour
    btst #1,Butin+1
    bne.s .retour
    lea Conseils+AideFrappe,a1
    tst.w CoffreOuvert
    beq.s .indice
    lea Conseils+AidePalme,a1
    bra.s .indice
.sommet
    cmp.w #22*16,Sol
    bne.s .retour
    move.w Butin,d0
    lea Conseils+AideSable,a1
    btst #0,d0
    beq.s .indice
    lea Conseils+AideCoffre,a1
    btst #1,d0
    beq.s .indice
    lea Conseils+AideBond,a1
    btst #2,d0
    beq.s .indice
    lea Conseils+AideSortie,a1
    cmp.w #32,Levee
    bne.s .retour
.indice
    move.w #2,RestaureAide
    lea 190*160(a6),a0
    moveq #0,d1
    move.w #139,d7
.texte
    move.w (a1)+,d0
    move.w d1,(a0)+
    move.w d0,(a0)+
    move.w d0,(a0)+
    move.w d1,(a0)+
    dbra d7,.texte
    rts
.retour
    tst.w RestaureAide
    beq .fin
    subq.w #1,RestaureAide
    lea 187*160(a6),a0
    lea Cadre+14*160,a1
    moveq #12,d7
    bra Copie
.dessine
    move.w #2,RestaureAide
    lea 190*160(a6),a0
    moveq #6,d7
.efface
    moveq #39,d0
.ligne
    clr.l (a0)+
    dbra d0,.ligne
    dbra d7,.efface
    move.w d6,d7
.lettre
    moveq #0,d0
    move.b (a1)+,d0
    cmp.b #32,d0
    beq.s .suivante
    sub.w #65,d0
    lsl.w #3,d0
    lea Petites,a0
    adda.w d0,a0
    move.l a2,a3
    moveq #6,d1
.trait
    move.b (a0)+,d0
    move.b d0,2(a3)
    move.b d0,4(a3)
    lea 160(a3),a3
    dbra d1,.trait
.suivante
    addq.l #1,a2
    btst #0,d7
    bne.s .paire
    addq.l #6,a2
.paire
    dbra d7,.lettre
.fin
    rts
