; Après avoir rendu les vecteurs au TOS, les pages vidéo sont libres.
; Réutiliser la première comme tampon d'entrée des banques comprimées.
AccueilIles dc.w 0
EnMer dc.w 0
DisqueInitial
    ifd CONTINENT
    ifnd DISQUETTE
    ifnd BENCH
    bra LitVisite
    endc
    endc
    endc
    ifd ILES
    move.w #1,AccueilIles
    move.w #2,Transition
    bsr Embarque
    tst.l d0
    rts
    else
    moveq #0,d0
    rts
    endc
Embarque
    clr.w Vague                ; Fin du dernier top musical avant le chargement.
    move.w Points,Butin
    move.w Record,Meilleur
    ifd LANCEUR
    bsr PaletteAttente
    else
    lea Sentier(pc),a0
    cmp.w #4,Transition
    beq.s .message
    lea CapIles(pc),a0
    cmp.w #3,Transition
    beq.s .message
    lea TraverseMer(pc),a0
    cmp.w #2,Transition
    bne.s .message
    lea Descente(pc),a0
.message
    move.l a0,-(sp)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    endc
.cherche
    lea NomVal(pc),a0
    cmp.w #4,Transition
    beq.s .nom
    lea NomMer(pc),a0
    cmp.w #3,Transition
    beq.s .nom
    lea NomPort(pc),a0
    cmp.w #2,Transition
    bne.s .nom
    lea NomMines(pc),a0
.nom
    bsr OuvrePort
    tst.l d0
    bpl.s .ouvert
    lea RacineVal(pc),a0
    cmp.w #4,Transition
    beq.s .racine
    lea RacineMer(pc),a0
    cmp.w #3,Transition
    beq.s .racine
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
    ifd CONTINENT
    clr.w FinChargee
    cmp.w #6,Transition
    beq LitPhare
    endc
    ; Aligner toutes les lectures GEMDOS sur des secteurs complets.
    ; L'index reste dans la marge d’alignement des pages pendant le déploiement.
    move.l #512,d5
    bsr LitPort
    bne .invalide
    lea DestVal,a5
    move.l #'VBV2',d1
    cmp.w #4,Transition
    beq.s .signature
    ifnd CONTINENT
    lea DestMer,a5
    move.l #$56425338,d1
    cmp.w #3,Transition
    beq.s .signature
    lea Destinations,a5
    move.l #'VBPC',d1
    cmp.w #2,Transition
    bne.s .signature
    lea DestMines,a5
    move.l #$56424d39,d1
    else
    lea Destinations,a5
    move.l #'VBPC',d1
    endc
.signature
    cmp.l Ecran,d1
    bne .invalide
    lea Ecran+4,a0
    lea Ecran+128000,a6
    moveq #29,d0
.index
    move.l (a0)+,(a6)+
    dbra d0,.index
    lea Ecran+128000,a6
    move.l 112(a6),d7
.lot
    move.l d7,d5
    beq .invalide
    cmp.l #128000,d5
    bhi .invalide
    add.l #511,d5
    and.w #$fe00,d5
    bsr LitPort
    bne .invalide
    lea Ecran,a0
.suite
    move.l (a5)+,d4
    beq .pret
    tst.l d7
    bne.s .bloc
    move.l Ecran+128000+116,d7
    clr.l Ecran+128000+116
    subq.l #4,a5
    bra .lot
.bloc
    move.l (a6)+,d5
    beq .invalide
    sub.l d5,d7
    bcs .invalide
    move.l (a6)+,d6
    ; DecompacteSur avance A0 jusqu'au bloc suivant.
    move.l a0,a1
    move.l d5,d0
    bsr NgChecksum
    cmp.l d6,d1
    bne .invalide
    move.l d4,a1
    move.l d5,d0
    move.l (a5)+,a4
    bsr DecompacteSur
    tst.l d0
    bne .invalide
    bra .suite
.pret
    or.l Ecran+128000+116,d7
    bne .invalide
    ifd CONTINENT
    cmp.w #1,Transition
    bne.s .ferme
    bsr LitQuartiers
    bne .invalide
.ferme
    endc
    bsr FermePort
    ; Les pages d'entrée sont de nouveau disponibles. Refaire les mots
    ; des quais avant de rendre l'écran au jeu, voilier compris.
    cmp.w #4,Transition
    bne.s .quais
    bsr PlansVal
    bra.s .efface
.quais
    cmp.w #1,Transition
    bne.s .efface
    bsr PlansQuais
.efface
    ; Les compteurs de pages et les anciens paquets IKBD repartent à zéro.
    lea Vues,a0
    lea Ecran,a1
.raz
    clr.w (a0)+
    cmpa.l a1,a0
    blo.s .raz
    move.w Meilleur,Record
    clr.w EnMer
    move.w Transition,Port
    cmp.w #4,Port
    bne.s .navire
    st ValCharge
    clr.w Port
    bra.s .decor
.navire
    cmp.w #3,Port
    bne.s .decor
    move.w #1,Port
    move.w #1,EnMer
.decor
    ifnd CONTINENT
    cmp.w #2,Port
    bne.s .panorama
    bsr RefletsMines
    endc
.panorama
    ifd CONTINENT
    ifd LANCEUR
    ; Pour revoir la démo après un combat, seuls les panoramas de
    ; VAL.PAK ont changé. Le sol et les pignons sont déjà décalés.
    cmp.w #2,TitreDemande
    beq.s .pretJeu
    endc
    endc
    jsr DecaleDecor
.pretJeu
    ifd CONTINENT
    cmp.w #4,Transition
    bne.s .sansVisite
    bsr LitVisite
    tst.l d0
    bmi .erreur
.sansVisite
    endc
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
; Inverser les différences modulo 65536 dans chacune des deux colonnes.
DeltaChutes
    lea Chutes+4,a0
    move.w #(BlocsChutes-Chutes)/2-3,d0
DeltaListe
.suite
    move.w -4(a0),d1
    add.w d1,(a0)+
    dbra d0,.suite
    rts

    include "raid/asm/transport.i"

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
ValCharge dc.w 0
; Trois pages pendant la démo, quatre pendant le jeu. La dernière
; vue se termine avant l'index de décompression à Ecran+128000.
Escales equ Ecran+96256
DestVal dc.l Intact,Intact+116*160,Village+40960+116*160,Berges
    dc.l Berges+26624,PontBrut,Escales,Escales+30720,0
RacineVal dc.b 92
NomVal dc.b 'VAL.PAK',0
Sentier dc.b 27,'E','ON THE TRAIL OF THE GOBLINS...',0
RacineMer dc.b 92
NomMer dc.b 'MER.PAK',0
CapIles dc.b 27,'E','SETTING SAIL...',0
RacinePort dc.b 92
NomPort dc.b 'PORT.PAK',0
RacineMines dc.b 92
NomMines dc.b 'MINES.PAK',0
Descente dc.b 27,'H',27,'K','SAILING TO THE ISLANDS...',0
TraverseMer dc.b 27,'H',27,'K','ENTERING VALBRUME HARBOR...',0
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
; Les trois codes gardent leur place dans le profil. Le premier, ancien
; Normal, s'affiche EASY. Le second, ancien Hard, s'affiche NORMAL et
; devient le réglage de départ. Le troisième est le nouveau HARD. Les
; essais rejoués assemblent avec DifficulteDepart=0.
    ifnd DifficulteDepart
DifficulteDepart equ Difficile
    endc
Difficulte dc.w DifficulteDepart
; Le second acte remplace exactement les zones du premier.
Destinations
    dc.l Horizon,Village,Village,Village+8448,Berges,Berges+3328,PontBrut,Horde
    dc.l Muret,Muret+1632,Horde,Motifs,Motifs,BanqueRaid,BanqueRaid,FinRaid
    dc.l ResteChutes,ResteChutes+TailleReste,BlocsChutes+6500,Arcade,Paysages,FinFuite
    dc.l BanqueRoi,FinRoi,Bandeau,PiecesRoi,Musique,Musique+25344,0

    ifnd CONTINENT
; Les calques du Kraken ne se trouvent que dans la banque du large.
DestMer
    dc.l Horizon,Village,PontBrut,Horde,Muret,Muret+1632,Voilier,BanqueRaid
    dc.l Village+40960,Village+56800,Bandeau,PiecesRoi
    dc.l BanqueRoi,FinRoi,PiecesRoi,PiecesRoi+24576
    dc.l Musique,Musique+25344,0
; Les six familles occupent ensemble le début des anciennes banques de horde.
DestMines
    dc.l Horizon,Village,Village,Village+5120,Berges,Berges+3328,PontBrut,Horde
    dc.l Muret,Muret+1632,Horde,BlocsMines,TirsMines,TirsMines+3840
    dc.l Paysages,Paysages+24000,Village+40960,Berges
    dc.l Berges+26624,PontBrut,Bandeau,PiecesRoi
    dc.l BanqueRoi,FinRoi,PiecesRoi,PiecesRoi+24576
    dc.l Musique,Musique+25344,0
    endc
