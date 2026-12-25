; Premier programme AUTO. Le TOS garde son écran physique pendant le
; Pexec et le retrouve entre les actes. Le TOS récupère la peinture
; comprimée avant de réserver la mémoire du jeu.
    section text
    move.l 4(sp),a5
    lea FinPile,sp
    move.w #4,-(sp)
    trap #14
    addq.l #2,sp
    tst.w d0
    bne LanceJeu
    pea Cache(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
    lea Ancienne,a4
    moveq #0,d4
.couleur
    move.w #-1,-(sp)
    move.w d4,-(sp)
    move.w #7,-(sp)
    trap #14
    addq.l #6,sp
    move.w d0,(a4)+
    addq.w #1,d4
    cmp.w #16,d4
    blo.s .couleur
    lea Noir(pc),a0
    bsr Palette
    move.w #2,-(sp)
    trap #14
    addq.l #2,sp
    move.l d0,a1
    lea Image(pc),a0
    move.l #FinImage-Image,d0
    ifd ILES
    bsr Decompacte
    else
    ; Une fois le flux lu, sa place sert à la table des paires.
    lea 32000(a1),a4
    movea.l a0,a6
    bsr PeintureLoad
    tst.l d0
    bne .echecImage
    endc
    lea Teintes(pc),a0
    bsr Palette
    st Dessin
    ifnd ILES
    bra.s LanceJeu
.echecImage
    st Dessin
    moveq #-1,d0
    bra RetourLanceur
    endc
LanceJeu
    ; Replacer la pile du parent dans les 2 Kio du début de l'image.
    ; Le TOS peut réutiliser tout le reste pendant le Pexec.
    lea Image+2048(pc),sp
    move.l sp,d0
    sub.l a5,d0
    move.l d0,-(sp)
    move.l a5,-(sp)
    clr.w -(sp)
    move.w #$4a,-(sp)
    trap #1
    lea 12(sp),sp
    tst.l d0
    bmi.s RetourLanceur
    bsr ChargeJeu
RetourLanceur
    move.l d0,d4
    tst.b Dessin
    beq.s .verifie
    lea Ancienne,a0
    bsr Palette
    pea Curseur(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
.verifie
    tst.l d4
    bpl.s Sortie
    pea Erreur(pc)
    move.w #9,-(sp)
    trap #1
    addq.l #6,sp
Sortie
    clr.w -(sp)
    trap #1

; Pexec 5 réserve la base d'un enfant, son environnement et la TPA.
; Seul le lanceur autonome de pack.rb est accepté (pas de relogements).
; Les blocs du mode 4 restent au parent et sont libérés par son Pterm.
ChargeJeu
    clr.l -(sp)
    pea Vide(pc)
    clr.l -(sp)
    move.w #5,-(sp)
    move.w #$4b,-(sp)
    trap #1
    lea 16(sp),sp
    tst.l d0
    bmi .fin
    move.l d0,a5
    move.l 4(a5),d1
    sub.l d0,d1
    cmp.l #TailleRam+256,d1
    blo .echec
    ifd CONTINENT
    clr.l 132(a5)
.relit
    endc
    clr.w -(sp)
    pea Jeu(pc)
    move.w #$3d,-(sp)
    trap #1
    addq.l #8,sp
    tst.l d0
    bmi .fin
    move.w d0,d6
    lea 256(a5),a4
    move.l a4,8(a5)
    move.l #TailleTexte,12(a5)
    move.l a4,a0
    adda.l #TailleTexte,a0
    move.l a0,16(a5)
    clr.l 20(a5)
    move.l a0,24(a5)
    move.l #TailleRam-TailleTexte,28(a5)
    ; Stocker le fichier entier à partir des 28 derniers octets
    ; inutilisés de la ligne de commande vide, avant TEXT.
    suba.w #28,a4
    move.l #TailleTexte+32,d5
    move.l a4,-(sp)
    move.l d5,-(sp)
    move.w d6,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    adda.l d5,a4
    sub.l d0,d5
    move.w d6,-(sp)
    move.w #$3e,-(sp)
    trap #1
    addq.l #4,sp
    tst.l d5
    bne.s .echec
    lea Entete(pc),a0
    lea 228(a5),a1
    moveq #6,d0
.verifie
    cmpm.l (a0)+,(a1)+
    dbne d0,.verifie
    bne.s .echec
    tst.l -4(a4)
    bne.s .echec
    ifd CONTINENT
    move.l a5,-(sp)
    endc
    clr.l -(sp)
    move.l a5,-(sp)
    clr.l -(sp)
    move.w #4,-(sp)
    move.w #$4b,-(sp)
    trap #1
    lea 16(sp),sp
    ifd CONTINENT
    move.l (sp)+,a5
    ; Le mode 4 n'a libéré ni la base ni la mémoire appartenant au
    ; parent. Réemployer le même bloc pour revenir des quais au val.
    cmp.w #$5642,d0
    beq .relit
    endc
.fin
    rts
.echec
    moveq #-1,d0
    rts


Palette
    move.l a0,-(sp)
    move.w #6,-(sp)
    trap #14
    addq.l #6,sp
    move.w #37,-(sp)
    trap #14
    addq.l #2,sp
    rts
    ifd ILES
STUB equ 1
    include "../../sdk/asm/common/pack.i"
    endc
Jeu dc.b 92,'RAID.PRG',0
Vide dc.b 0,13,0
Cache dc.b 27,'f',0
Curseur dc.b 27,'E',27,'e',0
Erreur dc.b 'Cannot launch RAID.PRG',13,10,0
    even
    include "attente.i"
Noir dcb.w 16,0
Ancienne dcb.w 16,0
Dessin dc.w 0
    ifd ILES
Teintes incbin "out/attente2.pal"
Image incbin "out/attente2.dat"
    else
Teintes incbin "out/attente.pal"
Image incbin "out/peinture.PAK"
    endc
FinImage
    ifnd ILES
    ; Rendre aussi le lecteur au TOS lors du Mshrink.
    include "out/peinture.i"
    ifne PeintureBytes-32000
    fail "Unexpected loading screen size"
    endc
    ifgt PeintureWork-(FinImage-Image)
    fail "Loading table overlaps reader"
    endc
    endc
    iflt FinImage-Image-2048
    fail "Loading image cannot hold the launcher stack"
    endc
    even
    section bss
    ds.b 2048
FinPile
    end
