    include "out/phare.i"
VisagesMotifs equ Cloches+2*8960
FinChargee dc.w 0
PasCloche dc.w 0
AppuisPhare dc.w 0
ToucheCloche dc.b 0
    even
; Le dernier lot précède les quartiers, sans changer l'adresse relative
; de la visite. La banque des attaques ne sert plus avant la relecture.
LitPhare
    move.w #2,-(sp)
    move.w FichierPort,-(sp)
    move.l #-LectureMarees-TailleAdieux-TaillePhare,-(sp)
    move.w #$42,-(sp)
    trap #1
    lea 10(sp),sp
    tst.l d0
    bmi .erreur
    move.l #TaillePhare,d5
    bsr LitPort
    bne .erreur
    lea Ecran,a0
    lea Horde,a1
    moveq #0,d1
    moveq #0,d2
.somme
    rol.l #1,d1
    move.b (a0)+,d2
    move.b d2,(a1)+
    add.l d2,d1
    subq.l #1,d5
    bne.s .somme
    cmp.l #SommePhare,d1
    bne.s .erreur
    ; Les six visages des adieux suivent le lot. Quatre vont après les
    ; cloches balancées, deux après le lot lui-même.
    move.l #TailleAdieux,d5
    bsr LitPort
    bne.s .erreur
    lea Ecran,a0
    lea VisagesMotifs,a1
    move.w #4*TailleVisage/4-1,d0
.quatre
    move.l (a0)+,(a1)+
    dbra d0,.quatre
    lea Horde+TaillePhare,a1
    move.w #2*TailleVisage/4-1,d0
.deux
    move.l (a0)+,(a1)+
    dbra d0,.deux
    bsr FermePort
    moveq #16,d0
    lea Motifs,a1
    lea Motifs+TailleFuite,a4
    bsr OuvrePlan
    tst.l d0
    bne.s .fin
    ; Deux amplitudes de balancement autour de la suspente.
    lea Cloches,a0
    moveq #6,d4
    bsr BalanceBronze
    moveq #13,d4
    bsr BalanceBronze
    st FinChargee
    clr.w Transition
    moveq #0,d0
.fin
    rts
.erreur
    bsr FermePort
    moveq #-1,d0
    rts

OuvrePlan
    lea Horde,a0
    lea (a0,d0.w),a2
    moveq #0,d1
    move.w (a2)+,d1
    adda.l d1,a0
    moveq #0,d0
    move.w (a2),d0
    bra DecompacteSur

DebutPhare
    ; NgAligneEcran vient de replacer Dos sur la première page.
    clr.w Page
    clr.w SonActif
    clr.w Bruit
    lea Touches,a0
    moveq #63,d0
.clavier
    clr.l (a0)+
    dbra d0,.clavier
    clr.l MilieuxManquants
    clr.l PontManquant
    clr.w EnAttente
    clr.w EffetDemo
    clr.w Tempete
    clr.w CoupsPhare
    clr.w EchoPhare
    clr.w PasCloche
    clr.w AppuisPhare
    clr.b Paquet
    clr.b MancheZero
    clr.b Manche
    clr.b FrontFeu
    clr.w Capitaine
    move.w #1,Sens
    clr.l Pulsation
    move.w #4,Bilan
    move.w #2,FilmMer
    move.l #SoirPhare,TeinteSort
    lea GrosPlanTemps(pc),a0
    clr.l (a0)+
    clr.w (a0)
    bsr ConstruitDouble
    moveq #0,d0
PlanPhare
    clr.b ToucheCloche
    clr.b FrontFeu
    move.w d0,CleRade
    cmp.w #12,d0
    beq.s .carte
    lea Arches,a1
    lea Arches+32000,a4
    cmp.w #4,d0
    bne.s .lit
    lea Arches+16000,a1
.lit
    bsr OuvrePlan
    tst.l d0
    bne.s .erreur
    bsr ConvertitPhare
    bra.s .pret
.carte
    ; Laisser la mer entre les bandeaux de 32 et 48 lignes.
    lea Intact,a1
    lea Intact+12800,a4
    bsr OuvrePlan
    tst.l d0
    bne.s .erreur
    lea Intact,a0
    lea Arches,a1
    move.w #1279,d0
.haut
    move.l (a0)+,(a1)+
    dbra d0,.haut
    lea Arches+152*160,a1
    move.w #1919,d0
.bas
    move.l (a0)+,(a1)+
    dbra d0,.bas
    move.w #-1,PhaseNef
    bra.s .pret
.erreur
    jmp OuvreMenu
.pret
    st Feu
    move.w #1,Traversee
    move.w SignalVbl,HorlogeJeu
    rts

SoirPhare
    dc.w $001,$112,$224,$346,$445,$655,$777,$013
    dc.w $125,$236,$210,$421,$631,$752,$776,$712

; Plan 0, Bram franchit la jetée. Plan 4, le joueur donne trois coups.
; Plan 8, le bracelet répond pendant que la nef prend le large.
SignalEira
    ; Capturer aussi les pressions terminées entre deux images.
    move.w sr,-(sp)
    ori.w #$0700,sr
    move.b Feu,d1
    move.b Manche,d0
    or.b MancheZero,d0
    and.b #$80,d0
    or.b Touches+$1d,d0
    or.b Touches+$1c,d0
    or.b Touches+$39,d0
    move.b d0,Feu
    move.b FrontFeu,d2
    or.b ToucheCloche,d2
    clr.b ToucheCloche
    clr.b FrontFeu
    move.w (sp)+,sr
    addq.w #1,Traversee
    bne.s .plan
    subq.w #1,Traversee
.plan
    cmp.w #12,CleRade
    beq .carte
    cmp.w #8,CleRade
    beq .large
    tst.w CleRade
    bne.s .cloche
    cmp.w #225,Traversee
    blo.s .fin
    moveq #4,d0
    bra PlanPhare
.cloche
    ; Un front capturé et le niveau du même bouton ne valent qu’un coup.
    tst.b d2
    bne.s .ajoute
    tst.b d0
    beq.s .balance
    tst.b d1
    bne.s .balance
.ajoute
    cmp.w #3,AppuisPhare
    bhs.s .balance
    addq.w #1,AppuisPhare
.balance
    tst.w PasCloche
    bne.s .frappe
    move.w CoupsPhare,d0
    cmp.w #3,d0
    beq.s .reponse
    cmp.w AppuisPhare,d0
    beq.s .fin
    move.w #28,PasCloche
.frappe
    subq.w #1,PasCloche
    cmp.w #16,PasCloche
    bne.s .fin
    addq.w #1,CoupsPhare
    move.w #25,Bruit
.fin
    rts
.reponse
    clr.w EchoPhare
    clr.w AppelEira
    clr.w ReculEira
    move.w #-1,PhaseNef
    moveq #8,d0
    bra PlanPhare
.large
    ; Treize secondes en PAL comme en NTSC. Une seule décision par top
    ; de 20 ms, même quand deux VBL consécutives affichent le même top.
    ; Le temps des six gros plans ne compte pas : le navire les attend.
    moveq #0,d0
    move.w Traversee,d0
    cmp.w #1800,SeuilDemo
    bne.s .pal
    mulu #5,d0
    divu #6,d0
.pal
    ; Le sursis se compte en tops, après la mise à l'échelle NTSC.
    sub.w SursisPhare(pc),d0
    cmp.w ReculEira,d0
    beq .fin
    lea GrosPlanTemps(pc),a0
    tst.w (a0)
    beq.s .navire
    ; Trois secondes de gros plan : le visage monte du noir, y retourne,
    ; puis la mer reprend sa teinte.
    addq.w #1,SursisPhare-GrosPlanTemps(a0)
    subq.w #1,(a0)
    bne.s .fonduVisage
    move.l #SoirPhare,TeinteSort
    rts
; Huit niveaux d'encre, deux tops par niveau, à l'entrée comme à la
; sortie. A0 = GrosPlanTemps. Détruit D0-D3/D6-D7/A1-A2.
.fonduVisage
    move.w (a0),d0
    move.w #150,d1
    sub.w d0,d1
    cmp.w d0,d1
    bls.s .fvCote
    move.w d0,d1
.fvCote
    lsr.w #1,d1
    cmp.w #7,d1
    bls.s .fvNiveau
    moveq #7,d1
.fvNiveau
    cmp.w NiveauFondu-GrosPlanTemps(a0),d1
    beq.s .fvFin
    move.w d1,NiveauFondu-GrosPlanTemps(a0)
    move.l TeinteVisage-GrosPlanTemps(a0),a1
    lea TeinteFondu(pc),a2
    moveq #15,d7
.fvEncre
    move.w (a1)+,d0
    moveq #0,d3
    moveq #2,d6
.fvComposante
    move.w d0,d2
    and.w #7,d2
    mulu d1,d2
    addq.w #3,d2
    divu #7,d2
    lsr.w #4,d3
    lsl.w #8,d2
    or.w d2,d3
    lsr.w #4,d0
    dbra d6,.fvComposante
    move.w d3,(a2)+
    dbra d7,.fvEncre
    move.l #TeinteFondu,TeinteSort
.fvFin
    rts
.navire
    move.w d0,ReculEira
    move.w NumeroPlan-GrosPlanTemps(a0),d1
    cmp.w #6,d1
    bhs.s .suite
    add.w d1,d1
    lea SeuilsFin(pc),a1
    cmp.w (a1,d1.w),d0
    blo.s .suite
    addq.w #1,NumeroPlan-GrosPlanTemps(a0)
    move.w #150,(a0)
    lsl.w #4,d1
    lea TeintesAdieux(pc),a1
    adda.w d1,a1
    move.l a1,TeinteVisage-GrosPlanTemps(a0)
    ; Le visage est d'abord présenté tout noir.
    move.w #-1,NiveauFondu-GrosPlanTemps(a0)
    move.l #NoirPhare,TeinteSort
    rts
.suite
    tst.w EchoPhare
    beq.s .appel
    subq.w #1,EchoPhare
.appel
    cmp.w #750,d0
    bhs.s .carteFin
    ; Après la dernière réponse, la mer s'éteint. Garder la fin du I
    ; seule à l'écran avant de dévoiler le titre de la traversée.
    cmp.w #612,d0
    blo.s .signal
    cmp.w #660,d0
    bhs .fin
    sub.w #612,d0
    lsr.w #4,d0
    lsl.w #5,d0
    lea NuitPhare(pc),a0
    adda.w d0,a0
    move.l a0,TeinteSort
    rts
.signal
    move.w AppelEira,d1
    cmp.w #12,d1
    bhs .fin
    add.w d1,d1
    lea .notes(pc),a0
    cmp.w (a0,d1.w),d0
    bne .fin
    addq.w #1,AppelEira
    move.w #12,EchoPhare
    move.w #26,Bruit
    rts
.notes dc.w 25,57,89,180,212,244,360,392,424,520,552,584
.carteFin
    moveq #12,d0
    bsr PlanPhare
    move.l #SoirPhare,TeinteSort
    clr.l Pulsation
    move.w #4,FilmMer
    rts
.carte
    move.w #300,d2
    cmp.w #1800,SeuilDemo
    bne.s .attente
    move.w #360,d2
.attente
    cmp.w Traversee,d2
    bls MerciFin
    cmp.w #75,Traversee
    blo .fin
    tst.b d0
    beq .fin
    tst.b d1
    bne .fin
    bra MerciFin

NuitPhare
    dc.w $000,$001,$113,$235,$436,$655,$666,$002
    dc.w $024,$246,$100,$311,$531,$642,$664,$601
    dc.w $000,$000,$002,$013,$214,$433,$444,$001
    dc.w $012,$024,$000,$100,$310,$420,$442,$400
    dc.w $000,$000,$000,$001,$102,$111,$222,$000
    dc.w $000,$001,$000,$000,$100,$200,$111,$200
NoirPhare
    dcb.w 14,0
    dc.w $775,0
FinSeule
    move.l Dos,a0
    move.w #7999,d7
    moveq #0,d0
.noir
    move.l d0,(a0)+
    dbra d7,.noir
    move.l Dos,a0
    lea 94*160+40(a0),a0
    lea .titre(pc),a2
    moveq #19,d7
    bra TexteVoyage
.titre dc.b '      THE END       '

; Gros plans de la fin. Temps restant, numéro du prochain, tops suspendus.
GrosPlanTemps dc.w 0
NumeroPlan dc.w 0
SursisPhare dc.w 0
NiveauFondu dc.w 0
TeinteVisage dc.l 0
TeinteFondu dcb.w 16,0
; Recul du navire, en tops, où chaque gros plan coupe. Bram puis Eira
; occupent les trois silences entre les quatre réponses du bracelet
; (.notes dans SignalEira). Le dernier choc d'une réponse sonne 23 tops :
; aucun portrait avant sa fin, ni entre deux chocs d'une même réponse.
SeuilsFin dc.w 115,150,270,315,450,485
    include "out/adieux.i"
; Six phrases de vingt lettres, dans l'ordre des gros plans.
PhrasesFin
    dc.b 'EIRA...  COME BACK  '
    dc.b ' BRAM...  FAREWELL  '
    dc.b ' I WAS TOO SLOW...  '
    dc.b ' SO FAR FROM HOME...'
    dc.b 'I WILL FIND YOU EIRA'
    dc.b ' I WILL HOLD ON BRAM'
    even
; Table d'élargissement : chaque bit d'un octet devient deux bits d'un mot.
ConstruitDouble
    lea TableDouble,a0
    moveq #0,d0
.octet
    move.w d0,d1
    moveq #0,d2
    moveq #7,d3
.bit
    add.w d2,d2
    add.w d2,d2
    add.b d1,d1
    bcc.s .zero
    addq.w #3,d2
.zero
    dbra d3,.bit
    move.w d2,(a0)+
    addq.b #1,d0
    bne.s .octet
    rts
; A1 = visage de 80 pixels de large. Le montre seul, doublé, au centre
; d'une page noire : 160 sur 140 à partir de la ligne 22.
; Détruit D0-D1/D5-D7/A0-A2.
GrosPlan
    move.l Dos,a0
    move.w #7999,d7
.noir
    clr.l (a0)+
    dbra d7,.noir
    move.l Dos,a0
    lea 22*160+40(a0),a0
    lea TableDouble,a2
    moveq #HauteurVisage-1,d7
.ligne
    moveq #4,d6
.groupe
    moveq #3,d5
.plan
    moveq #0,d0
    move.b (a1)+,d0
    add.w d0,d0
    move.w (a2,d0.w),d1
    move.w d1,(a0)
    move.w d1,160(a0)
    moveq #0,d0
    move.b (a1)+,d0
    add.w d0,d0
    move.w (a2,d0.w),d1
    move.w d1,8(a0)
    move.w d1,168(a0)
    addq.l #2,a0
    dbra d5,.plan
    addq.l #8,a0
    dbra d6,.groupe
    lea 320-80(a0),a0
    dbra d7,.ligne
    rts

DessinePhare
    cmp.w #8,CleRade
    bne.s .fond
    cmp.w #660,ReculEira
    blo.s .fond
    move.l #NoirPhare,TeinteSort
    bra FinSeule
.fond
    lea Arches,a1
    move.l Dos,a0
    suba.l a6,a6
    move.w #199,d7
    jsr CopieRoute
    cmp.w #12,CleRade
    bne.s .large
    move.w ReculEira,-(sp)
    move.w #320,ReculEira
    bsr NefEira
    move.w (sp)+,ReculEira
    rts
.large
    cmp.w #8,CleRade
    bne .rive
    ; Six gros plans coupent l'éloignement du navire : Bram puis Eira,
    ; trois fois. La peine, l'effondrement, puis le sursaut de Bram et
    ; le courage d'Eira. Chacun a son image, ses encres et sa phrase.
    tst.w GrosPlanTemps
    beq NefEira
    move.w NumeroPlan(pc),d4
    subq.w #1,d4
    move.w d4,d0
    mulu #TailleVisage,d0
    lea VisagesMotifs,a1
    cmp.w #4,d4
    blo.s .visage
    lea Horde+TaillePhare-4*TailleVisage,a1
.visage
    adda.l d0,a1
    move.w d4,-(sp)
    bsr GrosPlan
    move.w (sp)+,d4
    mulu #20,d4
    lea PhrasesFin(pc),a2
    adda.w d4,a2
    move.l Dos,a0
    lea 176*160+40(a0),a0
    moveq #19,d7
    jmp TexteVoyage
.rive
    tst.w CleRade
    bne.s .interieur
    move.w Traversee,d0
    cmp.w #214,d0
    bhs.s .fin
    move.w d0,d6
    and.w #31,d0
    lsr.w #1,d0
    add.w #16,d0
    btst #0,d6
    beq.s .marche
    add.w #224,d0
.marche
    move.w d0,Pose
    bra BramPhare
.fin
    rts
.interieur
    move.w CoupsPhare,d0
    mulu #40,d0
    lea .appel(pc),a2
    adda.w d0,a2
    move.l Dos,a0
    moveq #39,d7
    bsr TexteVoyage
    move.l Dos,a0
    lea 49*160+56(a0),a0
    lea Bronze,a1
    moveq #7,d6
    moveq #70,d5
    move.w PasCloche,d0
    beq.s .pose
    cmp.w #13,d0
    bhi.s .pose
    lea Cloches,a1
    moveq #8,d6
    moveq #80,d5
    cmp.w #6,d0
    blo.s .pose
    cmp.w #11,d0
    bhi.s .pose
    lea 8960(a1),a1
.pose
    moveq #111,d7
    bsr PeintCoque
    move.w PasCloche,d0
    beq.s .repos
    cmp.w #16,d0
    bhi.s .geste
    cmp.w #10,d0
    blo.s .geste
    lea .choc(pc),a1
    move.l Dos,a0
    lea 144*160+56(a0),a0
    moveq #10,d7
.brille
    move.w (a1)+,d1
    or.w d1,2(a0)
    or.w d1,4(a0)
    or.w d1,6(a0)
    not.w d1
    and.w d1,(a0)
    lea 160(a0),a0
    dbra d7,.brille
.geste
    ; Le fer du remontant croise le rebord aux poses 9 et 10.
    moveq #0,d1
    move.b .coup(pc,d0.w),d1
    add.w #19*16,d1
    move.w d1,Pose
    bra.s .bram
.coup dc.b 0,15,15,15,14,14,13,13,12,12,11,11,10,10,10,9,9,8,7,7,6,6,5,4,3,2,1,0
.repos
    clr.w Pose
.bram
    moveq #72,d6
    bra BramPhare
.choc dc.w $0010,$0010,$0092,$0054,$0038,$07ff,$0038,$0054,$0092,$0010,$0010
.appel
    dc.b ' RING BELL   FIRE / CTRL / SPACE   0/3  '
    dc.b ' RING BELL   FIRE / CTRL / SPACE   1/3  '
    dc.b ' RING BELL   FIRE / CTRL / SPACE   2/3  '
    dc.b '         EIRA   CAN YOU HEAR ME         '

BramPhare
    move.w d6,d0
    and.w #15,d6
    lsr.w #4,d0
    lsl.w #3,d0
    add.w #140*160,d0
    tst.w CleRade
    beq.s .ancre
    sub.w #3*160,d0
.ancre
    move.l Dos,a0
    adda.w d0,a0
    jsr CadreNain
    jmp NainRapide

AppelEira dc.w 0
ReculEira dc.w 0
PhaseNef dc.w -1
; La coque rétrécit en seize étapes. Durant chaque étape elle avance
; d'un pixel toutes les trois à quatre images. Intact contient le dernier
; décalage, masque compris, avec un groupe de retenue à droite.
NefEira
    moveq #0,d0
    move.w ReculEira,d0
    cmp.w #600,d0
    bls.s .date
    move.w #600,d0
.date
    move.w d0,d4
    divu #40,d0
    lsl.w #3,d0
    lea Motifs,a1
    lea (a1,d0.w),a2
    adda.w (a2)+,a1
    move.w (a2)+,d3
    move.w (a2)+,d6
    move.w (a2),d7
    mulu #7,d4
    divu #20,d4
    add.w #64,d4
    add.w d4,d3
    move.w d4,d2
    and.w #15,d2
    ; L'identité de la taille et la phase doivent être disjointes.
    add.w d0,d0
    or.w d2,d0
    cmp.w PhaseNef,d0
    beq.s .cache
    move.w d0,PhaseNef
    movem.w d3-d4/d6-d7,-(sp)
    bsr DecaleNef
    movem.w (sp)+,d3-d4/d6-d7
.cache
    moveq #0,d0
    move.w ReculEira,d0
    ; La mer commence à la ligne 125 : la flottaison s'arrête à 130.
    divu #16,d0
    cmp.w #34,d0
    bls.s .eau
    moveq #34,d0
.eau
    neg.w d0
    add.w #164,d0
    btst #4,ReculEira+1
    beq.s .roulis
    addq.w #1,d0
.roulis
    sub.w d7,d0
    mulu #160,d0
    move.l Dos,a0
    adda.w d0,a0
    move.w d7,d1
    mulu #2,d1
    divu #3,d1
    mulu #160,d1
    add.w d1,d0
    move.w d3,d2
    and.w #15,d2
    and.w #$fff0,d3
    lsr.w #1,d3
    add.w d3,d0
    movem.w d0/d2,-(sp)
    and.w #$fff0,d4
    lsr.w #1,d4
    adda.w d4,a0
    lea Intact,a1
    addq.w #1,d6
    move.w d6,d5
    mulu #10,d5
    bsr PeintCoque
    movem.w (sp)+,d0/d2
    tst.w EchoPhare
    beq .texte
    move.l Dos,a0
    adda.w d0,a0
    ; Le reflet traverse les limites des groupes de seize pixels.
    ; Deux flancs dorés et un coeur blanc. Les derniers éclats se resserrent.
    moveq #5,d7
    cmp.w #6,AppelEira
    bls.s .tailleFeu
    moveq #3,d7
.tailleFeu
    cmp.w #5,EchoPhare
    bhi.s .largeFeu
    subq.w #2,d7
.largeFeu
    move.l a0,a1
    move.l a0,a2
    move.w #$8000,d1
    lsr.w d2,d1
    move.w d7,d3
.vertical
    or.w d1,2(a1)
    or.w d1,4(a1)
    or.w d1,6(a1)
    or.w d1,2(a2)
    or.w d1,4(a2)
    or.w d1,6(a2)
    lea -160(a1),a1
    lea 160(a2),a2
    dbra d7,.vertical
    sub.w d3,d2
    add.w d3,d3
.halo
    move.w d2,d0
    asr.w #4,d0
    lsl.w #3,d0
    move.w d2,d1
    and.w #15,d1
    move.w #$8000,d4
    lsr.w d1,d4
    or.w d4,2(a0,d0.w)
    or.w d4,4(a0,d0.w)
    or.w d4,6(a0,d0.w)
    not.w d4
    and.w d4,(a0,d0.w)
    addq.w #1,d2
    dbra d3,.halo
.texte
    cmp.w #25,ReculEira
    blo.s .fin
    cmp.w #145,ReculEira
    bhs.s .fin
    lea .reponse(pc),a2
    move.l Dos,a0
    moveq #39,d7
    bra TexteVoyage
.fin
    rts
.reponse dc.b '          BRAM   I HEAR YOU             '

; D4 = déport du bas en pixels. Le premier rang reste fixe.
BalanceBronze
    lea Bronze,a1
    moveq #7,d6
    moveq #111,d7
    bra.s DecaleForme
DecaleNef
    lea Intact,a0
    moveq #0,d4
DecaleForme
    subq.w #1,d6
.ligne
    tst.w d4
    beq.s .constant
    moveq #111,d2
    sub.w d7,d2
    mulu d4,d2
    divu #111,d2
.constant
    lea VideCoque,a3
    move.w d6,d5
.bloc
    move.l a1,a2
    rept 5
    move.w (a3)+,d0
    swap d0
    move.w (a1)+,d0
    lsr.l d2,d0
    move.w d0,(a0)+
    endr
    move.l a2,a3
    dbra d5,.bloc
    lea VideCoque,a2
    rept 5
    move.w (a3)+,d0
    swap d0
    move.w (a2)+,d0
    lsr.l d2,d0
    move.w d0,(a0)+
    endr
    dbra d7,.ligne
    rts

; Une paire d'indices donne quatre octets de deux bits, un par plan.
; Intact est encore libre avant le départ de la nef. A0-A4 et D0-D7 libres.
ConvertitPhare
    lea Intact,a2
    move.l a2,a1
    moveq #0,d0
.table
    move.w d0,d1
    moveq #0,d2
    moveq #3,d3
.plan
    lsl.l #8,d2
    btst #4,d1
    beq.s .droite
    addq.b #2,d2
.droite
    btst #0,d1
    beq.s .suite
    addq.b #1,d2
.suite
    lsr.b #1,d1
    dbra d3,.plan
    move.l d2,(a1)+
    addq.b #1,d0
    bne.s .table
    lea Arches,a0
    move.l a0,a1
    moveq #19,d5
    cmp.w #4,CleRade
    bne.s .plein
    lea 16000(a1),a1
    moveq #9,d5
.plein
    move.w #199,d7
    lea Inverse,a4
.ligne
    move.w d5,d6
.groupe
    moveq #0,d0
    moveq #0,d1
    rept 2
    rept 4
    moveq #0,d2
    move.b (a1)+,d2
    lsl.w #2,d2
    lsl.l #2,d0
    or.l (a2,d2.w),d0
    endr
    exg d0,d1
    endr
    movep.l d0,0(a0)
    movep.l d1,1(a0)
    addq.l #8,a0
    dbra d6,.groupe
    cmp.w #9,d5
    bne.s .suivante
    ; L'arcade symétrique occupe un demi-écran sur disque.
    move.l a0,a3
    moveq #9,d6
.miroir
    subq.l #8,a3
    rept 4
    moveq #0,d0
    move.b (a3)+,d0
    moveq #0,d1
    move.b (a3)+,d1
    move.b (a4,d1.w),(a0)+
    move.b (a4,d0.w),(a0)+
    endr
    lea -8(a3),a3
    dbra d6,.miroir
.suivante
    dbra d7,.ligne
    rts
