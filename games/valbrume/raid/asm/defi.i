; Dans les six quartiers, laisser Bram choisir sa prochaine rencontre.
; Le chemin garde ses vivres. La course saute le détour et son butin.
GestesVus dc.w 0
Capitaine dc.w 0
SabreBas equ 14
SabreHaut equ 15
DelaiRenfortPhare equ 96
CoupsPhare dc.w 0
EchoPhare dc.w 0

ChoixPassage
    move.w Vague,d0
    subq.w #1,d0
    jsr SortiePort
    subq.w #2,d0
    mulu #22,d0
    lea .choix(pc),a2
    adda.w d0,a2
    move.l Dos,a0
    lea 1*160+72(a0),a0
    moveq #21,d7
    jmp TexteVoyage
.choix dc.b 'WALK LOOT  RUN DUEL  >'
       dc.b 'WALK LOOT  RUN BOMB  >'
       dc.b 'WALK LOOT  RUN BOW   >'

; Au phare, le capitaine combat seul jusqu'à mi-vie. Son second arrive
; sur le flanc opposé à Bram. Un orage compte aussi comme un impact.
SecondeGarde
    ; D'abord seul, puis quatre gemmes sous la couverture de l’artificier.
    move.w #4,VieG(a5)
    jsr LeveRondache
    move.w #2,Capitaine
    ; Il ferme la ligne du dernier coup. Sa garde ordonne le renfort.
    ; Laisser au joueur le temps de voir le sabre avant de riposter.
    clr.w Serie
    clr.w DureeSerie
    move.w #SabreHaut,PoseG(a5)
    cmp.w #18,Etat
    bne.s .haute
    move.w #SabreBas,PoseG(a5)
.haute
    clr.w PrevoitG
    clr.l Scores
    clr.l Scores+4
    move.w #17,Bruit
    move.w #1,Artificier
    move.l a5,-(sp)
    lea Archer,a5
    move.w #1,VieG(a5)
    move.w #DelaiRenfortPhare,TempsG(a5)
    moveq #1,d0
    cmp.w #160,X
    bhs.s .bord
    moveq #-1,d0
.bord
    move.w d0,DirG(a5)
    jsr PlaceEntree
    move.l (sp)+,a5
.fin
    rts

; En récit, garder le lieu en vue entre deux patrouilles.
NomDuLieu
    move.w Secteur,d0
    tst.w Port
    beq.s .val
    move.w Quartier,d0
    addq.w #5,d0
.val
    ; Après les deux premières rencontres, une seule invite par combat.
    ; Rendre son nom au lieu dès la fin de la vague.
    cmp.w #1,d0
    bne.s .lieu
    tst.w AvanceRaid
    bne.s .lieu
    move.w Vague,d1
    subq.w #3,d1
    cmp.w #2,d1
    bhi.s .lieu
    mulu #10,d1
    lea .ecole(pc),a2
    adda.w d1,a2
    bra.s .texte
.ecole dc.b ' UP FIRE  ','PARRY HIGH',' LOW KICK '
.lieu
    subq.w #1,d0
    cmp.w #10,d0
    bhi.s .fin
    mulu #10,d0
    lea .lieux(pc),a2
    adda.w d0,a2
.texte
    move.l Dos,a0
    lea 1*160+72(a0),a0
    moveq #9,d7
    jmp TexteVoyage
.fin
    rts
.lieux dc.b '  FIELDS  ','  FOREST  ',' BRIDGES  ','   CITY   ','  DOCKS   '
       dc.b '  MARKET  ',' SHIPYARD ',' FOUNDRY  ',' SEA CAVE ','   LOCK   ','  BEACON  '

    include "raid/asm/phare.i"
    include "raid/asm/jauge.i"
