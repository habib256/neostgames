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
    ; Après un retour au palier, laisser voir le choc pendant quatre
    ; images. Seul un nouvel appui permet alors de repartir tout de
    ; suite. Garder la protection et le coût de la chute.
    cmp.w #208,Geste
    bne.s .retourMarteau
    cmp.w #32,FinGeste
    bne.s .blesse
    cmp.w #8,TempsGeste
    blo .tempo
    move.w Front,d0
    and.w #$cf,d0
    beq .tempo
    clr.w Geste
    bra .libre
.blesse
    ; Un coup ordinaire garde ses seize pas de recul. Comme à la fin
    ; d'une frappe, accepter le saut dans les six derniers pas.
    cmp.w #10,TempsGeste
    blo .tempo
    bra.s .prepareSaut
.retourMarteau
    ; Après la dernière pose de contact du marteau, autoriser une
    ; garde immédiate. Ni les autres coups ni les chocs ne sont coupés.
    cmp.w #25,TempsGeste
    blo.s .prepareSaut
    bsr GardeEnRetour
    beq.s .prepareSaut
    clr.w Geste
    clr.w FeuRetenu
    clr.w DoublePas
    bra .libre
.prepareSaut
    move.w Front,d0
    and.w #$41,d0
    beq .tempo
    btst #7,Direction+1
    bne.s .tempo
    move.w #6,Demande
    clr.w FeuRetenu           ; dernière intention, un seul geste
    ; Annuler seulement les dernières poses de retour du marteau.
    ; L'uppercut et la botte gardent leur fenêtre de contact entière.
    cmp.w #64,Geste
    bne.s .tempo
    move.w FinGeste,d0
    sub.w TempsGeste,d0
    cmp.w #5,d0
    bhi.s .tempo
    clr.w Geste
    bra .libre
.tempo
    ; Un feu donné pendant la fin d'un coup part dès que Bram est libre.
    btst #7,Front+1
    beq.s .botteBasse
    move.w FinGeste,d0
    sub.w TempsGeste,d0
    cmp.w #14,d0
    bhi.s .botteBasse
    ; Conserver le sens du manche au moment de l'appui. Une botte
    ; brève reste une botte même si le manche revient au neutre.
    move.w Direction,d0
    and.w #$8f,d0
    move.w d0,FeuRetenu
    clr.w Demande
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
    move.w FeuRetenu,d0
    beq.s .pose
    clr.w FeuRetenu
    tst.w Sol
    beq.s .pose
    bset #7,d7
    move.w d6,d1
    and.w #$30,d1             ; Maj et le catalogue restent prioritaires
    bne.s .pose
    and.w #15,d0
    beq.s .simple
    move.w d0,d6              ; la direction réelle reste disponible au pas suivant
    bra .nouveau
.simple
    btst #7,d6
    beq .coup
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
    ; Viser le tir avec feu doit fonctionner en marchant comme à
    ; l'arrêt. Dans ce cas précis, ne pas lancer de dague ni de revers.
    btst #7,d7
    beq.s .maj
    move.w d6,d0
    bsr ViseTrait
    beq.s .maj
    move.w d0,d7             ; orienter aussi un écu déjà levé
    bra .ecu
.maj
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
    bne.s .ecu
.maintient
    cmp.w #50,Charge
    bhs .fin
    addq.w #1,Charge
    cmp.w #48,Charge
    bne .fin
    move.w #8,Tintement
    rts
.recule
    ; Arrière + feu protège le côté déjà regardé.
    move.w #DelaiRevers,ReversBref
    bra.s .ouvre
.ecu
    tst.w Garde
    bne.s .oriente
    ; Lire l'axe dès la levée, même si Maj et la direction sont
    ; arrivées dans le même pas. Au neutre, conserver le regard.
    bsr TourneEcu
    clr.w ReversBref
.ouvre
    bsr LeveEcu
    bra.s .leve
.oriente
    ; Écu déjà levé, un nouveau feu donne le revers.
    btst #7,d7
    bne .revers
    ; Bas après la levée de l'écu, jamais sur le même appui que
    ; bas + feu. Rester de face et garder la protection frontale.
    btst #1,d7
    bne RetraitEcu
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
    tst.w Garde
    bne ReculeAbri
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

; La caméra suit les appuis. En vol, ne déplacer le décor que si
; Bram sort de la zone sûre, en chute ou après deux bonds sur l'échelle.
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
    ; En reprenant un barreau près du sommet d'un saut, Bram peut
    ; repartir avant que le décor ait rattrapé le palier précédent.
    cmp.w #72,d1
    bge.s .bas
    moveq #72,d1
    sub.w d0,d1
    cmp.w #88,d1
    ble.s .borne
    moveq #88,d1
    bra.s .borne
.bas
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

; D0 = commande au sol. Rendre l'axe du tir si feu le désigne,
; sinon zéro. Réserver les diagonales aux bottes et au remontant.
; Détruit D0-D2. D6-D7 intacts.
ViseTrait
    and.w #$8f,d0
    cmp.w #$84,d0
    beq.s .tir
    cmp.w #$88,d0
    bne.s .non
.tir
    bsr MenaceArc
    and.w Direction,d0
    rts
.non
    moveq #0,d0
    rts

; Z=0 pour une défense à la fin d'un coup de marteau.
; Le geste défensif remplace la commande en attente.
GardeEnRetour
    tst.w Sol
    beq.s .non
    move.w Geste,d0
    cmp.w #64,d0
    beq.s .teste
    cmp.w #320,d0
    beq.s .teste
    cmp.w #336,d0
    bne.s .non
.teste
    btst #4,Direction+1
    bne.s .fin
    btst #7,Front+1
    beq.s .non
    move.w Direction,d0
    bsr ViseTrait
    bne.s .fin
    move.w Direction,d0
    and.w #15,d0
    tst.w Regard
    bne.s .gauche
    cmp.w #4,d0
    bra.s .sens
.gauche
    cmp.w #8,d0
.sens
    bne.s .non
    moveq #1,d0
.fin
    rts
.non
    moveq #0,d0
    rts

; Huit images de retrait. La parade précise ne se recharge pas et
; les attaques dans le dos restent dangereuses. Aucun pas automatique
; au relâchement du bouton, aucun rebond d'inertie en bout de planche.
RetraitEcu
    move.w #368,d0
    bsr Court
    st Garde
    clr.w Elan
    clr.w DoublePas
    clr.w ReversBref
    clr.w EcuPrecis
    rts

; D0 est déjà nul. Trois, deux puis un pixel par pas, quatre pas
; à chaque vitesse puis quatre pas sur place, soit 24 pixels au plus.
ReculeAbri
    move.w TempsGeste,d2
    lsr.w #2,d2
    moveq #-3,d1
    add.w d2,d1
    beq.s .fin
    lsl.w #4,d1
    bra.s PasOriente
.fin
    rts

; La poussée de la masse dure six pas. Garder les semelles de Bram
; sur sa planche même si l'attaque part du bord, dans les deux sens.
Fente
    tst.w Puissance
    beq.s FinPoussee
    cmp.w #13,TempsGeste
    blo.s FinPoussee
    cmp.w #18,TempsGeste
    bhi.s FinPoussee
    move.w Puissance,d1
    lsr.w #4,d1
    addq.w #1,d1
    lsl.w #4,d1
PasOriente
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
FinPoussee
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
    bsr RebondBram
    clr.w Geste
.fin
    rts
; Appel bref dans les huit derniers pas ou haut tenu au contact.
; Sommet à 44 pixels, suffisamment bas pour ne pas sortir du cadre.
RebondBram
    ; Ne pas traverser le bandeau en plongeant sur une sentinelle.
    move.w BramY,d0
    asr.w #4,d0
    add.w Camera,d0
    cmp.w #78,d0
    bhs.s .normal
    move.w #-24,Chute
    rts
.normal
    move.w #-40,Chute
    move.w Direction,d0
    and.w #$41,d0
    or.w Demande,d0
    beq.s .fin
    move.w BramY,d0
    asr.w #4,d0
    add.w Camera,d0
    cmp.w #103,d0
    bhs.s .haut
    cmp.w #80,d0
    blo.s .fin
    move.w #-46,Chute
    bra.s .efface
.haut
    move.w #-66,Chute
.efface
    clr.w Demande
    clr.w BordSaut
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
    clr.w ManetteAide
    clr.w TempsAide
    ; A4 et A5 restent libres dans TexteFrise. La copie du fond
    ; en défilement s'arrête au-dessus de la frise. Sur chaque page,
    ; réutiliser seulement les douze lettres des consignes immuables.
    lea LibellesPage,a4
    tst.w PagePlage
    beq.s .page
    addq.l #4,a4
.page
    move.l (a4),a5
    clr.l (a4)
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
    cmpa.l #CapTexte,a1
    bne.s .court
    lea 190*160+48(a6),a2
    moveq #15,d6
    bra .dessine
.court
    tst.w TempsAide
    bne.s .compose
    move.l a1,(a4)
    cmpa.l a1,a5
    bne.s .compose
    move.w #2,RestaureAide
    bra .manche              ; le manche, lui, reste animé
.compose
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
    ; 7 lignes de 40 longs. Sur 68000, MOVE évite la lecture de CLR.
    moveq #0,d0
    moveq #13,d7
.ligne
    rept 20
    move.l d0,(a0)+
    endr
    dbra d7,.ligne
    move.w d6,d7
.lettre
    moveq #0,d0
    move.b (a1)+,d0
    cmp.b #32,d0
    beq.s .suivante
    cmp.b #'+',d0
    bne.s .az
    lea PlusGlyph(pc),a0
    bra.s .copie
.az
    sub.w #65,d0
    lsl.w #3,d0
    lea Petites,a0
    adda.w d0,a0
.copie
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
    tst.w TempsAide
    beq.s .manche
    bsr JaugeCombat
.manche
    tst.w ManetteAide
    bne AnimeManche
.fin
    rts

PlusGlyph dc.b 0,16,16,124,16,16,0,0

; Jauge à droite des douze lettres. La bande est déjà effacée
; sur chaque page. Or avant l'action, ivoire durant la riposte.
; D0-D4/A0 détruits. Les 48 pixels couvrent 48 pas d'alerte ou
; 96 pas de riposte. Un trait discret marque les portions vides.
JaugeCombat
    lea 192*160+112(a6),a0
    move.w TempsAide,d0
    moveq #0,d4
    tst.w d0
    bpl.s .debut
    neg.w d0
    addq.w #1,d0
    lsr.w #1,d0
    moveq #-1,d4
.debut
    moveq #2,d3
.mot
    moveq #-1,d1
    sub.w #16,d0
    bpl.s .plein
    move.w d0,d2
    neg.w d2
    lsl.w d2,d1
.plein
    and.w #$fffe,d1
    move.w d1,d2
    and.w d4,d2
    move.w d1,(a0)
    move.w d2,2(a0)
    move.w d1,4(a0)
    move.w #$fffe,160(a0)
    move.w d1,160+4(a0)
    not.w d1
    or.w d2,d1
    and.w #$fffe,d1
    move.w d1,160+2(a0)
    move.l (a0),320(a0)
    move.w 4(a0),320+4(a0)
    addq.l #8,a0
    dbra d3,.mot
    rts

; Exemple au manche dans la frise. Attendre la fin du bilan précédent.
; Un enregistrement donne la salle, la position du manche et le texte.
LeconManche
    tst.w RangMontre
    bne.s .non
    move.w Etape,d0
    bne.s .salles
    cmp.w #35,TempsPlage
    blo.s .non
    lea LeconsBram(pc),a0
    cmp.w #155,TempsPlage
    blo.s .trouve
    lea 14(a0),a0
    cmp.w #270,TempsPlage
    blo.s .trouve
    bra.s .non
.salles
    cmp.w #11,d0
    bne.s .debut
    tst.w PorteCle
    beq.s .non
    bra.s .cherche
.debut
    cmp.w #340,TempsPlage
    bhi.s .non
    cmp.w #2,d0
    bne.s .cherche
    tst.w Archer+8
    beq.s .non
.cherche
    lea LeconsBram+28(pc),a0
.compare
    tst.b (a0)
    beq.s .non
    cmp.b (a0),d0
    beq.s .trouve
    lea 14(a0),a0
    bra.s .compare
.non
    moveq #0,d0
    rts
.trouve
    lea 2(a0),a1
    move.b 1(a0),ManetteAide+1
    rts
LeconsBram
    dc.b 0,1," UP TO JUMP "
    dc.b 0,4,"FIRE HAMMER "
    dc.b 1,1,"HOLD UP HOP "
    dc.b 2,7,"BACK+FIRE   "
    dc.b 3,3,"TAP TWICE R "
    dc.b 4,4," HOLD FIRE  "
    dc.b 10,6," DOWN+FIRE  "
    dc.b 11,5,"UP+FIRE TOSS"
    dc.w 0
; Le point à droite représente le bouton. Deux impulsions rapprochées
; pour la course et une longue pression pour les gestes chargés.
AnimeManche
    move.w ManetteAide,d0
    tst.w RoiVie
    bne.s .active
    tst.w TempsAide
    bne.s .active
    move.w TempsPlage,d1
    and.w #63,d1
    cmp.w #3,d0
    bne.s .pose
    cmp.w #32,d1
    bhs.s .repos
    and.w #8,d1
    bne.s .repos
    bra.s .active
.pose
    cmp.w #18,d1
    bhs.s .active
.repos
    moveq #0,d0
.active
    moveq #0,d2
    btst #2,d0
    beq.s .direction
    moveq #14,d2
.direction
    and.w #3,d0
    cmp.w #7,ManetteAide
    bne.s .icone
    tst.w d0
    beq.s .icone
    tst.w Regard
    bne.s .icone
    moveq #4,d0
.icone
    mulu #14,d0
    lea PosesManche(pc),a1
    adda.w d0,a1
    lea 190*160+40(a6),a0
    moveq #6,d7
.trace
    move.w (a1)+,d1
    cmp.w #3,d7
    bhi.s .dessine
    cmp.w #1,d7
    blo.s .dessine
    or.w d2,d1
.dessine
    move.w d1,2(a0)
    move.w d1,4(a0)
    lea 160(a0),a0
    dbra d7,.trace
    rts
PosesManche
    dc.w $0000,$0e00,$0e00,$0400,$0400,$1f00,$3f80
    dc.w $0e00,$0e00,$0400,$0400,$0400,$1f00,$3f80
    dc.w $0000,$0000,$0000,$0e00,$0e00,$1f00,$3f80
    dc.w $00e0,$00e0,$0100,$0200,$0400,$1f00,$3f80
    dc.w $e000,$e000,$1000,$0800,$0400,$1f00,$3f80
