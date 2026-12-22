; « Trois coups au large ». Ré mineur, deux voix sans percussion.
; Le chant descend par degrés. La basse répond dans les silences.
; Une croche = 24 VBL PAL. Le canal C reste aux bracelets et au bronze.
Lamento
    move.b #$3c,7(a0)
    clr.b 10(a0)
    moveq #6,d0
    cmp.w #1800,SeuilDemo
    bne.s .avance
    moveq #5,d0
.avance
    add.w d0,Pulsation
    cmp.w #144,Pulsation
    blo.s .note
    sub.w #144,Pulsation
    addq.w #4,PasLamento
    and.w #124,PasLamento
.note
    move.w PasLamento,d0
    lea .air(pc),a1
    adda.w d0,a1
    move.w (a1)+,d1
    rol.w #8,d1
    move.w d1,(a0)
    move.w (a1),d2
    rol.w #8,d2
    move.w d2,2(a0)
    move.w Pulsation,d0
    lsr.w #4,d0
    lea .pince(pc),a1
    move.b (a1,d0.w),d3
    tst.w d1
    bne.s .basse
    moveq #0,d3
.basse
    moveq #8,d4
    lsr.w #1,d0
    sub.b d0,d4
    cmp.w #8,CleRade
    bne.s .pose
    ; Au large, ne laisser que le balancement grave, puis le silence.
    ; La mélodie se dissout sur huit croches. La basse s'efface
    ; ensuite pour laisser la dernière réponse entièrement seule.
    move.w ReculEira,d0
    lsr.w #4,d0
    sub.b d0,d3
    bcc.s .grave
    moveq #0,d3
.grave
    ; Effacer le grave sous chaque frappe du bracelet.
    subq.b #2,d4
    ; Retarder le retour de la basse entre deux appels.
    ; L'écho lumineux ne couvre que le début du son du bracelet.
    cmp.w #26,SonActif
    beq.s .seul
    tst.w EchoPhare
    beq.s .lointain
.seul
    moveq #0,d3
    moveq #0,d4
    bra.s .pose
.lointain
    cmp.w #360,ReculEira
    blo.s .pose
    subq.b #2,d4
    cmp.w #500,ReculEira
    blo.s .pose
    moveq #0,d4
.pose
    move.b d3,8(a0)
    move.b d4,9(a0)
    rts
.pince dc.b 8,10,9,8,7,6,6,5,4,0
.air
    ; Dm | Bb | F | Am
    dc.w 426,1703, 358,1136, 379,852, 426,1136
    dc.w 0,2145, 568,1432, 536,1073, 426,1432
    dc.w 478,1432, 0,956, 568,716, 716,956
    dc.w 638,2273, 568,1517, 0,1136, 0,1517
    ; Gm | Dm/F | A7 | Dm
    dc.w 319,1276, 358,852, 426,638, 0,852
    dc.w 568,1432, 478,1136, 426,852, 358,1136
    dc.w 379,2273, 478,1517, 451,1136, 568,1517
    dc.w 426,1703, 0,1136, 0,852, 0,1136
Pulsation dc.w 0
PasLamento dc.w 0
