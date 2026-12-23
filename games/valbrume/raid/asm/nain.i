; Une fois par top logique. D0-D2/D4 libres au freinage, D0 au repos.
; Passer par Limites avant le suivi de caméra. Les commandes gardent
; la priorité dès la première trame. Un seul salut par période de repos.
ReposNain
    ifd CONTINENT
    ; En grotte, les quatre premiers appuis de freinage glissent
    ; encore. La moindre commande interrompt naturellement l'état 17.
    cmp.w #17,Etat
    bne.s .sol
    cmp.w #4,Quartier
    bne.s .sol
    cmp.w #4,Temps
    bhi.s .sol
    move.w Sens,d0
    bsr Limites
.sol
    ; Même poussière pour le premier appui, le freinage et la réception.
    ; L'impact d'une arme reste prioritaire.
    tst.w DureeChoc
    bne.s .repos
    cmp.b #7,Amorti
    beq.s .nuage
    cmp.w #1,Temps
    bne.s .repos
    cmp.w #17,Etat
    beq.s .nuage
    cmp.w #2,Etat
    bne.s .repos
.nuage
    move.w X,ChocX
    move.w #182,ChocY
    move.w #5,TeinteChoc
    bsr NoteChoc
    move.w #5,DureeChoc
.repos
    endc
    tst.b Solo
    beq .annule
    move.w Etat,d0
    or.w Action,d0
    or.w Charge,d0
    or.w Canal,d0
    or.w Hauteur,d0
    or.b Feu,d0
    or.b Gauche,d0
    or.b Droite,d0
    or.b Haut,d0
    or.b Bas,d0
    tst.w d0
    bne .annule
    cmp.w #16,Pose
    bhs .annule
    move.w Inactif,d0
    addq.w #1,Inactif
    ifd CONTINENT
    ; Une fois, vérifier le fer. Après une bataille difficile, porter
    ; la paume au front et remettre le casque à la place du petit coup.
    cmp.w #64,d0
    blo.s .normal
    cmp.w #128,d0
    bhs.s .normal
    tst.w Integrite
    bne.s .fer
    tst.w AvanceRaid
    beq.s .fer
    sub.w #64,d0
    bsr GesteVisiere
    bra.s .pose
.fer
    cmp.w #88,d0
    bhs.s .normal
    sub.w #64,d0
    lsr.w #2,d0
    move.b .tap(pc,d0.w),d0
    add.w #536,d0
    bra.s .pose
.tap dc.b 0,1,2,2,1,0
.normal
    endc
    cmp.w #200,d0
    blo.s .souffle
    sub.w #200,d0
    cmp.w #192,d0
    bhs.s .apres
    lsr.w #3,d0
    add.w #536,d0
    bra.s .pose
.apres
    ; Après le salut, boucler uniquement sur les huit poses du souffle.
    sub.w #192,d0
    cmp.w #127,d0
    bne.s .souffle
    move.w #392,Inactif
.souffle
    lsr.w #4,d0
    and.w #7,d0
    add.w #528,d0
.pose
    move.w d0,Pose
.fin
    rts
.annule
    clr.w Inactif
    rts

    ifd CONTINENT
; D0 = top 0..63. Raccourcir le salut autour du passage de la main
; devant le casque. La tête se tourne avant le mouvement du bras.
GesteVisiere
    lsr.w #2,d0
    move.b .main(pc,d0.w),d0
    add.w #536,d0
    rts
.main dc.b 0,3,5,7,9,10,11,12,12,11,12,10,8,6,4,0
    endc

; D5 = Feu. Absorber uniquement la direction qui sort le bouclier.
; Ensuite, chaque nouvelle direction horizontale impose le côté défendu.
PrecisionEcu equ 6
    ifd CONTINENT
; D0 = côté demandé. L'écu protège dès le premier top. Si le joueur
; tapote et qu'il n'a rien bloqué, les tops écoulés comptent déjà
; pour la préparation du revers. Une parade ne frappe jamais toute seule.
DelaiRevers equ 6
GardeRapide
    neg.w d0
    move.w d0,Sens
    move.w #DelaiRevers,ReversPossible
    bra.s EntreEcu
; L'attaque est allée jusqu'au bout. Retrouver la direction d'origine
; même si le verrou sur la cible a changé au dernier top du geste.
GardeReservee
    move.w ArriereReserve,d0
    neg.w d0
    move.w d0,Sens
    ; N'accorder aucun top de préparation pris sur la frappe précédente.
    clr.w ReversPossible
    clr.b Suivant
    clr.b Finale
    clr.w DureeReserve
    bra.s EntreEcu
ReversBref
    move.w DirectionEcu,Sens
    clr.w FenetreEcu
    clr.w Puissance
    moveq #31,d1
    jsr Lance
    ; Technique incrémente Temps pendant le top du relâchement.
    moveq #DelaiRevers,d0
    sub.w ReversPossible,d0
    move.w d0,Temps
    clr.w ReversPossible
    rts
    endc
LeveEcu
    ifd CONTINENT
    clr.w ReversPossible
EntreEcu
    clr.w ArriereRecent
    clr.w ArriereReserve
    endc
    move.w MancheAvant,DirectionEcu
    clr.w Charge
    clr.w Puissance
    clr.w Elan
    clr.w Fenetre
    clr.b Contre
    move.w #6,Action
    move.w #6,Etat
    clr.w Temps
    clr.w DureeBond
    sf HauteurJouee
    bsr.s ArmeEcu
    bra.s LitEcu
HauteurJouee dc.b 0,0
; La fenêtre de parade précise suit la difficulté, comme le contre :
; six tops en Normal, quatre en Hard, neuf en Easy. Détruit D0.
ArmeEcu
    move.l a0,-(sp)
    lea FenetresParade,a0
    adda.w Difficulte,a0
    moveq #0,d0
    move.b (a0),d0
    move.w d0,FenetreEcu
    move.l (sp)+,a0
    rts
MaintienEcu
    tst.w FenetreEcu
    beq.s LitEcu
    subq.w #1,FenetreEcu
LitEcu
    clr.b MemoSaut
    clr.w Etape
    ifd CONTINENT
    tst.w ReversPossible
    beq.s .garde
    ; Toute correction de hauteur ou de direction confirme la garde.
    move.b Haut,d0
    or.b Bas,d0
    bne.s .confirme
    move.w MancheAvant,d0
    beq.s .neutre
    cmp.w DirectionEcu,d0
    bne.s .confirme
.neutre
    tst.b d5
    beq ReversBref
    tst.w d0
    beq.s .confirme
    subq.w #1,ReversPossible
    bra.s .garde
.confirme
    clr.w ReversPossible
.garde
    endc
    tst.b d5
    bne.s .oriente
    clr.w FenetreEcu
    clr.w HauteurEcu
    clr.w Action
    clr.w Etat
    clr.w Temps
    ; Après un trait dévié au dernier instant, relâcher Feu vers le
    ; tireur choisit le bond. Au neutre, Bram range simplement l'écu.
    tst.w DureeBond
    beq.s .range
    move.w MancheAvant,d0
    cmp.w SensBond,d0
    bne.s .annule
    move.w d0,Sens
    move.b #1,MemoSaut
    rts
.annule
    clr.w DureeBond
.range
    rts
.oriente
    tst.w DureeBond
    beq.s .direction
    subq.w #1,DureeBond
.direction
    tst.b HauteurJouee
    beq.s .libre
    subq.b #1,HauteurJouee
.libre
    move.w MancheAvant,d0
    cmp.w DirectionEcu,d0
    beq.s .hauteur
    move.w d0,DirectionEcu
    beq.s .hauteur
    cmp.w Sens,d0
    beq.s .hauteur
    move.w d0,Sens
    bsr ArmeEcu
.hauteur
    move.b Bas,d0
    sub.b Haut,d0
    ext.w d0
    cmp.w HauteurEcu,d0
    beq.s .fin
    move.w d0,HauteurEcu
    ; Placer la hauteur au dernier instant donne la parade parfaite,
    ; au plus une fois tous les 18 tops : tapoter ne la garde pas ouverte.
    tst.b HauteurJouee
    bne.s .fin
    move.b #18,HauteurJouee
    bsr ArmeEcu
.fin
    rts

; Une seule ouverture par geste. Le son aigu et le cœur doré de la
; gerbe distinguent ce contre de l'éclat blanc d'une garde tenue.
ParadeJuste
    clr.w FenetreEcu
    move.w #16,Bruit
    move.w #13,TeinteChoc
    move.w #4,Ruban
    move.w #24,DelaiRuban
    bra EchoParade

; D0 modifié. Déployer la rondache puis amortir les chocs sans
; redémarrer l'animation complète, même après un maintien très long.
PoseEcu
    tst.w HauteurEcu
    beq.s .milieu
    moveq #106,d0
    tst.w HauteurEcu
    bpl.s .angle
    moveq #108,d0
.angle
    cmp.w #5,Temps
    blo.s .fixe
    cmp.w #8,Temps
    bhs.s .fixe
    addq.w #1,Temps
    addq.w #1,d0
    bra.s .montre
.fixe
    move.w #4,Temps
.montre
    move.w d0,Pose
    rts
.milieu
    move.w Temps,d0
    cmp.w #4,d0
    beq.s .stable
    cmp.w #8,d0
    bhs.s .stable
    addq.w #1,Temps
    lea .poses(pc),a1
    move.b (a1,d0.w),d0
    move.w d0,Pose
    rts
.poses dc.b 98,98,99,99,100,104,104,103
.stable
    move.w #100,Pose
    rts

; D2 = sens de l'attaque (-1 ou +1). Z si l'écu l'a interceptée.
; Conserver les registres de l'attaquant. Pas de points de contre.
PareHaut
    tst.w HauteurEcu
    bgt.s Intercepte
    bra EcuLarge
PareBas
    tst.w HauteurEcu
    blt.s Intercepte
    bra EcuLarge
PareDeFace
    tst.w HauteurEcu
    bne EcuLarge
Intercepte
    cmp.w #6,Action
    bne.s RateEcu
    cmp.w Sens,d2
    beq.s RateEcu
    ifd CONTINENT
    clr.w ReversPossible
    endc
    move.w #5,Temps
    move.w #4,Bruit
    bsr ChocEcu
    ifd CONTINENT
.ok
    endc
    cmp.w d2,d2
    rts
RateEcu
    tst.w d2
    rts
; L'écu levé face à l'attaquant arrête aussi un coup porté à une autre
; hauteur. La fenêtre de précision est perdue, donc ni contre, ni bond,
; ni foudre. D2 = sens de l'attaque.
EcuLarge
    cmp.w #6,Action
    bne.s RateEcu
    cmp.w Sens,d2
    beq.s RateEcu
    clr.w FenetreEcu
    ifd CONTINENT
    clr.w ReversPossible
    endc
    move.w #5,Temps
    move.w #4,Bruit
    bsr ChocEcu
    cmp.w d2,d2
    rts
; Le souffle d'une bombe exige toujours la garde basse.
PareSouffle
    tst.w HauteurEcu
    blt Intercepte
    bra.s RateEcu
