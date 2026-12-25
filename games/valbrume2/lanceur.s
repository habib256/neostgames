; Lanceur résident de Valbrume II. Il enchaîne deux programmes, la mer et
; les salles, puis la montée, et garde entre eux la demande et les totaux.
; BRAM.PAK ne se lit qu'au départ. Les dessins suivent le joueur entre
; les deux programmes, dans le bloc que le lanceur garde jusqu'à la fin.
; Mode utilisateur, appels GEMDOS et XBIOS seulement.
    include "out/colis.i"
    section text
MargePile equ 8192
Debut
    bra.w Lance
    dc.b "VLB2"              ; signature lue par les deux programmes
; 0 quitter, 1 montée, 3 menu. Puis total, meilleur total et reprise.
Demande dc.w 3
Totaux  dc.w 0,0,0
    ; Maximum de la route, six records, puis la sauvegarde de porte.
    ds.w 7
    ds.b 320
    ds.b 80                 ; défis, médailles, temps et record du défi

Gem macro                    ; fonction, octets d'arguments à retirer
    move.w #\1,-(sp)
    trap #1
    lea \2+2(sp),sp
    endm

Lance
    move.l 4(sp),a5
    lea Pile,sp
    move.l 12(a5),d0
    add.l 20(a5),d0
    add.l 28(a5),d0
    add.l #256,d0
    move.l d0,-(sp)
    move.l a5,-(sp)
    clr.w -(sp)
    Gem $4a,10               ; Mshrink
    suba.l a5,a5
    lea Anciennes,a4
    moveq #0,d4
    bsr LitCouleur
    moveq #3,d4
    bsr LitCouleur
    moveq #15,d4
    bsr LitCouleur
.encore
    moveq #0,d4
    moveq #0,d5
    bsr Couleur
    moveq #3,d4
    move.w #$776,d5
    bsr Couleur
    moveq #15,d4
    bsr Couleur
    lea TexteMer(pc),a0
    lea NomMer(pc),a3
    lea FicheMer(pc),a2
    cmp.w #1,Demande
    bne.s .annonce
    lea TexteMontee(pc),a0
    lea NomMontee(pc),a3
    lea FicheTour(pc),a2
.annonce
    bsr Affiche
    lea BarreDepart(pc),a0
    tst.l Dessins
    beq.s .jauge
    lea BarreMer(pc),a0
    move.l CacheMer,d0
    cmp.w #1,Demande
    bne.s .reserve
    lea BarreTour(pc),a0
    move.l CacheTour,d0
.reserve
    move.l d0,Relit
    bne.s .charge
.jauge
    bsr Affiche
.charge
    bsr Charge
    tst.w d0
    bne.s .panne
    ; Sans avis contraire, le programme rend le bureau.
    clr.w Demande
    clr.l -(sp)
    move.l a5,-(sp)
    clr.l -(sp)
    move.w #4,-(sp)
    Gem $4b,14               ; Pexec 4 laisse la mémoire au père
    tst.w Demande
    bne .encore
.fin
    bsr Libere
    lea Anciennes,a4
    moveq #0,d4
    move.w (a4)+,d5
    bsr Couleur
    moveq #3,d4
    move.w (a4)+,d5
    bsr Couleur
    moveq #15,d4
    move.w (a4)+,d5
    bsr Couleur
    clr.w -(sp)
    trap #1
.panne
    lea TextePanne(pc),a0
    bsr Affiche
    Gem 7,0                  ; attendre une touche
    bra.s .fin

Affiche
    move.l a0,-(sp)
    Gem 9,4
    rts
LitCouleur
    moveq #-1,d5
    bsr.s Couleur
    and.w #$fff,d0
    move.w d0,(a4)+
    rts
; Couleur D4 = D5. Rend l'ancienne en D0.
Couleur
    move.w d5,-(sp)
    move.w d4,-(sp)
    move.w #7,-(sp)
    trap #14
    addq.l #6,sp
    rts
; Rendre l'environnement puis la page de base A5.
Libere
    move.l a5,d0
    beq.s .fin
    move.l $2c(a5),-(sp)
    Gem $49,4
    move.l a5,-(sp)
    Gem $49,4
    suba.l a5,a5
.fin
    rts

; Pexec 5 réserve le bloc au nom du lanceur. Ne jamais rendre ce bloc
; entre deux Pexec 4. Les deux programmes n'allouent rien et ne changent
; pas leur environnement. Restaurer la page de base avant chaque départ.
; A2 pointe la fiche attendue du programme, A3 son nom.
Charge
    move.l a5,d0
    bne.s .reprise
    clr.l -(sp)
    pea Vide(pc)
    clr.l -(sp)
    move.w #5,-(sp)
    Gem $4b,14
    move.l d0,a5
    tst.l d0
    bgt.s .page
    suba.l a5,a5
    bra .echec
.page
    move.l a5,a0
    lea PageNeuve,a1
    bra.s .copie
.reprise
    lea PageNeuve,a0
    move.l a5,a1
.copie
    moveq #63,d0
.mot
    move.l (a0)+,(a1)+
    dbra d0,.mot
    lea 256(a5),a6
    move.l Relit,d0
    bne .memoire
    ; En montant, lire sous les dessins encore à leur place dans la mer.
    ; Au retour, les ranger en haut du bloc avant de réécrire la mer.
    move.l 4(a5),Limite
    move.l Dessins,d0
    beq.s .lit
    move.l d0,Limite
    cmp.w #1,Demande
    beq.s .lit
    move.l d0,a0
    move.l 4(a5),a1
    suba.l #TailleBram,a1
    move.l a1,Limite
    move.l a1,Dessins
    move.l a3,-(sp)
    move.l #TailleBram,d0
    bsr Copie
    move.l (sp)+,a3
.lit
    move.l a6,a4
    bsr Deplie
    bne .echec
    ; Relogement : le flux se termine par la table du PRG.
    move.l a6,a0
    adda.l 20(a2),a0
    move.l (a0)+,d1
    beq.s .dessins
    move.l a6,a1
    adda.l d1,a1
    move.l a6,d2
.fixe
    add.l d2,(a1)
.suite
    moveq #0,d1
    move.b (a0)+,d1
    beq.s .dessins
    cmp.b #1,d1
    beq.s .loin
    adda.w d1,a1
    bra.s .fixe
.loin
    lea 254(a1),a1
    bra.s .suite
.dessins
    move.l a6,a4
    adda.l 20(a2),a4
    tst.l Dessins
    bne.s .deplace
    lea NomBram(pc),a3
    move.l a2,-(sp)
    lea FicheBram(pc),a2
    bsr Deplie
    movea.l (sp)+,a2          ; MOVEA conserve le Z de la vérification
    bne .echec
    move.l a2,-(sp)
    bsr Entrelace
    move.l (sp)+,a2
    bra.s .garde
.deplace
    bsr PlaceBram
.garde
    move.l a4,Dessins
    ; Avec assez de place, garder le texte et les données déjà relogés
    ; des deux actes. Les réserves de jeu restent entièrement disponibles.
    move.l 4(a5),d0
    sub.l a6,d0
    cmp.l #TailleJeu+TrouMer+TrouTour+MargePile,d0
    blo .sectionsJeu
    move.l a6,a1
    adda.l #TailleJeu,a1
    cmp.w #1,Demande
    beq.s .tour
    move.l a1,CacheMer
    bra.s .sauve
.tour
    adda.l #TrouMer,a1
    move.l a1,CacheTour
.sauve
    move.l a6,a0
    move.l 20(a2),d0
    bsr Copie
    bra.s .sectionsJeu
.memoire
    ; La base A6 est identique. Remettre les dessins avant le programme,
    ; car la mer recouvre leur ancien emplacement dans la tour.
    move.l a6,a4
    adda.l 20(a2),a4
    bsr PlaceBram
    move.l a4,Dessins
    move.l Relit,a0
    move.l a6,a1
    move.l 20(a2),d0
    bsr Copie
.sectionsJeu
    ; Page de base : texte, données et réserve.
    lea 8(a5),a0
    move.l a2,a1
    move.l a6,d0
    moveq #2,d1
.sections
    move.l d0,(a0)+
    move.l (a1),(a0)+
    add.l (a1)+,d0
    dbra d1,.sections
    ; Huit longs nuls par tour, puis les derniers mots. Ne rien écrire
    ; au-delà de la réserve, le cache peut la suivre immédiatement.
    move.l 24(a5),a0
    move.l 28(a5),d0
    adda.l d0,a0
    moveq #0,d1
    moveq #0,d2
    moveq #0,d3
    moveq #0,d4
    moveq #0,d5
    moveq #0,d6
    moveq #0,d7
    suba.l a1,a1
    lsr.l #5,d0
    subq.w #1,d0
.nettoie
    movem.l d1-d7/a1,-(a0)
    dbra d0,.nettoie
    move.w 30(a5),d0
    and.w #30,d0
    beq.s .pret
.reste
    move.w d1,-(a0)
    subq.w #2,d0
    bne.s .reste
.pret
    moveq #0,d0
    rts
.echec
    moveq #-1,d0
    rts

PlaceBram
    move.l Dessins,a0
    move.l a4,a1
    move.l #TailleBram,d0
; D0 octets pairs, adresses paires. Copie croissante de A0 vers A1.
; En cas de chevauchement, A1 doit précéder A0. Conserve A2 et A4-A6.
Copie
    move.w d0,d1
    and.w #30,d1
    beq.s .blocs
.reste
    move.w (a0)+,(a1)+
    subq.w #2,d1
    bne.s .reste
.blocs
    lsr.l #5,d0
    beq.s .fin
    subq.w #1,d0
.un
    movem.l (a0)+,d1-d7/a3
    movem.l d1-d7/a3,(a1)
    lea 32(a1),a1
    dbra d0,.un
.fin
    rts

; Lire A3 en haut de la mémoire de A5, puis le déplier en A4. A2 = fiche
; de sept longs : texte, données, réserve, taille dépliée, taille du flux,
; place du trou, somme. Z si tout va bien. Conserve A4-A6.
Deplie
    clr.w -(sp)
    move.l a3,-(sp)
    Gem $3d,6
    move.w d0,d7
    bmi .non
    pea Controle
    pea 28.w
    move.w d7,-(sp)
    Gem $3f,10
    moveq #28,d1
    cmp.l d1,d0
    bne .ferme
    ; Écarter un colis d'une autre version avant d'utiliser ses tailles,
    ; ses adresses de dessins ou sa table de relogement.
    lea Controle,a0
    move.l a2,a1
    moveq #6,d0
.valide
    cmpm.l (a0)+,(a1)+
    bne .ferme
    dbra d0,.valide
    ; Le bureau GEM peut laisser moins de place que le dossier AUTO.
    ; Garder la pile intacte, même en cas de mémoire insuffisante.
    move.l (a2),d0
    add.l 4(a2),d0
    add.l 8(a2),d0
    add.l a4,d0
    add.l #2048,d0
    cmp.l 4(a5),d0
    bhi .ferme
    ; Réserver aussi la fin du flux déplié, table de relogement comprise.
    move.l 12(a2),d0
    add.l a4,d0
    add.l #8,d0
    cmp.l Limite,d0
    bhi .ferme
    move.l 16(a2),d1
    move.l Limite,d0
    sub.l d1,d0
    and.b #$fe,d0
    move.l d0,a3
    ; Le flux ne doit pas commencer sous la cible.
    cmpa.l a4,a3
    bls .ferme
    ; Après la fiche, viser un secteur entier dès la première lecture.
    move.l d1,d6
    move.l a3,a0
    move.l #65536-28,d5
.bloc
    cmp.l d5,d6
    bhs.s .taille
    move.l d6,d5
.taille
    move.l a0,-(sp)
    move.l a0,-(sp)
    move.l d5,-(sp)
    move.w d7,-(sp)
    Gem $3f,10
    move.l (sp)+,a0
    cmp.l d5,d0
    bne .ferme
    adda.l d5,a0
    move.l a0,-(sp)
    move.w #'#',-(sp)
    Gem 2,2
    move.l (sp)+,a0
    sub.l d5,d6
    beq.s .lu
    move.l #65536,d5
    bra.s .bloc
.lu
    move.w d7,-(sp)
    Gem $3e,2
    movem.l a2/a4-a6,-(sp)
    move.l a3,a0
    move.l a4,a1
    bsr Zx0
    movem.l (sp)+,a2/a4-a6
    move.l a4,a0
    move.l 12(a2),d1
    move.w d1,d2
    and.w #60,d2
    lsr.l #6,d1
    subq.w #1,d1
    moveq #0,d0
.somme
    rept 16
    add.l (a0)+,d0
    endr
    dbra d1,.somme
    tst.w d2
    beq.s .verifie
.reste
    add.l (a0)+,d0
    subq.w #4,d2
    bne.s .reste
.verifie
    cmp.l 24(a2),d0
    rts
.ferme
    move.w d7,-(sp)
    Gem $3e,2
.non
    moveq #-1,d0
    rts

; Remettre les octets de même poids dans l'ordre des mots et longs.
; Les deux banques sont encore dans le premier acte. Le haut du bloc
; est libre jusqu'à la création du cache. Conserve A4-A6.
Entrelace
    move.l a4,a0
    move.l #TailleImages,d0
    bsr.s .sauve
    move.l a4,a1
    move.l a0,a2
    adda.l #TailleImages/2,a2
    move.w #TailleImages/2-1,d0
.image
    move.b (a0)+,(a1)+
    move.b (a2)+,(a1)+
    dbra d0,.image
    move.l a4,a0
    adda.l #PlaceMotifs,a0
    move.l #TailleMotifs,d0
    bsr.s .sauve
    move.l a4,a1
    adda.l #PlaceMotifs,a1
    lea TailleMotifs/4(a0),a2
    lea TailleMotifs/4(a2),a3
    move.l a4,-(sp)
    lea TailleMotifs/4(a3),a4
    move.w #TailleMotifs/4-1,d0
.motif
    move.b (a0)+,(a1)+
    move.b (a2)+,(a1)+
    move.b (a3)+,(a1)+
    move.b (a4)+,(a1)+
    dbra d0,.motif
    move.l (sp)+,a4
    rts
.sauve
    move.l 4(a5),a1
    suba.l d0,a1
    move.l a1,-(sp)
    bsr Copie
    move.l (sp)+,a0
    rts

Zx0 incbin "out/zx0.bin"
    even
    ifd DISQUEDUR
NomMer dc.b "SEA.PAK",0
NomMontee dc.b "CLIMB.PAK",0
NomBram dc.b "BRAM.PAK",0
    else
NomMer dc.b "\SEA.PAK",0
NomMontee dc.b "\CLIMB.PAK",0
NomBram dc.b "\BRAM.PAK",0
    endc
    include "out/jauges.i"
Vide dc.b 0
TexteMer dc.b 27,"E",27,"f",27,"Y",42,43,"V A L B R U M E   II"
    dc.b 27,"Y",45,44,"Loading the seas...",0
TexteMontee dc.b 27,"E",27,"f",27,"Y",42,37,"THE HEART OF THE MOUNTAIN"
    dc.b 27,"Y",45,38,"Three signals, far above.",27,"Y",47,46,"Loading...",0
TextePanne dc.b 27,"E","Cannot read the game disk, or not enough",13,10,"free memory. Press a key.",0
    even

    section bss
Controle ds.l 7
Anciennes ds.w 3
PageNeuve ds.b 256
Limite ds.l 1                ; fin de la zone disponible pour le flux
Dessins ds.l 1               ; adresse courante des dessins dépliés
CacheMer ds.l 1
CacheTour ds.l 1
Relit ds.l 1
    ds.l 256
Pile
