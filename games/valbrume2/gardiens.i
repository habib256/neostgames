; Le roi du port et le gardien de la montagne. Quatre poses de 64x40
; dans la fin du tampon de mer, au-delà des deux profils de l'archer.
BaseRoi equ BaseArc+TableArc+2*ProfilArc
    ifgt BaseRoi+6400-ReserveVallee
    fail "Guardian sprites overflow"
    endc
RoiDebut
    lea RoiPort,a1
    cmp.w #9,Etape
    beq.s .charge
    cmp.w #19,Etape
    bne .fin
    lea RoiPierre,a1
.charge
    tst.b MemeSalle
    bne.s .ferme
    move.l a0,-(sp)
    move.l a1,a0
    lea Vallee+BaseRoi,a1
    move.l Dos,a6
    bsr Decompacte
    move.l (sp)+,a0
.ferme
    move.w #1,Verrou
    clr.w Trames
.fin
    rts

RoiPas
    tst.w RoiVie
    bne.s .veille
    tst.w Verrou
    beq .fin
    cmp.w #7,Butin
    bne .fin
    moveq #3,d0
    cmp.w #9,Etape
    beq.s .entre
    cmp.w #19,Etape
    bne .fin
    cmp.w #3,VagueNo
    bne .fin
    tst.w VagueReste
    bne .fin
    addq.w #1,d0
.entre
    clr.w Crabes+8
    clr.w Crabes+20
    move.w d0,RoiVie
    move.w #36,RoiTemps
    rts
.veille
    ; Le plastron bloque le passage. Il reste assez de place pour
    ; atterrir à gauche, face au cœur et hors de la silhouette du roi.
    cmp.w #112*16,BramY
    bhi.s .onde
    cmp.w #252*16,BramX
    bls.s .onde
    move.w #252*16,BramX
    clr.w Elan
.onde
    tst.w RoiRetour
    beq.s .normal
    addq.w #5,RoiOnde
    cmp.w #288,RoiOnde
    bhs RoiTouche
    rts
.normal
    tst.w RoiOnde
    beq.s .cycle
    bsr OndePas
    tst.w RoiVie
    beq .fin
.cycle
    cmp.w #2,RoiPose
    beq .coeur
    subq.w #1,RoiTemps
    bne .fin
    cmp.w #1,RoiPose
    beq .frappe
    move.w #1,RoiPose
    move.w #44,RoiTemps
    clr.w RoiType
    clr.w RoiOuvert
    clr.w RoiOnde
    clr.w RoiChute
    cmp.w #19,Etape
    beq.s .pierre
    cmp.w #2,RoiVie
    beq.s .pince
    cmp.w #1,RoiVie
    bne.s .fin
    move.w #2,RoiType
    bra.s .double
.pince
    move.w #1,RoiType
    move.w #60,RoiTemps
    rts
.pierre
    not.w RoiHaut
    cmp.w #3,RoiVie
    bne.s .dernier
    move.w #3,RoiType
    move.w #54,RoiTemps
    rts
.dernier
    cmp.w #1,RoiVie
    bne.s .fin
    move.w #4,RoiType
    st RoiHaut
.double
    move.w #1,RoiSuite
.fin
    rts
.frappe
    move.w #2,RoiPose
    clr.w RoiOuvert
    move.w #72,RoiTemps
    move.w #920,Note
    move.w #16,Duree
    cmp.w #1,RoiType
    beq.s .vertical
    cmp.w #3,RoiType
    beq.s .vertical
    move.w #292,RoiOnde
    cmp.w #1,RoiVie
    bne.s .simple
    move.w #96,RoiTemps
.simple
    tst.w RoiSuite
    beq.s .fin
    move.w #44,RoiTemps
    rts
.vertical
    move.w #108,RoiTemps
    move.w #18,RoiChute
    rts
.coeur
    subq.w #1,RoiTemps
    bne.s .teste
    clr.w RoiPose
    clr.w RoiOuvert
    move.w #32,RoiTemps
    rts
.teste
    tst.w RoiChute
    beq.s .horizontale
    subq.w #1,RoiChute
    cmp.w #5,RoiChute
    bhi .fin
    tst.w RoiChute
    beq .ouvre
    cmp.w #234*16,BramX
    blo .fin
    cmp.w #108*16,BramY
    bhi .fin
    move.w Protection,d0
    or.w Abri,d0
    bne .fin
    bra Blesse
.horizontale
    tst.w RoiSuite
    beq.s .ondeSeule
    cmp.w #1,RoiTemps
    bne .fin
    clr.w RoiSuite
    clr.w RoiHaut
    move.w #1,RoiPose
    move.w #36,RoiTemps
    rts
.ondeSeule
    ; La frappe est fiable quand le projectile est derrière Bram.
    tst.w RoiRetour
    bne .fin
    clr.w RoiOuvert
    move.w BramX,d0
    lsr.w #4,d0
    sub.w #12,d0
    cmp.w RoiOnde,d0
    bls .fin
.ouvre
    st RoiOuvert
    cmp.w #240*16,BramX
    blo .fin
    tst.w Regard
    bne .fin
    move.w BramY,d0
    sub.w #76*16,d0
    cmp.w #28*16,d0
    bhi .fin
    bsr FrappeActive
    beq .fin
    cmp.w #336,Geste
    bne.s RoiTouche
    subq.w #1,RoiVie
RoiTouche
    clr.w RoiRetour
    clr.w RoiOuvert
    clr.w RoiSuite
    clr.w RoiChute
    clr.w RoiOnde
    move.w #3,RoiPose
    move.w #38,RoiTemps
    move.w #8,Tintement
    subq.w #1,RoiVie
    bgt.s .fin
    clr.w RoiVie
    clr.w Verrou
    move.w #100,VagueFete
.fin
    rts

; La vague basse passe sous un saut, la haute au-dessus du casque
; baissé. Une parade précise brise aussi un segment du cœur.
OndePas
    subq.w #3,RoiOnde
    cmp.w #12,RoiOnde
    bhs.s .impact
    clr.w RoiOnde
    rts
.impact
    move.w RoiOnde,d0
    lsl.w #4,d0
    sub.w BramX,d0
    add.w #12*16,d0
    cmp.w #24*16,d0
    bhi.s .fin
    move.w BramY,d0
    tst.w RoiHaut
    beq.s .bas
    tst.w Accroupi
    bne .fin
    add.w #24*16,d0
.bas
    sub.w #82*16,d0
    cmp.w #38*16,d0
    bhi.s .fin
    tst.w Protection
    bne .fin
    tst.w Abri
    bne .fin
    tst.w Regard
    bne.s .blesse
    bsr PareJuste
    beq.s .garde
    bsr TinteEcu
    st RoiRetour
    rts
.blesse
    clr.w RoiOnde
    bra Blesse
.garde
    clr.w RoiOnde
    tst.w Garde
    beq Blesse
.fin
    rts

TexteRoi
    lea RoiNom(pc),a1
    tst.w RoiPose
    beq .oui
    lea RoiBlesse(pc),a1
    cmp.w #3,RoiPose
    beq .oui
    lea RoiRenvoi(pc),a1
    tst.w RoiRetour
    bne .oui
    tst.w RoiOuvert
    bne .ouvert
    lea RoiPince(pc),a1
    cmp.w #1,RoiType
    beq .oui
    lea RoiBloc(pc),a1
    cmp.w #3,RoiType
    beq .oui
    ; D'abord annoncer la hauteur. Sauter dès le début de la pose
    ; ferait retomber Bram avant le passage de la vague.
    lea RoiBas(pc),a1
    tst.w RoiHaut
    beq.s .double
    lea RoiHautTexte(pc),a1
.double
    tst.w RoiSuite
    beq.s .avance
    lea RoiDeux(pc),a1
    cmp.w #2,RoiType
    beq.s .avance
    lea RoiDeuxHauteurs(pc),a1
.avance
    cmp.w #120*16,BramY
    bhi .oui
    move.w RoiOnde,d0
    cmp.w #1,RoiPose
    bne.s .vol
    ; Exprimer le délai de préparation en pixels à trois pixels par
    ; pas. À 68 pixels, le saut couvre les deux bords de la vague.
    move.w RoiTemps,d0
    mulu #3,d0
    add.w #292,d0
.vol
    move.w BramX,d1
    asr.w #4,d1
    sub.w d1,d0
    cmp.w #-12,d0
    blt.s .passee
    sub.w #68,d0
    ble.s .agir
    cmp.w #48*3,d0
    bhi .oui
    addq.w #2,d0
    and.l #$ffff,d0
    divu #3,d0
    move.w d0,TempsAide
    bra.s .oui
.agir
    tst.w Sol
    beq.s .oui
    lea RoiSaute(pc),a1
    move.w #1,ManetteAide
    tst.w RoiHaut
    beq.s .oui
    lea RoiBaisse(pc),a1
    move.w #2,ManetteAide
    bra.s .oui
.passee
    lea RoiSuivant(pc),a1
    bra.s .oui
.ouvert
    move.w RoiTemps,d0
    neg.w d0
    move.w d0,TempsAide
    lea RoiApproche(pc),a1
    cmp.w #240*16,BramX
    blo.s .oui
    cmp.w #92*16,Sol
    bne.s .oui
    lea RoiTourne(pc),a1
    tst.w Regard
    bne.s .oui
    lea RoiFrappe(pc),a1
.oui
    moveq #1,d0
    rts
RoiApproche dc.b " CLOSE IN   "
RoiPince dc.b " CLAW  BACK "
RoiBloc dc.b " ROCK  BACK "
RoiRenvoi dc.b " REFLECTED  "
RoiDeux dc.b " TWO WAVES  "
RoiNom dc.b " GUARDIAN   "
RoiBas dc.b "  LOW WAVE  "
RoiHautTexte dc.b " HIGH BOLT  "
RoiDeuxHauteurs dc.b "HIGH AND LOW"
RoiSuivant dc.b " NEXT WAVE  "
RoiTourne dc.b " FACE RIGHT "
RoiSaute dc.b "  JUMP NOW  "
RoiBaisse dc.b "  DUCK NOW  "
RoiFrappe dc.b " STRIKE NOW "
RoiBlesse dc.b " HEART HIT  "

DessineRoi
    tst.w RoiVie
    beq .fin
    move.l Efface,a2
    move.w #$8000+49*160+128,(a2)+
    move.l a2,Efface
    lea 49*160+128(a6),a0
    move.w RoiVie,d0
    subq.w #1,d0
.vie
    move.l #$0ff00ff0,(a0)
    move.l #$0ff00000,4(a0)
    move.l #$0ff00ff0,160(a0)
    move.l #$0ff00000,164(a0)
    addq.l #8,a0
    dbra d0,.vie
    lea 52*160+128(a6),a0
    lea Vallee+BaseRoi,a1
    move.w RoiPose,d0
    cmp.w #2,d0
    bne.s .pose
    tst.w RoiOuvert
    bne.s .pose
    moveq #1,d0
.pose
    mulu #1600,d0
    adda.w d0,a1
    moveq #39,d7
.ligne
    rept 4
    move.w (a1)+,d0
    move.w d0,d1
    swap d1
    move.w d0,d1
    rept 2
    move.l (a0),d2
    and.l d1,d2
    or.l (a1)+,d2
    move.l d2,(a0)+
    endr
    endr
    lea 128(a0),a0
    dbra d7,.ligne
    bsr Armure
    cmp.w #1,RoiType
    beq.s .special
    cmp.w #3,RoiType
    bne.s .trait
.special
    cmp.w #1,RoiPose
    bne.s .chute
    lea OmbreRoi(pc),a1
    move.w #244,d0
    moveq #80,d1
    bra PetitActeur
.chute
    move.w RoiChute,d1
    beq.s .fin
    move.w #246,d0
    lea RocRoi(pc),a1
    cmp.w #3,RoiType
    bne.s .griffe
    add.w d1,d1
    add.w RoiChute,d1
    neg.w d1
    add.w #81,d1
    bra PetitActeur
.griffe
    add.w d1,d0
    moveq #70,d1
    lea GriffeRoi(pc),a1
    bra PetitActeur
.trait
    move.w RoiOnde,d0
    beq .fin
    lea OndeRoi,a1
    moveq #80,d1
    tst.w RoiHaut
    beq PetitActeur
    moveq #56,d1
    bra PetitActeur
.fin
    rts

    section data
RoiPort incbin "out/crabe.dense"
    even
RoiPierre incbin "out/pierre.dense"
    even
OndeRoi incbin "out/onde.bin"
    section text

; Les éclats restent sur les épaules, dans la zone effacée du gardien.
Armure
    moveq #3,d0
    cmp.w #9,Etape
    beq.s .compte
    addq.w #1,d0
.compte
    sub.w RoiVie,d0
    beq.s .fin
    lea 68*160+136(a6),a0
    subq.w #1,d0
.fissure
    move.w #$0300,d1
    move.l a0,a1
    moveq #5,d2
.trait
    or.w d1,(a1)
    or.w d1,2(a1)
    or.w d1,4(a1)
    ror.w #1,d1
    cmp.w #3,d2
    bne.s .suite
    rol.w #3,d1
.suite
    lea 160(a1),a1
    dbra d2,.trait
    addq.l #8,a0
    dbra d0,.fissure
.fin
    rts
OmbreRoi incbin "out/dangers.bin"
GriffeRoi equ OmbreRoi+120
RocRoi equ OmbreRoi+240
MurOs equ OmbreRoi+360
Statue equ OmbreRoi+480
Pilon equ OmbreRoi+720
Souffle equ OmbreRoi+840
Vanne equ OmbreRoi+960
