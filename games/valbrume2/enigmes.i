; Salles à énigme. Un levier échange les sols rouges et bleus, et la porte
; attend une clé. Bram la porte au-dessus de lui : il ne frappe plus et ne
; grimpe plus aux échelles. Feu la pose, haut et feu la lancent sur le sol
; du dessus, droit au-dessus de lui ou un peu devant. Elle revient à sa place au bout de
; dix secondes, après un choc, ou si le sol qui la porte disparaît.
; Les sols sont peints dans le paysage au changement de couleur, puis
; recopiés une fois sur chaque page : aucun coût pendant le jeu ordinaire.
; Fiche, voir campagne.rb : 0 salle, 2 trésor de la clé, 6 x et y de la
; clé, 10 x et y du levier au seizième, puis trois sols de douze octets,
; hauteur en mémoire, hauteur, couleur, adresse écran, mot libre.
    include "out/enigmes.i"
DureeCle equ 500
DureeVol equ 24
HauteurVol equ 66*16         ; un étage, jamais deux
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
    ; FondsSols survit à la remise à zéro. En cas de reprise, repartir
    ; du fond nu sauvegardé, même si les sols bleus étaient visibles.
    tst.b MemeSalle
    bne.s .repeint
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
.repeint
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
    tst.w VolCle
    bne CleVole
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
    move.w Sol,d0
    beq.s .enVol
    move.w d0,AppuiCle
.enVol
    btst #7,Front+1
    beq.s .garde
    btst #0,Direction+1
    bne LanceCle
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

; Haut et feu, au sol ou au début d'un saut. Chercher un sol au-dessus du
; dernier appui, à zéro, 16, 32 puis 48 pixels devant Bram. Sans lui, la
; clé retombe sur l'étage de Bram, ou rentre s'il n'y a que du vide.
LanceCle
    move.w BramX,d3
    moveq #3,d4
.essai
    bsr SolDessus
    bne.s .part
    moveq #16,d0
    lsl.w #4,d0
    tst.w Regard
    beq.s .devant
    neg.w d0
.devant
    add.w d0,d3
    cmp.w #16*16,d3
    blo.s .rate
    cmp.w #303*16,d3
    bhi.s .rate
    dbra d4,.essai
.rate
    move.w BramX,d3
    moveq #0,d5
    bsr SolMeme
    beq RendCle
.part
    move.l a1,VolSol
    move.w (a1),VolHaut
    move.w (a4),VolX0
    move.w 2(a4),VolY0
    asr.w #4,d3
    move.w d3,VolX1
    move.w (a1),d0
    asr.w #4,d0
    sub.w #27,d0
    move.w d0,VolY1
    move.w #DureeVol,VolCle
    clr.w PorteCle
    clr.w ClePosee
    st FeuPose
    ; Le geste du lancer ne touche pas le levier.
    bclr #7,Front+1
    bclr #7,Direction+1
    move.w #304,d0
    bsr Long
    st LevierPris
    move.w #240,Note
    move.w #12,Duree
    rts

; D3 = abscisse. Z=0 et A1 = hauteur du sol le plus proche au-dessus de
; l'appui. Détruit D0-D2/A0.
SolDessus
    move.l Solides,a0
    move.w #HauteurVol+1,d2
.sol
    move.w (a0)+,d0
    beq.s .fin
    move.w (a0)+,d1
    cmp.w d0,d3
    blt.s .suite
    cmp.w d1,d3
    bgt.s .suite
    move.w AppuiCle,d0
    sub.w (a0),d0
    cmp.w #12*16,d0
    blt.s .suite
    cmp.w d2,d0
    bge.s .suite
    move.w d0,d2
    move.l a0,a1
.suite
    addq.l #2,a0
    bra.s .sol
.fin
    cmp.w #HauteurVol+1,d2
    rts

; Le sol de l'appui lui-même. Mêmes conventions.
SolMeme
    move.l Solides,a0
.sol
    move.w (a0)+,d0
    beq.s .fin
    move.w (a0)+,d1
    cmp.w d0,d3
    blt.s .suite
    cmp.w d1,d3
    bgt.s .suite
    move.w AppuiCle,d0
    cmp.w (a0),d0
    beq.s .oui
.suite
    addq.l #2,a0
    bra.s .sol
.oui
    move.l a0,a1
    moveq #1,d0
.fin
    rts

; La clé monte, passe devant le sol et se pose. A4 = trésor, A5 = fiche.
CleVole
    subq.w #1,VolCle
    beq.s .arrive
    moveq #DureeVol,d0
    sub.w VolCle,d0          ; temps écoulé
    move.w VolX1,d1
    sub.w VolX0,d1
    muls d0,d1
    divs #DureeVol,d1
    add.w VolX0,d1
    move.w d1,(a4)
    move.w VolY1,d1
    sub.w VolY0,d1
    muls d0,d1
    divs #DureeVol,d1
    add.w VolY0,d1
    mulu VolCle,d0           ; flèche de quatorze pixels
    divu #10,d0
    sub.w d0,d1
    move.w d1,2(a4)
    rts
.arrive
    move.l VolSol,a0
    move.w (a0),d0
    cmp.w VolHaut,d0
    bne.s RendCle
    move.w VolX1,(a4)
    move.w VolY1,2(a4)
    st ClePosee
    move.w #DureeCle,RestaureCle
    move.w #430,Note
    move.w #8,Duree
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
    lea TexteLance(pc),a1
    btst #6,TempsPlage+1
    bne.s .oui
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
TexteLance  dc.b "UP+FIRE TOSS"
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
AppuiCle ds.w 1              ; dernier étage de Bram, clé en main
VolCle ds.w 1                ; pas restants du lancer
VolSol ds.l 1                ; hauteur du sol visé, en mémoire
VolHaut ds.w 1
VolX0 ds.w 1
VolY0 ds.w 1
VolX1 ds.w 1
VolY1 ds.w 1
RefaitSols ds.w 1
FinEnigme
FondsSols ds.w 3*12*16
    section text
