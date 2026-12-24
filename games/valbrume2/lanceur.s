; Lanceur résident de Valbrume II. Il enchaîne deux programmes, la mer et
; les salles, puis la montée, et garde entre eux la demande et les totaux.
; Les dessins de Bram ne sont qu'une fois sur la disquette : BRAM.PAK se
; loge dans le trou laissé à la fin des données de chaque programme.
; Mode utilisateur, appels GEMDOS et XBIOS seulement.
    include "out/colis.i"
    section text
Debut
    bra.w Lance
    dc.b "VLB2"              ; signature lue par les deux programmes
; 0 quitter, 1 montée, 3 menu. Puis total, meilleur total et reprise.
Demande dc.w 3
Totaux  dc.w 0,0,0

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
    cmp.w #1,Demande
    bne.s .annonce
    lea TexteMontee(pc),a0
    lea NomMontee(pc),a3
.annonce
    bsr Affiche
    bsr Charge
    tst.w d0
    bne.s .panne
    ; Sans avis contraire, le programme rend le bureau.
    clr.w Demande
    clr.l -(sp)
    move.l a5,-(sp)
    clr.l -(sp)
    move.w #4,-(sp)
    Gem $4b,14               ; Pexec, départ seul
    bsr Libere
    tst.w Demande
    bne.s .encore
.fin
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
    bsr Libere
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

; Créer une page de base dans toute la mémoire libre, y déplier le fichier
; A3 et les dessins de Bram, reloger, effacer la réserve. D0 = 0 si tout
; va bien, A5 = page de base.
Charge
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
    lea 256(a5),a6           ; début du texte
    move.l a6,a4
    lea Fiche,a2
    bsr Deplie
    bne .echec
    ; Relogement : le flux se termine par la table du PRG.
    move.l a6,a0
    adda.l Fiche+20,a0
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
    adda.l Fiche+20,a4
    lea NomBram(pc),a3
    lea FicheBram,a2
    bsr Deplie
    bne .echec
    ; Rendre leur ordre aux octets rangés par poids.
    move.l a4,a0
    move.l #TailleImages,d6
    moveq #2,d7
    bsr Entrelace
    move.l a4,a0
    adda.l #PlaceMotifs,a0
    move.l #TailleMotifs,d6
    moveq #4,d7
    bsr Entrelace
    ; Page de base : texte, données et réserve.
    lea 8(a5),a0
    lea Fiche,a1
    move.l a6,d0
    moveq #2,d1
.sections
    move.l d0,(a0)+
    move.l (a1),(a0)+
    add.l (a1)+,d0
    dbra d1,.sections
    move.l 24(a5),a0
    move.l 28(a5),d0
    addq.l #3,d0
    lsr.l #2,d0
.nettoie
    clr.l (a0)+
    subq.l #1,d0
    bne.s .nettoie
    moveq #0,d0
    rts
.echec
    moveq #-1,d0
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
    pea (a2)
    pea 28.w
    move.w d7,-(sp)
    Gem $3f,10
    moveq #28,d1
    cmp.l d1,d0
    bne .ferme
    move.l 16(a2),d1
    move.l 4(a5),d0
    sub.l d1,d0
    and.b #$fe,d0
    move.l d0,a3
    ; Le flux ne doit pas commencer sous la cible.
    cmpa.l a4,a3
    bls .ferme
    move.l a3,-(sp)
    move.l d1,-(sp)
    move.w d7,-(sp)
    Gem $3f,10
    cmp.l 16(a2),d0
    bne .ferme
    move.w d7,-(sp)
    Gem $3e,2
    movem.l a2/a4-a6,-(sp)
    move.l a3,a0
    move.l a4,a1
    bsr Zx0
    movem.l (sp)+,a2/a4-a6
    move.l a4,a0
    move.l 12(a2),d1
    lsr.l #2,d1
    moveq #0,d0
.somme
    add.l (a0)+,d0
    subq.l #1,d1
    bne.s .somme
    cmp.l 24(a2),d0
    rts
.ferme
    move.w d7,-(sp)
    Gem $3e,2
.non
    moveq #-1,d0
    rts

; A0 = banque de D6 octets, rangée en D7 suites. La remettre dans l'ordre
; en passant par le haut de la mémoire.
Entrelace
    move.l 4(a5),a1
    suba.l d6,a1
    move.l a1,a3
    move.l a0,a2
    move.l d6,d0
.sauve
    move.b (a2)+,(a1)+
    subq.l #1,d0
    bne.s .sauve
    move.l d6,d2
    divu d7,d2
    subq.w #1,d2
    move.w d7,d3
    subq.w #1,d3
.suite
    move.l a0,a2
    move.w d2,d0
.octet
    move.b (a3)+,(a2)
    adda.w d7,a2
    dbra d0,.octet
    addq.l #1,a0
    dbra d3,.suite
    rts

Zx0 incbin "out/zx0.bin"
    even
NomMer dc.b "\SEA.PAK",0
NomMontee dc.b "\CLIMB.PAK",0
NomBram dc.b "\BRAM.PAK",0
Vide dc.b 0
TexteMer dc.b 27,"E",27,"f",27,"Y",42,43,"V A L B R U M E   II"
    dc.b 27,"Y",45,44,"Loading the seas...",0
TexteMontee dc.b 27,"E",27,"f",27,"Y",42,37,"THE HEART OF THE MOUNTAIN"
    dc.b 27,"Y",45,38,"Three signals, far above.",27,"Y",47,46,"Loading...",0
TextePanne dc.b 27,"E","Cannot read the game disk, or not enough",13,10,"free memory. Press a key.",0
    even

    section bss
Fiche ds.l 7
FicheBram ds.l 7
Anciennes ds.w 3
    ds.l 256
Pile
