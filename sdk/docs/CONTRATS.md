# Contrats du 68000

Les tampons et les écrans sont fournis par le programme. Aligner les mots et les longs sur des adresses paires.

- **Depart** appelle Demarre en superviseur puis termine le programme via GEMDOS. Définir EtatSysteme sur 64 octets. Appeler SauveSysteme avant toute modification des vecteurs, puis RendSysteme en sortie. Sauvegarder séparément les registres supplémentaires utilisés par le programme.
- **Silhouette** reçoit en a0 le début de la ligne écran, en a1 les seize variantes par défaut, en d0.w l'abscisse modulo 512, en d1.w la largeur en groupes de seize avec débordement et en d2.w la hauteur positive. Limiter les sprites à la fenêtre de découpe prévue, par défaut de −112 à 319. Le programme contrôle la hauteur et le bas d'écran. Prévoir dix octets par groupe et par ligne par phase, masque de transparence puis quatre plans. Registres de travail d0 à d5, d7, a0 et a1.
- **NgCopie160** utilise quatre MOVEM de dix registres par ligne. Adresses source et destination en a1 et a0, supplément de pas source signé en a6.w, nombre de lignes moins un en d7.w. Zones distinctes. Aucun tampon. Registres détruits en tête du module.
- **DecompacteSur** reçoit a0 et d0.l pour la source et sa longueur, a1 et a4 pour la destination et sa fin exclusive. d0.l vaut zéro en cas de succès et −1 en cas d'erreur. Le contenu partiel doit alors être abandonné. La variante Decompacte est réservée aux flux internes validés à la construction. Le compresseur hôte vérifie systématiquement le retour aux octets originaux.
- **Toile** emploie des indices de 0 à 15 et une valeur négative pour les pixels transparents. Choisir une largeur multiple de seize. La méthode decalages ajoute un groupe et génère les seize phases de gauche à droite.

Les coûts du rendu dépendent du nombre de blocs masqués et des lectures vidéo. Relever les cycles dans le programme consommateur avec son écran et ses interruptions actifs.

## Effets en basse résolution

Les trois entrées reçoivent en A0 la base du plan, soit l’adresse écran plus 0, 2, 4 ou 6. Elles ajoutent les pixels par OU. Le programme appelant efface les zones modifiées. Aucun tampon auxiliaire ni appel système.

| Entrée | Paramètres | Registres modifiés en plus du CCR |
| --- | --- | --- |
| NgLine | D0 à D3, deux couples X et Y signés de −1024 à 1023, recadrage sur 320 × 200 | D0 à D6, A1 |
| NgCloud | A1, mots non signés Y × 320 + X déjà cadrés. D7, nombre de points moins un | D0 à D2, D7, A1 et A2 |
| NgWave | A1, 160 octets de colonnes bitmap. A2, 160 mots de décalage vertical entre 0 et 29 440 par pas de 160 | D0, D2, D7, A0 à A3 |

Les tables de mots et les adresses de plans doivent être paires. Chaque colonne de NgWave double les pixels sur les deux axes. Le bit faible est en haut. Les indications de cycles dans les sources restent des estimations. Les tests de Vibe contrôlent le rendu en situation et le retour au bureau.

## Ruban quatre plans

Le module NG_RUBAN remplace les 320 pixels de chaque ligne de destination, sans transparence. Prévoir huit phases contiguës, chacune de hauteur × pas octets. Le pas vaut (largeur + 336) / 2 pour une largeur multiple de 16 supérieure ou égale à 336. Répéter à droite les 336 premiers pixels de la ligne. Les adresses de mots doivent être paires.

- NgRibbonInit reçoit la base en A0 et le nombre de mots par phase en D0.W (5 à 32767). Il construit les sept décalages de deux pixels dans l’espace réservé après la phase initiale. Il modifie A0, A1, D0 à D3 et le CCR.
- NgRibbon reçoit en A0 la phase choisie plus huit octets par groupe de 16 pixels défilés, en A1 la ligne d'écran cible, en D0.W le pas moins 160 et en D1.W la hauteur moins un. Il modifie A0 à A5, D1 à D7 et le CCR. Le programme appelant doit finir la copie avant le balayage de la zone.

### Lettres mobiles

NgWaveLetters efface et recompose 48 lignes de 320 pixels. A1 pointe vers le haut de cette zone. A2 désigne une suite de couples de mots X et décalage source divisé par deux. X est pair, compris entre −28 et 318. Un mot 32767 termine la liste. A3 pointe vers les glyphes prédécalés de 48 × 27 pixels. A4 contient l’adresse des 128 décalages verticaux, multiples de 160 entre 0 et 3360. D6.W donne la phase horizontale paire de la vague. La routine modifie D0 à D7, A0 à A2, A5, A6 et le CCR.

Dans Vibe, les glyphes possèdent une marge gauche de 14 pixels avant le prédécalage, une garde de huit octets en fin de banque et huit alignements de 15 560 octets. La hauteur dépend de X moins la phase, modulo 256. À chaque VBL, X recule de deux pixels et la phase avance de deux pixels. Le test suit les colonnes d’encre pendant 120 images, vérifie le pas horizontal et mesure un cycle vertical de 64 images sur 20 pixels.

## Défilement circulaire

Activer NG_PANORAMA dans l’interface assembleur ou inclure directement bande.i et cylindre.i. Les deux fichiers doivent recevoir les mêmes options. La sélection est faite par VASM, sans branche de sélection de largeur dans le rendu.

| Paramètres | Largeur du motif | Ligne brute | Ligne préparée | RAM pour 16 phases de hauteur H |
| --- | ---: | ---: | ---: | ---: |
| Par défaut | 512 px | 256 o | 288 o | 4 608 × H octets |
| NG_PANO_320 | 320 px | 160 o | 192 o | 3 072 × H octets |

- **NgCylindre** avance depuis la source linéaire A3 vers la banque A4. Pour 16 phases, fournir D1.W = 1, D2.W = 8, D3.W = H − 1, D4.W = 15. Il construit la phase zéro puis les quinze autres. Une garde de quatre groupes répète le début de chaque ligne. Les pas de 2 ou 4 pixels utilisent respectivement 7 ou 3 phases supplémentaires. NG_PANO_GARDE_200 conserve le chemin de préparation historique à garde étendue si D2 diffère de 8. Laisser D2 à 8 pour les deux formats ST décrits ici.
- **NgBande** reçoit A0 écran, A1 banque de 16 phases, D0.W abscisse positive réduite à la période et D7.W = H − 1. Le produit du pas de ligne préparé par H doit tenir sur 16 bits. Le programme appelant contrôle le cadrage vertical.
- **NgFenetre** puis **NgCopie** permettent de choisir une phase ou une portion de la bande séparément. D2.L contient alors le décalage en octets depuis A1. Pour un pas de deux pixels, utiliser la partie entière de (X modulo 16) / 2 comme indice de phase. Ne modifier ni D0 ni A2 entre les deux appels. Quatre paires de MOVEM transfèrent 160 octets par ligne. Le point de bouclage est choisi une fois par bande.
- **NgBloc** copie H lignes contiguës depuis A2 vers A0, D7.W = H − 1. Les registres modifiés sont indiqués en tête des modules.

## Variantes des sprites

La largeur de découpe à gauche NG_SPRITE_GAUCHE est exprimée en pixels positifs, 112 par défaut et 192 au maximum pour une abscisse modulo 512. NG_SPRITE_SAUT_VIDE sélectionne la boucle qui traite immédiatement les groupes transparents. NG_SPRITE_PAIRS conserve huit positions et arrondit X au pixel pair inférieur. La banque doit correspondre à la variante assemblée.

Sur l’hôte, `toile.decalages(f, pas: 2)` produit huit positions. Pour une fenêtre circulaire, ajouter par exemple `largeur: 32` sur une toile de 512 pixels. La fenêtre inclut un groupe de débordement pris dans le panorama. Une toile de largeur entière reçoit à la place une marge transparente. Une banque de largeur L multiple de 16 et de hauteur H occupe (L / 16 + 1) × 10 × H octets par phase.

## Trame YM2149

Activer NG_YM ou inclure ym.i avant l’emploi de la macro `NgYm11 Ports`. A0 pointe vers onze octets pour R0 à R10. Les deux bits de poids fort de l’octet R7 doivent être nuls. Ports est un octet mémoire contenant les deux bits de direction lus au départ et masqués avec $C0. La macro déroule les écritures sans appel, avance A0 de 11 et modifie D0.B, A1 et le CCR. L’appelant gère le mode superviseur, l’exclusion des accès concurrents au PSG et la restauration en sortie.

## Prise en main d’un ST couleur PAL

NG_PAL et NG_IKBD définissent des macros. NG_SYSTEME fournit les routines auxquelles elles font appel. Les macros sont développées sur place sans saut supplémentaire. Le [diagnostic des entrées](../examples/entrees/pad.s) illustre la séquence complète.

- `NgEntreePAL Retour,Prepare` teste le mode monochrome et saute à Retour si nécessaire. Le second argument est facultatif. En mode couleur, la macro empile D2–D7 et A2–A6, appelle la préparation éventuelle, empile SR et masque les interruptions. Elle appelle SauveSysteme et CoupeIkbd puis sélectionne la basse résolution à 50 Hz. Réserver 64 octets pour EtatSysteme et conserver la pile superviseur. Les registres D0, D1, A0, A1 et CCR servent de travail.
- `NgAligneEcran Pixels,Dos` arrondit l’adresse vers le haut à 256 octets et la met dans D0.L et dans le long Dos. Prévoir 32 000 octets par page et 255 octets de marge pour l’ensemble. `NgAfficheEcran` programme la base depuis D0.L et utilise A0. `NgPalette Palette` transfère les seize mots en utilisant D0–D7.
- `NgInstalleRaster Balise,Vertical` prend le timer B en acquittement automatique et branche la VBL. La macro réactive les interruptions. Dans la VBL, `NgArmeRaster 152` lance le décompte en mode événement. Le gestionnaire `NgSignaleRaster Pret` arrête le timer, écrit $FF dans l’octet Pret et finit par RTE. La ligne choisie et la remise à zéro du drapeau restent à la charge de la scène.
- Revenir à SR=$2700 avant de débrancher les extensions. Utiliser `NgStopRaster` pour le timer B. Pour les lecteurs de musique, `NgSauveMix Ancien,Ports` lit R7 avant lecture et `NgRendMix Ancien` coupe les volumes puis rétablit le mélangeur. Terminer avec `NgSortiePAL` puis RTS. Le chemin de refus monochrome saute directement au RTS.

## Entrées asynchrones

Conserver la souris coupée pendant la réception. Le gestionnaire suppose le format des événements de joystick et le mode d’acquittement logiciel du MFP utilisé par le TOS. Le mode raster ci-dessus change cet acquittement. Les deux installations sont des profils distincts.

1. Réserver en BSS un long pair pour Vecteur, un octet pour Masque, 128 octets pour Touches, un octet pour Paquet, un autre pour Manche et éventuellement un pour Front. Mettre les états à zéro avant le premier usage.
2. Après avoir installé la VBL, appeler `NgBrancheIkbd Vecteur,Masque,Reception`. La macro sauvegarde $118 et IMRB, branche l’IRQ ACIA, réactive les interruptions et active le joystick. NG_IKBD_ETAT demande également les directions déjà tenues au démarrage. Définir les options avant l’installation et les conserver jusqu’au gestionnaire.
3. Placer `NgReceptionIkbd Touches,Paquet,Manche,Front` au label Reception. Le gestionnaire conserve D0 et A0 et se termine par RTE. Il poursuit les paquets incomplets à l’interruption suivante. Une touche maintenue vaut $FF. NG_IKBD_COMPACT sélectionne le décodage compact des transitions clavier.
4. `NgLisManche Manche,Front` donne en D6.B les directions du port 1 (bits 0 à 3 pour haut, bas, gauche, droite) et le feu (bit 7). Le paramètre Front est facultatif dans les deux macros. Si présent, la lecture consomme sous masque d’interruptions le dernier front montant mémorisé avec ses directions. Plusieurs fronts avant une lecture ne forment pas une file. La lecture sans Front renvoie l’état instantané.
5. Avec SR=$2700, appeler `NgDebrancheIkbd Vecteur,Masque` avant `NgSortiePAL`. Les autres registres MFP sont restaurés par RendSysteme.
