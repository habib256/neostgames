; Les 64 images du fût, puis les six familles de dalles. Les deux
; projections suivent la même règle : une texture de seize tons tourne
; devant une lumière fixe pour chaque colonne et chaque phase de trame.
; La banque des motifs retournés ne sert qu'après PrepareEnvers. Pendant
; la construction elle accueille les tables, sans allonger la réserve.
Paires equ MotifsG
Couples equ Paires+30720         ; quatre paires de 4 x 256 longs au plus
DroiteTons equ Couples+16384     ; seize longs de travail

AnglesPilier equ DroiteTons+64  ; vingt octets de 64 crans de quatre mots
FinProjection equ AnglesPilier+20*64*8

PreparePilier
    ; Pour chaque paire, dérouler un tour de 64 colonnes de 48 mots.
    lea RocheAngles,a0
    lea AnglesPilier,a1
    moveq #19,d4
.octet
    moveq #3,d3
.paire
    move.l a1,a2
    move.w (a0)+,d0
    move.w (a0)+,d1
    moveq #63,d2
.cran
    move.w d0,(a2)
    addq.l #8,a2
    add.w #48*2,d0
    cmp.w d1,d0
    blo.s .suite
    sub.w #64*48*2,d0
.suite
    dbra d2,.cran
    addq.l #2,a1
    dbra d3,.paire
    lea 64*8-8(a1),a1
    dbra d4,.octet
    lea Roche,a0
    lea RocheTons,a1
    lea AnglesPilier,a2
    lea Pilier,a3

; A0 = fiche, A1 = éclairages, A2 = angles, A3 = banque à remplir.
; Écrit tous les octets, même hors du nez. Détruit D0-D7/A0-A6.
Projette
    move.l a0,FicheVue
    move.l a1,SuiteTons
    move.l a2,SuiteAngles
    move.l a3,ColonneVue
    move.w (a0)+,d7             ; nombre de couples de colonnes moins un
    move.w (a0)+,d6             ; surface d'un motif moins un
    move.w (a0)+,d4             ; masque de la ligne dans la trame
    move.w (a0)+,OctetsVue
    lea 12(a0),a4               ; deux décalages par couple, puis la texture
    move.w d7,d0
    addq.w #1,d0
    lsl.w #2,d0
    lea (a4,d0.w),a3
    lea Paires,a0
    moveq #0,d3
.paire
    move.w (a4)+,d0
    lea (a3,d0.w),a1
    move.w (a4)+,d0
    lea (a3,d0.w),a2
    move.w d6,d5
.indice
    ; Deux tons de quatre bits et la phase donnent directement le
    ; déplacement du long à lire dans la table de cette paire.
    moveq #0,d0
    move.b (a1)+,d0
    lsl.w #4,d0
    or.b (a2)+,d0
    lsl.w #2,d0
    add.w d3,d0
    move.w d0,(a0)+
    add.w #1024,d3
    and.w d4,d3
    dbra d5,.indice
    dbra d7,.paire

.octet
    ; Quatre tables, une par paire dans l'octet courant. Pour chaque
    ; phase, combiner les seize encres de gauche avec celles de droite.
    move.l FicheVue,a6
    move.l SuiteTons,a1
    lea BitsPlans,a5
    lea Couples,a0
    moveq #3,d7
    moveq #0,d0
.deux
    move.w 8(a6),d6
.phase
    lea DroiteTons,a2
    moveq #15,d5
.droite
    move.b (a1)+,d0
    move.l 64(a5,d0.w),(a2)+
    dbra d5,.droite
    moveq #15,d5
.gauche
    move.b (a1)+,d0
    move.l (a5,d0.w),d1
    lea DroiteTons,a2
    rept 16
    move.l d1,d2
    or.l (a2)+,d2
    move.l d2,(a0)+
    endr
    dbra d5,.gauche
    dbra d6,.phase
    lea 128(a5),a5
    dbra d7,.deux
    move.l a1,SuiteTons

    move.l ColonneVue,a0
    lea Paires,a1
    move.l a1,BasePaires
    move.w 16(a6),GenresVue
    move.w 10(a6),d5            ; hauteur moins un
    move.w 12(a6),d4            ; pas en octets
    move.w 4(a6),d3
    add.w #1024,d3              ; taille d'une table
    lea Couples,a5
    lea (a5,d3.w),a6
    add.w d3,d3
.genre
    move.l FicheVue,a4
    move.w 14(a4),d7            ; nombre de crans moins un
    move.l SuiteAngles,d2
.cran
    ; Quatre positions dans la texture pour les huit pixels de ce cran.
    move.l d2,a4
    addq.l #8,d2
    movem.w (a4),a1-a4
    move.l BasePaires,d1
    adda.l d1,a1
    adda.l d1,a2
    adda.l d1,a3
    adda.l d1,a4
    move.w d5,d6
.ligne
    move.w (a1)+,d0
    move.l (a5,d0.w),d1
    move.w (a2)+,d0
    or.l (a6,d0.w),d1
    move.w (a3)+,d0
    add.w d3,d0
    or.l (a5,d0.w),d1
    move.w (a4)+,d0
    add.w d3,d0
    or.l (a6,d0.w),d1
    movep.l d1,0(a0)
    adda.w d4,a0
    dbra d6,.ligne
    dbra d7,.cran
    move.l FicheVue,a4
    moveq #0,d0
    move.w 18(a4),d0
    add.l d0,BasePaires
    subq.w #1,GenresVue
    bpl.s .genre
    move.l d2,SuiteAngles
    ; Dans un groupe de seize pixels, avancer d'un octet puis de sept.
    addq.l #1,ColonneVue
    btst #0,OctetsVue+1
    bne.s .suite
    addq.l #6,ColonneVue
.suite
    subq.w #1,OctetsVue
    bpl .octet
    rts

    section data
Roche       incbin "out/roche.bin"
RocheTons   incbin "out/roche_tons.bin"
RocheAngles incbin "out/roche_angles.bin"
BitsPlans   incbin "out/bits.bin"
    even
    section bss
FicheVue ds.l 1
SuiteTons ds.l 1
SuiteAngles ds.l 1
ColonneVue ds.l 1
BasePaires ds.l 1
GenresVue ds.w 1
OctetsVue ds.w 1
    section text
