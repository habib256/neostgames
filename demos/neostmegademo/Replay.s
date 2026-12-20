; « Courant ascendant » — un paquet des registres 0 à 10 à chaque VBL.
; Préserver les bits de direction des ports et ne pas toucher au port disquette.
InitVol
    move.b #7,$ffff8800.w
    move.b $ffff8800.w,ancienMix
    move.l #Partition,lecture
    rts
; Entrée par la VBL, registres sauvés par l’appelant. Modifie d0-d1 et a0-a3.
JoueVol
    move.l lecture,a0
    ifd SHOW
    ; Quatre dictionnaires de six trames. Le dernier contient bruit, mixage et volumes.
    lea Paquet,a2
    move.w SousPas,d1
    lea Notes,a1
    adda.w d1,a1
    ; Le premier mot désigne la paire basse / accompagnement.
    move.w (a0)+,d0
    lea DuoYM,a3
    adda.w d0,a3
    rept 2
    move.w (a3)+,d0
    move.w 0(a1,d0.w),(a2)+
    endr
    move.w (a0)+,d0
    move.w 0(a1,d0.w),(a2)+
    move.w (a0)+,d0
    add.w d1,d0
    add.w d1,d0
    move.l 0(a1,d0.w),(a2)+
    move.b 4(a1,d0.w),(a2)
    addq.w #2,d1
    cmp.w #12,d1
    blo.s .attend
    moveq #0,d1
    cmp.l #FinPartition,a0
    blo.s .garde
    lea Partition,a0
.garde
    move.l a0,lecture
.attend
    move.w d1,SousPas
    lea Paquet,a0
    endc
    lea $ffff8800.w,a1
reg set 0
    rept 11
    move.b #reg,(a1)
    ifeq reg-7
    move.b ancienMix,d0
    and.b #$c0,d0
    or.b (a0)+,d0
    move.b d0,2(a1)
    else
    move.b (a0)+,2(a1)
    endc
reg set reg+1
    endr
    ifnd SHOW
    cmp.l #FinPartition,a0
    blo.s .suite
    lea Partition,a0
.suite
    move.l a0,lecture
    endc
    rts
StopVol
    jsr YmMuet
    move.b #7,$ffff8800.w
    move.b ancienMix,$ffff8802.w
    rts
ancienMix dc.w 0
lecture dc.l 0
    section data
    ifd SHOW
Paquet ds.b 12
SousPas dc.w 0
Notes incbin "export/notes.bin"
DuoYM incbin "export/duo.bin"
Partition incbin "export/partition.bin"
    else
Partition incbin "export/vol.ymraw"
    endc
FinPartition
    section text
