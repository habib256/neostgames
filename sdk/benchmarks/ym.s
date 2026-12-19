; Deux lectures consécutives de la même partition, sans puis avec effets.
NG_SYSTEME equ 1
NG_PAL equ 1
NG_YM equ 1
NG_YMFX equ 1
    ifd ANIMATION
NG_SEQUENCE equ 1
    else
NG_REPLAY equ 1
    endc
    section text
    include "include/asm/neost.i"

Demarre
    NgEntreePAL Retour
    NgSauveMix Original,Ports
    move.l #Vertical,$70.w
    move.w #119,d7
Attend
    stop #$2300
    dbra d7,Attend
    move.w #$2700,sr
    lea Commandes,a0
    move.l #FinCommandes-Commandes,d0
    lea Curseur,a2
    ifd ANIMATION
    moveq #2,d1
    bsr NgSequenceStart
    else
    bsr NgReplayOuvre
    endc
    tst.l d0
    bmi Echec
    lea Musique,a4
    lea Repere,a0
    NgYm11 Ports
Reference
    stop #$2300
    move.w #$2700,sr
DebutReference
    movea.l a4,a0
    NgYm11 Ports
    movea.l a0,a4
FinReference
    cmpa.l #FinMusique,a4
    blo Reference
    lea Musique,a4
AvecEffets
    stop #$2300
    move.w #$2700,sr
DebutAudio
    lea Curseur,a2
    ifd ANIMATION
    bsr NgSequenceUpdate
    tst.l d0
    bmi Echec
    else
    bsr NgReplayLit
    tst.l d0
    beq Echec
    moveq #0,d1
    move.b d2,d1
    endc
    lea Voix,a2
    tst.w d1
    beq.s Copie
    lea Pas,a0
    moveq #Impact-Pas,d0
    cmp.w #1,d1
    beq.s Lance
    lea Impact,a0
    moveq #FinEffets-Impact,d0
Lance
    bsr NgPlayFx
FinLance
    tst.l d0
    bmi Echec
Copie
    ; La source alterne entre adresses paires et impaires (11 octets).
    lea RegistresYM,a0
    rept 11
    move.b (a4)+,(a0)+
    endr
    lea RegistresYM,a0
Mixage
    bsr NgYmFx
Ecrit
    NgYm11 Ports
FinAudio
    cmpa.l #FinMusique,a4
    blo AvecEffets
    stop #$2300
    move.w #$2700,sr
    ; Sonde séparée : même enveloppe sur A et C, sans réécriture de R13.
    lea $ffff8800.w,a1
    move.b #11,(a1)
    move.b (a1),Periode
    move.b #12,(a1)
    move.b (a1),Periode+1
    move.b #13,(a1)
    move.b (a1),Forme
Enveloppe
    move.b #11,(a1)
    move.b #$34,2(a1)
    move.b #12,(a1)
    move.b #1,2(a1)
    move.b #13,(a1)
    move.b #10,2(a1)
FinEnveloppe
    moveq #2,d7
Maintien
    lea Accord,a0
    NgYm11 Ports
    stop #$2300
    move.w #$2700,sr
    dbra d7,Maintien
    NgRendMix Original
    lea $ffff8800.w,a1
    move.b #11,(a1)
    move.b Periode,2(a1)
    move.b #12,(a1)
    move.b Periode+1,2(a1)
    move.b #13,(a1)
    move.b Forme,2(a1)
    stop #$2300
    move.w #$2700,sr
Succes
    nop
Echec
    NgRendMix Original
    NgSortiePAL
Retour
    rts
Vertical
    rte

    section data
Accord dc.b 90,1,0,0,120,1,1,58,16,0,16
Repere dc.b $ad,11,$ce,9,$ed,7,17,63,0,0,0
    even
Pas incbin "step.ngf"
Impact incbin "hit.ngf"
FinEffets
Commandes incbin "commands.bin"
FinCommandes
Musique incbin "music.bin"
FinMusique
    section bss
EtatSysteme ds.b NG_SYSTEM_BYTES
    ifd ANIMATION
Curseur ds.b NG_SEQUENCE_BYTES
    else
Curseur ds.b NG_REPLAY_BYTES
    endc
Voix ds.b NG_YMFX_BYTES
Original ds.b 1
Ports ds.b 1
RegistresYM ds.b 11
Periode ds.b 2
Forme ds.b 1
