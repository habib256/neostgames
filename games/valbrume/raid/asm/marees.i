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
    lea ChargementPort(pc),a5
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
    lea Ecran,a1
    move.l #LectureMarees,d0
    bsr NgChecksum
    cmp.l #SommeMarees,d1
    bne.s .erreur
    lea Ecran,a0
    move.l a5,a2
    moveq #NbQuartiers-1,d2
    ifgt NbFragments
    lea ChargementPort(pc),a1
    cmpa.l a1,a5
    bne.s .bloc
    addq.w #NbFragments-1,d2
    endc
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

; La table des couples est libre dès que le dernier plan est copié.
; Elle ne survit pas à la fabrication des arches.
FinVuePort equ Arches+27600
    ifgt 27600+NG_PAIRS_BYTES-16*2944
    fail "Pixel table exceeds bridge cache"
    endc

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
    ifgt NbFragments
    ; Recoller un seul flux dans la future table de couleurs. La fin de
    ; vue est exclue de la destination du décodeur, y compris le bourrage.
    lea FinVuePort,a1
    cmpa.l a1,a0
    bne.s .entier
    lea FragmentsPort(pc),a2
    moveq #NbFragments-1,d2
.fragment
    move.l (a2)+,a3
    move.w (a2)+,d1
    lsr.w #1,d1
    subq.w #1,d1
.mot
    move.w (a3)+,(a1)+
    dbra d1,.mot
    dbra d2,.fragment
.entier
    endc
    lea Arches,a1
    lea FinVuePort,a4
    bsr DecompacteSur
    tst.l d0
    bne .invalide
    lea FinVuePort,a2
    cmp.w #QuartierDirect,(sp)
    beq.s .direct
    bsr NgPairsInit
.direct
    lea Arches,a0
    lea Horizon+16*160,a1
    move.w #10880/8-1,d7
    bsr .plan
    lea Village,a1
    move.w #8448/8-1,d7
    bsr .plan
    lea Berges,a1
    move.w #3328/8-1,d7
    bsr .plan
    lea PontBrut,a1
    move.w #3312/8-1,d7
    bsr .plan
    lea Muret,a1
    move.w #1632/8-1,d7
    bsr .plan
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
.plan
    cmp.w #QuartierDirect,4(sp)
    bne NgPairs
.copie
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    dbra d7,.copie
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
