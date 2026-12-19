; Après avoir rendu les vecteurs au TOS, les pages vidéo sont libres.
; Réutiliser la première comme tampon d'entrée des banques comprimées.
Embarque
    move.w Points,Butin
    move.w Record,Meilleur
    lea TraverseMer(pc),a0
    cmp.w #2,Transition
    bne.s .message
    lea Descente(pc),a0
.message
    move.l a0,-(sp)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    lea NomPort(pc),a0
    cmp.w #2,Transition
    bne.s .nom
    lea NomMines(pc),a0
.nom
    bsr OuvrePort
    tst.l d0
    bpl.s .ouvert
    lea RacinePort(pc),a0
    cmp.w #2,Transition
    bne.s .racine
    lea RacineMines(pc),a0
.racine
    bsr OuvrePort
    tst.l d0
    bmi .erreur
.ouvert
    move.w d0,FichierPort
    ; Aligner toutes les lectures GEMDOS sur des secteurs complets.
    ; L'index reste dans les anciennes arches pendant le déploiement.
    move.l #512,d5
    bsr LitPort
    bne .invalide
    lea Destinations,a5
    move.l #$56425034,d1
    cmp.w #2,Transition
    bne.s .signature
    lea DestMines,a5
    move.l #$56424d34,d1
.signature
    cmp.l Ecran,d1
    bne .invalide
    lea Ecran+4,a0
    lea Arches,a6
    moveq #27,d0
.index
    move.l (a0)+,(a6)+
    dbra d0,.index
    lea Arches,a6
.suite
    move.l (a5)+,d4
    beq .pret
    move.l (a6)+,d5
    beq .invalide
    cmp.l #128000,d5
    bhi .invalide
    move.l (a6)+,d6
    move.l d5,d7
    add.l #511,d5
    and.w #$fe00,d5
    bsr LitPort
    bne .invalide
    move.l d7,d5
    ; Détecter un bloc incomplet ou altéré avant de le déployer.
    lea Ecran,a0
    move.l d5,d0
    moveq #0,d1
    moveq #0,d2
.somme
    rol.l #1,d1
    move.b (a0)+,d2
    add.l d2,d1
    subq.l #1,d0
    bne.s .somme
    cmp.l d6,d1
    bne.s .invalide
    lea Ecran,a0
    move.l d4,a1
    move.l d5,d0
    move.l (a5)+,a4
    bsr DecompacteSur
    tst.l d0
    bne.s .invalide
    bra .suite
.pret
    bsr FermePort
    ; Les compteurs de pages et les anciens paquets IKBD repartent à zéro.
    lea Vues,a0
    lea Ecran,a1
.raz
    clr.w (a0)+
    cmpa.l a1,a0
    blo.s .raz
    move.w Transition,Port
    bsr DecaleDecor
    clr.w Transition
    moveq #0,d0
    rts
.invalide
    bsr FermePort
.erreur
    pea ErreurPort(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    moveq #-1,d0
    rts
OuvrePort
    clr.w -(sp)
    move.l a0,-(sp)
    move.w #$3d,-(sp)
    trap #1
    addq.l #8,sp
    rts
LitPort
    pea Ecran
    move.l d5,-(sp)
    move.w FichierPort,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    cmp.l d5,d0
    rts
FermePort
    move.w FichierPort,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    rts
RacinePort dc.b 92
NomPort dc.b 'PORT.PAK',0
RacineMines dc.b 92
NomMines dc.b 'MINES.PAK',0
Descente dc.b 13,10,'ENTERING THE ASH MINES...',13,10,0
TraverseMer dc.b 13,10,'SAILING TO THE IRON HARBOR...',13,10,0
ErreurPort dc.b 'Level archive missing or damaged',13,10,0
    even
FichierPort dc.w 0
Port dc.w 0
Transition dc.w 0
Butin dc.w 0
Meilleur dc.w 0
; Hors de la zone effacée par Embarque, comme le score de campagne.
Normal equ 0
Difficile equ 1
Facile equ 2
Difficulte dc.w Normal
; Le second acte remplace exactement les zones du premier.
Destinations
    dc.l Horizon,Village,Village,Village+5120,Berges,Berges+3328,PontBrut,Horde
    dc.l Muret,Muret+1632,Horde,Motifs,Motifs,BanqueRaid,BanqueRaid,FinRaid
    dc.l Chutes,BlocsChutes,BlocsChutes,Arcade,Bandeau,PiecesRoi
    dc.l BanqueRoi,FinRoi,PiecesRoi,PiecesRoi+24576
    dc.l Musique,Musique+25344,0

; Les six familles occupent ensemble le début des anciennes banques de horde.
DestMines
    dc.l Horizon,Village,Village,Village+5120,Berges,Berges+3328,PontBrut,Horde
    dc.l Muret,Muret+1632,Horde,Horde+69120,Blason,Blason+3840,Bandeau,PiecesRoi
    dc.l BanqueRoi,FinRoi,PiecesRoi,PiecesRoi+24576
    dc.l Musique,Musique+25344,0
