; Visite des onze niveaux sur trois pages. Le pont et les six quartiers
; n'ont besoin que d'une phase courante entre deux changements de caméra.
; L'écu de l'écran titre occupe les 10 240 premiers octets des arches.
VueVisite dc.w 0
PagesVisite dc.w 0
PhaseToits dc.w 0
PhasePartielle dc.w 0
SourceFlot dc.l 0
SourceGarde dc.l 0
SourceBateaux dc.l 0
SourceRade dc.l 0
CarteVisite equ Arches+10240
FinCarteVisite equ CarteVisite+27608
FlotVisite equ CacheChemin
RiveVisite equ FlotVisite+2944
PontVisite equ CarteVisite+19328
ToitsVisite equ Berges+47104
DallesPont equ ToitsVisite+4608

FinBalade
    tst.w VueVisite
    beq.s .fin
    clr.b CheminPret
    clr.l PhaseMilieu
    clr.w VueVisite
    lea DallesPont,a1
    lea Muret,a0
    move.l a0,a2
    move.w #1088/4-1,d7
.sol
    move.l (a1)+,(a2)+
    dbra d7,.sol
    jmp PhasesDalles
.fin
    rts

OuvreBalade
    tst.w VueVisite
    bne.s .lu
    lea Muret,a1
    lea DallesPont,a0
    move.w #1088/4-1,d7
.garde
    move.l (a1)+,(a0)+
    dbra d7,.garde
.lu
    move.w PlanDemo,d0
    move.w d0,VueVisite
    clr.w PagesVisite
    move.w #-1,PhaseToits
    move.w #-1,PhasePartielle
    clr.l PhaseMilieu
    clr.b CheminPret
    cmp.w #3,d0
    bne.s .marche
    move.l #Village,SourceBateaux
    move.l #Village+36864,SourceRade
    move.l #Berges,SourceGarde
    move.l #PontBrut,SourceFlot
    bra RangsBalade
.marche
    sub.w #21,d0
    mulu #6,d0
    lea PlansBalade,a2
    adda.w d0,a2
    move.l (a2)+,a0
    moveq #0,d0
    move.w (a2),d0
    lea PlansBalade+QuartierDirect*6+4(pc),a3
    cmpa.l a3,a2
    bne.s .paires
    lea CarteVisite,a1
    lea CarteVisite+27600,a4
    bsr DecompacteSur
    tst.l d0
    bne .erreur
    bra.s .plan
.paires
    ; Relire les huit octets de chaque groupe avant les deux MOVEP.L.
    ; L'écriture avance donc un groupe derrière la lecture.
    lea CarteVisite+8,a1
    lea FinCarteVisite,a4
    bsr DecompacteSur
    tst.l d0
    bne .erreur
    ; Les toits sont recalculés après cette conversion. Garder les
    ; arches et le parapet indépendants du choix de table du SDK.
    lea ToitsVisite,a2
    bsr NgPairsInit
    lea CarteVisite+8,a0
    lea CarteVisite,a1
    move.w #27600/8-1,d7
    bsr NgPairs
.plan
    move.l #CarteVisite+10880,SourceBateaux
    move.l #CarteVisite+10880+4608,SourceRade
    move.l #CarteVisite+19328,SourceGarde
    move.l #CarteVisite+22656,SourceFlot
    lea CarteVisite+25968,a1
    lea Muret,a0
    jsr PrepareDalles
    bra.s RangsBalade
.erreur
    rts

; Une période de parapet mesure 128 pixels. Quatre phases sur la source
; déjà lue, quatre dans le cache du sentier. Les 512 pixels de la berge
; d'origine restent intacts pour lancer le pont jouable depuis le menu.
RangsBalade
    move.l SourceGarde,a1
    lea PontVisite,a0
    moveq #12,d7
.rang
    rept 16
    move.l (a1)+,(a0)+
    endr
    lea 192(a1),a1
    dbra d7,.rang
    move.l a0,a1
    lea PontVisite,a0
    moveq #12,d4
    moveq #27,d5
    moveq #2,d2
.phase
    cmp.w #8,d2
    bne.s .decale
    lea RiveVisite,a1
.decale
    jsr DecalePlan
    addq.w #2,d2
    cmp.w #16,d2
    blo.s .phase
    moveq #0,d0
    rts

VisitePort
    cmp.w VueVisite,d0
    beq.s .prete
    bsr OuvreBalade
    tst.l d0
    beq.s .prete
    bsr FinBalade
    jmp OuvreMenu
.prete
    ; Préparer les bandes pendant que le Shifter consomme la page
    ; précédente. Ne jamais commencer à dessiner sur la page balayée.
    move.l Camera,d0
    lsr.l #1,d0
    move.l SourceFlot,a1
    lea PhaseMilieu,a4
    lea FlotVisite,a5
    moveq #45,d7
    jsr PrepareCourte
    bsr AnticipeToits
    jsr AttendPage
    move.w PlanDemo,d0
    lea CielDemo,a2
    adda.w Page,a2
    cmp.w (a2),d0
    beq.s .mouvant
    move.w d0,(a2)
    addq.w #1,PagesVisite
    lea CarteVisite,a1
    cmp.w #3,d0
    bne.s .haut
    lea Horizon+2560,a1
.haut
    move.l Dos,a0
    lea 2560(a0),a0
    suba.l a6,a6
    moveq #67,d7
    jsr CopieRoute
.mouvant
    move.w Camera+2,d4
    lsr.w #2,d4
    and.w #254,d4
    lea PositionToits,a2
    adda.w Page,a2
    cmp.w (a2),d4
    beq.s .eau
    move.w (a2),d0
    move.w d4,(a2)
    tst.w d0
    bmi.s .premieres
    ; Tant qu'une page attend son ciel, la carte doit le garder intact.
    ; Composer la frise sur la page elle-même, comme à l'ouverture.
    cmp.w #3,PagesVisite
    blo.s .premieres
    cmp.w PhaseToits,d4
    beq.s .copie
    bsr PrepareToits
    move.w d4,PhaseToits
    lea CarteVisite,a0
    bsr ComposeToits
.copie
    ; Les huit lignes de fond au-dessus des mâts sont fixes. Les
    ; charger sur chaque page à l’ouverture, puis ne copier que la
    ; partie mobile, même quand les trois pages changent de phase.
    lea CarteVisite+1280,a1
    move.l Dos,a0
    lea 92*160(a0),a0
    moveq #31,d7
    suba.l a6,a6
    jsr CopieRoute
    bra.s .eau
.premieres
    bsr PrepareToits
    move.l Dos,a0
    lea 84*160(a0),a0
    bsr ComposeToits
.eau
    move.l Dos,a0
    lea 124*160(a0),a0
    move.w Camera+2,d0
    lsr.w #1,d0
    and.w #112,d0
    lea FlotVisite,a1
    jsr PontCompact
    move.l Camera,d0
    add.l d0,d0
    divu #3,d0
    lea PontVisite,a1
    btst #3,d0
    beq.s .pres
    lea RiveVisite,a1
.pres
    moveq #6,d1
    and.w d0,d1
    mulu #416,d1
    adda.w d1,a1
    moveq #12,d7
    jsr TraveeCompacte
    move.w Camera+2,d0
    jmp SolRoute

; Les trois ciels sont maintenant sur leurs pages. Les huit tops de
; chaque déplacement de la frise paient deux moitiés de décalage puis
; une seule composition. Les tops pairs servent déjà à déplacer l'eau.
AnticipeToits
    cmp.w #3,PagesVisite
    blo .fin
    move.w Camera+2,d4
    moveq #7,d0
    and.w d4,d0
    btst #0,d0
    beq .fin
    addq.w #8,d4
    lsr.w #2,d4
    and.w #254,d4
    cmp.w #7,d0
    beq.s .compose
    move.w d4,d2
    and.w #14,d2
    move.l SourceBateaux,a1
    lea ToitsVisite,a0
    moveq #15,d7
    cmp.w #3,d0
    bne.s .seconde
    move.w d4,PhasePartielle
    jmp RangeesPignons
.seconde
    cmp.w #5,d0
    bne.s .fin
    ; Le rideau peut libérer la caméra au milieu du cycle de huit
    ; tops. Dans ce cas, laisser PrepareToits refaire la phase entière.
    cmp.w PhasePartielle,d4
    bne.s .fin
    move.w d4,CleMilieu
    lea 2048(a1),a1
    lea 2048(a0),a0
    jsr RangeesPignons
    jmp MasquesPignons
.compose
    cmp.w CleMilieu,d4
    bne.s .fin
    move.w d4,PhaseToits
    lea CarteVisite,a0
    bra.s ComposeToits
.fin
    rts

ComposeToits
    move.w d4,-(sp)
    move.l SourceRade,a1
    moveq #7,d7
    suba.l a6,a6
    jsr CopieRoute
    move.w (sp)+,d4
    lea ToitsVisite,a2
    jmp PosePignons

PrepareToits
    cmp.w CleMilieu,d4
    beq.s .fin
    move.w d4,CleMilieu
    move.w d4,d2
    and.w #14,d2
    move.l SourceBateaux,a1
    lea ToitsVisite,a0
    jmp DecaleMaisons
.fin
    rts
