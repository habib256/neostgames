; L'index et les tailles restent dans le programme. Une fois le lot lu,
; les 64 premiers Kio des pages servent au désentrelacement et les 4 Kio
; suivants à la table de couples. La quatrième page garde les escales.
NG_PAIRS_WIDE equ 1
    include "../../sdk/asm/common/pairs.i"
PairesBanque macro
    lea \1,a0
    move.l a0,a1
    move.w #(\2)/8-1,d7
    bsr NgPairs
    endm

PlansVal
    lea Ecran,a2
    bsr NgPairsInit
    PairesBanque Intact,116*160
    PairesBanque Village+40960+116*160,22400
    PairesBanque Berges+26624,26624
    rts

; Les chutes communes sont déjà installées. L'écu occupe les premiers
; 10240 octets des arches. Le reste est libre jusqu'à FabriquePont.
ResteChutes equ Arches+10240
TailleReste equ 9164-5228
PlansQuais
    Recompose Horde,Motifs,4
    lea Horde+4,a0
    move.w #(Motifs-Horde)/2-3,d0
    bsr DeltaListe
    Recompose ResteChutes,ResteChutes+TailleReste,4
    lea ResteChutes+4,a0
    move.w #TailleReste/2-3,d0
    bsr DeltaListe
    ; L'index passe de 20 à 40 mots. Déplacer en arrière uniquement
    ; au premier passage depuis la vallée. Une reprise peut garder le port.
    cmp.w #40,Chutes
    bne.s .index
    lea Chutes+40+5228,a0
    lea 40(a0),a1
    move.w #5228/4-1,d0
.bram
    move.l -(a0),-(a1)
    dbra d0,.bram
.index
    lea ResteChutes,a0
    lea Chutes,a1
    moveq #80/4-1,d0
.entete
    move.l (a0)+,(a1)+
    dbra d0,.entete
    lea 5228(a1),a1
    move.w #(TailleReste-80)/4-1,d0
.corps
    move.l (a0)+,(a1)+
    dbra d0,.corps

    Recompose Motifs,Motifs+(Voilier-Motifs)/5,2
    Recompose Voilier,BanqueRaid,2
    Recompose Paysages,FinFuite,2
    Recompose BanqueRoi,FinRoi,2
    lea Ecran+65536,a2
    bsr NgPairsInit
    PairesBanque Horizon,13440
    PairesBanque Village,8448
    PairesBanque Berges,3328
    PairesBanque PontBrut,3312
    PairesBanque Muret,1632
    PairesBanque BanqueRaid+480,FinRaid-BanqueRaid-480
    PairesBanque Bandeau,PiecesRoi-Bandeau
    lea Motifs,a3
    move.w #(Voilier-Motifs)/10-1,d6
    bsr.s MotifsMasques
    lea BlocsChutes+6500,a3
    move.w #(Arcade-BlocsChutes-6500)/10-1,d6
MotifsMasques
    ; Sauver seulement les masques. La sortie rattrape les quatre
    ; plans du dernier groupe exactement au dernier mot.
    move.l a3,a0
    lea Ecran,a1
    move.w d6,d7
.masques
    move.w (a0)+,(a1)+
    dbra d7,.masques
    move.l a0,a1
    move.w d6,d7
    bsr NgPairs
    lea Ecran,a0
    move.l a3,a1
    move.w d6,d0
    addq.w #1,d0
    add.w d0,d0
    adda.w d0,a1
.groupe
    move.w (a0)+,(a3)+
    move.l (a1)+,(a3)+
    move.l (a1)+,(a3)+
    dbra d6,.groupe
    rts
