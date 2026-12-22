; Tables des rencontres de la vallée, réunies pour le premier épisode.
; Champs, récit. Le premier échange laisse le temps de voir la fiole.
; Puis parer, soulever le premier, charger sur deux cibles et casser
; une garde. L'abscisse de départ désigne le bord d'entrée.
; Le bit 2 seul choisit un masque explicite sans lancier parmi les
; deux postes actifs, au lieu du lancier automatique au troisième combat.
Champs
    dc.w 278,2, 0,0, 40,0, 0,0, 0,0
    dc.w  52,3, 0,2,266,2,122,0, 0,0
    dc.w 240,3, 0,2,280,3,24,1, 4,0
    dc.w 252,3, 0,2,282,3,18,0, 4,0
    dc.w 258,5,12,2, 44,0, 0,0, 0,0
Patrouilles
    dc.w 278,2, 0,0, 40,0, 0,0, 0,0
    dc.w  52,3, 0,1,266,2,64,3, 0,0
    dc.w 240,3, 0,2,280,3,40,0, 2,0
    dc.w  48,3,12,3,262,4, 0,1, 1,2
    dc.w 258,5, 0,2, 44,4,18,0, 3,1
; Campagne uniquement. Trois sabres et un tireur par ligne au maximum.
; Chaque triplet donne la vie signée (+ depuis la gauche), le retard
; en tops et l'index dans EnchaineG. Les deux derniers octets sont les
; masques de charge et de feinte. Zéro vie laisse le poste vacant.
Escarmouches
    ; Bois. Une flèche seule, puis l'arc couvert. Après la première
    ; bombe, les deux embusqués tentent une feinte sans tireur.
    dc.b  0,0,0,   0,0,0,   0,0,0,  -1, 0,0, 0,0
    dc.b  0,0,0,  -3,152,4,  0,0,0,   1, 0,0, 0,0
    dc.b -3,0,3,  -3,40,1,  0,0,0,  -1,62,0, 2,0
    dc.b  3,0,1,  -3,52,2,  0,0,0,   0, 0,0, 1,1
    dc.b -4,0,3,   3,85,1,  0,0,0,  -1,32,0, 1,0
    ; Ponts. Deux charges séparées, une mèche roulante, une tenaille
    ; à trois sans projectile, puis les deux menaces ensemble.
    dc.b -2,0,0,   2,132,1,  0,0,0,   0, 0,0, 3,0
    dc.b  3,0,3,  -2,64,5,  0,0,0,  -1,86,0, 0,0
    dc.b -3,0,2,   2,28,1, -2,76,0,  0, 0,0, 5,2
    dc.b  3,12,5, -4,0,3,   2,84,4, -1,46,0, 1,2
    dc.b -4,0,4,   3,42,2, -2,98,5,  1,68,0, 3,1
    ; Ville. Duel contre le garde de la porte, deux assauts de poudre
    ; de sens opposés, archer sous escorte, puis garde royale.
    dc.b -6,0,2,   0,0,0,   0,0,0,   0, 0,0, 0,0
    dc.b  3,0,4,  -2,64,6,  0,0,0,   1,22,0, 0,0
    dc.b -3,0,5,  -3,40,3,  2,22,3, -1,62,0, 2,0
    dc.b  4,56,1,  0,0,0,   0,0,0,  -1, 0,0, 1,1
    dc.b -5,0,5,   4,18,3,  2,40,5, -1,22,0, 3,1
