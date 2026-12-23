; Valbrume. Un vétéran, une seule rondache. Les autres fiches gardent
; leur comportement habituel et l'archer n'a jamais d'arme de contact.
RondacheG equ 7
PrevoitG dc.w 0
PrimesVague dc.w 0
GardeBrisee dc.w 0

SansBlessure
    addq.w #1,SansFaute
    move.w #5,Ruban
    move.w #54,DelaiRuban
    move.w #500,d0
    bra Renom

; D0 et D2 restent les dégâts et le sens si le coup passe. Le vétéran
; peut couvrir un seul coup de face. Varier la hauteur, charger ou passer
; dans son dos brise la garde et donne droit à la prime.
PareVeteran
    cmp.w #RondacheG,ModeG(a5)
    bne.s .lourd
    cmp.w #2,Capitaine
    bne .face
    ; Briser le signal avec le coup opposé. Une charge ou un plongeon
    ; traverse aussi la garde, mais laisse venir l’artificier.
    move.w Etat,d1
    cmp.w #18,d1
    blo .face
    cmp.w #19,d1
    bhi .face
    add.w PoseG(a5),d1
    ; Pied (18) + sabre haut = remontant (19) + sabre bas.
    cmp.w #18+SabreHaut,d1
    beq.s .coupe
    cmp.w DirG(a5),d2
    bne .passe
    tst.w FoudrePrete
    bne .passe
    bra .pare
.coupe
    tst.w Artificier
    beq.s .brise
    move.w #1,FaitLieu
.brise
    move.w #8,Gel
    clr.w Archer+VieG
    clr.w Archer+ModeG
    clr.w Artificier
    bra .passe
.lourd
    ; Pince refermée pendant l'armé rapide. La botte, le dos et
    ; la masse chargée gardent leur efficacité contre la carapace.
    tst.w Port
    beq .passe
    cmpa.l #Bande+TailleG,a5
    bne.s .chef
    cmp.w #1,ModeG(a5)
    bne .passe
    cmp.w #3,BotteG(a5)
    bne .passe
    cmp.w #12,TempsG(a5)
    blo .face
    bra .passe
.chef
    ; Pendant l'armé lourd du capitaine, le fer protège encore
    ; son torse. Au contact et pendant la récupération il est ouvert.
    tst.w Capitaine
    beq .passe
    cmpa.l #Bande,a5
    bne .passe
    cmp.w #1,ModeG(a5)
    bne .passe
    cmp.w #2,BotteG(a5)
    bne .passe
    cmp.w #34,TempsG(a5)
    bhs .passe
.face
    cmp.w DirG(a5),d2
    bne .passe
    tst.w FoudrePrete
    bne .passe
    move.w Etat,d1
    cmp.w #4,d1
    beq.s .pare
    cmp.w #27,d1
    blo .passe
    cmp.w #29,d1
    bhi .passe
.pare
    tst.w Port
    bne.s .choc
    ; La rondache dévie le troisième estoc. Le vétéran riposte
    ; avec un lourd lisible et respecte les créneaux de ses alliés.
    move.w #1,ModeG(a5)
    clr.w TempsG(a5)
    move.w #2,ChoixG(a5)
    jsr ArmeG
    move.w DirG(a5),d2
.choc
    move.w #3,Gel
    move.w #4,Bruit
    move.w #11,Ruban
    move.w #32,DelaiRuban
    clr.w Serie
    clr.w DureeSerie
    move.w d2,d0
    muls #14,d0
    add.w (a5),d0
    move.w d0,ChocX
    move.w #161,ChocY
    move.w #6,TeinteChoc
    jsr NoteChoc
    moveq #1,d0
    rts
.passe
    cmp.w d0,d0
    rts

; Les deux estocs neutres successifs sont un indice, pas une immunité.
; L'écu s'abaisse de lui-même et ne peut pas être relevé en boucle.
ObserveBram
    cmpa.l #Bande,a5
    bne .fin
    ; Au-delà du premier niveau, le premier sabre de chaque rencontre
    ; sait parer, sur la côte comme dans la vallée. Le capitaine garde
    ; sa propre seconde garde.
    tst.w Difficulte
    beq.s .lieux
    ; Ni le lancier, qui n'a pas de rondache, ni la seconde garde.
    btst #0,Assauts
    bne .fin
    cmp.w #2,Capitaine
    bne.s .commun
    rts
.lieux
    tst.w Port
    beq.s .terre
    cmp.w #1,Capitaine
    bne .fin
    bra.s .commun
.terre
    tst.w Epreuve
    beq.s .recit
    cmp.w #Arene,Epreuve
    bne .fin
    tst.w VeteranArene
    bne.s .commun
    bra .fin
.recit
    cmp.w #4,Secteur
    bne.s .pont
    cmp.w #1,Vague
    beq.s .commun
    cmp.w #4,Vague
    beq.s .commun
.pont
    cmp.w #1,Secteur
    beq.s .dernier
    cmp.w #3,Secteur
    blo.s .fin
.dernier
    cmp.w #5,Vague
    bne.s .fin
.commun
    move.w PrevoitG,d0
    clr.w PrevoitG
    ; Les trois estocs comptent, celui de l'avant compris.
    move.w Etat,d1
    sub.w #27,d1
    cmp.w #2,d1
    bhi.s .fin
    tst.w d0
    bne.s LeveRondache
    ; Au troisième niveau, la garde monte dès le premier estoc.
    cmp.w #Facile,Difficulte
    beq.s LeveRondache
    move.w #50,PrevoitG
    ; Le capitaine retient un estoc plus longtemps que les gardes.
    tst.w Port
    beq.s .fin
    move.w #88,PrevoitG
.fin
    rts
LeveRondache
    move.w #RondacheG,ModeG(a5)
    ; La lame en travers du marin utilise sa propre banque de poses.
    move.w #32,PoseG(a5)
    tst.w Port
    beq.s .ruban
    move.w #6,PoseG(a5)
.ruban
    move.w #11,Ruban
    move.w #42,DelaiRuban
    rts

AttendVeteran
    tst.w Port
    bne.s AvanceGarde
    addq.w #1,TempsG(a5)
    cmp.w #42,TempsG(a5)
    blo.s .fin
    clr.w ModeG(a5)
    clr.w PoseG(a5)
    clr.w TempsG(a5)
.fin
    rts

; D1 = distance. La garde avance à pas comptés, sans se retourner.
; Après la fenêtre de rupture, réutiliser la préparation et les
; créneaux de l'escrime normale, y compris face au second du capitaine.
AvanceGarde
    addq.w #1,TempsG(a5)
    cmp.w #DelaiRenfortPhare,TempsG(a5)
    bhs.s .arme
    cmp.w #34,d1
    bls.s .fin
    cmp.w DirG(a5),d2
    bne.s .fin
    add.w d2,(a5)
.fin
    rts
.arme
    clr.w TempsG(a5)
    move.w #1,ModeG(a5)
    move.w #4,PoseG(a5)
    ; Une garde expirée au phare annonce toujours un coup haut.
    tst.w Capitaine
    beq.s .choix
    clr.l Scores
    clr.l Scores+4
    clr.w ChoixG(a5)
.choix
    jmp ArmeG

; Prime à la première riposte, interruption d'un lourd ou ouverture de
; garde. La première rupture reste payée après une interruption.
; A5 est encore la cible d'origine. Conserver D0 (dégâts) et D2 (sens).
PrimeTechnique
    tst.w Couronne
    bne .fin
    cmpa.l #Archer,a5
    bne.s .sabre
    cmp.w #30,Etat
    bne .fin
    tst.w RiposteArc
    bne .prime
    ; Sauter la flèche et atteindre l'archer en plongeant.
    btst #4,PrimesVague+1
    beq .fin
    bra .prime
.sabre
    move.w ModeG(a5),d1
    cmp.w #6,d1
    beq .prime
    cmp.w #RondacheG,d1
    bne.s .lourd
    cmp.w #2,Capitaine
    bne.s .garde
    tst.w Artificier
    bne.s .garde
    move.w #27,Bruit
.garde
    ; Une ouverture par vague, même si une interruption a déjà payé.
    ; Le bit de la cible reste le témoin du défi DUEL.
    tst.w GardeBrisee
    bne .fin
    st GardeBrisee
    ; À la porte, désarmer la sentinelle confère la foudre.
    tst.w Port
    bne.s .primeGarde
    cmp.w #4,Secteur
    bne.s .primeGarde
    cmp.w #1,Vague
    bne.s .primeGarde
    move.w #1,FaitLieu
    move.w #1,FoudrePrete
.primeGarde
    bset #0,PrimesVague+1
    bra.s .paie
.lourd
    cmp.w #1,d1
    bne.s .fin
    cmp.w #2,BotteG(a5)
    bne.s .fin
    cmp.w #34,TempsG(a5)
    bhs.s .fin
.prime
    cmpa.l #Archer,a5
    bne.s .poste
    tst.w Port
    bne.s .poste
    cmp.w #2,Secteur
    bne.s .poste
    move.w #1,FaitLieu
.poste
    move.l a5,d1
    sub.l #Bande,d1
    lsr.w #4,d1
    bset d1,PrimesVague+1
    beq.s .paie
.fin
    rts
.paie

PrimeAdresse
    addq.w #1,Exploits
    move.w d0,-(sp)
    move.w #400,d0
    bsr Renom
    move.w (sp)+,d0
    move.w #10,Ruban
    move.w #46,DelaiRuban
.fin
    rts
