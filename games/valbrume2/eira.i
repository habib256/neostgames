; Le signal d'Eira. Dans le premier Valbrume, trois coups de bracelet
; disent « Je suis là ». Ils répondent ici derrière trois portes, quand la
; herse se lève : Kingsgate, Stone Kings et Dragon Vault. Une étoile marque
; chaque tintement au-dessus de l'arche. Rien ne retarde la sortie.
DureeSignal equ 170
PremierCoup equ 150
EcartCoups equ 30

; À l'entrée d'une salle. Conserve tous les registres.
EiraDebut
    clr.w SignalEira
    clr.w EiraVue
    clr.w Indice
    rts

; Un pas de 20 ms. Détruit D0/A0-A1.
EiraPas
    tst.w Indice
    beq.s .signal
    subq.w #1,Indice
.signal
    move.w SignalEira,d0
    bne.s .compte
    tst.w Levee
    beq.s .fin
    tst.w EiraVue
    bne.s .fin
    st EiraVue
    bsr.s MotEira
    beq.s .fin
    move.w #DureeSignal,SignalEira
    rts
.compte
    subq.w #1,d0
    move.w d0,SignalEira
    cmp.w #PremierCoup,d0
    beq.s .tinte
    cmp.w #PremierCoup-EcartCoups,d0
    beq.s .tinte
    cmp.w #PremierCoup-2*EcartCoups,d0
    bne.s .fin
.tinte
    move.w #71,Note
    move.w #18,Duree
    move.w PorteX,Eclat
    move.w PorteY,d0
    sub.w #44*16,d0
    move.w d0,Eclat+2
    move.w #DureeEclat,Eclat+4
.fin
    rts

; Z=0 et A1 = douze lettres si Eira répond dans cette salle. Détruit D0/A0.
MotEira
    lea MotsEira(pc),a1
    moveq #2,d0
.salle
    move.w (a1)+,a0
    cmpa.w Etape,a0
    beq.s .oui
    lea 12(a1),a1
    dbra d0,.salle
    moveq #0,d0
    rts
.oui
    moveq #1,d0
    rts
MotsEira
    dc.w 9
    dc.b "THREE CHIMES"
    dc.w 14
    dc.b "SHE IS ALIVE"
    dc.w 18
    dc.b "EIRA IS NEAR"
    even

; Z=0 et A1 = texte pour la frise. Garder la priorité aux dangers,
; au signal d'Eira et à l'aide demandée avant les conseils de mouvement.
TexteFrise
    tst.w RoiVie
    bne TexteRoi
    tst.w AvisParade
    beq.s .signal
    lea TexteParade(pc),a1
    tst.w Renvoi
    bne.s .alerte
    lea TexteBlocage(pc),a1
    moveq #1,d0
    rts
.signal
    tst.w SignalEira
    bne.s MotEira
    lea TexteBotte(pc),a1
    tst.w Indice
    bne.s .alerte
    bsr AlerteSalle
    bne.s .alerte
    bsr AlerteArc
    bne.s .alerte
    bsr TexteVague
    beq.s .aide
.alerte
    rts
.aide
    tst.b Touches+$23          ; H, même pendant une leçon
    bne CapBram
    tst.w RangMontre
    bne .non
    tst.l Echelle
    bne.s .barreaux
    tst.w Abri
    beq.s .garde
    move.w Sol,d0
    cmp.w SauveY,d0
    bne.s .garde
    move.w BramX,d0
    cmp.w SauveX,d0
    bne.s .garde
    lea TextePalier(pc),a1
    bra.s .montre
.barreaux
    lea TexteBond(pc),a1
    move.w #4,ManetteAide
    btst #1,Direction+1
    beq.s .montre
    lea TexteGlisse(pc),a1
    move.w #6,ManetteAide
    bra.s .montre
.garde
    tst.w Garde
    beq.s .lecon
    lea TexteRetrait(pc),a1
    cmp.w #368,Geste
    beq.s .montre
    tst.w EcuPrecis
    bne.s .lecon
    lea TexteRecule(pc),a1
    move.w #2,ManetteAide
.montre
    moveq #1,d0
    rts
.lecon
    bsr LeconManche
    bne.s .fin
    bsr IndiceSalle
    bne.s .fin
    bsr TexteEnigme
    bne.s .fin
    cmp.w #100,Repos
    bhs CapBram
.non
    moveq #0,d0
.fin
    rts
TextePalier dc.b " CHECKPOINT "
TexteBond dc.b "FIRE TO JUMP"
TexteGlisse dc.b "SLIDE FASTER"
TexteRetrait dc.b " BACK DODGE "
TexteRecule dc.b "DOWN  DODGE "
TexteBotte dc.b " DOWN FIRE  "
TexteParade dc.b " REFLECTED  "
TexteBlocage dc.b "  BLOCKED   "
    even

    section data
    section bss
SignalEira ds.w 1
EiraVue ds.w 1
    section text
