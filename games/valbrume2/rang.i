; Rang par salle, total de la partie et reprise dans la session. Rien
; n'est écrit sur la disquette. Les points d'entrée appelés par les
; autres fichiers conservent tous les registres.
; Pénalité : une par palier de temps dépassé (2, 3 et 5 fois le trajet
; de référence), une par choc ou chute. Deux contres au plus en rachètent
; chacun une. Une blessure interdit le S.
; Chaque salle vaut au plus 250 points, primes comprises.
ContresMax equ 5
BonusMax equ 400               ; trois vagues à 100 et une course à 100
TotalMax equ 10000

RangDebut
    clr.w RangTemps
    clr.w RangChocs
    clr.w RangContres
    clr.w RangPrime
    move.w Etape,Reprise
    addq.w #1,Reprise
    rts

RangPas
    cmp.w #60000,RangTemps
    bhs.s .fin
    addq.w #1,RangTemps
.fin
    rts

; Un choc ou une chute. Borné à l'affichage sur deux chiffres.
RangTouche
    cmp.w #99,RangChocs
    bhs.s .fin
    addq.w #1,RangChocs
.fin
    rts

RangContre
    cmp.w #ContresMax,RangContres
    bhs.s .fin
    addq.w #1,RangContres
.fin
    rts

; D0.W = points non signés, plafonnés pour la salle entière.
RangBonus
    move.l d0,-(sp)
    add.w RangPrime,d0
    bcs.s .plein
    cmp.w #BonusMax,d0
    bls.s .pose
.plein
    move.w #BonusMax,d0
.pose
    move.w d0,RangPrime
    move.l (sp)+,d0
    rts

; Suite vient d'être choisie. Compter la salle une seule fois et viser
; la suivante, même si le joueur quitte depuis le col.
RangSortie
    movem.l d0-d2/a0-a1,-(sp)
    move.w Etape,d0
    add.w d0,d0
    lea RangReperes(pc),a0
    move.w (a0,d0.w),d1
    move.w RangChocs,d2
    move.w d1,d0
    add.w d0,d0
    cmp.w RangTemps,d0
    bhs.s .temps
    addq.w #1,d2
    add.w d1,d0
    cmp.w RangTemps,d0
    bhs.s .temps
    addq.w #1,d2
    add.w d1,d0
    add.w d1,d0
    cmp.w RangTemps,d0
    bhs.s .temps
    addq.w #1,d2
.temps
    move.w RangContres,d0
    cmp.w #2,d0
    bls.s .rachat
    moveq #2,d0
.rachat
    sub.w d0,d2
    bpl.s .bas
    moveq #0,d2
.bas
    cmp.w #3,d2
    bls.s .choc
    moveq #3,d2
.choc
    tst.w d2
    bne.s .note
    tst.w RangChocs
    beq.s .note
    moveq #1,d2
.note
    move.w d2,RangSalle
    jsr Medailles
    move.w RangTemps,RangDuree
    move.w RangChocs,RangCoups
    st RangMontre
    add.w d2,d2
    lea RangPoints(pc),a0
    move.w (a0,d2.w),d0
    move.w RangContres,d1
    mulu #10,d1
    add.w d1,d0
    ; Transformer la prime de retour en 0..50. Les trois vagues
    ; comptent dans le rang du gardien, à ne pas additionner trois fois.
    move.w RangPrime,d1
    cmp.w #19,Etape
    bne.s .course
    sub.w #300,d1
    bcc.s .course
    clr.w d1
.course
    lsr.w #1,d1
    add.w d1,d0
    ; Un S très rapide peut aussi atteindre le maximum dans les
    ; salles sans course. Le temps de référence admet 25 % de marge.
    tst.w RangSalle
    bne.s .borne
    lea RangReperes(pc),a0
    move.w Etape,d1
    add.w d1,d1
    move.w (a0,d1.w),d1
    mulu #5,d1
    lsr.l #2,d1
    cmp.w RangTemps,d1
    blo.s .borne
    move.w #250,d0
.borne
    cmp.w #250,d0
    bls.s .ajoute
    move.w #250,d0
.ajoute
    add.w RangTotal,d0
    cmp.w #TotalMax,d0
    bls.s .total
    move.w #TotalMax,d0
.total
    move.w d0,RangTotal
    move.w Suite,d1
    addq.w #1,d1
    cmp.w #21,d1
    blo.s .reprise
    beq.s .col
    ; Reste la montée : montee/aube.i tient le total et le record.
    clr.w RangMontre
    bra.s .reprise
.col
    moveq #11,d1
.reprise
    move.w d1,Reprise
    jsr SortieDefi
    movem.l (sp)+,d0-d2/a0-a1
    rts

; Avant Debarque. L'or n'est acquis qu'en arrivant par la mer (Etat 2).
; DepartCrique vaut 1 quand le menu reprend la crique en cours.
RangRivage
    cmp.w #1,DepartCrique
    beq.s RangFin
    bsr.s RangNeuf
    cmp.w #2,Etat
    bne.s RangFin
    movem.l d0-d1,-(sp)
    move.w Pieces,d0
    ; Or, maîtrise des réceptions et temps. Le pire trajet ne
    ; coûte jamais de points dans les chapitres suivants.
    move.w #10000,Maximum
    move.w Surfs,d1
    mulu #10,d1
    add.w d1,d0
    move.w #10000,d1
    sub.w Chrono,d1
    bcs.s .plafond
    lsr.w #2,d1
    add.w d1,d0
.plafond
    cmp.w #2000,d0
    bls.s .or
    move.w #2000,d0
.or
    move.w d0,RangTotal
    movem.l (sp)+,d0-d1
    rts
RangNeuf
    move.w #8000,Maximum
    clr.w RangTotal
    clr.w RangMontre
RangFin
    rts

; Durée en pas de 20 ms du trajet rejoué par test_parcours.rb.
RangReperes
    dc.w 940
    dc.w 465,685,570,855,1400,470,765,1380,1100
    dc.w 670,1480,635,785,695,925,1540,1180,685,2400
RangPoints dc.w 210,155,100,45
RangLettres dc.b 'SABC'
Bilan dc.b 'RANK A      T 000   HITS 00   TOTAL 0000',0
    even

; Le bilan de la salle quittée s'inscrit pendant que la vue suivante est
; préparée, sur la bande des conseils. PrepareSalle le recopie sur la
; seconde page. Trois secondes plus tard, AfficheGeste rend la bande.
AfficheRang
    tst.w RangMontre
    beq RangFin
    cmp.w #4,Etat
    bne RangFin
    tst.w TempsPlage
    beq.s .ecrit
    cmp.w #150,TempsPlage
    blo RangFin
    clr.w RangMontre
    move.w #2,RestaureAide
    rts
.ecrit
    lea Bilan(pc),a0
    lea RangTexte,a1
    bsr CopieTexte
    move.w RangSalle,d0
    lea RangLettres(pc),a0
    move.b (a0,d0.w),RangTexte+5
    moveq #0,d0
    move.w RangDuree,d0
    divu #50,d0
    cmp.w #999,d0
    bls.s .duree
    move.w #999,d0
.duree
    lea RangTexte+17,a1
    moveq #2,d1
    bsr EcritNombre
    move.w RangCoups,d0
    lea RangTexte+27,a1
    moveq #1,d1
    bsr EcritNombre
    move.w RangTotal,d0
    lea RangTexte+40,a1
    moveq #3,d1
    bsr EcritNombre
    lea RangTexte+7,a1
    move.w Insignes,d0
    jsr ChiffreInsignes
    lea 190*160(a6),a0
    move.w #6*160+152,d0
.efface
    clr.l (a0,d0.w)
    clr.l 4(a0,d0.w)
    subq.w #8,d0
    bpl.s .efface
    bra EcritTexte

CopieTexte
    move.b (a0)+,(a1)+
    bne.s CopieTexte
    rts

; D0.W en D1+1 chiffres, A1 suit le dernier. Détruit D0-D1/A1.
EcritNombre
    and.l #$ffff,d0
.chiffre
    divu #10,d0
    swap d0
    add.b #'0',d0
    move.b d0,-(a1)
    clr.w d0
    swap d0
    dbra d1,.chiffre
    rts

; RangTexte vers A0, groupe pair de l'écran. Lettres ivoire de huit
; pixels de large, fond des plans 0 et 3 inchangé. Détruit D0-D1/A0-A3.
EcritTexte
    lea RangTexte,a1
.lettre
    moveq #0,d0
    move.b (a1)+,d0
    beq.s .fin
    cmp.b #' ',d0
    beq.s .suivante
    cmp.b #'*',d0
    bne.s .chiffre
    lea EtoileTexte,a2
    moveq #0,d0
    bra.s .dessine
.chiffre
    cmp.b #'9',d0
    bhi.s .alphabet
    sub.b #'0',d0
    lea Chiffres,a2
    move.w d0,d1
    lsl.w #3,d0
    sub.w d1,d0
    bra.s .dessine
.alphabet
    sub.b #'A',d0
    lsl.w #3,d0
    lea Petites,a2
.dessine
    adda.w d0,a2
    move.l a0,a3
    moveq #6,d1
.trait
    move.b (a2)+,d0
    move.b d0,2(a3)
    move.b d0,4(a3)
    lea 160(a3),a3
    dbra d1,.trait
.suivante
    addq.l #1,a0
    move.l a0,d0
    btst #0,d0
    bne.s .lettre
    addq.l #6,a0
    bra.s .lettre
.fin
    rts

; Dernière entrée du menu, sur la rangée déjà recopiée. Éteinte sans
; salle à reprendre, bleue au repos, ivoire avec ses losanges au choix.
MenuSuite
    lea MotSuite(pc),a1
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    tst.w Reprise
    bne.s .active
    moveq #-1,d2
    bra.s .dessine
.active
    moveq #-1,d3
    cmp.w #5,Choix
    bne.s .dessine
    lea 70(a1),a1
    moveq #-1,d2
    moveq #-1,d4
.dessine
    lea 189*160+120(a6),a0
    moveq #6,d7
.ligne
    moveq #4,d6
.mot
    move.w (a1)+,d5
    move.w d5,d0
    and.w d1,d0
    move.w d0,(a0)+
    move.w d5,d0
    and.w d2,d0
    move.w d0,(a0)+
    move.w d5,d0
    and.w d3,d0
    move.w d0,(a0)+
    and.w d4,d5
    not.w d5
    move.w d5,(a0)+
    dbra d6,.mot
    lea 120(a0),a0
    dbra d7,.ligne
    rts
MotSuite incbin "out/suite.bin"
    even

    section bss
Reprise ds.w 1               ; étape à reprendre plus un, zéro sans partie
RangTemps ds.w 1
RangChocs ds.w 1
RangContres ds.w 1
RangPrime ds.w 1
RangSalle ds.w 1             ; 0 S, 1 A, 2 B, 3 C
RangDuree ds.w 1             ; temps et chocs de la salle quittée
RangCoups ds.w 1
RangMontre ds.w 1
RangTotal ds.w 1
RangMeilleur ds.w 1
Maximum ds.w 1
RangTexte ds.b 42
    even
    section text
