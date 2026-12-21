; Profil privé de Valbrume. GEMDOS en mode utilisateur avant le premier
; Supexec et après le dernier. D0-D7/A0-A1 et A5 libres, aucune IRQ du jeu.
LitProfil
    lea ProfilA(pc),a5
    bsr.s LitCopie
    lea ProfilB(pc),a5
    bsr.s LitCopie
    move.w Profil+12,Difficulte
    move.w Profil+14,Record
    move.l Profil+16,EtapeSauvee
    move.l Profil+20,ModeSauve
    move.w Profil+24,NiveauSauve
    ifd CONTINENT
    move.w Profil+28,RecordComplet
    move.w Profil+26,NiveauMax
    move.w NiveauMax,NiveauDepart
    endc
    rts

LitCopie
    movea.l a5,a0
    bsr OuvrePort
    cmp.l #-33,d0              ; EFILNF au premier lancement
    beq .fin
    tst.l d0
    bmi .protege
    move.w d0,FichierPort
    pea LectureProfil
    move.l #35,-(sp)           ; un octet de plus pour détecter un excédent
    move.w d0,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    move.l d0,d4
    bsr FermePort
    tst.l d0
    bmi .protege
    tst.l d4
    bmi .protege
    lea LectureProfil,a0
    cmp.l #4,d4
    blo .fin
    cmp.l #'VBRM',(a0)
    bne .protege
    cmp.l #6,d4
    blo .fin
    cmp.w #1,4(a0)
    beq .ancien
    ifd CONTINENT
    ; V4 conserve les offsets de V3. Deux octets avant le CRC portent
    ; le mot haut du record. Le butin d'avant les quais reste sur 16 bits.
    cmp.w #4,4(a0)
    bne.s .version3
    cmp.l #34,d4
    bne .fin
    cmp.w #9,28(a0)
    bhi .fin
    cmp.w #5+NbQuartiers,26(a0)
    bhi .fin
    bra.s .niveau
.version3
    cmp.w #3,4(a0)
    bne.s .version2
    cmp.l #32,d4
    bne .fin
    cmp.w #5,26(a0)
    bhi .fin
.niveau
    cmp.w #1,26(a0)
    blo .fin
    tst.w 16(a0)
    beq.s .champs
    cmp.w #5,26(a0)
    blo .fin
    bra.s .controle
.version2
    endc
    cmp.w #2,4(a0)
    bne .protege
    cmp.l #30,d4
    bne .fin
.controle
    cmp.w #1,16(a0)
    blo .fin
    cmp.w #2,16(a0)
    bhi .fin
    ifd CONTINENT
    cmp.w #1,16(a0)
    bne .fin
    endc
    ifd ILES
    cmp.w #2,16(a0)
    bne .fin
    endc
.champs
    cmp.w #RunePierre,18(a0)
    bhi .fin
    cmp.w #Siege,20(a0)
    bhi .fin
    cmp.w #Facile,24(a0)
    bhi .fin
    bra.s .entete
.ancien
    cmp.l #20,d4
    bne .fin
.entete
    cmp.w 6(a0),d4
    bne .fin
    cmp.w #Facile,12(a0)
    bhi .fin
    bsr CrcProfil
    cmp.l (a0),d0
    bne .fin
    lea LectureProfil,a0
    lea Profil(pc),a1
    tst.l DerniereCopie
    beq.s .prend
    move.l 8(a0),d0
    sub.l 8(a1),d0             ; comparaison modulo 2^32
    ble.s .fin
.prend
    move.l a5,DerniereCopie
    move.l 8(a0),8(a1)
    move.l 12(a0),12(a1)
    clr.l 16(a1)
    clr.l 20(a1)
    clr.w 24(a1)
    ifd CONTINENT
    move.w #1,26(a1)
    clr.w 28(a1)
    cmp.w #1,4(a0)
    beq.s .fin
    ; Un point de reprise V2 hérité du premier disque ouvrait le port.
    move.w #5,26(a1)
    cmp.w #3,4(a0)
    blo.s .reprend
    move.w 26(a0),26(a1)
    cmp.w #4,4(a0)
    bne.s .reprend
    move.w 28(a0),28(a1)
.reprend
    else
    cmp.w #2,4(a0)
    bne .fin
    endc
    move.l 16(a0),16(a1)
    move.l 20(a0),20(a1)
    move.w 24(a0),24(a1)
.fin
    rts
.protege
    st ProfilVerrou
    rts

EcritProfil
    tst.b ProfilVerrou
    bne .fin
    lea Profil(pc),a0
    move.w Difficulte,d0
    swap d0
    move.w Record,d0
    cmp.l 12(a0),d0
    bne.s .modifie
    ifd CONTINENT
    move.w RecordComplet,d1
    cmp.w 28(a0),d1
    bne.s .modifie
    move.w NiveauMax,d1
    cmp.w 26(a0),d1
    bne.s .modifie
    endc
    move.l EtapeSauvee,d1
    cmp.l 16(a0),d1
    bne.s .modifie
    move.l ModeSauve,d1
    cmp.l 20(a0),d1
    bne.s .modifie
    move.w NiveauSauve,d1
    cmp.w 24(a0),d1
    beq .fin
.modifie
    move.l d0,12(a0)
    ifd CONTINENT
    move.w #3,4(a0)
    move.w #32,6(a0)
    move.w NiveauMax,26(a0)
    ; Les premières étapes continuent à produire une sauvegarde V3.
    move.w RecordComplet,28(a0)
    bne.s .etendu
    cmp.w #5,26(a0)
    bls.s .court
.etendu
    move.w #4,4(a0)
    move.w #34,6(a0)
.court
    else
    tst.w EtapeSauvee
    beq.s .encode
    move.w #2,4(a0)
    move.w #30,6(a0)
    endc
    move.l EtapeSauvee,16(a0)
    move.l ModeSauve,20(a0)
    move.w NiveauSauve,24(a0)
.encode
    addq.l #1,8(a0)
    bsr CrcProfil
    move.l d0,(a0)
    lea ProfilA(pc),a0
    cmpa.l DerniereCopie,a0
    bne.s .cree
    lea ProfilB(pc),a0
.cree
    clr.w -(sp)
    move.l a0,-(sp)
    move.w #$3c,-(sp)
    trap #1
    addq.l #8,sp
    tst.l d0
    bmi.s .fin
    move.w d0,FichierPort
    pea Profil(pc)
    moveq #0,d1
    move.w Profil+6,d1
    move.l d1,-(sp)
    move.w d0,-(sp)
    move.w #$40,-(sp)
    trap #1
    lea 12(sp),sp
    ; Même en cas d'écriture courte, ne jamais toucher à l'autre copie.
    bra FermePort
.fin
    rts

; CRC32 IEEE du contenu avant le CRC. A0 avance jusqu'au champ CRC.
CrcProfil
    moveq #-1,d0
    move.w 6(a0),d1
    subq.w #5,d1
.octet
    move.b (a0)+,d2
    eor.b d2,d0
    moveq #7,d3
.bit
    lsr.l #1,d0
    bcc.s .suite
    eor.l #$edb88320,d0
.suite
    dbra d3,.bit
    dbra d1,.octet
    not.l d0
    rts
ProfilA dc.b 'VALBRM1.SAV',0
ProfilB dc.b 'VALBRM2.SAV',0
    even
Profil dc.l 'VBRM'
    dc.w 1,20
    dc.l 0
    dc.w Normal,0
    dcb.b 10,0
    dc.w 1,0,0,0
DerniereCopie dc.l 0
ProfilVerrou dc.w 0
