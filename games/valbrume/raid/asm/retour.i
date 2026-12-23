; PORT.PAK occupe les banques de la vallée. En revenant des quais,
; seule la sélection et la progression survivent au changement de banque.
RetourDirect dc.w 0
    ifd LANCEUR
BaseEnfant dc.l 0

; Au port, seul le premier ciel est conservé dans les phases inutilisées.
; Une vue du val accompagne le trajet de retour depuis la côte.
VueRetour
    tst.w Port
    bne.s .champs
    tst.w TitreDemande
    bne.s .champs
    move.w NiveauDepart,d0
    tst.w Epreuve
    bne.s .ville
    cmp.w #3,d0
    bhs.s .ville
    bra.s .montre
.ville
    moveq #4,d0
    bra.s .montre
.champs
    moveq #1,d0
.montre
    bsr Lointain
    lea .val(pc),a2
    bra VueAttente
.val dc.b ' VALBRUME VALE  '

; La queue de commande du lanceur reste vide. La zone 132..209 est
; réservée au relais privé, avant l'entête de RAID.PRG à l'octet 228.
RetourVal
    ; Le lanceur peut échouer à relire le programme : enregistrer avant.
    bsr EcritProfil
    clr.w FinChargee
    move.l BaseEnfant,a0
    lea 132(a0),a0
    move.l #'VB1R',(a0)+
    move.w NiveauDepart,(a0)+
    move.w NiveauMax,(a0)+
    move.w ModeMenu,(a0)+
    move.w PageArene,(a0)+
    move.w Difficulte,(a0)+
    move.w Serment,(a0)+
    move.w Record,(a0)+
    move.l EtapeSauvee,(a0)+
    move.l ModeSauve,(a0)+
    move.w NiveauSauve,(a0)+
    move.w TitreDemande,(a0)+
    move.w RecordComplet,(a0)+
    move.w Trainer,(a0)+
    lea RecordsLieu,a1
    moveq #39,d0
.rangs
    move.b (a1)+,(a0)+
    dbra d0,.rangs
    ; Quatre octets de plus, toujours avant l'entête du programme.
    move.w FoesArene,(a0)+
    move.w VieArene,(a0)
    ; L'octet bas porte DerniereLigne, recalculé avant tout usage.
    move.b SortieChoix,1(a0)
    move.w #$5642,-(sp)
    move.w #$4c,-(sp)
    trap #1
RecoitRetour
    move.l BaseEnfant,a0
    lea 132(a0),a0
    cmp.l #'VB1R',(a0)+
    bne .normal
    clr.l -4(a0)
    move.w (a0)+,NiveauDepart
    move.w (a0)+,NiveauMax
    move.w (a0)+,ModeMenu
    move.w (a0)+,PageArene
    move.w (a0)+,Difficulte
    move.w (a0)+,Serment
    move.w (a0)+,Record
    move.l (a0)+,EtapeSauvee
    move.l (a0)+,ModeSauve
    move.w (a0)+,NiveauSauve
    move.w (a0)+,TitreDemande
    move.w (a0)+,RecordComplet
    move.w (a0)+,Trainer
    lea RecordsLieu,a1
    moveq #39,d0
.rangs
    move.b (a0)+,(a1)+
    dbra d0,.rangs
    move.w (a0)+,FoesArene
    move.w (a0),VieArene
    move.b 1(a0),SortieChoix
    move.w #1,RetourDirect
    move.w Record,Meilleur
    bra.s RechargeVal
.normal
    moveq #0,d0
    rts
    else
; En GEMDOS, le programme de développement est un PRG non comprimé.
; Relire uniquement les données graphiques et musicales, sans toucher
; au code, aux relogements, au profil ni aux réglages en mémoire.
RetourVal
    clr.w FinChargee
    lea .nom(pc),a0
    bsr OuvrePort
    tst.l d0
    bpl.s .ouvert
    lea .autre(pc),a0
    bsr OuvrePort
    tst.l d0
    bmi .fin
.ouvert
    move.w d0,FichierPort
    lea .blocs(pc),a5
.bloc
    move.l (a5)+,d4
    beq .pret
    move.l (a5)+,d5
    sub.l d4,d5
    move.l d4,d6
    sub.l #Campagne-28,d6
    clr.w -(sp)
    move.w FichierPort,-(sp)
    move.l d6,-(sp)
    move.w #$42,-(sp)
    trap #1
    lea 10(sp),sp
    cmp.l d6,d0
    bne.s .erreur
    move.l d4,-(sp)
    move.l d5,-(sp)
    move.w FichierPort,-(sp)
    move.w #$3f,-(sp)
    trap #1
    lea 12(sp),sp
    cmp.l d5,d0
    beq.s .bloc
.erreur
    bsr FermePort
    moveq #-1,d0
.fin
    rts
.nom
    ifd DISQUETTE
    dc.b 'AVENTURE.PRG',0
    else
    dc.b 'RAID.PRG',0
    endc
.autre dc.b 'VALBRUM1.PRG',0
    even
.blocs
    dc.l Horizon,FinRoi,Bandeau,PiecesRoi,Couronnebas,FinPieces,Chutes,Arcade
    dc.l Paysages,NomsEtapes,Muret,Orbes,Intact,Portraits
    dc.l Blason,Blason+10240,0
.pret
    bsr FermePort
    move.w #1,RetourDirect
    move.w Record,Meilleur
    clr.w Port
    ifd DISQUETTE
    Recompose Horde,Motifs,4
    Recompose Motifs,BanqueRaid,2
    Recompose BlocsChutes,Arcade,10
    else
    lea Vues,a0
    lea Ecran,a1
.raz
    clr.w (a0)+
    cmpa.l a1,a0
    blo.s .raz
    move.w Meilleur,Record
    clr.w Transition
    bra LitVisite
    endc
    endc
    ifd DISQUETTE
RechargeVal
    lea Intact,a1
    lea Village+40960,a0
    moveq #115,d7
    suba.l a6,a6
    jsr CopieRoute
    move.w #4,Transition
    bsr Embarque
    move.w Meilleur,Record
    tst.l d0
    rts
    endc
