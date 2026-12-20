# Contrats du 68000

Les tampons et les écrans sont fournis par le programme. Aligner les mots et les longs sur des adresses paires.

- **Depart** appelle Demarre en superviseur puis termine le programme via GEMDOS. Définir `EtatSysteme ds.b NG_SYSTEM_BYTES` sur une adresse paire. Appeler SauveSysteme avant toute modification des vecteurs, puis RendSysteme en sortie. Sauvegarder séparément les registres supplémentaires utilisés par le programme.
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

- `NgEntreePAL Retour,Prepare` teste le mode monochrome et saute à Retour si nécessaire. Le second argument est facultatif. En mode couleur, la macro empile D2–D7 et A2–A6, appelle la préparation éventuelle, empile SR et masque les interruptions. Elle appelle SauveSysteme et CoupeIkbd puis sélectionne la basse résolution à 50 Hz. Réserver NG_SYSTEM_BYTES octets pour EtatSysteme et conserver la pile superviseur. Les registres D0, D1, A0, A1 et CCR servent de travail.
- `NgEntreeCouleur Retour,Prepare` conserve la fréquence vidéo courante lors du passage en basse résolution. La pile, les registres et la sortie par `NgSortiePAL` sont identiques. Le bit 1 de `$ffff820a` est à 1 en 50 Hz et à 0 en 60 Hz. Le programme peut ainsi adapter un délai exprimé en secondes tout en gardant un pas de jeu par VBL.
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

## NgSparse (NG_SPARSE, format expérimental de NGTool 0.1)

Pour une pose de largeur L multiple de 16 et de hauteur H, charger D0.W
avec X signé (par exemple −1 pour un pixel à gauche), D1.W avec L/16 + 1
et D2.W avec H. A0 pointe sur le début de la ligne de destination
(pas de 160 octets), A1 sur la première entrée de la banque de la pose.
Les deux adresses sont paires. L'appelant garantit que les H lignes tiennent
dans la page. La routine cadre horizontalement sur 320 pixels. D0–D7,
A0–A3 et CCR sont détruits. Aucun tampon temporaire ni allocation.

La banque commence par 16 offsets non signés de 16 bits en octets depuis
A1, ou 8 avec NG_SPRITE_PAIRS (X arrondi vers le bas au pixel pair).
Chaque variante commence par une carte de présence de (L/16 + 1) × H bits,
en ordre de lecture, bit fort en premier, arrondie au mot uniquement en fin
de carte. Chaque bit à 1 consomme un masque et quatre plans comme dans
Silhouette. Un bit à 0 ne consomme rien. Tous les mots sont gros-boutistes.
La limite est de 65 536 octets par pose, index compris. Concaténer des poses
exige un index externe. Utiliser uniquement des données générées et des
dimensions concordantes, le lecteur ne valide pas les bornes de la banque.

Le banc `make test-sparse` compare le rendu entier sur un fond non uniforme
avec deux lignes de garde, puis calcule les cycles moyens des 16 positions
intérieures, appel inclus. Les positions coupées sont vérifiées séparément.

## NgPose (NG_ANIM)

Le format NGA1 est gros-boutiste. Les quatre octets ASCII NGA1 sont suivis
de cinq mots non signés (nombre de poses, largeur, hauteur, pivot X, pivot Y)
puis de deux octets (8 ou 16 décalages, 0 pour Silhouette ou 1 pour NgSparse).
À l'octet 16 commence la table des offsets longs pairs relatifs au début de la
banque. Chaque pose reprend le format de la commande sprite, avec son propre
index de décalages pour Sparse. Le pivot est commun à toutes les poses.

A1 pointe sur la banque paire produite par NGTool, D0.W contient le numéro
de pose à partir de zéro. Un numéro hors limites rend D0.L = −1 et laisse
A1 intact. Le lecteur suppose le contenu de la banque valide. Au succès,
D0.L = 0, A1 pointe sur la pose, D1.W contient le nombre de groupes avec
marge, D2.W la hauteur, D3.W et D4.W le pivot, D5.W le format et D6.W
le nombre de décalages. CCR modifié, aucun tampon. Sélectionner la routine
du format associé et définir NG_SPRITE_PAIRS uniquement pour huit décalages.

```asm
    lea Banque,a1
    moveq #1,d0
    bsr NgPose
    tst.l d0
    bmi Erreur
    ; Banque Sparse à 16 décalages, X du pivot = 128.
    ; L'appelant a placé A0 à la ligne Y du pivot moins D4.
    move.w #128,d0
    sub.w d3,d0
    bsr NgSparse
```

## NgTrace et NgRestaureTraces (NG_TRACES)

Réserver une liste paire initialisée à zéro par page de 320 × 200. La
taille NG_TRACE_BYTES vaut 2 + 6 × NG_TRACE_MAX, soit 386 octets par
défaut (64 entrées), ou 772 octets pour deux pages. Régler NG_TRACE_MAX
entre 1 et 5 461 avant l'inclusion. Les deux pages et le fond de référence
sont distincts, alignés sur une adresse paire, avec 160 octets par ligne.

1. Quand une page redevient le dos, passer sa base en A0, celle du fond en
   A1 et sa liste en A2, puis appeler NgRestaureTraces. La liste est vidée.
2. Pour chaque objet dessiné, rappeler sa liste en A2 et appeler NgTrace
   avec D0.W et D1.W signés (coin supérieur gauche réellement utilisé),
   D2.W et D3.W en pixels (1 à 320 et 1 à 200). Les dimensions hors plage
   sont ignorées. La routine cadre le rectangle et arrondit vers l'extérieur
   aux groupes de 16 pixels. Le dessin lui-même reste à la charge de l'appelant.
3. Échanger page et liste ensemble. En cas de changement global du fond,
   écrire −1 dans le premier mot de chaque liste pour forcer la copie complète.

NgTrace détruit D0–D5, A3 et CCR. La dernière entrée peut fusionner avec
la nouvelle si les groupes se touchent ou se recouvrent sur exactement
les mêmes lignes. Au débordement, le compteur passe à −1 sans écrire après
la liste. NgRestaureTraces détruit D0–D4, A3–A5 et CCR, conserve A0–A2
et utilise au plus 20 octets de pile hors adresse de retour. Aucun appel
concurrent depuis une interruption.

Dans le banc test-traces sur NeoST 1 Mio, la restauration de cinq groupes
sur deux rectangles coûte 680 cycles, la copie de secours de la page entière
153 000 cycles. Ce dernier cas laisse peu de temps pour la logique de jeu.

## NG_BANK

La banque NGB1 commence par les quatre caractères ASCII, le nombre de
ressources et la taille totale (deux longs gros-boutistes). Chaque entrée
de 24 octets contient un nom sur 16 octets complété de zéros, un offset
long depuis la base et la taille utile longue. Les données se suivent dans
l'ordre du répertoire, avec un octet de bourrage si nécessaire. L'index
commence à zéro. Un changement d'ordre modifie les index.

- NgChargeBanque prend le chemin ASCIIZ en A0, un tampon pair libre en A1
  et sa capacité non signée en D0.L. Appeler en mode normal avec GEMDOS
  disponible, hors interruption. La routine vérifie la taille avant lecture,
  les retours de lecture et fermeture puis les bornes du répertoire. D0.L
  rend la taille positive ou −1. D1–D2, A0–A1 et CCR sont détruits.
  La validation inclut les entrées commençant par NGA1. Prévoir 136 octets
  de pile locale en plus du retour et des appels système (40 + 4 + 36 + 4 + 52).
- NgRessource prend la base paire en A0, la taille exacte en D0.L et le
  numéro en D1.L. D0.L vaut 0 au succès, A1 pointe sur les données et D1.L
  donne leur taille sans bourrage. D0.L vaut −1 en cas d'erreur. D2–D4,
  A2 et CCR sont détruits. Les contrôles portent sur le conteneur, sans
  interpréter les noms ni vérifier le contenu des ressources.

```asm
    lea NomScene,a0
    lea ZoneLibre,a1
    move.l #65536,d0
    bsr NgChargeBanque
    tst.l d0
    bmi Erreur
    lea ZoneLibre,a0
    moveq #1,d1
    bsr NgRessource
    tst.l d0
    bmi Erreur
```

La zone libre peut être partiellement modifiée après un échec. Conserver
la banque active jusqu'à validation de la nouvelle, puis échanger les bases.
Tout pointeur vers l'ancienne banque devient caduc à sa réutilisation.

## NG_REPLAY

Un pas logique comporte huit actions binaires. Appeler NgActions après la
fusion clavier et joystick. D1.B contient les actions maintenues, D2.B les
impulsions captées entre deux pas et D3.B les actions maintenues au pas
précédent (zéro au départ). D1.B reste inchangé. D2.B rend les appuis et
D3.B les relâchements. Une impulsion déjà terminée peut produire les deux.
D4.B et CCR sont détruits. Conserver D1.B pour le pas suivant.

Le tampon NGR1 pair contient le code ASCII, la graine longue, la fréquence
logique en Hz et le nombre de séries sur un mot chacun. Chaque série contient
une durée de 1 à 65 535 pas sur un mot, puis les deux octets d'entrée de
NgActions. Tous les entiers sont gros-boutistes. Chaque appel rend son
statut dans D0.L, à tester explicitement avec TST.L.

- NgReplayInit prend A0 (base), D0.L (capacité), D1.L (graine), D2.W (Hz).
  Il rend 12 ou −1. NgReplayNote reprend la **capacité** en D0.L et la
  même base en A0, avec D1.B et D2.B avant NgActions. Il rend la longueur
  utilisée ou −1 si la série ne tient pas. D3 et A1 sont détruits. Garder
  la dernière longueur positive. Maximum de 65 535 séries.
- NgReplayOuvre prend A0 (flux), D0.L (longueur exacte), A2 (curseur pair
  séparé de NG_REPLAY_BYTES, soit 12 octets). Il vérifie les durées, rend
  0, D1.L (graine) et D2.W (Hz) ou −1 en cas d'erreur. Détruit D3 et A1.
- NgReplayLit prend A2 et rend 1 avec D1.B, D2.B et D3.B comme NgActions,
  ou 0 en fin de flux. Détruit A1 et D4.B. Conserver le flux intact pendant
  la lecture. Chaque lecteur dispose de son propre curseur.

Restaurer le même état initial, la graine et le pas logique côté jeu. Le
flux décrit les commandes et ne contient aucune sauvegarde du jeu. Voir
`examples/preview/preview.s` pour une capture en mémoire et son rejeu.

## Validation des animations et accès aux banques (NG_BANK)

NgValideAnim et NgValideBanque reçoivent A0 (base paire), D0.L (taille
exacte), rendent D0.L = 0 ou −1 et préservent les autres registres hors
CCR. Prévoir respectivement 52 et 92 octets de pile hors retour. Les
contrôles NGA1 couvrent les dimensions, le pivot, les décalages, les offsets
et les tailles de chaque pose et de chaque phase Sparse. Les bits de
remplissage en fin de carte sont ignorés. La validation structurelle ne
vérifie pas que les variantes représentent visuellement la même pose.

NgChargeBanque appelle NgValideBanque avant de rendre la taille. Pour une
banque intégrée par incbin, appeler NgValideBanque une fois. Les entrées
commençant par NGA1 sont réservées aux animations. Une ressource d'un
autre type reste opaque. Sur une banque validée et inchangée uniquement,
NgRessourceRapide reçoit A0 et D1.L comme NgRessource, sans taille en D0.
Il contrôle l'index puis rend D0.L, A1 et D1.L comme NgRessource. A2 et
CCR sont détruits. Les contrôles complets restent hors de la boucle de jeu.

## NG_BOUNDS

Le module inclut NG_TRACES si nécessaire. NGD1 est suivi du nombre de
poses et d'un mot réservé nul, puis de quatre mots par pose (X, Y, largeur,
hauteur). Le rectangle est relatif à l'origine de la cellule après miroir
et rotation. Associer exclusivement la table produite pour la même NGA1.

NgTracePose prend A1 (table paire générée), A2 (liste du dos), D0.W et
D1.W (origine signée de la cellule), D4.W (pose). Le mode NG_SPRITE_PAIRS
arrondit X vers le bas avant application du rectangle. Pose vide ou hors
index ignorée. Même cadrage et mêmes registres détruits que NgTrace.
La table coûte 8 + 8 × N octets, sans allocation par trame.

## NG_SEQUENCE

NGS1 est suivi de deux mots (nombre de pas et boucle 0 ou 1) puis de cinq
mots par pas (pose, durée, événement, delta X et delta Y signés). Tous les
formats utilisent des mots gros-boutistes et des bases paires.

NgSequenceStart prend A0 (NGS1), D0.L (taille exacte), D1.W (nombre de
poses NGA1) et A2 (curseur de NG_SEQUENCE_BYTES, 14 octets). Il vérifie
la table et rend D0.L = 0 ou −1. A1, D2 et CCR sont détruits. Conserver
la table intacte pendant la lecture. Chaque acteur a son propre curseur.

NgSequenceUpdate prend A2 et rend la pose en D0.L, ou −1 après la fin.
D1.W contient l'événement, D2.W et D3.W les déplacements. Ces trois mots
valent zéro après le premier pas logique de chaque entrée. A1 et CCR
sont détruits. Le jeu applique les déplacements et distribue les événements
avant d'appeler NgPose avec la pose obtenue. Les deux appels n'utilisent
aucun tampon supplémentaire.

## NG_YMFX

NGF1 est suivi du nombre de pas et d'un mot réservé, puis de six octets
par pas (durée et période tonale sur un mot chacune, période de bruit et
volume sur un octet chacun). Une période nulle désactive la source.

NgPlayFx prend A0 (NGF1), D0.L (longueur exacte), D1.W (priorité non signée)
et A2 (état de NG_YMFX_BYTES, 10 octets initialement nuls). D0.L vaut 1
pour un effet accepté, 0 pour une priorité inférieure, −1 pour un flux
invalide. À égalité le nouvel effet remplace le précédent. A1, D2 et CCR
sont détruits. Les pas sont vérifiés au déclenchement. Garder les données
accessibles pendant la lecture. Ne pas déclencher en concurrence avec le
mixage dans une interruption.

NgYmFx prend A2 et A0 (copie modifiable de R0 à R10, 11 octets réinitialisés
depuis la musique à chaque pas). Détruit A1, D0–D1 et CCR. Modifie seulement
R4, R5, R6, les bits 2 et 5 de R7 et R10. A et B restent prioritaires
sur la période de bruit. La routine ne touche pas aux ports du YM.
Avec NgYm11, laisser les bits 6 et 7 à zéro dans la copie et fournir le
masque sauvegardé comme d'habitude. Au pas suivant la fin, la musique
reprend sans réinitialisation. Exemple après préparation de la copie :

```asm
    lea Voix,a2
    lea CopieYM,a0
    bsr NgYmFx
    NgYm11 Ports
```

## NG_FONT

Les trois routines dessinent sur une page basse résolution de 320 × 200
en A0, avec une police en A1 et l'indice de couleur en D2.W (0 à 15).
Page et tables paires, non superposées. Chaque glyphe occupe huit octets,
un par ligne, bit 7 à gauche. Les indices 0 à 9 correspondent aux chiffres.
L'hôte prépare les métriques et convertit les caractères en indices.
Fournir uniquement des indices présents dans la police. Les pixels vides
laissent le fond intact. Restaurer la zone avant de changer un score.

- **NgGlyph** prend X et Y en D0.W et D1.W, l'indice en D3.W (0 à 255).
  Refuse X hors de 0 à 319 et Y hors de 0 à 192. Coupe à droite. Préserve
  les registres hors CCR. Utilise 44 octets de sauvegarde sur la pile,
  plus les adresses de retour.
- **NgText** prend en A2 un flux de positions préparé par Font.layout.
  Chaque entrée contient X sur un mot, Y et l'indice sur un octet chacun.
  D0.W donne le nombre d'entrées restantes, D1.W le budget en caractères.
  Au retour D0.W indique le reste et A2 pointe sur la suite. D1, D7 et CCR
  sont disponibles comme temporaires. Un espace consomme une entrée.
  Pour un dialogue, conserver A2 et D0.W entre les appels. Budget zéro
  sans effet. Prévoir huit octets de pile en plus de NgGlyph et des retours.
- **NgScore** prend un entier non signé en D3.L, de 1 à 10 chiffres en
  D4.W et un pas horizontal positif en D5.W. D0.W et D1.W donnent la
  position du chiffre des unités. Écrit vers la gauche avec des zéros en
  tête, conserve les chiffres de poids faible si le champ est trop court.
  Un nombre de chiffres hors limites annule le dessin. Détruit D0, D3,
  D4, D6, D7 et CCR. Prévoir un pas adapté à la police et un champ à
  l'écran.

La police fournie occupe 360 octets. Les métriques restent sur l'hôte.
Dans `make test-ui`, le H à X=13 chevauche deux groupes, le score vaut
4 294 967 295. Avec le déroulage des quatre plans, les cycles ST et STE
émulés passent de 5 552 à 4 432 pour le H et de 39 356 à 32 876 pour
le score. Code isolé avant et après avec VASM sans optimisation, 222 puis
250 octets, 224 puis 232 après RaidPack. La pile et les données restent
identiques. Les mesures incluent les appels. Ce sont deux cas précis,
pas des bornes de temps pour d'autres glyphes.

## NG_FADE

**NgFade** prend en A0 la table paire de NgUI.fade et en D0.W l'indice
non signé. Renvoie en A1 l'adresse de la palette à transmettre avec
`NgPalette (a1)` pendant la VBL. Détruit D0 et CCR. Aucun accès matériel
dans NgFade. NgPalette utilise D0 à D7. La table commence par le dernier
indice N (mot de 1 à 65 535), suivi de N+1 palettes de 16 mots en
gros-boutiste. Les indices supérieurs à N sélectionnent l'arrivée.
Coût de 2 + 32 × (N+1) octets. Pour revenir en arrière, décrémenter
l'indice. L'hôte interpole chaque composante avec arrondi au plus proche,
après décodage du bit faible STE en position 3 de chaque quartet.
Choisir le format de la machine au moment de la génération.

## NG_WIPE

**NgUI::WIPES** énumère 39 motifs. Le générateur choisit les motifs
à exporter. `NgUI::CLASSIC_WIPES` conserve les six motifs historiques.

**NgWipeExpand** lit en A0 les 250 octets de `NgUI.wipe_compact(motif)`
et écrit en A1 une table de 1 000 octets alignée, distincte de la source.
Chaque demi-octet donne un rang parmi seize, le demi-octet fort en premier.
À rang égal, les pavés suivent l’ordre de lecture. Pour conserver l’ordre
exact, utiliser `NgUI.wipe(motif)` directement. Prévoir 32 octets de pile.
Détruit D0 à D3, D5, D6, A0, A2, A3 et CCR. Réutiliser la table entre
deux transitions et effectuer le décodage hors interruption.

**NgWipe** prend en A0 la page à modifier, en A1 l'image finale stable
et en A2 la table de NgUI.wipe. Trois adresses paires et disjointes.
D0.W est le nombre de pavés déjà copiés, zéro au départ. D1.W limite
le nombre de pavés supplémentaires. Les deux mots sont non signés.
Conserver D0.W en sortie pour le prochain appel, 500 signale la fin.
Le budget zéro suspend la copie. La progression sature à 500. Détruit
D1, D2, A3 à A5 et CCR. Aucun tampon supplémentaire.

Une table de 1 000 octets donne les 500 offsets en octets, chacun sur
un mot. Fournir une permutation valide des origines de pavés 16 × 8
de la page 320 × 200. La routine ne contrôle pas les données embarquées.
Chaque pavé transfère 64 octets. Le banc mesure 6 632 cycles pour
13 pavés sur ST et STE émulés. L'exemple utilise dix pavés par trame
et une seule page visible. Avec plusieurs pages, suivre la progression
de chaque destination séparément.

## NG_RESTORE

Sélectionner NG_SYSTEME, NG_PAL et NG_RESTORE avant l'inclusion de
`include/asm/neost.i`. Ajouter NG_IKBD pour le clavier sur interruption.
Deux réserves paires appartiennent à l'appelant, sans allocation en jeu.

```asm
    section bss
EtatSysteme    ds.b NG_SYSTEM_BYTES
EtatExtensions ds.b NG_RESTORE_BYTES
```

[systeme.i](../asm/common/systeme.i) déduit NG_SYSTEM_USED des deux listes
d'adresses, sentinelles exclues. Les 13 longs et 11 octets occupent 63 octets.
NG_SYSTEM_BYTES arrondit à 64 pour aligner la suite. Une vérification
d'assemblage protège les productions qui réservent encore 64 octets en dur.
Les 18 octets de [l'extension](../asm/common/restore.i) contiennent deux
adresses de rappel, l'indicateur STE et trois octets vidéo, le vecteur
clavier, son masque et son indicateur. Sans NG_RESTORE, les macros PAL
conservent leur chemin d'origine.

Sur le diagnostic PAD.PRG assemblé avec VASM 1.9d sans optimisation,
l'activation de NG_RESTORE fait passer le texte de 910 à 1 116 octets
et la BSS de 32 462 à 32 476 octets. Le PRG complet passe de 976 à
1 200 octets, ou de 806 à 998 octets avec RaidPack sans enveloppe.
Les appels ajoutés interviennent à l'entrée et à la sortie du programme.
La boucle de lecture du joystick est inchangée.

### Prise de contrôle

1. Appeler `NgEntreePAL Retour` une seule fois depuis le superviseur. Le
   monochrome rejoint directement Retour sans initialisation ni dépilement.
   En couleur, la macro réinitialise les rappels sous SR=$2700. NgEstSTE
   lit le cookie vidéo. Sur STE, la macro conserve la base basse, la largeur
   supplémentaire et le décalage fin, puis neutralise ces deux derniers.
2. Installer la VBL avant `NgRestoreIkbd Reception`. Cette macro facultative
   utilise NgBrancheIkbd, réactive les interruptions et arme la restitution
   automatique de $118 et IMRB. L'appeler une fois au plus. Omettre le
   débranchement manuel dans ce mode. Les autres paramètres d'IKBD sont
   ceux du contrat NgBrancheIkbd.
3. Chaque pilote détecte son matériel et conserve ses propres registres.
   Sous SR=$2700, après sauvegarde et avant modification, enregistrer si
   nécessaire `NgRestoreDma RoutineDMA` ou `NgRestoreBlitter RoutineBLT`.
   Chaque macro mémorise une adresse longue et modifie CCR. Un seul rappel
   par périphérique. Les routines et leurs données doivent rester résidentes.
   Le cookie vidéo ne prouve pas la disponibilité de ces périphériques.

### Sortie commune

Toutes les sorties après entrée en couleur, y compris les erreurs partielles,
rejoignent le même chemin. Masquer les interruptions avec SR=$2700,
arrêter les effets raster et rétablir le mélangeur YM si utilisés.
`NgSortiePAL` désarme et appelle les rappels DMA puis Blitter enregistrés,
débranche l'IRQ clavier si installée, rend IKBD et l'état commun. Sur STE,
la restitution du registre bas $820D suit celle de $8201 et $8203.
La macro rétablit ensuite SR et les registres empilés à l'entrée.

Les rappels sont des sous-programmes superviseur sans argument terminés
par RTS. Ils conservent SR=$2700 et la pile équilibrée, sans appel GEMDOS.
D0–D7 et A0–A6 peuvent servir de temporaires dans les rappels. Au retour
de NgSortiePAL, D2–D7 et A2–A6 ont retrouvé leurs valeurs d'entrée.
Prévoir les 46 octets empilés par NgEntreePAL et jusqu'à 8 octets
d'adresses de retour pour ces appels imbriqués, en plus de la pile des
pilotes, des interruptions et de l'appelant. Aucun emboîtement de sessions.

### Vérification

`make test-restore` relève les vecteurs, les couleurs, la configuration
vidéo, les masques et commandes MFP et les directions des ports YM sur
ST et STE. [La liste indépendante](../tests/restore.s) exclut les compteurs
libres et les lectures ACIA. [Le comparateur](../tests/restore.rb) masque
les bits non significatifs et vérifie une corruption simulée du vecteur
VBL et du bit faible rouge STE. Le test modifie aussi les trois registres
de défilement STE juste avant restitution. Des routines témoins vérifient
les rappels, sans piloter le Blitter ou le DMA. Le test compare également la zone centrale du bureau après les trois
sorties couleur. Les tests de la visionneuse et du diagnostic de manette contrôlent séparément le retour visuel au bureau.

## NG_BLITTER

Activer NG_SYSTEME, NG_PAL, NG_RESTORE et NG_BLITTER avant `neost.i`.
NG_TRACES est inclus automatiquement. Ajouter en BSS paire, en plus de
l'état système et des extensions, un bloc résident pour la session PAL.

```asm
EtatBlitter ds.b NG_BLITTER_BYTES
```

`NgEntreePAL` interroge [Blitmode](https://freemint.github.io/tos.hyp/en/xbios_special.html)
avec −1 avant la préparation, à partir de TOS 1.02. Le mot
`NgBlitterStatus` conserve le résultat (bit 1 présent, bit 0 activé,
−1 si non interrogé). Seule la valeur 3 autorise le contrôle du matériel.
Si le Blitter est libre, le pilote sauvegarde les quinze mots de $8A20 à
$8A3C, arme lui-même le rappel et marque l'octet `NgBlitterReady` à $FF.
Conserver ce rappel et l'accès exclusif au Blitter jusqu'à NgSortiePAL.
La sortie attend la fin de la copie avant de rendre les registres, même
lors d'un abandon. Le réglage GEM reste inchangé.

Après l'entrée, écrire dans l'octet `NgBlitterMode` pour choisir le chemin.
0 utilise le 68000, 1 sélectionne automatiquement le Blitter pour une
seule colonne d'un groupe sur au moins 64 lignes, 2 le demande pour toute
liste non vide, y compris la saturation. Le 68000 prend le relais pour
tout autre mode ou matériel indisponible. Le mot `NgBlitterLast` donne
le nombre de lancements matériels du dernier appel, zéro en logiciel.

```asm
    ; A0 page hors affichage, A1 fond stable, A2 liste de cette page
    bsr NgBlitBegin
    ; Enregistrer les nouvelles traces, préparer la pose avec NgPose
    bsr NgBlitWait
    ; Dessiner sur la page, puis autoriser l'échange à la VBL
```

Les deux images distinctes restent en RAM ST, paires, 32 000 octets
chacune. Utiliser uniquement des listes valides de NgTrace. NgBlitBegin
sérialise les lancements et les rectangles en
[mode partagé](https://www.atari-wiki.com/index.php?title=The_Atari_ST%28E%29_BLiTTER_in_brief_by_The_Paranoid_of_Paradox_2012).
La liste vidée est immédiatement réutilisable. Le dernier rectangle peut
encore être en cours. Attendre avec NgBlitWait avant de modifier le fond,
de lire, écrire ou afficher la page, ou de libérer les tampons.
`NgBlitTraces` enchaîne les deux appels pour une restauration synchrone.

Les deux entrées de copie préservent A0–A2, A6 et D5–D7. Elles modifient
D0–D4, A3–A5 et CCR. NgBlitWait ne modifie que CCR. Prévoir jusqu'à
28 octets de pile pour la copie synchrone, appel compris (saturation
logicielle), en plus des interruptions. La détection utilise la pile
système XBIOS. La sortie ajoute une adresse de retour de quatre octets
dans le rappel. Aucun tampon temporaire. Voir les [mesures](TRACES.md).

## NG_DMA

Sélectionner NG_SYSTEME, NG_PAL, NG_RESTORE et NG_DMA avant `neost.i`.
Ajouter `EtatDma ds.b NG_DMA_BYTES` en BSS paire pour toute la session PAL.
Le [pilote mono](../asm/ste/dma.i) prend dix octets. Sur un PRG minimal
qui entre et sort du mode PAL, sélectionner le pilote fait passer la BSS
de 82 à 92 octets et le fichier de 548 à 900 octets (491 à 814 après
RaidPack). Aucun tampon audio supplémentaire pour la lecture directe.

NgEntreePAL réserve le périphérique sur STE si la lecture est arrêtée.
Il sauvegarde contrôle, début, fin et mode et arme NgRestoreDma.
L'octet NgDmaReady vaut $FF en cas de succès, zéro sur ST ou si le DMA
est occupé. Garder l'accès exclusif au pilote pendant cette session.
NgSortiePAL arrête la lecture et rétablit les registres sauvegardés.
Le pilote ne modifie ni le mélangeur Microwire ni les registres YM.

```asm
    lea Son,a0
    move.l #FinSon-Son,d0
    bsr NgDmaPlay
    tst.l d0
    bmi Erreur
    beq EffetYm
```

A0 pointe sur le début pair d'un NGP1 résident en RAM ST accessible au
DMA, D0.L donne la taille exacte incluant l'en-tête. Le dernier octet
doit avoir une adresse de fin exclusive inférieure à $400000.
L'appelant garantit que la plage est allouée. D0.L renvoie 1 après
lancement, 0 si le matériel est indisponible et −1 en cas de rejet.
Une entrée invalide préserve le son en cours. Un nouveau lancement valide
remplace immédiatement le son précédent. Conserver les données jusqu'à
la fin de lecture, au remplacement ou à `NgDmaStop`. Ce dernier est
sans effet sur un pilote indisponible. Sérialiser ces appels en superviseur.
NgDmaPlay modifie D0–D3, A1 et CCR, utilise huit octets de pile appels
compris. NgDmaStop modifie CCR et utilise quatre octets. L'appelant
déclenche lui-même le repli NG_YMFX comme dans [le test](../tests/dma.s).

### NGP1

| Décalage | Taille | Donnée |
| ---: | ---: | --- |
| 0 | 4 | Signature ASCII NGP1 |
| 4 | 1 | Format 1, PCM signé 8 bits mono |
| 5 | 1 | Indice de fréquence de 0 à 3 |
| 6 | 2 | Fréquence nominale 6 258, 12 517, 25 033 ou 50 066 Hz |
| 8 | 4 | Longueur paire en octets, de 2 à 524 288, silence de fin compris |
| 12 | variable | Échantillons de −128 à 127 |

Les entiers NGP1 sont en grand-boutiste. Les fréquences suivent le
[mode audio du STE](https://alive.atari.org/alive6/ste4.php).
NGTool accepte les WAV RIFF PCM mono et stéréo, 8 bits non signés ou
16 bits signés. Il moyenne les canaux, interpole linéairement, arrondit
la durée au nombre supérieur d'échantillons et ajoute si nécessaire un
octet nul. Pour une forte réduction de fréquence, filtrer la source au
préalable. La conversion ne comporte pas de filtre anti-repliement.

`make test-dma` vérifie le convertisseur, le modèle d'avance sur l'hôte
et le lecteur sur ST et STE émulés. Il compare le journal YM6, mesure
la fréquence du signal dans le WAV à 48 kHz et vérifie le silence après
arrêt et sortie. Le mixeur optionnel est testé séparément dans la même cible.

## NG_DMA_MIX

Activer NG_DMA_MIX en plus de [NG_DMA](#ng_dma). Réserver en RAM ST
paire `EtatMix ds.b NG_MIX_BYTES`. Les 1 056 octets comprennent 32 octets
d'état et un tampon circulaire de 1 024 octets. Les deux NGP1 restent
résidents, en dehors de ce tampon. Le [mixeur](../asm/ste/mix.i) vise
le PAL à 50 Hz et le mono à 6 258 Hz. Le lecteur direct conserve les
quatre fréquences. Sur le même PRG minimal que NG_DMA, la BSS passe de
92 à 1 148 octets, le fichier de 900 à 1 444 octets et sa compression
RaidPack de 814 à 1 276 octets.

```asm
    lea SonA,a0
    move.l #FinA-SonA,d0
    lea SonB,a2
    move.l #FinB-SonB,d4
    bsr NgMixStart
    tst.l d0
    bmi Erreur
    beq EffetYm
    move.l Vbl,Derniere
    ; À chaque pas de la boucle principale, après la VBL
PasAudio
    move.l Vbl,d0
    move.l d0,d1
    sub.l Derniere,d0
    move.l d1,Derniere
    bsr NgMixUpdate
    tst.l d0
    bmi Rupture
```

Le gestionnaire VBL incrémente le long Vbl. L'appelant réserve le long
Derniere. Sérialiser les appels au pilote en superviseur, hors interruption.
NgMixStart vérifie les deux sources avant de remplacer le son. Il renvoie
1 après amorçage de 378 octets, 0 si le DMA est indisponible ou −1 en cas
de rejet. NgMixUpdate reçoit le nombre réel de VBL écoulées depuis le
lancement ou l'appel précédent. Il renvoie le nombre d'octets produits,
zéro sans travail ou −1 après arrêt sur rupture. Les deux routines
peuvent modifier D0–D7, A0–A2 et CCR. Prévoir dix octets de pile,
appel compris, hors interruptions.

La sortie vaut la somme signée des deux échantillons divisée par deux
avec arrondi vers le bas. Une voix terminée contribue zéro. Le gain de
l'autre voix reste constant. Continuer les mises à jour pour produire le
silence après la fin des deux voix. NgDmaStop, une lecture directe valide
et NgSortiePAL désactivent le mixeur. Arrêter avant de libérer les sources.

Le pilote lit deux fois les octets médian et bas du curseur jusqu'à
concordance. La différence modulo 1 024 suffit pour retrouver les octets
lus entre deux appels rapprochés. Les longs NgMixRead et NgMixWrite
comptent les octets consommés et produits modulo 2³². Le remplissage vise
378 octets d'avance, avec un maximum de 252 par appel. NgMixMinimum
mémorise la plus petite avance avant production. NgMixLate compte les appels
espacés de plusieurs VBL. Une avance épuisée ou plus de trois VBL sans
mise à jour incrémentent NgMixUnderruns et arrêtent le DMA au prochain
appel. Ces trois compteurs sont des mots remis à zéro ou réinitialisés au
lancement. Le pilote ne peut empêcher une relecture si le programme cesse
complètement de l'appeler.

### Mesures du mixeur

`make test-mix` compare chaque octet produit à une référence Ruby et
contrôle les gardes. La voix longue dure 3 072 octets. La courte change
de canal dans le deuxième essai. La trame 6 saute la production DMA
pendant que la musique YM continue. Le graphique `out/dma-mix.svg`
affiche les deux positions modulo 1 024 après chaque mise à jour.

| Voix courte | Cycles moyens par mise à jour | Maximum | Avance minimale |
| ---: | ---: | ---: | ---: |
| 1 022 octets | 5 091,2 | 11 024 | 128 octets |
| 1 024 octets | 5 085,3 | 10 796 | 128 octets |
| 1 026 octets | 5 093,4 | 11 112 | 128 octets |

Sur STE émulé à 1 Mio, les 117 mises à jour incluent le relevé des
compteurs, hors comparaison des octets et amorçage. Le maximum représente
6,9 % d'une trame PAL. À 6 258 octets par seconde, la marge minimale
équivaut à environ 20 ms. Aucune rupture pendant les trois lectures.
Une pause volontaire de quatre trames après chaque essai vérifie l'alarme
et l'arrêt. Le WAV confirme le passage de deux voix à une, puis au silence.
Le journal YM6 contrôle les 40 trames de chaque essai. Sur ST le test
vérifie l'indisponibilité, et `make test-dma` exerce le repli YM.
Les mesures physiques, la stéréo et le remplacement des voix restent à faire.
