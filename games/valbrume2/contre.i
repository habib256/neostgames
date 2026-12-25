; Contres et éliminations. Fiche d'un adversaire en A2, comme Patrouille :
; 8(a2)=0 le retire de la salle jusqu'à la sortie, y compris après Reprend.
; 10(a2) positif l'étourdit et le cache. Négatif, il est sur le dos :
; $8000 + pas restants, dessiné, inoffensif et achevé par le premier coup.
;
; La parade précise dure douze pas, soit six images et 240 ms. Le premier
; Valbrume en accorde six, mais il dessine chaque top. Ici un trait couvre
; 33 pixels et un crabe environ 8 pendant ce temps. Tapoter l'écu ne la garde pas
; ouverte : une seule réouverture tous les 24 pas.
FenetreEcu equ 12
PauseEcu equ 24
DureeDos equ 100             ; deux secondes, le temps de charger un marteau
RepitDos equ 14              ; fin du coup d'écu qui vient de le retourner

; Appelé quand l'écu passe de baissé à levé. Conserve tous les registres.
LeveEcu
    tst.w ReposEcu
    bne.s .fin
    move.w #FenetreEcu,EcuPrecis
    move.w #PauseEcu,ReposEcu
.fin
    rts

; Un pas des deux compteurs. Conserve tous les registres.
PasEcu
    tst.w AvisParade
    beq.s .ecu
    subq.w #1,AvisParade
.ecu
    tst.w EcuPrecis
    beq.s .repos
    subq.w #1,EcuPrecis
.repos
    tst.w ReposEcu
    beq.s .fin
    subq.w #1,ReposEcu
.fin
    rts

; Z=0 pendant une parade précise. Au manche, arrière + feu lève l'écu par
; le coup 424 : il compte comme la garde pendant la même fenêtre.
PareJuste
    tst.w EcuPrecis
    beq.s .fin
    cmp.w #424,Geste
    beq.s .oui
    tst.w Garde
    rts
.oui
    tst.w EcuPrecis
.fin
    rts

; Retourner le crabe de la fiche A2. Détruit D0-D2/A0-A1.
Retourne
    neg.w 2(a2)
    move.w #$8000+DureeDos,10(a2)
    move.w #12,Protection
    bsr RenverseCrabe
    bsr ImpactParade
TinteEcu
    move.w #40,Note
    move.w #18,Duree
    bra RangContre

; Retirer l'adversaire de la fiche A2. Conserve D0-D7/A0-A6.
Elimine
    bsr ImpactFort
    clr.w 8(a2)
    clr.w 10(a2)
    move.w #330,Note
    move.w #22,Duree
    bra RangContre

; Préparer une fois, au moment de la parade, la silhouette sur le dos.
; Port : les lignes 5 à 25 de la première pose échangent leur place, les
; motifs de seize pixels restent communs. Mines : douze lignes de dix
; octets, copiées de bas en haut. Détruit D0-D2/A0-A1.
RenverseCrabe
    lea CrabeDos,a1
    cmp.w #10,Etape
    bhs.s .mine
    lea Pinces,a0
    adda.w (a0),a0
    moveq #0,d1              ; adresse du début de la ligne source
.bloc
    move.w (a0)+,d0
    bmi.s .fin
.ligne
    move.w d0,d2
    sub.w d1,d2
    cmp.w #160,d2
    blo.s .colonne
    add.w #160,d1
    bra.s .ligne
.colonne
    ; (30-ligne)*160 + colonne = 4800 + 2*colonne - adresse
    add.w d2,d2
    add.w #30*160,d2
    sub.w d0,d2
    move.w d2,(a1)+
    move.w (a0)+,(a1)+
    bra.s .bloc
.fin
    move.w d0,(a1)
    rts
.mine
    lea Mine+120,a0
    moveq #11,d0
.rang
    lea -10(a0),a0
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0)+,(a1)+
    lea -10(a0),a0
    dbra d0,.rang
    rts

    ; Ouvrir data avant bss : les tests numérotent les sections dans l'ordre
    ; du fichier PRG (texte, données, réserve).
    section data
    section bss
EcuPrecis ds.w 1
ReposEcu ds.w 1
Renvoi ds.w 1                ; le trait en vol a été retourné par l'écu
PiedTrait ds.w 1             ; hauteur de l'archer au lâcher
CrabeDos ds.w 2*74+1         ; groupes du crabe, ou 120 octets de scarabée
    section text
