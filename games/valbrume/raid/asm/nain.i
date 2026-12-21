; Une fois par top logique PAL. D0 modifié, ni Action ni les collisions
; ne sont touchées. La garde et les commandes reprennent la priorité
; dès la première trame. Un seul salut par période de repos.
ReposNain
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
    bne.s .annule
    cmp.w #16,Pose
    bhs.s .annule
    move.w Inactif,d0
    addq.w #1,Inactif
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
    bsr Lance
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
    move.w #PrecisionEcu,FenetreEcu
    bra.s LitEcu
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
    move.w MancheAvant,d0
    cmp.w DirectionEcu,d0
    beq.s .hauteur
    move.w d0,DirectionEcu
    beq.s .hauteur
    cmp.w Sens,d0
    beq.s .hauteur
    move.w d0,Sens
    move.w #PrecisionEcu,FenetreEcu
.hauteur
    move.b Bas,d0
    sub.b Haut,d0
    ext.w d0
    cmp.w HauteurEcu,d0
    beq.s .fin
    move.w d0,HauteurEcu
    move.w #PrecisionEcu,FenetreEcu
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
    bra.s RateEcu
PareBas
    tst.w HauteurEcu
    blt.s Intercepte
    bra.s RateEcu
PareDeFace
    tst.w HauteurEcu
    bne.s RateEcu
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
    tst.w Lecon
    beq.s .ok
    st TemoinLecon
.ok
    endc
    cmp.w d2,d2
    rts
RateEcu
    tst.w d2
    rts
