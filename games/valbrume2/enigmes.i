; Salles à énigme. Un levier échange les sols rouges et bleus, et la porte
; attend une clé. Bram la porte au-dessus de lui : il ne frappe plus et ne
; grimpe plus aux échelles. Feu la pose. Elle revient à sa place au bout de
; dix secondes, après un choc, ou si le sol qui la porte disparaît.
; Les sols sont peints dans le paysage au changement de couleur, puis
; recopiés une fois sur chaque page : aucun coût pendant le jeu ordinaire.
; Fiche, voir campagne.rb : 0 salle, 2 trésor de la clé, 6 x et y de la
; clé, 10 x et y du levier au seizième, puis trois sols de douze octets,
; hauteur en mémoire, hauteur, couleur, adresse écran, mot libre.
    include "out/enigmes.i"
DureeCle equ 500
FinCle equ 150               ; la clé clignote pendant les trois dernières
TailleEnigme equ 50
ChocCle equ 67               ; Protection juste après une blessure

; Après le décodage de la salle. Conserve tous les registres.
EnigmeDebut
    movem.l d0-d7/a0-a6,-(sp)
    lea EnigmeVars,a0
    moveq #(FinEnigme-EnigmeVars)/2-1,d0
.raz
    clr.w (a0)+
    dbra d0,.raz
    lea Enigmes,a5
    moveq #NombreEnigmes-1,d0
.cherche
    move.w (a5),d1
    cmp.w Etape,d1
    beq.s .trouve
    lea TailleEnigme(a5),a5
    dbra d0,.cherche
    bra.s .fin
.trouve
    move.l a5,Enigme
    move.l 2(a5),a0
    move.l 6(a5),(a0)
    ; Garder le paysage nu sous les trois sols.
    lea 14(a5),a4
    lea FondsSols,a1
    moveq #2,d6
.fond
    bsr.s PlaceSol
    moveq #11,d7
.ligne
    movem.l (a0),d0-d5/a2-a3
    movem.l d0-d5/a2-a3,(a1)
    lea 160(a0),a0
    lea 32(a1),a1
    dbra d7,.ligne
    lea 12(a4),a4
    dbra d6,.fond
    bsr.s PeintSols
.fin
    movem.l (sp)+,d0-d7/a0-a6
    rts

; A4 = sol. A0 = son coin dans le paysage. Détruit D0.
PlaceSol
    lea Vallee,a0
    moveq #0,d0
    move.w 8(a4),d0
    adda.l d0,a0
    rts

; Sols de la couleur en cours pleins, les autres réduits à leur contour.
; A5 = fiche. Détruit D0-D7/A0-A4.
PeintSols
    lea 14(a5),a4
    lea FondsSols,a1
    moveq #2,d6
.sol
    bsr.s PlaceSol
    move.l (a4),a2
    lea TuilesSol,a3
    move.w 6(a4),d1
    beq.s .rouge
    lea 240(a3),a3
.rouge
    move.w 4(a4),d0
    cmp.w Couleur,d1
    beq.s .solide
    ; Trop bas pour être touché. La liste garde sa longueur.
    move.w #$7000,d0
    lea 120(a3),a3
.solide
    move.w d0,(a2)
    moveq #11,d7
.ligne
    move.w (a3)+,d0
    movem.w (a3)+,d1-d4
    moveq #3,d5
.groupe
    move.w (a1)+,(a0)
    and.w d0,(a0)
    or.w d1,(a0)+
    move.w (a1)+,(a0)
    and.w d0,(a0)
    or.w d2,(a0)+
    move.w (a1)+,(a0)
    and.w d0,(a0)
    or.w d3,(a0)+
    move.w (a1)+,(a0)
    and.w d0,(a0)
    or.w d4,(a0)+
    dbra d5,.groupe
    lea 128(a0),a0
    dbra d7,.ligne
    lea 12(a4),a4
    dbra d6,.sol
    rts

; Un pas de 20 ms, avant les commandes de Bram. Détruit D0-D7/A0-A5.
EnigmePas
    move.l Enigme,d0
    beq .fin
    move.l d0,a5
    move.l 2(a5),a4
    ; Le feu qui vient de poser la clé n'arme aucun coup avant d'être relâché.
    tst.w FeuPose
    beq.s .libre
    btst #7,Direction+1
    beq.s .relache
    bclr #7,Front+1
    bclr #7,Direction+1
    bra.s .libre
.relache
    clr.w FeuPose
.libre
    ; Bram est-il à portée du levier ?
    clr.w PresLevier
    move.w 12(a5),d0
    cmp.w Sol,d0
    bne.s .cle
    move.w 10(a5),d0
    sub.w BramX,d0
    move.w d0,d1
    add.w #38*16,d1
    cmp.w #76*16,d1
    bhi.s .cle
    st PresLevier
    ; Le coup doit partir du côté du levier. Un seul échange par geste.
    tst.w Geste
    bne.s .geste
    clr.w LevierPris
    bra.s .cle
.geste
    tst.w LevierPris
    bne.s .cle
    tst.w Regard
    beq.s .sens
    neg.w d0
.sens
    cmp.w #-9*16,d0
    blt.s .cle
    bsr FrappeActive
    beq.s .cle
    st LevierPris
    bsr Bascule
.cle
    tst.w PorteCle
    bne .portee
    btst #2,Butin+1
    bne .fin
    tst.w RestaureCle
    beq.s .touche
    subq.w #1,RestaureCle
    bne.s .touche
    bra RendCle
.touche
    move.w BramX,d0
    asr.w #4,d0
    sub.w (a4),d0
    add.w #10,d0
    cmp.w #20,d0
    bhi.s .loin
    move.w BramY,d0
    asr.w #4,d0
    sub.w 2(a4),d0
    subq.w #8,d0
    cmp.w #38,d0
    bhi.s .loin
    ; Une clé posée ne se reprend qu'après s'en être écarté.
    tst.w ClePosee
    bne .fin
    tst.l Echelle
    bne .fin
    move.w Geste,d0
    or.w Charge,d0
    or.w Garde,d0
    bne .fin
    st PorteCle
    clr.w RestaureCle
    move.w #142,Note
    move.w #15,Duree
    bra .suit
.loin
    clr.w ClePosee
    rts
.portee
    cmp.w #ChocCle,Protection
    bhs RendCle
    btst #7,Front+1
    beq.s .garde
    tst.w Sol
    beq.s .garde
    ; Poser aux pieds de Bram, à la hauteur des autres trésors.
    move.w BramX,d0
    asr.w #4,d0
    move.w d0,(a4)
    move.w Sol,d0
    lsr.w #4,d0
    sub.w #27,d0
    move.w d0,2(a4)
    clr.w PorteCle
    st ClePosee
    st FeuPose
    move.w #DureeCle,RestaureCle
    move.w #430,Note
    move.w #8,Duree
    bra.s .etouffe
.garde
    ; La porte ne s'ouvre qu'avec les deux gemmes.
    move.w Sol,d0
    cmp.w PorteY,d0
    bne.s .suit
    move.w BramX,d0
    sub.w PorteX,d0
    add.w #14*16,d0
    cmp.w #28*16,d0
    bhi.s .suit
    moveq #3,d0
    and.w Butin,d0
    cmp.w #3,d0
    bne.s .suit
    clr.w PorteCle
    move.w #7,Butin
    move.w #106,Note
    move.w #20,Duree
    rts
.suit
    move.w BramX,d0
    asr.w #4,d0
    move.w d0,(a4)
    move.w BramY,d0
    asr.w #4,d0
    sub.w #48,d0
    move.w d0,2(a4)
.etouffe
    ; Mains prises : ni marteau, ni écu.
    bclr #7,Front+1
    bclr #7,Direction+1
.fin
    rts

; La clé retourne à son point de départ. A4 = trésor, A5 = fiche.
RendCle
    clr.w PorteCle
    clr.w RestaureCle
    clr.w ClePosee
    move.l 6(a5),(a4)
    move.w #680,Note
    move.w #10,Duree
    rts

; Échanger les couleurs. Une clé posée sur un sol qui s'efface repart.
; A4 = trésor, A5 = fiche. Détruit D0-D7/A0-A3.
Bascule
    eor.w #1,Couleur
    move.l a4,-(sp)
    bsr PeintSols
    move.l (sp)+,a4
    move.w #2,RefaitSols
    move.w #220,Note
    move.w #18,Duree
    tst.w RestaureCle
    beq.s .fin
    lea 14(a5),a0
    moveq #2,d2
.sol
    move.w 6(a0),d0
    cmp.w Couleur,d0
    beq.s .suivant
    move.w 4(a0),d0
    lsr.w #4,d0
    sub.w #27,d0
    cmp.w 2(a4),d0
    bne.s .suivant
    move.w (a4),d0
    sub.w 10(a0),d0
    addq.w #3,d0
    cmp.w #70,d0
    bls RendCle
.suivant
    lea 12(a0),a0
    dbra d2,.sol
.fin
    rts

; Rendre les sols à la page de travail après un échange. A6 = page.
; Avant les acteurs. Détruit D0-D7/A0-A5.
EnigmeSols
    tst.w RefaitSols
    beq.s .fin
    subq.w #1,RefaitSols
    move.l Enigme,a4
    lea 14(a4),a4
    moveq #2,d6
.sol
    bsr PlaceSol
    move.l a6,a1
    adda.l d0,a1
    moveq #11,d7
.ligne
    movem.l (a0),d0-d5/a2-a3
    movem.l d0-d5/a2-a3,(a1)
    lea 160(a0),a0
    lea 160(a1),a1
    dbra d7,.ligne
    lea 12(a4),a4
    dbra d6,.sol
.fin
    rts

; Le levier penche du côté de la couleur solide. Une empreinte de la liste
; commune, celle que l'archer absent laisse libre. Conserve D6/A2.
EnigmeLevier
    move.l Enigme,d0
    beq.s .fin
    move.l d0,a0
    lea Levier,a1
    tst.w Couleur
    beq.s .pose
    lea 120(a1),a1
.pose
    move.w 10(a0),d0
    lsr.w #4,d0
    move.w 12(a0),d1
    lsr.w #4,d1
    sub.w #12,d1
    movem.l d6/a2,-(sp)
    bsr PetitActeur
    movem.l (sp)+,d6/a2
.fin
    rts

; Trésor D6. Z=0 s'il faut le cacher ; A1 devient la clé au besoin.
; Détruit D0.
ImageCle
    tst.l Enigme
    beq.s .montre
    cmp.w #2,d6
    bne.s .montre
    lea Cle,a1
    move.w RestaureCle,d0
    beq.s .montre
    cmp.w #FinCle,d0
    bhs.s .montre
    and.w #4,d0
    rts
.montre
    moveq #0,d0
    rts

; Z=0 et A1 = douze lettres pour la frise. Détruit D0.
TexteEnigme
    tst.l Enigme
    beq.s .rien
    tst.w PorteCle
    bne.s .portee
    lea TexteLevier(pc),a1
    tst.w PresLevier
    rts
.portee
    lea TextePose(pc),a1
    tst.w PresLevier
    bne.s .fin
    lea TextePorte(pc),a1
    move.w Sol,d0
    cmp.w PorteY,d0
    bne.s .oui
    moveq #3,d0
    and.w Butin,d0
    cmp.w #3,d0
    beq.s .oui
    lea TexteGemmes(pc),a1
.oui
    moveq #1,d0
.fin
    rts
.rien
    moveq #0,d0
    rts
TexteLevier dc.b "STRIKE LEVER"
TextePose   dc.b "FIRE TO DROP"
TextePorte  dc.b "KEY TO GATE "
TexteGemmes dc.b " GEMS FIRST "
    even

    section data
TuilesSol incbin "out/enigmes.bin"
Levier equ TuilesSol+480
Cle equ TuilesSol+720
    section bss
EnigmeVars
Enigme ds.l 1                ; fiche de la salle, zéro ailleurs
Couleur ds.w 1               ; 0 rouge solide, 1 bleu solide
PorteCle ds.w 1
FeuPose ds.w 1
RestaureCle ds.w 1           ; pas avant le retour d'une clé posée
ClePosee ds.w 1
LevierPris ds.w 1
PresLevier ds.w 1
RefaitSols ds.w 1
FinEnigme
FondsSols ds.w 3*12*16
    section text
