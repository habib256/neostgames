; Le lanceur garde les objets du dernier seuil, sans adresse relogeable.
; Les dalles fragiles sont neuves. Les clés non utilisées retournent
; à leur origine si le joueur décide de repartir de la porte.
NoteSeuil
    move.l Partage,a0
    lea 24(a0),a1
    move.w SauveAngle,(a1)+
    move.w SauveCote,(a1)+
    move.w Niveau,(a1)+
    move.w Couleur,(a1)+
    move.w Butin,(a1)+
    move.w Chutes,(a1)+
    move.l Chrono,(a1)+
    lea Portail,a0
    move.w #(FinObjets-Portail)/2-1,d0
.copie
    move.w (a0)+,(a1)+
    dbra d0,.copie
    move.w #DitSauve,d0
    bra Previent

ReprendSeuil
    move.l Partage,a0
    tst.w 22(a0)
    beq.s .depart
    clr.w 22(a0)
    lea 24(a0),a1
    move.w (a1)+,SauveAngle
    move.w SauveAngle,Angle
    move.w (a1)+,SauveCote
    move.w SauveCote,Cote
    move.w SauveCote,Appui0
    move.w (a1)+,d7
    move.w (a1)+,Couleur
    move.w (a1)+,Butin
    move.w (a1)+,Chutes
    move.l (a1)+,Chrono
    lea Portail,a0
    move.w #(FinObjets-Portail)/2-1,d0
.copie
    move.w (a1)+,(a0)+
    dbra d0,.copie
    lea Cles,a0
    moveq #NbCles-1,d1
.cle
    cmp.w #3,10(a0)
    beq.s .suite
    bsr RentreCle
.suite
    lea 14(a0),a0
    dbra d1,.cle
    bra.s .neige
.depart
    bsr NoteSeuil
    clr.w DureeAvis
    rts
.neige
    ; Reconstituer les passes au chargement, avant la première image.
    move.w #13,Porte
    move.w #21*384,Cote
    move.w d7,-(sp)
.passe
    move.w (sp),d0
    cmp.w Niveau,d0
    bhi.s .gele
    tst.l PasseSuite
    beq.s .pret
.gele
    bsr Gele
    bra.s .passe
.pret
    addq.l #2,sp
    clr.w Porte
    move.w SauveCote,Cote
    bsr CadreSeuil
    moveq #DitSauve,d0
    bra Previent

; Reprise et rappel abrégé. Le seuil doit être visible dès le premier
; pas de jeu, même si la caméra descendait de plusieurs étages.
CadreSeuil
    move.w Cote,d0
    sub.w #44*16,d0
    bpl.s .cadre
    moveq #0,d0
.cadre
    move.w d0,CameraFine
    rts

; Le premier appui sur la corniche enregistre un point sûr au levier.
Balcon
    move.w #25*384,SauveCote
    move.w #7*1024,SauveAngle
    bsr NoteSeuil
    moveq #DitPalier,d0
    bsr Previent
    bra Suivi

; Échap n'engage la lecture de la disquette qu'après confirmation.
; Retour sur place, au dernier appui (R), ou à la base (N).
MenuLocal
    jsr YmMuet
    lea LocalTexte(pc),a0
    bsr TracePause
    st Suspendu
.libere
    stop #$2300
    tst.b Touches+1
    bne.s .libere
    tst.b Manche
    bmi.s .libere
.attend
    stop #$2300
    tst.b Touches+1
    bne.s .quitte
    tst.b Touches+$31
    bne.s .neuf
    tst.b Touches+$13
    bne.s .palier
    move.b Touches+$19,d0
    or.b Touches+$39,d0
    or.b Manche,d0
    bpl.s .attend
    bra.s .rend
.palier
    bsr Rappelle
    bra.s .rend
.quitte
    st Retour
    bra.s .rend
.neuf
    ; Avant la première neige, les dalles fragiles et les leviers ont
    ; changé le plan de jeu mais pas les dessins. Réutiliser la pierre.
    cmp.w #1,Niveau
    beq.s .depart
    bsr RetirePause
    lea BaseTexte(pc),a0
    bsr TracePause
    clr.l PasseSuite
    ; La projection remplace chaque octet des deux banques et emprunte
    ; la place des motifs en miroir, à refaire avant de rendre la main.
    bsr PreparePilier
    bsr PrepareDalles
    bsr PrepareEnvers
.depart
    bsr Recommence
    bsr ReprendSeuil
    move.w #-1,Temoin
    move.w #-1,Annonce
.rend
    stop #$2300
    move.b Touches+$19,d0
    or.b Touches+$39,d0
    or.b Touches+$13,d0
    or.b Touches+$31,d0
    or.b Manche,d0
    bmi.s .rend
    clr.w Suspendu
    bra RetirePause
LocalTexte dc.b " FIRE PLAY  R RETRY  N NEW  ESC TO PORT",0
BaseTexte dc.b "          RESETTING THE TOWER",0
    even

; Fissure au milieu du nez visible, longue de deux à huit pixels.
; Appel après Bloc. D3-D4 sont sauvegardés par Face1.
Fissure
    move.w Y0,d0
    sub.w #Haut,d0
    cmp.w #Lignes_-8,d0
    bhi.s .fin
    add.w #Haut,d0
    mulu #160,d0
    move.w X0,d1
    add.w X1,d1
    lsr.w #1,d1
    cmp.w #319,d1
    bhi.s .fin
    cmp.w #48,d1
    bhs.s .centre
    move.l Paroi,a0           ; la fissure atteint la marge gauche
    clr.l (a0)
.centre
    move.w d1,d2
    lsr.w #4,d1
    lsl.w #3,d1
    add.w d1,d0
    move.l Dos,a0
    adda.w d0,a0
    and.w #15,d2
    move.w #$8000,d1
    lsr.w d2,d1
    move.w #190,d0
    sub.w Fente,d0
    lsr.w #3,d0
    addq.w #2,d0
.ligne
    or.w d1,(a0)
    or.w d1,2(a0)
    or.w d1,4(a0)
    lea 160(a0),a0
    dbra d0,.ligne
.fin
    rts

Apparition
    cmp.w #26*384,Cote
    blo.s .fin
    btst #7,Temps+1
    beq.s .fin
    move.l Paroi,a0           ; la silhouette recouvre la marge droite
    clr.l (a0)
    move.l Dos,a0
    lea 34*160+144(a0),a0
    lea ProfilEira(pc),a1
    move.w (a1)+,d1
.ligne
    move.w (a1)+,d0
    not.w d0
    and.w d0,(a0)
    and.w d0,2(a0)
    and.w d0,4(a0)
    not.w d0
    or.w d0,6(a0)
    lea 160(a0),a0
    dbra d1,.ligne
.fin
    rts
ProfilEira incbin "out/silhouette.bin"
