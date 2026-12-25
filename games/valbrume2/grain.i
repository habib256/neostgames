; La couleur 12 s'obtient en éteignant les deux plans bas et en allumant
; les deux hauts. Une rotation transporte le même bit dans chaque mot.
TraceGoutte macro
    and.l d4,\1(a0)
    or.l d3,\1+4(a0)
    endm
DecaleGoutte macro
    rol.l #1,d4
    rol.l #1,d3
    bcc.s .dedans\@
    subq.l #8,a0
.dedans\@
    endm

; Un grain traverse le chenal. L'intensité varie avec la distance et
; rejoint progressivement sa consigne, y compris au retour au menu.
; D0-D7/A0-A1/A3-A5 libres, A2 pointe toujours sur la houle.
Meteo
    moveq #20,d0
    tst.w Etat
    beq.s .cible
    move.l Distance,d0
    swap d0
    cmp.w #Accalmie/256,d0
    blo.s .monte
    neg.w d0
    add.w #RetourCote/256,d0
    bpl.s .descend
    moveq #0,d0
.descend
    mulu #15,d0
    bra.s .limite
.monte
    ; De seize gouttes au phare à quarante-cinq tant qu'un obstacle peut
    ; entrer dans le champ. Le plein grain éclate ensuite, avant la foudre :
    ; épave, tonneau, or et soixante gouttes coûteraient une trame de plus.
    cmp.w #(Grain-512)/256,d0
    bhs.s .plein
    lsr.w #1,d0
    add.w #16,d0
    bra.s .cible
.plein
    moveq #60,d0
.limite
    cmp.w #60,d0
    bls.s .cible
    moveq #60,d0
.cible
    tst.b Touches+$13           ; R, éclaircie ou reprise du grain
    beq.s .libre
    tst.b ToucheR
    bne.s .regle
    st ToucheR
    not.b Sec
    bra.s .regle
.libre
    clr.b ToucheR
.regle
    tst.b Sec
    beq.s .progression
    moveq #0,d0
.progression
    cmp.w Pluie,d0
    beq.s .vent
    blo.s .calme
    addq.w #1,Pluie
    bra.s .vent
.calme
    subq.w #1,Pluie
.vent
    ; Deux déplacements latéraux. Une rafale et le déplacement de la
    ; caméra accentuent la dérive au premier plan.
    move.w Allure,d0
    add.w #128,d0
    asr.w #8,d0
    bpl.s .ventAvant
    moveq #0,d0
.ventAvant
    move.w Temps,d1
    btst #7,d1
    beq.s .derive
    addq.w #1,d0
.derive
    addq.w #1,d0
    move.w d0,Vent
    rts

; Les gouttes lointaines passent derrière la voile. Les proches, plus
; rapides, passent devant. Chaque paire {x,160*y} reste dans le jeu.
; A6 = page invisible. Ne pas toucher A2, support du premier train de houle.
Rideau
    btst #3,DecalageNef+1
    bne .fin
    move.w Pluie,d7
    lsr.w #1,d7
    ; Pendant un éclair ou une gerbe, privilégier les gouttes proches.
    ; Les reflets et l'écume occupent déjà la plus grande partie du ciel.
    cmp.w #4,Eclair
    bhs.s .leger
    tst.w Gerbe
    bne.s .leger
    cmp.w #2,PlanMer
    bne.s .proche
    tst.w Reste
    bne.s .leger
    bra.s .nombre
.proche
    cmp.w #320,Allure
    blt.s .nombre
    ; Les épaves et les arcs rapprochés demandent le plus de masques.
    move.w Onde,d0
    and.w #255,d0
    cmp.w #132,d0
    blo.s .leger
    move.w Onde,d0
    and.w #1023,d0
    sub.w #608,d0
    cmp.w #380,d0
    bhi.s .nombre
    lsr.w #1,d7
    bra.s .nombre
.leger
    lsr.w #2,d7
.nombre
    tst.w d7
    beq .fin
    subq.w #1,d7
    lea Gouttes,a4
    lea Filets,a5
    move.w Vent,d6
    move.w #5*160,d5
.loin
    bsr Goutte
    bcs.s .suite
    TraceGoutte 0
    DecaleGoutte
    TraceGoutte 160
    TraceGoutte 320
    cmp.w #4,d6
    blo.s .suite
    DecaleGoutte
    TraceGoutte 480
.suite
    dbra d7,.loin
.fin
    rts

Averse
    move.w Pluie,d7
    lsr.w #1,d7
    ; Le Shifter a-t-il déjà atteint le dernier quart de l'écran ?
    ; À cette étape seul le premier plan reste à tracer. Réserver le
    ; retour vertical, même quand deux gerbes recouvrent une épave.
    beq .fin
    lea $ffff8200.w,a0
    movep.w 5(a0),d0
    move.l Face,d1
    lsr.l #8,d1
    sub.w d1,d0
    cmp.w #124,d0
    bhs .fin
    move.w #139,d1
    sub.w d0,d1
    cmp.w d1,d7
    bls.s .nombre
    move.w d1,d7
.nombre
    tst.w d7
    beq .fin
    subq.w #1,d7
    lea Gouttes+60*4,a4
    lea Filets,a5
    move.w Vent,d6
    add.w d6,d6
    move.w #9*160,d5
    lea Cretes,a3
.pres
    bsr Goutte
    bcs .suite
    cmp.w #64*160,d1
    blo.s .chute
    ; À la surface le filet se brise et forme une ride. Reprendre
    ; la hauteur de la travée pour suivre la montée des crêtes.
    move.w d0,d2
    lsr.w #3,d2
    and.w #$fffe,d2
    move.w (a3,d2.w),d2
    add.w #140,d2
    mulu #160,d2
    cmp.w d2,d1
    bhs.s .ride
.chute
    TraceGoutte 0
    DecaleGoutte
    TraceGoutte 160
    cmp.w #6,d6
    blo.s .court
    DecaleGoutte
.court
    TraceGoutte 320
    DecaleGoutte
    TraceGoutte 480
    TraceGoutte 640
    cmp.w #8,d6
    blo.s .suite
    DecaleGoutte
    TraceGoutte 800
    TraceGoutte 960
    bra.s .suite
.ride
    ; Deux éclats au-dessus d'un arc aplati. Décaler au mot pour
    ; couper la ride proprement au bord d'une travée.
    move.w d3,d2
    lsl.w #2,d2
    lsr.w #2,d3
    or.w d2,d3
    move.w d3,d2
    swap d3
    move.w d2,d3
    move.l d3,d4
    not.l d4
    TraceGoutte -320
    TraceGoutte 0
    lsl.w #1,d2
    lsr.w #1,d3
    or.w d2,d3
    move.w d3,d2
    swap d3
    move.w d2,d3
    move.l d3,d4
    not.l d4
    TraceGoutte 160
.suite
    dbra d7,.pres
.fin
    rts

; Avancer puis adresser le groupe de 16 pixels et les plans. C=1 si
; le filet sortirait par la gauche. Le dessin ne déborde pas sur le HUD.
Goutte
    move.w (a4),d0
    sub.w d6,d0
    bpl.s .x
    add.w #320,d0
.x
    move.w d0,(a4)+
    move.w (a4),d1
    add.w d5,d1
    cmp.w #162*160,d1
    blo.s .y
    sub.w #128*160,d1
.y
    move.w d1,(a4)+
    move.w d0,d2
    and.w #$fff0,d2
    lsr.w #1,d2
    add.w d1,d2
    lea (a6,d2.w),a0
    cmp.w #112*160,d1
    bhs.s .masque
    cmp.w #CielBas*160,d1
    blo.s .trace
    move.w BlocNef,d3
    add.w d3,d3
    neg.w d3
    add.w d0,d3
    sub.w #68,d3
    cmp.w #156,d3
    blo.s .masque
.trace
    move.l Traces,a1
    move.w d2,(a1)+
    move.w d0,d3
    and.w #15,d3
    cmp.w #4,d3
    bhs.s .note
    cmp.w #16,d0
    blo.s .note
    subq.w #8,d2
    move.w d2,(a1)+
.note
    move.l a1,Traces
.masque
    move.w d0,d2
    and.w #15,d2
    lsl.w #2,d2
    move.l (a5,d2.w),d3
    move.l d3,d4
    not.l d4
    cmp.w #4,d0
    rts
