; Après les quais, six quartiers jusqu'au phare. La table n'est jamais
; fournie par la disquette. Le générateur attribue leurs flux aux espaces
; devenus libres après le duel, hors des 108 lignes de la vue de retour.
NbQuartiers equ 6
ReserveMarche equ Village+40960+108*160
ReserveCale equ Berges+26624
PlansPort
    include "out/marees.i"
    ifgt LectureMarees-128000
    fail "Harbor input overflow"
    endc

; Un dernier lot aligné, juste après la musique. En cas d'erreur, suivre
; la même sortie propre que pour les quatorze autres blocs de PORT.PAK.
LitQuartiers
    ; Le lot du phare ne sera lu qu'après le dernier combat.
    move.w #1,-(sp)
    move.w FichierPort,-(sp)
    move.l #TaillePhare+TailleAdieux,-(sp)
    move.w #$42,-(sp)
    trap #1
    lea 10(sp),sp
    tst.l d0
    bpl.s .pret
    moveq #-1,d0
    rts
.pret
    lea PlansPort(pc),a5
    bra.s ChargeQuartiers
; Avant le premier titre, lire le même lot depuis la fin de PORT.PAK.
; Les 3 pages et le tampon de lecture sont alors à la disposition du TOS.
LitVisite
    lea NomPort,a0
    bsr OuvrePort
    tst.l d0
    bpl.s .ouvert
    lea RacinePort,a0
    bsr OuvrePort
    tst.l d0
    bmi.s .fin
.ouvert
    move.w d0,FichierPort
    move.w #2,-(sp)
    move.w d0,-(sp)
    move.l #-LectureMarees,-(sp)
    move.w #$42,-(sp)
    trap #1
    lea 10(sp),sp
    tst.l d0
    bmi.s .ferme
    lea PlansBalade(pc),a5
    bsr.s ChargeQuartiers
.ferme
    move.l d0,-(sp)
    bsr FermePort
    move.l (sp)+,d0
.fin
    rts
ChargeQuartiers
    move.l #LectureMarees,d5
    bsr LitPort
    bne.s .erreur
    lea Ecran,a0
    moveq #0,d1
    moveq #0,d2
.somme
    rol.l #1,d1
    move.b (a0)+,d2
    add.l d2,d1
    subq.l #1,d5
    bne.s .somme
    cmp.l #SommeMarees,d1
    bne.s .erreur
    lea Ecran,a0
    move.l a5,a2
    moveq #NbQuartiers-1,d2
.bloc
    move.l (a2)+,a1
    move.w (a2)+,d1
    subq.w #1,d1
    lsr.w #1,d1
.copie
    move.w (a0)+,(a1)+
    dbra d1,.copie
    dbra d2,.bloc
    moveq #0,d0
    rts
.erreur
    moveq #-1,d0
    rts

; Les couples de pixels AB deviennent quatre octets de deux bits,
; un par plan. La table ne survit pas à la fabrication des arches.
FinVuePort equ Arches+27600
CouplesPort
    lea FinVuePort,a2
RemplitCouples
    moveq #0,d0
.suite
    move.w d0,d1
    rept 4
    move.w d1,d2
    and.b #1,d2
    move.w d1,d3
    lsr.b #3,d3
    and.b #2,d3
    or.b d3,d2
    move.b d2,(a2)+
    lsr.b #1,d1
    endr
    addq.b #1,d0
    bne.s .suite
    rts

; A0 = couples, A1 = destination, A2 = table. D7 = groupes de 16 - 1.
; Écrire séparément les octets hauts et bas des quatre plans du Shifter.
PlanPort
    moveq #0,d0
.ligne
octetPort set 0
    rept 2
    move.b (a0)+,d0
    lsl.w #2,d0
    move.l (a2,d0.w),d1
    rept 3
    moveq #0,d0
    move.b (a0)+,d0
    lsl.w #2,d0
    lsl.l #2,d1
    or.l (a2,d0.w),d1
    endr
    movep.l d1,octetPort(a1)
    moveq #0,d0
octetPort set octetPort+1
    endr
    addq.l #8,a1
    dbra d7,.ligne
    rts

; Le changement intervient après les chevrons de la dernière vague.
; Aucune des quatre pages affichables n'est utilisée comme tampon.
PasseQuartier
    move.w Quartier,d0
    bsr.s InstalleQuartier
    beq.s .sansMenu
    jmp OuvreMenu
.sansMenu
    move.w #160,X
    move.w #1,Sens
    clr.w Vague
    jmp Renforts

; Au menu ou lors du démarrage sur un profil, ne pas rejouer le film
; des quais. Le numéro déjà gagné correspond directement au tableau.
ReprendQuartier
    move.w NiveauDepart,d0
    subq.w #6,d0
InstalleQuartier
    move.w d0,-(sp)
    mulu #6,d0
    lea PlansPort(pc),a2
    adda.w d0,a2
    move.l (a2)+,a0
    moveq #0,d0
    move.w (a2),d0
    lea Arches,a1
    lea FinVuePort,a4
    bsr DecompacteSur
    tst.l d0
    bne .invalide
    bsr CouplesPort
    lea Arches,a0
    lea FinVuePort,a2
    lea Horizon+16*160,a1
    move.w #10880/8-1,d7
    bsr PlanPort
    lea Village,a1
    move.w #8448/8-1,d7
    bsr PlanPort
    lea Berges,a1
    move.w #3328/8-1,d7
    bsr PlanPort
    lea PontBrut,a1
    move.w #3312/8-1,d7
    bsr PlanPort
    lea Muret,a1
    move.w #1632/8-1,d7
    bsr PlanPort
    jsr DecaleDecor
    bsr FabriquePont
    jsr EffacePanneau
    move.l #-1,VueFond
    move.l #36864,Camera
    move.w (sp)+,Quartier
    addq.w #1,Quartier
    ; Pendant la reconstruction, le Shifter et le YM ont conservé la
    ; dernière page. Le récit dispose de sa durée entière dès maintenant.
    move.w SignalVbl,HorlogeJeu
    moveq #0,d0
    rts
.invalide
    addq.l #2,sp
    moveq #-1,d0
    rts

TeintesQuais
    incbin "out/marees.pal"
CielQuartier
    move.w Quartier,d0
EncresPort
    mulu #6,d0
    lea TeintesQuais-6(pc),a1
    move.w (a1,d0.w),$ffff8246.w
    move.l 2(a1,d0.w),$ffff8248.w
    rts
