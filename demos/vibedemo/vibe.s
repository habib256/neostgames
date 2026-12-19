    include "out/ruban.i"
    section text
    pea Concert
    move.w #38,-(sp)
    trap #14
    addq.l #6,sp
    clr.w -(sp)
    trap #1

; Le TOS garde la gestion du clavier, du pointeur et des interruptions MFP.
    ifd COLLECTION
    dc.b "MDII"
Chapitre dc.w 0
    endc
Concert
    movem.l d2-d7/a2-a6,-(sp)
    move.w #4,-(sp)
    trap #14
    addq.l #2,sp
    tst.w d0
    bne Retour
    btst #1,$ffff820a.w
    beq Retour
    move.w #2,-(sp)
    trap #14
    addq.l #2,sp
    move.l d0,Ancien
    movem.l $ffff8240.w,d0-d7
    movem.l d0-d7,Couleurs
    lea Ruban,a0
    move.w #Taille/2,d0
    bsr NgRibbonInit
    move.l #Pages+255,d0
    clr.b d0
    move.l d0,Dessin
    move.l d0,a0
    add.l #32000,d0
    move.l d0,Autre
    add.l #32000,d0
    move.l d0,Visible
    moveq #2,d1
.page
    lea Decor,a1
    move.w #7999,d0
.copie
    move.l (a1)+,(a0)+
    dbra d0,.copie
    dbra d1,.page
    bsr Attente
    move.w sr,-(sp)
    ori.w #$0700,sr
    ifd COLLECTION
    move.w Chapitre,d0
    ble.s .complet
    subq.w #1,d0
    mulu #192,d0
    move.w d0,Temps
    move.w d0,DebutPose
    add.w #112,d0
    move.w d0,FinPose
.complet
    endc
    bsr VibeMusicStart
    move.l $70.w,Chaine
    move.l #Musique,$70.w
    move.w (sp)+,sr
    movem.l Teintes,d0-d7
    movem.l d0-d7,$ffff8240.w
Boucle
    move.w Temps,d0
    lsr.w #1,d0
    move.w d0,Pose
    ; Effacer les deux plans animés uniquement, sans toucher au titre.
    movea.l Dessin,a0
    lea 34*160(a0),a1
    moveq #0,d1
    move.w #117,d7
.ligne
j set 0
    rept 20
    move.l d1,j(a1)
j set j+8
    endr
    lea 160(a1),a1
    dbra d7,.ligne
    cmp.w #55,d0
    bhi.s Poussiere
    mulu #386,d0
    lea Traits,a4
    adda.l d0,a4
    move.w (a4)+,d7
    subq.w #1,d7
    bmi.s Poussiere
    addq.l #2,a0
.fil
    movem.w (a4)+,d0-d3
    bsr NgLine
    dbra d7,.fil
    subq.l #2,a0
Poussiere
    lea Points,a1
    move.w Pose,d0
    mulu #640,d0
    adda.l d0,a1
    move.w #319,d7
    bsr NgCloud
    bsr Attente
    move.l Dessin,d0
    bsr Affiche
    move.l d0,Cible
    move.l Autre,Dessin
    move.l Visible,Autre
    move.l d0,Visible
    ifd COLLECTION
    tst.w Enchaine
    bne.s .sort
    endc
    move.w #2,-(sp)
    move.w #1,-(sp)
    trap #13
    addq.l #4,sp
    tst.l d0
    beq Boucle
    move.w #2,-(sp)
    move.w #2,-(sp)
    trap #13
    addq.l #4,sp
    ifd COLLECTION
    cmp.b #27,d0
    beq.s .sort
    endc
    cmp.b #32,d0
    bne Boucle
.sort
    bsr Attente
    move.w sr,-(sp)
    ori.w #$0700,sr
    move.l Chaine,$70.w
    bsr VibeMusicStop
    move.w (sp)+,sr
    move.l Ancien,d0
    bsr Affiche
    bsr Attente
    movem.l Couleurs,d0-d7
    movem.l d0-d7,$ffff8240.w
Retour
    ifd COLLECTION
    move.w Enchaine,d0
    endc
    movem.l (sp)+,d2-d7/a2-a6
    rts
Affiche
    move.l d0,d1
    lsr.l #8,d1
    lea $ffff8201.w,a0
    movep.w d1,0(a0)
    rts
Attente
    move.w #37,-(sp)
    trap #14
    addq.l #2,sp
    rts
Musique
    movem.l d0-d7/a0-a6,-(sp)
    bsr VibeMusicTick
    addq.w #1,Temps
    ifd COLLECTION
    move.w Temps,d0
    cmp.w FinPose,d0
    blo.s .texte
    move.w DebutPose,Temps
    ; Deux passages visuels pour entendre la partition complète.
    tst.w Chapitre
    bpl.s .texte
    subq.w #1,Passages
    bne.s .texte
    move.w #1,Enchaine
    else
    cmp.w #768,Temps
    blo.s .texte
    clr.w Temps
    endc
.texte
    ; Le Shifter lit la page annoncée à la VBL précédente. Écrire son bas
    ; dès maintenant, avant le balayage de la ligne 152.
    move.l Cible,d0
    beq.s .fin
    movea.l d0,a1
    lea 152*160(a1),a1
    lea Trajet,a2
    adda.l Colonne,a2
    lea Ruban,a3
    lea Onde,a4
    move.w Phase,d6
    bsr NgWaveLetters
    addq.w #2,Phase
    add.l #PasTexte,Colonne
    cmp.l #FinTexte,Colonne
    blo.s .fin
    clr.l Colonne
.fin
    movem.l (sp)+,d0-d7/a0-a6
    move.l Chaine,-(sp)
    rts
    include "orbite.i"
    include "../../sdk/asm/common/ligne.i"
    include "../../sdk/asm/common/nuage.i"
    include "../../sdk/asm/common/ruban.i"
    section data
    ifd COLLECTION
Enchaine dc.w 0
Passages dc.w 2
DebutPose dc.w 0
FinPose dc.w 768
    endc
Teintes
    dc.w $001,$577,$067,$777,$213,$777,$257,$777
    dc.w $524,$777,$767,$741,$752,$775,$777,$324
Decor
    incbin "out/sky.bin"
Traits
    incbin "out/lines.bin"
Points
    incbin "out/points.bin"
Onde
    incbin "out/onde.bin"
Trajet
    incbin "out/trajet.bin"
; Les sept autres phases sont dans la BSS contiguë aux données TOS.
Ruban
    incbin "out/ruban.bin"
    section bss
    ds.b 7*Taille
Couleurs ds.l 8
Chaine ds.l 1
Ancien ds.l 1
Dessin ds.l 1
Visible ds.l 1
Autre ds.l 1
Temps ds.w 1
Cible ds.l 1
Phase ds.w 1
Colonne ds.l 1
Pose ds.w 1
Pages ds.b 96255
