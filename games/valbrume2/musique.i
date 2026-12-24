; Musique à deux voix et une frappe. B chante, A accompagne, C garde le
; vent, le ressac et l'ambiance des mines. Un bruitage de A ou de B prend
; sa voix tant que BruitA ou BruitB reste levé. La partition continue
; dessous et la note en cours revient aussitôt après.
; Un top suit chaque présentation, donc toutes les 40 ms exactement et
; jamais au milieu d'un autre accès au YM. Pendant un chargement, la VBL
; prend le relais : le décodeur ne touche pas au son.
; Fiche de voix, 14 octets : 0 lecture, 4 départ, 8 reste, 10 âge, 12 note.
TailleVoix equ 14

; Encadrent un décodage. Conservent tous les registres.
MusiqueCharge
    clr.b BruitA
    clr.b BruitB
    clr.b TopCharge
    st EnCharge
    rts
MusiqueJeu
    clr.b EnCharge
    rts

; Appelé par la VBL. Une trame sur deux. Conserve tous les registres.
MusiqueVbl
    tst.b EnCharge
    beq .fin
    not.b TopCharge
    bne .fin
    bsr.s Musique
.fin
    rts

; Conserve tous les registres.
Musique
    movem.l d0-d3/a0-a3,-(sp)
    lea $ffff8800.w,a3
    ifd MONTEE
    ; Les mines jusqu'au sommet, puis la ballade après la fanfare.
    moveq #3,d0
    tst.w Etat
    beq.s .choisi
    moveq #4,d0
    cmp.w #96,FinPas
    bhs.s .choisi
    move.b #9,(a3)
    clr.b 2(a3)
    bra .fin
    else
    moveq #1,d0
    move.w Etat,d1
    cmp.w #4,d1
    bhs.s .terre
    ; L'illustration de la tempête ne laisse entendre que le tonnerre.
    cmp.w #1,PlanMer
    beq .fin
    bra.s .choisi
.terre
    beq.s .salle
    ; La petite fanfare d'arrivée sonne seule.
    cmp.w #96,FinPlage
    bhs.s .final
    move.b #9,(a3)
    clr.b 2(a3)
    bra .fin
.final
    moveq #2,d0
    bra.s .choisi
.salle
    moveq #2,d0
    cmp.w #10,Etape
    blo.s .choisi
    moveq #3,d0
    endc
.choisi
    lea VoixA,a1
    cmp.w Theme,d0
    beq.s .avance
    move.w d0,Theme
    mulu #12,d0
    lea Airs-12,a0
    adda.w d0,a0
    moveq #2,d1
.voix
    move.l (a0),(a1)+
    move.l (a0)+,(a1)+
    clr.w (a1)+
    clr.l (a1)+
    dbra d1,.voix
    lea VoixA,a1
.avance
    moveq #2,d3
.top
    addq.w #1,10(a1)
    subq.w #1,8(a1)
    bgt.s .suivante
.lit
    move.l (a1),a0
    moveq #0,d0
    move.b (a0)+,d0
    moveq #0,d1
    move.b (a0)+,d1
    bne.s .note
    move.l 4(a1),(a1)
    bra.s .lit
.note
    move.l a0,(a1)
    move.w d1,8(a1)
    clr.w 10(a1)
    move.w d0,12(a1)
.suivante
    lea TailleVoix(a1),a1
    dbra d3,.top

    tst.b BruitA
    bne.s .chant
    lea VoixA,a1
    lea Pince(pc),a2
    bsr LitTimbre
    clr.b (a3)
    move.b d0,2(a3)
    move.b #1,(a3)
    lsr.w #8,d0
    move.b d0,2(a3)
    move.b #8,(a3)
    move.b d2,2(a3)
.chant
    tst.b BruitB
    bne.s .frappe
    lea VoixB,a1
    lea Flute(pc),a2
    bsr LitTimbre
    ; Vibrato de six battements par seconde sur les notes tenues.
    move.w 10(a1),d1
    cmp.w #5,d1
    blo.s .droit
    btst #0,d1
    beq.s .droit
    move.w d0,d3
    lsr.w #7,d3
    addq.w #1,d3
    btst #1,d1
    beq.s .monte
    neg.w d3
.monte
    add.w d3,d0
.droit
    move.b #2,(a3)
    move.b d0,2(a3)
    move.b #3,(a3)
    lsr.w #8,d0
    move.b d0,2(a3)
    move.b #9,(a3)
    move.b d2,2(a3)
.frappe
    ; Un top de bruit. Le dessin suivant rend C à l'ambiance.
    lea VoixC,a1
    move.w 12(a1),d0
    beq .fin
    tst.w 10(a1)
    bne .fin
    moveq #5,d1
    moveq #7,d2
    subq.w #1,d0
    beq.s .bruit
    moveq #24,d1
    moveq #9,d2
.bruit
    move.b #6,(a3)
    move.b d1,2(a3)
    move.b #10,(a3)
    move.b d2,2(a3)
.fin
    movem.l (sp)+,d0-d3/a0-a3
    rts

; A1 = voix, A2 = enveloppe. D0 = période, D2 = volume. Détruit D1/A0.
LitTimbre
    moveq #0,d2
    move.w 12(a1),d0
    beq .fin
    add.w d0,d0
    lea PeriodesMusique-2,a0
    move.w (a0,d0.w),d0
    move.w 10(a1),d1
    cmp.w #11,d1
    bls.s .age
    moveq #11,d1
.age
    move.b (a2,d1.w),d2
.fin
    rts
Pince dc.b 9,8,8,7,6,6,5,4,3,2,1,0
Flute dc.b 9,10,10,9,9,9,8,8,8,7,7,7

    section data
    include "out/musique.i"
    even
    section bss
Theme ds.w 1                 ; 1 mer, 2 côte, 3 mines, 4 fin
VoixA ds.b TailleVoix
VoixB ds.b TailleVoix
VoixC ds.b TailleVoix
BruitA ds.b 1                ; un bruitage tient cette voix
BruitB ds.b 1
EnCharge ds.b 1
TopCharge ds.b 1
    even
    section text
