; Duel local. Un seul adversaire sur pied, le suivant attend hors jeu.
; MancheArene+1 et +2 restent les scores de J1 et J2 pendant tout le match.
RangDuo dc.w 0
ReserveDuo dc.w 0
GesteDuo dc.b 0
; Armer et Esquive consultent aussi le clavier via A0. Après répartition
; des touches physiques, les deux manches doivent être indépendants.
NeutreDuo dcb.b $51,0
    even

ToucheDuo macro
    tst.b \1(a0)
    beq.s .suite\@
    bset #\2,\3
.suite\@
    endm

; D6.B = manche de Bram, A0 = clavier neutre. D0-D1 libres.
; Conserver le front de Feu du gobelin sur quelques tops,
; sans répéter une frappe tenue ni la reporter sur la prochaine vie.
ManettesDuo
    NgLisManche Manche,FrontFeu
    move.b MancheZero,d0
    lea TouchesPhysiques,a0
    ToucheDuo $48,0,d6
    ToucheDuo $50,1,d6
    ToucheDuo $4b,2,d6
    ToucheDuo $4d,3,d6
    ToucheDuo $1d,7,d6
    ToucheDuo $17,0,d0
    ToucheDuo $25,1,d0
    ToucheDuo $24,2,d0
    ToucheDuo $26,3,d0
    ToucheDuo $39,7,d0
    cmp.b #2,MancheArene
    bne.s .repartit
    exg d0,d6
.repartit
    lea NeutreDuo(pc),a0
    move.b GesteDuo(pc),d1
    move.b d0,GesteDuo
    bpl.s .attend
    tst.b d1
    bmi.s .attend
    move.b d0,ReserveDuo
    move.b #5,ReserveDuo+1
    rts
.attend
    tst.b ReserveDuo+1
    beq.s .fin
    subq.b #1,ReserveDuo+1
.fin
    rts

; A5 = fiche au repos, D1 = distance, D2 = direction de Bram.
; La direction se verrouille au départ du coup comme dans EscrimeG.
; Les touches, la parade, les projections et le recul restent communs.
PiloteDuo
    move.b GesteDuo(pc),d0
    tst.b ReserveDuo+1
    beq.s .pas
    move.b ReserveDuo(pc),d0
.pas
    moveq #0,d3
    btst #2,d0
    beq.s .droite
    subq.w #1,d3
.droite
    btst #3,d0
    beq.s .axe
    addq.w #1,d3
.axe
    tst.b ReserveDuo+1
    bne.s .feu
    clr.w PoseG(a5)
    tst.w d3
    beq.s .fin
    cmp.w d2,d3
    bne.s .marche
    cmp.w #26,d1
    blo.s .fin
.marche
    add.w d3,(a5)
    add.w d3,(a5)
    move.w #2,PoseG(a5)
    bra BorneG
.feu
    clr.w ReserveDuo
    clr.w TempsG(a5)
    clr.w ChoixG(a5)
    moveq #2,d4
    btst #0,d0
    bne.s .botte
    moveq #1,d4
    btst #1,d0
    bne.s .botte
    moveq #0,d4
    tst.w d3
    beq.s .botte
    cmp.w d2,d3
    beq.s .fente
    ; Arrière + Feu : sept pas de retrait sans invulnérabilité.
    move.w #4,ModeG(a5)
    move.w #8,TempsG(a5)
    move.w #2,PoseG(a5)
    rts
.fente
    move.w #1,ChoixG(a5)
.botte
    move.w #1,ModeG(a5)
    move.w d4,BotteG(a5)
    move.w #4,PoseG(a5)
    tst.w Port
    bne.s .fin
    lsl.w #2,d4
    add.w #16,d4
    move.w d4,PoseG(a5)
.fin
    rts

; A1 = signature du ruban de cette page, invalidée à chaque manche.
; Les noms restent en face des gemmes de leur camp. Le score suit le joueur.
RubanDuo
    move.w RangDuo(pc),d0
    cmp.w (a1),d0
    beq.s .fin
    move.w d0,(a1)
    lea .ligne(pc),a2
    add.b #'0',d0
    move.b d0,33(a2)
    lea MancheArene(pc),a0
    move.b (a0)+,d0
    add.b #'0',d0
    move.b d0,18(a2)
    moveq #'1',d1
    moveq #'2',d2
    move.b (a0)+,d3
    move.b (a0),d4
    cmp.b #'2',d0
    bne.s .noms
    exg d1,d2
    exg d3,d4
.noms
    move.b d1,1(a2)
    move.b d2,24(a2)
    add.b #'0',d3
    move.b d3,9(a2)
    add.b #'0',d4
    move.b d4,21(a2)
    lea .camp(pc),a0
    tst.w Port
    beq.s .nom
    addq.l #6,a0
.nom
    move.l (a0)+,26(a2)
    move.w (a0),30(a2)
    move.l Dos,a0
    lea 17*160+8(a0),a0
    moveq #35,d7
    bra TexteVoyage
.fin
    rts
.camp dc.b 'GOBLIN','SAILOR'
.ligne dc.b 'P1 BRAM  0  ROUND 1  0 P2 GOBLIN 1/2'

; Même mise en page que le verdict solo, sans record contre un humain.
VerdictDuo
    lea .texte(pc),a2
    moveq #'1',d0
    move.b MancheArene+1(pc),d1
    cmp.b #2,d1
    beq.s .gagnant
    addq.b #1,d0
.gagnant
    move.b d0,12(a2)
    add.b #'0',d1
    move.b d1,24+9(a2)
    move.b MancheArene+2(pc),d1
    add.b #'0',d1
    move.b d1,24+18(a2)
    rts
.texte
    dc.b '     PLAYER 1  WINS     '
    dc.b '     P1  0    P2  0     '
    dc.b ' FIRE REMATCH  ESC MENU '
