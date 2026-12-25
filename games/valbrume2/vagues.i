; Final de Deep Throne. Chaque gemme prise appelle une vague de garde.
; Verrou retient la herse jusqu'à la fin de la troisième. RazTerre le
; remet à zéro à l'entrée de chaque salle, VagueDebut l'arme pour celle-ci.
; Un adversaire touché une seule fois quitte la salle : ce qui reste à
; l'écran est ce qui reste à battre. Le butin sert de file d'attente.
; Tous les points d'appel conservent les registres.
SalleVagues equ 19
Repit equ 25                    ; pas entre deux vagues
Annonce equ 64                  ; clignotement inoffensif avant l'attaque
; Avec l'entrée par le bout opposé, cette marge autour du poste laisse
; toujours au moins 48 pixels entre Bram et un garde du même étage.
PlaceVague equ 10*16

VagueDebut
    cmp.w #SalleVagues,Etape
    bne.s .fin
    clr.w VagueNo
    clr.w VagueReste
    clr.w VaguePause
    clr.w VagueDelai
    clr.w VagueFete
    ; Le plan a déjà fait charger les poses de l'archer. Vider les fiches.
    clr.w Crabes+8
    clr.w Crabes+12+8
    clr.w Archer
    clr.w Archer+8
    move.w #1,Verrou
.fin
    rts

VaguePas
    cmp.w #SalleVagues,Etape
    beq.s .salle
    rts
.salle
    movem.l d0-d4/a0-a3,-(sp)
    tst.w VagueFete
    beq.s .etat
    subq.w #1,VagueFete
.etat
    tst.w VagueReste
    bne.s .combat
    ; Une gemme prise pendant une vague attend ici son tour.
    move.w Butin,d0
    moveq #0,d1
    moveq #2,d2
.gemme
    lsr.w #1,d0
    bcc.s .suivante
    addq.w #1,d1
.suivante
    dbra d2,.gemme
    cmp.w VagueNo,d1
    bls .fin
    addq.w #1,VaguePause
    cmp.w #Repit,VaguePause
    blo .fin
    clr.w VaguePause
    bsr LanceVague
    bra .fin
.combat
    tst.w VagueDelai
    beq.s .contacts
    subq.w #1,VagueDelai
    cmp.w #Annonce/2,VagueDelai
    bne .fin
    move.w #760,Note
    move.w #14,Duree
    bra .fin
.contacts
    moveq #0,d2
    move.w VagueReste,d3
    move.w d3,d4
    lea Crabes,a2
    bsr.s Touche
    lea Crabes+12,a2
    moveq #1,d2
    bsr.s Touche
    lea Archer,a2
    moveq #2,d2
    bsr.s Touche
    cmp.w d3,d4
    beq.s .fin
    move.w d3,VagueReste
    btst #2,d4
    beq.s .solde
    btst #2,d3
    bne.s .solde
    ; La corde et le trait disparaissent avec le tireur.
    clr.w Archer
    clr.w FlecheX
    clr.w Tension
.solde
    tst.w d3
    bne.s .fin
    moveq #100,d0
    bsr RangBonus
    cmp.w #3,VagueNo
    beq.s .victoire
    move.w #126,Note
    move.w #18,Duree
    bra.s .fin
.victoire
    ; Le gardien prend la relève. Lui seul ouvre la herse.
    move.w #8,Tintement
.fin
    movem.l (sp)+,d0-d4/a0-a3
    rts

; A2 = fiche, D2 = son bit, D3 = ceux qui restent. Un coup, un rebond
; ou une élimination comptent tous. La fiche est libérée aussitôt.
Touche
    btst d2,d3
    beq.s .fin
    tst.w 8(a2)
    beq.s .compte
    ; Retourné par une parade, il reste sur le dos : à Bram de l'achever.
    tst.w 10(a2)
    ble.s .fin
.compte
    bclr d2,d3
    clr.w 8(a2)
.fin
    rts

LanceVague
    move.w VagueNo,d0
    addq.w #1,VagueNo
    mulu #12,d0
    lea OrdreVagues(pc),a1
    adda.w d0,a1
    move.w (a1)+,d3
    move.w d3,VagueReste
    move.w (a1)+,d4
    lea Crabes,a2
    bsr PoseGarde
    btst #1,d3
    beq.s .archer
    lea Crabes+12,a2
    bsr PoseGarde
.archer
    btst #2,d3
    beq.s .annonce
    ; Au centre d'un groupe de seize pixels, comme toutes les sentinelles.
    move.w #80*16,d0
    move.w BramX,d1
    cmp.w #144*16,d1
    bhi.s .poste
    move.w #92*16,d2
    sub.w BramY,d2
    add.w #21*16,d2
    cmp.w #42*16,d2
    bhi.s .poste
    move.w #192*16,d0
.poste
    lea Archer,a2
    move.w d0,(a2)
    clr.w 2(a2)
    move.w d0,4(a2)
    move.w d0,6(a2)
    move.w #92*16,8(a2)
    move.w #Annonce,10(a2)
    move.w #40,Recharge
    clr.w Tension
    clr.w FlecheX
    bsr OrienteArc
.annonce
    move.w #Annonce,VagueDelai
    move.w #900,Note
    move.w #22,Duree
    rts

; A1 = deux postes possibles, A2 = fiche, D4 = vitesse. Le second poste
; est à un autre étage : Bram ne peut pas être près des deux à la fois.
PoseGarde
    lea Postes(pc),a3
    move.w (a1)+,d0
    move.w (a1)+,d1
    lea (a3,d0.w),a0
    move.w 4(a0),d2
    sub.w BramY,d2
    add.w #21*16,d2
    cmp.w #42*16,d2
    bhs.s .pose
    move.w (a0),d2
    sub.w #PlaceVague,d2
    cmp.w BramX,d2
    bgt.s .pose
    move.w 2(a0),d2
    add.w #PlaceVague,d2
    cmp.w BramX,d2
    blt.s .pose
    lea (a3,d1.w),a0
.pose
    move.w (a0)+,d0
    move.w (a0)+,d1
    move.w d0,4(a2)
    move.w d1,6(a2)
    move.w (a0),8(a2)
    move.w #Annonce,10(a2)
    ; Entrer par le bout le plus éloigné de Bram.
    move.w d0,(a2)
    move.w d4,2(a2)
    add.w d1,d0
    lsr.w #1,d0
    cmp.w BramX,d0
    blt.s .fin
    move.w d1,(a2)
    neg.w 2(a2)
.fin
    rts

; Adversaires, vitesse, puis deux couples de postes.
OrdreVagues
    dc.w 1,12,18,0,0,0
    dc.w 3,10,18,6,24,0
    dc.w 7,12,12,0,18,6
; Bornes et étage. Aucun poste ne couvre le départ ni un palier d'échelle.
Postes
    dc.w 118*16,168*16,176*16
    dc.w 205*16,244*16,176*16
    dc.w 99*16,153*16,134*16
    dc.w 191*16,243*16,134*16
    dc.w 154*16,212*16,92*16

; D0 = temps de retrait non nul. Z=0 si la silhouette doit rester cachée.
; Les patrouilles clignotent pendant les 24 derniers pas et tant que
; Bram occupe la place. Les gardes du trône gardent leur annonce commune.
Clignote
    cmp.w #SalleVagues,Etape
    beq.s .garde
    cmp.w #24,d0
    bhi.s .cache
    move.w TempsPlage,d0
    and.w #4,d0
    rts
.garde
    cmp.w #Annonce,d0
    bhi.s .cache
    not.w d0
    and.w #4,d0
    rts
.cache
    moveq #1,d0
    rts

; Z=0 et A1 = douze lettres pour la frise, Z=1 hors des vagues.
TexteVague
    cmp.w #SalleVagues,Etape
    bne.s .rien
    lea TexteOuvert(pc),a1
    tst.w VagueFete
    bne.s .oui
    move.w VagueReste,d0
    beq.s .rien
    tst.w VagueDelai
    beq.s .compte
    move.w VagueNo,d0
    subq.w #1,d0
    bra.s .choix
.compte
    moveq #2,d1
    moveq #2,d2
.bit
    lsr.w #1,d0
    bcc.s .vide
    addq.w #1,d1
.vide
    dbra d2,.bit
    move.w d1,d0
.choix
    mulu #12,d0
    lea TextesVague(pc),a1
    adda.w d0,a1
.oui
    moveq #1,d0
    rts
.rien
    moveq #0,d0
    rts
TextesVague
    dc.b "  WAVE ONE  ","  WAVE TWO  "," LAST WAVE  "
    dc.b "  ONE LEFT  ","  TWO LEFT  "," THREE LEFT "
TexteOuvert
    dc.b " GATE OPENS "
    even

    ; Ouvrir data avant bss : les tests numérotent les sections dans
    ; l'ordre texte, données, réserve.
    section data
    section bss
VagueNo ds.w 1                  ; vagues déjà lancées
VagueReste ds.w 1               ; bits 0 et 1 scarabées, bit 2 archer
VaguePause ds.w 1
VagueDelai ds.w 1
VagueFete ds.w 1
    section text
