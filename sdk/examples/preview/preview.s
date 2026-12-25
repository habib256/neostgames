; Visionneuse de banque NGA1. Une liste de traces par page.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_IKBD equ 1
NG_INPUT equ 1
NG_RESTORE equ 1
NG_IKBD_ETAT equ 1
NG_ANIM equ 1
NG_CLIP equ 1
NG_REPLAY equ 1
NG_BLITTER equ 1
NG_TRACE_MAX equ 3
    ifd PREVIEW_SEQ
NG_SEQUENCE equ 1
    endc
    section text
    ifd PREVIEW_SEQ
    include "examples/preview/save.i"
    endc
    include "include/asm/neost.i"
    ifd PREVIEW_SEQ
    include "examples/preview/editor.i"
    endc
    ifd PREVIEW_BOXES
    include "examples/preview/boxes.i"
    endc

Demarre
    NgEntreePAL Retour
    NgAligneEcran Pixels,Face
    move.l d0,Page
    add.l #32000,Page
    move.l Page,Libre
    add.l #32000,Libre
    NgAfficheEcran
    NgPalette Palette
    move.w #320,d0
    sub.w Banque+6,d0
    lsr.w #1,d0
    move.w d0,X
    move.w #200,d0
    sub.w Banque+8,d0
    lsr.w #1,d0
    move.w d0,Y
    ifd PREVIEW_SEQ
    lea Steps,a0
    move.l #StepsEnd-Steps,d0
    move.w Banque+4,d1
    lea Player,a2
    bsr NgSequenceStart
    tst.l d0
    bmi Fin
    move.l Player+4,Current
    move.w Steps+8,Index
    endc
    move.l #TraceA,Avant
    move.l #TraceB,Arriere
    move.l #TraceC,Reserve
    lea Touches,a0
    lea Codes(pc),a1
    moveq #(CodesEnd-Codes)/2,d0
    bsr NgInputInit
    tst.l d0
    bmi Fin
    move.l #Vertical,$70.w
    NgRestoreIkbd Reception
Boucle
    stop #$2300
    tst.b Echange
    bne.s Boucle
    tst.b Pret
    beq.s Boucle
    clr.b Pret
    tst.b Touches+1
    bne Fin
    ; F1 compare les deux chemins sans modifier les listes en rotation.
    move.b Touches+$3b,d0
    eor.b d0,OldF1
    and.b OldF1,d0
    move.b Touches+$3b,OldF1
    tst.b d0
    beq.s .same
    st CompareMode
    cmp.b #2,NgBlitterMode
    beq.s .cpu
    move.b #2,NgBlitterMode
    bra.s .same
.cpu
    clr.b NgBlitterMode
.same
    ifd PREVIEW_BOXES
    move.b Touches+$23,d0
    eor.b d0,OldH
    and.b OldH,d0
    move.b Touches+$23,OldH
    tst.b d0
    beq.s .visible
    not.b Hide
.visible
    endc
    ifd PREVIEW_SEQ
    bsr Edit
    tst.b Save
    bne Fin
    endc
    lea Touches,a0
    bsr NgInputRead
    ; R démarre ou arrête la capture. P restaure le point de départ.
    move.b Touches+$13,d0
    eor.b d0,ToucheR
    and.b ToucheR,d0
    move.b Touches+$13,ToucheR
    tst.b d0
    beq .lecture
    tst.b Mode
    beq.s .debut
    clr.b Mode
    bra .direct
.debut
    ifd PREVIEW_SEQ
    lea State,a0
    lea Saved,a1
    bsr CopyState
    endc
    move.w X,DepartX
    move.w Y,DepartY
    move.w Index,DepartIndex
    move.b Temps,DepartTemps
    move.b Pause,DepartPause
    clr.b Ancien
    movem.w d1-d2,-(sp)
    lea Flux,a0
    move.l #4096,d0
    moveq #0,d1
    moveq #50,d2
    bsr NgReplayInit
    move.l d0,Taille
    movem.w (sp)+,d1-d2
    move.b #1,Mode
    bra .capture
.lecture
    move.b Touches+$19,d0
    eor.b d0,ToucheP
    and.b ToucheP,d0
    move.b Touches+$19,ToucheP
    tst.b d0
    beq.s .mode
    move.l Taille,d0
    cmp.l #12,d0
    bls.s .mode
    lea Flux,a0
    lea Curseur,a2
    bsr NgReplayOuvre
    tst.l d0
    bmi Fin
    ifd PREVIEW_SEQ
    lea Saved,a0
    lea State,a1
    bsr CopyState
    endc
    move.w DepartX,X
    move.w DepartY,Y
    move.w DepartIndex,Index
    move.b DepartTemps,Temps
    move.b DepartPause,Pause
    move.b #2,Mode
.mode
    cmp.b #2,Mode
    bne.s .capture
    lea Curseur,a2
    bsr NgReplayLit
    tst.l d0
    beq.s .termine
    move.b d1,Ancien
    bra.s .commande
.termine
    clr.b Mode
    bra Boucle
.capture
    tst.b Mode
    beq.s .direct
    lea Flux,a0
    move.l #4096,d0
    bsr NgReplayNote
    tst.l d0
    bmi.s .plein
    move.l d0,Taille
    bra.s .direct
.plein
    clr.b Mode
.direct
    move.b Ancien,d3
    move.b d1,Ancien
    bsr NgActions
.commande
    tst.b d2
    bpl.s .gauche
    not.b Pause
.gauche
    and.b #$3c,d1
    beq.s .pas
    move.w d2,-(sp)
    moveq #0,d2
    moveq #0,d3
    btst #2,d1
    beq.s .droite
    subq.w #2,d2
.droite
    btst #3,d1
    beq.s .haut
    addq.w #2,d2
.haut
    btst #4,d1
    beq.s .bas
    subq.w #2,d3
.bas
    btst #5,d1
    beq.s .place
    addq.w #2,d3
.place
    bsr MovePose
    move.w (sp)+,d2
.pas
    ifd PREVIEW_SEQ
    bsr Tick
    bra Dessine
    else
    btst #0,d2
    beq.s .suivant
    st Pause
    tst.w Index
    bne.s .recule
    move.w Banque+4,Index
.recule
    subq.w #1,Index
    bra.s Dessine
.suivant
    btst #1,d2
    beq.s .auto
    st Pause
    bra.s .avance
.auto
    tst.b Pause
    bne.s Dessine
    addq.b #1,Temps
    cmp.b #6,Temps
    blo.s Dessine
.avance
    clr.b Temps
    addq.w #1,Index
    move.w Index,d0
    cmp.w Banque+4,d0
    blo.s Dessine
    clr.w Index
    endc
Dessine
    movea.l Page,a0
    lea Fond,a1
    movea.l Arriere,a2
    bsr NgBlitBegin
    move.w X,d0
    move.w Y,d1
    ifd NG_SPRITE_PAIRS
    and.w #$fffe,d0
    endc
    ifd NG_BOUNDS
    lea Limites,a1
    move.w Index,d4
    bsr NgTracePose
    else
    move.w Banque+6,d2
    move.w Banque+8,d3
    bsr NgTrace
    endc
    move.w Index,d0
    lea Banque,a1
    bsr NgPose
    bsr NgBlitWait
    move.w X,d0
    move.w Y,d3
    ifd NG_SPARSE
    bsr NgSparseClip
    else
    bsr NgSpriteClip
    endc
    ifd PREVIEW_BOXES
    bsr ShowBoxes
    endc
    ifd PREVIEW_SEQ
    tst.b Pause
    beq.s .ready
    bsr Panel
.ready
    endc
    tst.b CompareMode
    beq.s .publish
    ; Une barre pour le 68000, deux pour une copie matérielle terminée.
    movea.l Page,a0
    move.w #$f000,d0
    tst.w NgBlitterLast
    beq.s .badge
    move.w #$f0f0,d0
.badge
    lea 31360(a0),a0
    moveq #3,d1
.row
    move.w d0,(a0)
    clr.w 2(a0)
    clr.l 4(a0)
    lea 160(a0),a0
    dbra d1,.row
.publish
    st Echange
    bra Boucle
Fin
    move.w #$2700,sr
    NgSortiePAL
Retour
    rts

; D2.W/D3.W = déplacement manuel ou pas de séquence. Borner en longs
; pour pouvoir ressortir du cadre même après un delta de -32768.
MovePose
    lea X,a0
    move.w Banque+6,d0
    move.w #320,d1
    bsr.s .axis
    lea Y,a0
    move.w Banque+8,d0
    move.w #200,d1
    move.w d3,d2
.axis
    neg.w d0
    ext.l d0
    ext.l d1
    ext.l d2
    move.w (a0),d4
    ext.l d4
    add.l d2,d4
    cmp.l d0,d4
    bge.s .high
    move.l d0,d4
.high
    cmp.l d1,d4
    ble.s .store
    move.l d1,d4
.store
    move.w d4,(a0)
    rts

Reception
    NgInputReceive Touches
Vertical
    tst.b Echange
    beq.s .fin
    move.l d0,-(sp)
    move.l a0,-(sp)
    move.l Page,d0
    ; La base programmée ici sera prise à la VBL suivante.
    move.l Libre,Page
    move.l Face,Libre
    move.l d0,Face
    NgAfficheEcran
    move.l Arriere,d0
    move.l Reserve,Arriere
    move.l Avant,Reserve
    move.l d0,Avant
    clr.b Echange
    move.l (sp)+,a0
    move.l (sp)+,d0
.fin
    st Pret
    rte
Codes dc.b $48,0,$50,1,$4b,2,$4d,3,$17,4,$25,5,$39,7
CodesEnd
    section data
Palette incbin "colors.pal"
Banque incbin "bank.nga"
    ifd NG_BOUNDS
Limites incbin "bounds.ngd"
    endc
    ifd PREVIEW_BOXES
Boxes incbin "boxes.bin"
    endc
    ifd PREVIEW_SEQ
Steps incbin "steps.ngs"
StepsEnd
    endc
    section bss
    ifd PREVIEW_BOXES
OldH ds.b 1
Hide ds.b 1
    endc
    ifd PREVIEW_SEQ
State
Player ds.b NG_SEQUENCE_BYTES
Current ds.l 1
StateEnd
Saved ds.b StateEnd-State
Save ds.b 1
Field ds.b 1
OldKeys ds.b 6
    endc
EtatSysteme ds.b NG_SYSTEM_BYTES
Face ds.l 1
Page ds.l 1
Avant ds.l 1
Arriere ds.l 1
EtatExtensions ds.b NG_RESTORE_BYTES
EtatBlitter ds.b NG_BLITTER_BYTES
OldF1 ds.b 1
CompareMode ds.b 1
Libre ds.l 1
Reserve ds.l 1
TraceC ds.b NG_TRACE_BYTES
TraceA ds.b NG_TRACE_BYTES
TraceB ds.b NG_TRACE_BYTES
Index ds.w 1
X ds.w 1
Y ds.w 1
    even
Touches ds.b NG_INPUT_BYTES
Temps ds.b 1
Pret ds.b 1
Ancien ds.b 1
Pause ds.b 1
Echange ds.b 1
    even
DepartX ds.w 1
DepartY ds.w 1
DepartIndex ds.w 1
DepartTemps ds.b 1
DepartPause ds.b 1
ToucheR ds.b 1
ToucheP ds.b 1
Mode ds.b 1
    even
Taille ds.l 1
Curseur ds.b NG_REPLAY_BYTES
Flux ds.b 4096
Fond ds.b 32000
Pixels ds.b 96256
