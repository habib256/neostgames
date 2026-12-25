# Contrats du 68000

Les tampons et les écrans sont fournis par le programme. Aligner les mots et les longs sur des adresses paires.

- **Depart** appelle Demarre en superviseur puis termine le programme via GEMDOS. Définir `EtatSysteme ds.b NG_SYSTEM_BYTES` sur une adresse paire. Appeler SauveSysteme avant toute modification des vecteurs, puis RendSysteme en sortie. Sauvegarder séparément les registres supplémentaires utilisés par le programme.
- **Silhouette** reçoit en a0 le début de la ligne écran, en a1 les seize variantes par défaut, en d0.w l'abscisse modulo 512, en d1.w la largeur en groupes de seize avec débordement et en d2.w la hauteur positive. Limiter les sprites à la fenêtre de découpe prévue, par défaut de −112 à 319. Le programme contrôle la hauteur et le bas d'écran. Prévoir dix octets par groupe et par ligne par phase, masque de transparence puis quatre plans. Registres de travail d0 à d5, d7, a0 et a1.
- **NgCopie160** utilise quatre MOVEM de dix registres par ligne. Adresses source et destination en a1 et a0, supplément de pas source signé en a6.w, nombre de lignes moins un en d7.w. Zones distinctes. Aucun tampon. Registres détruits en tête du module.
- **DecompacteSur** reçoit a0 et d0.l pour la source et sa longueur, a1 et a4 pour la destination et sa fin exclusive. d0.l vaut zéro en cas de succès et −1 en cas d'erreur. Le contenu partiel doit alors être abandonné. La variante Decompacte est réservée aux flux internes validés à la construction. Le compresseur hôte vérifie systématiquement le retour aux octets originaux.
- **NgPackMove** dans [pack_move.i](../asm/common/pack_move.i) déplace un flux interne vers le haut, par la fin. A0 et A1 pointent sur les fins exclusives paires de la source et de la destination, avec A1 ≥ A0. La macro prend la taille paire en octets, bourrage compris. A0 et A1 reviennent aux débuts des deux zones. D0–D1 et CCR sont détruits. Les deux zones peuvent se recouvrir. Calculer la réserve de dépliage avec [RaidPack.in_place_bytes](PREDICTION.md#raidpack-optimal).
- **Décompactage dense**. Le [chargeur TOS](../tools/pack.s) est le seul appelant du [décodeur](../asm/common/dense.i). En mode utilisateur, a0 pointe sur le premier mot du flux, a1 sur la destination et a6 sur la base de TEXT. Le décodeur conserve a6 et emploie d0 à d7 et a0 à a5. La pile TOS doit rester disponible. Les tranches contiennent au plus 16 384 octets dépliés. Le dictionnaire est constitué des octets déjà produits, sur 64 Kio au maximum. Une tranche brute peut alimenter les références suivantes.
- **Mémoire du chargeur dense**. TEXT + DATA et la BSS doivent avoir des tailles paires. Le programme conserve sa réservation TOS initiale. En haut de la BSS se trouvent 1 024 octets de marge et 5 408 octets de travail, répartis en deux tables de 4 096 et 1 024 octets et 288 longueurs. Le [compacteur](../tools/pack.rb) refuse le programme si, après l'image et ses relogements, il reste au plus `5408 + 16384 + 4096 + 2 × floor(taille / 16384)` octets. La taille désigne le fichier sans l'en-tête TOS. Après relogement le chargeur efface toute la BSS. Pour une banque externe, choisir DecompacteSur pour RaidPack ou [NgDenseSafe](#ng_dense_safe) pour Dense.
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
   Appeler la macro avec SR=$2700. Elle appelle VideAcia, qui vide les ACIA clavier et MIDI une fois le canal autorisé : une touche frappée pendant la préparation est perdue, mais elle ne bloque plus les entrées. D0 et CCR sont détruits.
3. Placer `NgReceptionIkbd Touches,Paquet,Manche,Front` au label Reception. Le gestionnaire conserve D0 et A0 et se termine par RTE. Il poursuit les paquets incomplets à l’interruption suivante. Une touche maintenue vaut $FF. NG_IKBD_COMPACT sélectionne le décodage compact des transitions clavier.
   Le MIDI partage la ligne d’interruption du clavier. Le gestionnaire lit et jette les octets MIDI reçus, sinon la ligne resterait basse et les entrées s’arrêteraient. Un programme qui veut recevoir du MIDI doit fournir son propre gestionnaire. Le contrôle ajoute 16 octets de code et 26 cycles par interruption sans MIDI, calculés d’après les tables du 68000, hors attentes de l’ACIA. La purge à l’installation appelle VideAcia.
   Un cinquième paramètre facultatif donne le label d’un décodeur clavier qui remplace le décodage standard ou compact. Il reçoit le code brut dans D0.W (bit 7 au relâchement) et le tableau Touches dans A0. Il s’exécute en interruption uniquement pour les événements clavier, met à jour le tableau, préserve tous les registres sauf D0 et revient par RTS.
   Un sixième paramètre facultatif désigne un octet qui reçoit le port 0 (paquets $FE et réponse $FD). Le bit 7 correspond au feu de ce port, partagé avec le bouton gauche de la souris.
   Le septième paramètre facultatif désigne le décodeur du port 1, appelé pour un paquet $FF ou le dernier octet de la réponse $FD. Il reçoit Touches en A0 et le nouvel état dans D0.W (0 à 255). Il remplace l'écriture de Manche et doit donc la réaliser lui-même, après le calcul éventuel de Front. Comme le décodeur clavier, il préserve A0, D1–D7 et A1–A6 et revient par RTS.
4. `NgLisManche Manche,Front` donne en D6.B les directions du port 1 (bits 0 à 3 pour haut, bas, gauche, droite) et le feu (bit 7). Le paramètre Front est facultatif dans les deux macros. Si présent, la lecture consomme sous masque d’interruptions le dernier front montant mémorisé avec ses directions. Plusieurs fronts avant une lecture ne forment pas une file. La lecture sans Front renvoie l’état instantané.
5. Avec SR=$2700, appeler `NgDebrancheIkbd Vecteur,Masque` avant `NgSortiePAL`. Les autres registres MFP sont restaurés par RendSysteme.

`make test-inputs` simule une touche frappée pendant la préparation et un flux MIDI continu sur ST et STE émulés, avec les deux décodages. Le [test IKBD](../tests/ikbd.rb) suit la couleur de la bordure pour dater le retour au bureau après Échap, indépendamment du dessin des fenêtres du TOS. La suite contrôle aussi NgLitTouche et la reprise du clavier par le TOS après la sortie.

### NG_INPUT

Activer NG_INPUT avec NG_IKBD pour regrouper clavier et port 1 sur huit
actions. Cette extension facultative reste en évaluation. L'installation
du vecteur et la sortie suivent les mêmes règles que ci-dessus. Voir
[PAD](../examples/entrees/pad.s) pour l'emploi avec NG_RESTORE.

1. Réserver un bloc pair de NG_INPUT_BYTES (270 octets) pour Touches.
   Il inclut les 128 octets du clavier brut, la réception du paquet et
   l'index des touches. Les raccourcis peuvent toujours lire
   `Touches+scancode` (0 ou $FF). Laisser l'IRQ seule écrire le bloc.
2. Avant de brancher l'IRQ, appeler `NgInputInit` avec A0 = Touches,
   A1 = table distincte de couples d'octets (scancode, numéro de bit),
   D0.W = nombre de couples, de 0 à 124. Une table vide suffit pour
   le joystick seul. Un code de $01 à $7C ne peut apparaître qu'une
   fois. Plusieurs codes peuvent partager un bit de 0 à 7. Le port 1
   utilise les bits 0 à 3 pour haut, bas, gauche et droite, le bit 7
   pour le feu. Exemple de validation par Espace, Entrée ou Feu avec
   `dc.b $39,7,$1c,7`. La routine efface le bloc, construit l'index et
   rend D0.L = 0 ou −1 pour une table invalide. Tester le résultat avant
   d'installer l'IRQ. En cas d'erreur, réinitialiser le bloc. La table
   peut ensuite être réutilisée. D1, D2, A1, A2 et CCR sont temporaires.
3. Placer `NgInputReceive Touches` au label de réception. La macro se
   termine par RTE. Les deux rappels `NgInputKey` et `NgInputStick`
   prennent A0 = bloc et D0.W = octet brut de 0 à 255. Chacun détruit
   D0 et CCR et utilise 8 octets de pile en plus de l'adresse de retour.
   Les appels doivent rester sérialisés. La fusion conserve les deux
   sens en cas de directions opposées. Le jeu décide de leur priorité.
4. Appeler `NgInputRead` **une fois par pas logique**, en superviseur,
   avec A0 = Touches. D1.W rend le maintien actuel et D2.W les appuis
   depuis la lecture précédente (0 à 255 chacun). La routine masque les
   IRQ le temps de copier le mot et d'effacer les seuls appuis. Elle
   rétablit le masque initial. Prévoir 2 octets de pile en plus du retour.
   Seuls D1.W, D2.W et CCR changent.

Tant qu'une source garde un bit actif, les autres ne le déclenchent
plus. Une répétition de la même touche reste sans effet. Un relâchement
de toutes les sources suivi d'un nouvel appui redéclenche le bit, même
dans le même pas. Plusieurs appuis sur le même bit avant la lecture
donnent une seule impulsion. L'ordre des événements n'est pas conservé.

Pour le [rejeu](#ng_replay), transmettre D1.B et D2.B tels quels à
NgReplayNote. Puis fournir le maintien précédent dans D3.B à NgActions.
Un appui déjà terminé produit un appui et un relâchement au même pas.
Si le bit est encore actif en fin de pas, seul l'appui est signalé.
La [visionneuse](../examples/preview/preview.s) utilise D1 pour le
déplacement et D2 pour la pause ou le changement de pose. Pendant une
relecture, elle continue de vider les événements physiques.

### Lecture sans interruption

`NgLitTouche Vide`, fournie par systeme.i, lit l’ACIA clavier quand l’IRQ n’est pas branchée. D0.W reçoit le plus ancien code brut, avec le bit 7 au relâchement. Sans octet reçu, la macro saute à Vide et laisse D0 intact. Seuls D0 et CCR changent. Ne pas l’employer avec NgBrancheIkbd, qui consomme déjà les octets. L’ACIA ne garde qu’un octet : lire au moins une fois par trame. Une rafale plus rapide perd des codes, préférer alors l’IRQ. La macro prend 14 octets.

### Vidage des ACIA

`VideAcia` lit et jette les octets clavier et MIDI en attente. L’appeler avec SR=$2700, après avoir autorisé le canal 6 du MFP. Elle ne modifie que CCR et prend 26 octets. RendSysteme s’y termine, donc NgSortiePAL aussi : une touche frappée dans un programme qui ne lit pas le clavier ne rend plus le bureau sourd. La touche encore en attente à la sortie est perdue.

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

L'option `ngtool anim --trim` recadre ensemble les poses transformées
et leur pivot. La largeur reste multiple de 16. À huit décalages le bord
gauche retiré est pair. Une banque entièrement transparente tient dans
des cellules de 16 × 1. Pour connaître le déplacement de l'origine,
soustraire le nouveau pivot de celui obtenu sans recadrage avec les mêmes
options. Soustraire ce déplacement aux points d'ancrage et boîtes exprimés
dans la cellule. Régénérer les données NGD1 à partir de la nouvelle NGA1.

## NG_COLUMNS

Ce format interne expérimental remplace la banque masquée au montage.
Produire le binaire avec [columns.rb](../tools/columns.rb) et l'intégrer
par `incbin` sur une adresse paire. Conserver la NGA1 sur l'hôte pour
les bornes et la génération. `--asm Nom` écrit sur la sortie standard les
constantes NomWidth, NomHeight, NomPivotX, NomPivotY, NomShifts, NomFrames
et NomDictionaryBytes. La banque cible ne contient ni pivot ni hauteur.

- Définir NG_COLUMNS et, pour huit variantes, NG_SPRITE_PAIRS. La forme
  directe est prête à dessiner et peut être en lecture seule.
- Pour `--packed`, ajouter NG_COLUMNS_PACKED. Au chargement, appeler
  **NgColumnsInit** avec A1 sur la banque en RAM modifiable et A0 sur une
  zone paire distincte de NomDictionaryBytes octets. L'appel écrit le
  déplacement du dictionnaire à l'offset 4, conserve A1 et avance A0
  juste après le dictionnaire. D0–D3, A2–A3 et CCR sont libres. Conserver
  les deux zones en place jusqu'au dernier dessin. Réinitialiser après
  un rechargement ou un déplacement relatif. Aucun travail par trame.
- **NgColumns** reçoit A0 au début de la première ligne de destination
  (adresse paire, pas de 160 octets), A1 sur la banque prête, D0.W pour
  X signé du coin gauche et D1.W pour le numéro de pose non signé à partir
  de zéro. Un index hors limites ne dessine rien. X est arrondi au pair
  inférieur à huit phases. Le cadrage horizontal couvre 320 pixels sans
  bouclage. L'appelant garantit que toutes les lignes tiennent dans la
  page et restaure le fond. A0 est préservé. D0–D4, A1–A4 et CCR sont
  libres. Les deux routines ne demandent que les quatre octets de retour.

La table associe à chaque pose et décalage une suite de colonnes de
seize pixels. Les groupes entre la première et la dernière ligne visible
de chaque colonne utilisent des indices signés en octets. Le dictionnaire
commun contient au plus 5 461 entrées de douze octets, masque dupliqué et
quatre plans. Au-delà, scinder la banque. Le lecteur suppose le format
et le nombre de décalages corrects. Réserver ces entrées aux données
produites avec le programme. Aucun contrôle de fichier externe sur cible.

## NG_STRIPS

Utiliser une banque interne produite par [strips.rb](../tools/strips.rb).
Elle contient la phase zéro et les limites verticales de chaque colonne
de seize pixels. Largeur multiple de 16 de 16 à 320, hauteur de 1 à 200,
1 à 65 535 poses. Le générateur vérifie les autres phases et mutualise les
poses identiques. Pour huit décalages, définir NG_SPRITE_PAIRS et accepter
un X arrondi au pair inférieur. Sinon utiliser seize décalages.

- **NgStripsInit** prend A1 sur la banque paire modifiable et A0 sur une
  zone paire distincte de `StripBytes` octets. Inscrit la base en 4(A1).
  Conserve A1, avance A0 après la zone et détruit D0–D7, A2–A6 et CCR.
  Garder les deux zones en place. Une colonne vide occupe deux octets
  dans la réserve. Une colonne de N lignes occupe 4 + 12 × N octets.
- **NgStrips** prend A0 au début de la ligne écran, A1 sur la banque
  initialisée, D0.W = X signé et D1.W = indice de pose depuis zéro.
  Pas de 160 octets. Le jeu garantit que toutes les lignes tiennent dans
  la page. La routine découpe en X et ignore les poses hors banque.
  Conserve A0 et A1, détruit D0–D4, A2–A3 et CCR. NG_STRIPS_UNROLL de 1
  à 32 déroule dessin et restauration jusqu'à cette hauteur. Les colonnes
  plus hautes empruntent la boucle ordinaire.
- **NG_STRIPS_FULL** de 1 à 32 remplace NG_STRIPS_UNROLL lorsque la hauteur
  maximale des banques est connue. L'initialisation prépare les indices
  d'entrée du dessin et de la restauration. Si une banque est trop haute,
  elle est désactivée en mettant son compte de poses à zéro, A0 inchangé.
- **NG_STRIPS_COMPACT** exige le format `--compact`, incompatible avec le
  cache. Chaque pose contient un mot de renvoi arrière en nombre de poses,
  nul pour une nouvelle pose. La réserve `StripBytes` inclut les adresses
  des décalages, soit 4 × poses × phases octets. L'initialisation utilise
  quatre octets de pile en plus de l'adresse de retour. Après celle-ci,
  le dessin ne lit plus que les huit premiers octets (`NG_STRIPS_HEADER`)
  de la source et la réserve entière. On peut déplacer cet en-tête à une
  adresse paire et réutiliser les anciens octets source. Ne pas déplacer
  la réserve et conserver une source intacte si une seconde initialisation
  est nécessaire.
- **NG_STRIPS_SAVE** ajoute la sauvegarde des pixels sous chaque colonne.
  A4 avance, D5 est détruit. Réserver **par page et par couche** deux
  octets puis la somme des `SaveBytes` de tous les appels possibles
  (6 + 8 × N octets par colonne dessinée). Écrire `move.w #-1,(a4)+`
  avant la première pose. Aucun contrôle de capacité à l'exécution.
  Garder la valeur finale de A4 avec la page. Ne pas changer le fond
  sous les objets entre sauvegarde et restauration.
- **NgStripsRestore** repart de cette valeur de A4 et remonte les
  enregistrements jusqu'à la sentinelle, y compris en cas de superposition.
  A4 revient juste après elle. Détruit D0, A3, CCR et, si déroulé, D1.
  Restaurer la couche du dessus en premier. Les adresses mémorisées
  désignent la page physique, indépendamment de l'écran affiché.
- **NG_STRIPS_CACHE** exige une banque générée avec `--cache`. Le format
  diffère. L'initialisation réserve 16 octets et deux fois la plus grande
  phase, sans la calculer. **NgStripsPredict** prend A1 sur la banque,
  D0.W = X courant, D1.W = pose prévue et D2.W = déplacement horizontal
  signé. Détruit D0, D2–D4, A2–A3 et CCR. Un appel prépare une phase.
  Les deux derniers couples pose/décalage restent disponibles. En cas
  d'erreur de prédiction, NgStrips calcule la bonne phase immédiatement.
  Prévoir au plus 52 octets de pile pour le dessin, retour compris.
  Ne pas partager le cache entre une interruption et le dessin.

## NG_PAIRS et NG_RUNS

- **NgChecksum** dans [checksum.i](../asm/common/checksum.i) calcule
  une somme tournante à partir de zéro, avec une rotation de 32 bits
  d’un bit à gauche avant chaque addition d’octet non signé.
  A1 pointe sur le premier octet, même impair. D0.L contient la taille,
  de 0 à 524 287 octets. Retour en D1.L, A1 juste après les données.
  D0 et D2–D3 ainsi que CCR sont détruits. Aucun tampon. Le dernier
  groupe de moins de huit octets ne demande aucun bourrage.
- **NgPairsInit** construit dans A2 une table paire de NG_PAIRS_BYTES
  (1 024 octets ou 4 096 avec NG_PAIRS_WIDE). Préserve A2 et détruit
  D0–D3, A3 et CCR.
- **NgPairs** retrouve les quatre plans ST depuis deux indices par octet,
  poids fort à gauche, produits par `Prediction.pairs`. A0 pointe sur les
  octets, A1 sur la destination, A2 sur la table et D7.W contient le
  nombre de groupes de seize pixels moins un (1 à 65 536 groupes).
  Utiliser deux zones distinctes ou la même adresse. Les huit octets
  sont lus avant la première écriture. A0 et A1 avancent de huit octets
  par groupe. Détruit D0–D2, D7 et CCR. Table distincte des pixels.
  NG_PAIRS_WIDE sauvegarde A3–A5 sur 12 octets de pile en plus du retour.
  La réserve de NgDenseSafe peut servir à ces tables après décompression.
  Il faut les reconstruire après chaque réutilisation de la même zone.
  Sur les deux machines émulées, NgPairsInit passe de 72 744 à 19 188
  cycles avec une table de 1 Kio. Pour 64 groupes, la conversion prend
  32 552 cycles. Avec les tables de 4 Kio, compter 59 136 cycles pour
  l'initialisation et 26 500 pour les 64 groupes. Le module occupe
  respectivement 172 et 212 octets de code.
- **NgRuns** lit en A0 les aplats et trames de `NgRuns.encode` et écrit
  en A1 les groupes planaires. Départ pair, zones disjointes, 1 à 65 535
  groupes de huit octets. Les deux pointeurs avancent à la fin utile,
  éventuellement impaire pour A0. Détruit D0–D7, A2–A5 et CCR.
  Réserver la taille d'origine. Employer uniquement des flux internes
  produits par l'outil. Le décodeur ne contrôle pas les entrées externes.

## NG_INTERLEAVE

Pour annuler `Prediction.split_words`, appeler **NgInterleave** avec A0
sur le premier bloc pair et A1 sur une réserve paire distincte d'un
demi-bloc. D6.W vaut la taille du bloc divisée par 32 moins un, D7.W le
nombre de blocs complets moins un. Dimensions de 1 à 65 536 unités.
Ne pas appeler la routine sans bloc entier. Les derniers octets restent
en place. A0 avance après les blocs, A1 et D6 sont préservés. Détruit
D0–D1, D5, D7, A2–A3 et CCR. La première moitié est mise de côté pour
entrelacer les deux suites par MOVEP sans écraser un octet à lire.
Les huit MOVEP de chaque groupe de 32 octets utilisent des déplacements
fixes. La routine avance A2 une fois par groupe. Sur ST et STE émulés,
le [test](../tests/dense_safe.rb) de deux blocs de 2 048 octets passe de
54 392 à 51 320 cycles. Le code passe de 88 à 84 octets, sans réserve
supplémentaire.

## NG_CLIP

Activer NG_CLIP avec NG_SPRITE pour **NgSpriteClip**, avec NG_SPARSE
pour **NgSparseClip**, ou avec les deux. En inclusion directe, placer
`asm/common/clip.i` une seule fois avant les moteurs choisis. Les entrées
Silhouette et NgSparse conservent leurs conventions.

| Entrée | Valeur |
| --- | --- |
| A0 | Base paire de la page entière de 32 000 octets, quatre plans, 160 octets par ligne |
| A1 | Adresse paire de la pose validée, au format du moteur choisi |
| D0.W, D3.W | X et Y signés du coin supérieur gauche, de −32 768 à 32 767 |
| D1.W | Largeur en groupes de 16, débordement inclus, soit L/16 + 1 de 2 à 21 |
| D2.W | Hauteur **complète** de la pose, de 1 à 200 |

Conserver A1, D1 et D2 fournis par NgPose. Soustraire le pivot si besoin
avant de réutiliser D3 pour Y. Pour huit décalages, définir NG_SPRITE_PAIRS,
qui arrondit X au pixel pair inférieur. Les deux entrées utilisent X sans
modulo ni limite NG_SPRITE_GAUCHE. Une pose entièrement hors de la page ou
des dimensions hors des intervalles indiqués ne déclenchent aucune écriture
vidéo. Les routines supposent la banque conforme aux dimensions et au nombre
de décalages. Elles ne renvoient aucun statut.

NgSpriteClip détruit D0–D5, D7, A0–A1 et CCR. NgSparseClip détruit D0–D7,
A0–A3 et CCR. Les deux appellent NgClipRows en interne. Compter 8 octets
de pile avec les deux adresses de retour, sans allocation ni tampon.
Pour restaurer le fond, transmettre la même origine à NgTracePose ou
l'origine arrondie et les dimensions en pixels à NgTrace.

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
et utilise au plus 28 octets de pile hors adresse de retour. Aucun appel
concurrent depuis une interruption.

Dans le banc test-traces sur NeoST 1 Mio, la restauration de cinq groupes
sur deux rectangles coûte 664 cycles, la copie de secours de la page entière
150 228 cycles. Ce dernier cas laisse peu de temps pour la logique de jeu.

Définir NG_TRACE_UNROLL avant l'inclusion pour dérouler la copie
partielle. Même interface et mêmes tampons. Le 68000 vérifie la largeur
de 1 à 20 groupes avant le saut dans la ligne déroulée. Réserver la liste
à NgTrace, qui garantit aussi les décalages et hauteurs. Voir les
[mesures selon la largeur](TRACES.md#copie-déroulée).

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

## NG_DENSE_SAFE

Pour les flux de [dense.rb](../tools/dense.rb) lus sur disque. Un flux
par ressource indépendante. Une tranche dépliée tient dans 16 Kio.
La distance maximale est 65 535 octets. L'historique traverse les
tranches du même flux et recommence à chaque appel.

| Entrée | NgDenseSafe | NgDenseResource (avec NG_BANK) |
|---|---|---|
| A0 | Flux Dense pair | Banque NGB1 paire |
| D0.L | Octets du flux, terminaison comprise | Octets de la banque complète |
| D1.L | Libre | Indice de ressource depuis zéro |
| A1 | Début de la sortie | Libre |
| A3 | Libre | Début de la sortie |
| A4 | Fin exclusive exacte attendue | Idem |
| A6 | Zone paire de NG_DENSE_BYTES (5 408 octets) | Idem |

Fournir trois zones valides et disjointes en mémoire adressable par le
68000. Garder la réserve séparée de la pile. Calculer A4 avec une taille
connue du programme, dans les limites du tampon. Pour NGB1, garder la
banque entière séparée des deux autres zones. NgRessource contrôle son
répertoire avant de transmettre le bloc. La réserve est réutilisable dès
le retour. Coût maximal de pile de 28 octets, retour compris.

**D0.L = 0** indique une sortie complète. Sur −1, jeter la sortie,
même partiellement écrite. A6 est préservé. Tous les autres registres
de travail et CCR sont libres. Les contrôles portent sur les longueurs
et limites des tranches, les arbres canoniques complets, chaque recharge
de mots, l'historique, le bourrage et les deux fins exactes. Conserver
le contrôle d'intégrité et de version du jeu. Un flux modifié peut rester
structurellement valide. Valider aussi le format de la ressource dépliée
avant de suivre des pointeurs ou des dimensions issus du disque.

## Blocs sélectionnés à la construction

Le [sélecteur](../tools/select.rb) fournit deux fichiers indissociables.
Garder le chargeur dans le TEXT du programme. Avec `--name Scene`,
voici un appel après lecture du fichier externe dans une zone libre.

```asm
    ; D0.L contient le nombre exact d'octets lus, bourrage compris.
    lea Flux,a0
    lea Image,a1
    lea Image+SceneBytes,a4
    lea Travail,a6
    bsr SceneLoad
    tst.l d0
    bne Erreur
    ; Image est complète. Valider sa structure avant utilisation.
    rts
    include "out/SCENE.i"
    section bss
    even
Flux ds.b SceneStored
    even
Image ds.b SceneBytes
    even
Travail ds.b SceneWork
```

Le fichier assembleur contient du code 68000 indépendant de sa position,
émis en mots par le générateur. Chaque nom de chargement doit être unique.
Au-delà de la portée de BSR employer JSR. Pour plusieurs ressources dans
NGB1, choisir `--sector 1` et passer chaque entrée de NgRessource au lecteur
prévu pour son indice. La longueur utile du flux est `ScenePacked`.

Le programme fournit des zones paires, valides et disjointes. Le chargeur
compare D0.L à SceneStored et la capacité exacte A4 − A1 à SceneBytes
avant tout décodage. Il ne présente au décodeur borné que les octets
utiles. Seuls les paramètres de l'include pilotent la conversion.
Sur succès, D0.L vaut zéro. Sur −1, abandonner la sortie partielle.
Tous les registres de travail et CCR sont libres. SceneStack comprend
le retour, hors interruptions. La réserve peut être partagée entre blocs
traités successivement. Prévoir le maximum demandé et ne pas la partager
entre deux chargements simultanés.

Pour un lecteur RaidPack fixé à la construction, le filtre ne commence
qu'après consommation complète du flux. Si SceneWork ≤ SceneStored, A6
peut donc pointer sur une copie paire et modifiable du fichier en A0.
Après succès, cette copie est à jeter. Réserver une zone séparée pour
Dense, pour toute banque à conserver ou si le choix du lecteur peut varier.

Le bilan considère un bloc autonome avec son lecteur et le tampon d'entrée
complet. Si toute la banque reste en mémoire, remplacer le coût d'entrée
par celui de la banque complète et ajouter les autres ressources résidentes.
Les alignements de l'exécutable final, les relogements de l'appelant, les
contrôles d'intégrité et les entrées/sorties du jeu restent à mesurer.
Le sélecteur conserve le lecteur hors du PAK. Une version ou une somme
de contrôle du jeu reste nécessaire pour repérer les échanges de fichiers.

### Banques NGB1 à lecteurs partagés

Avec `--bank --name Map EAST=east.bin WEST=west.bin out/MAP`, garder
MAP.PAK entier en RAM et assembler MAP.i dans le TEXT. Définir NG_BANK
avant neost.i. Vérifier la longueur effective de lecture et les sommes de
contrôle du jeu. Demander l'entrée par son indice connu à la construction.

```asm
    ; D0.L est le nombre réel d'octets lus dans Banque.
    cmp.l #MapStored,d0
    bne Erreur
    lea Banque,a0
    move.l #Map_EAST_Index,d1
    bsr NgRessource
    tst.l d0
    bne Erreur
    movea.l a1,a0
    move.l d1,d0
    lea Image,a1
    lea Image+Map_EAST_Bytes,a4
    lea Travail,a6
    jsr Map_EAST_Load
    tst.l d0
    bne Erreur
    rts
    include "out/MAP.i"
    section bss
    even
Banque ds.b MapStored
Image ds.b MapBytes
Travail ds.b MapWork
```

MapBytes est la capacité paire nécessaire au plus grand bloc. Passer
la longueur exacte propre à chaque entrée, même impaire. MapStack
couvre le plus grand besoin des lecteurs appelés séparément. La banque,
l'image et la réserve sont disjointes. Aucun nom, indice ou octet du
disque ne fournit d'adresse de code. Les contrôles de version restent
à la charge du jeu. Après une première validation, NgRessourceRapide
convient tant que la banque reste inchangée.
NgChargeBanque interprète toute entrée commençant par NGA1 comme une
animation brute. Le sélecteur exclut donc les flux comprimés dont les
quatre premiers octets coïncident avec cette signature.

La recherche conserve, pour chaque ensemble de routines, les choix
qu'aucun autre ne bat simultanément en taille des flux, code, réserve
et temps si demandé. Elle aligne chaque entrée au mot et arrondit le
fichier complet au secteur dans le calcul du prix. Les entrées s'appellent
par branchement relatif aux routines partagées. Limites de ce générateur
de lecteurs, 128 entrées et 32 766 octets de code. Le format général
NGB1 accepte des banques plus grandes.

## NG_REPLAY

Un pas logique comporte huit actions binaires. Appeler NgActions après la
fusion clavier et joystick, par exemple avec [NgInputRead](#ng_input).
D1.B contient les actions maintenues, D2.B les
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

Sur la version du diagnostic PAD.PRG antérieure à NG_INPUT, assemblée avec VASM 1.9d sans optimisation,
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
de 82 à 92 octets et le fichier de 548 à 900 octets (491 à 815 après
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
paire `EtatMix ds.b NG_MIX_BYTES`. Par défaut, les 1 056 octets comprennent 32 octets
d'état et un tampon circulaire de 1 024 octets. Les deux NGP1 restent
résidents, en dehors de ce tampon. Le [mixeur](../asm/ste/mix.i) vise
le PAL à 50 Hz et le mono. Les deux sources doivent correspondre à
NG_MIX_MODE, choisi à l'assemblage (0 par défaut, voir le tableau
des fréquences plus bas). Sur le même PRG minimal que NG_DMA, la BSS passe de
92 à 1 148 octets, le fichier de 900 à 1 452 octets et sa compression
RaidPack de 815 à 1 278 octets.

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
1 après amorçage de trois blocs, 0 si le DMA est indisponible ou −1 en cas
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
concordance. La différence modulo NG_MIX_CAP suffit pour retrouver les octets
lus entre deux appels rapprochés. Les longs NgMixRead et NgMixWrite
comptent les octets consommés et produits modulo 2³². Le remplissage vise
trois blocs d'avance, avec un maximum de deux par appel. Un bloc
vaut NG_MIX_BLOCK octets, la fréquence divisée par 50 arrondie au
supérieur (126 à 6 258 Hz). NgMixMinimum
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
Les essais suivants étendent ce banc mono.

## NG_MIX_QUEUE

Activer NG_MIX_QUEUE avec NG_DMA_MIX et réserver en RAM paire
`EtatFile ds.b NG_MIX_QUEUE_BYTES` (32 octets). Sur le programme minimal
à 6 258 Hz, le PRG passe de 1 452 à 1 909 octets, de 1 278 à 1 617 après
RaidPack et la BSS de 1 148 à 1 180 octets. La [file](../asm/ste/mix_queue.i)
ne réserve aucun autre tampon. Conserver les NGP1 en RAM pendant la
session, y compris ceux qui attendent une voix.

```asm
    ; Après NgMixUpdate, ambiance de priorité 3 valable cinq VBL
    lea Ambiance,a0
    move.l #FinAmbiance-Ambiance,d0
    moveq #3,d4
    moveq #5,d5
    bsr NgMixRequest
```

D4.W et D5.W sont non signés. Les deux voix de départ ont priorité zéro.
D0.L renvoie −1 pour des données invalides ou une fréquence différente,
0 si la demande est refusée ou le mixeur inactif, 1 pour un remplacement
et 2 pour une mise en attente. L'appel modifie D0–D3, D6–D7, A0–A1 et
CCR. Prévoir huit octets de pile pour NgMixRequest et douze pour
NgMixUpdate avec la file, appels compris, hors interruptions.

- Avec D5.W nul, affecter une voix libre. Sinon choisir la moins prioritaire
  des voix actives, puis celle dont il reste le moins d'octets à mixer.
  À égalité complète, choisir A. Refuser toute priorité inférieure à celle
  de la voix retenue. Les octets déjà produits restent dans le tampon.
- Avec D5.W positif, attendre une voix libre. Deux places sont disponibles,
  priorité la plus élevée en tête et ordre d'arrivée à priorité égale.
  Une file pleine accepte une nouvelle demande seulement si elle dépasse
  la priorité de la dernière entrée. Celle-ci est alors évincée.
- NgMixUpdate décompte les VBL réellement écoulées et peut servir deux
  demandes avant le remplissage. À l'échéance, la demande a une dernière
  chance de démarrer. Une mise à jour plus tardive l'écarte même si une
  voix est désormais libre. Une voix qui finit pendant le remplissage
  redevient disponible pour la file à la mise à jour suivante.

NgMixExpired compte les expirations et NgMixDropped les évictions et
les refus de priorité ou de capacité. Ces mots repartent de zéro au
démarrage du mixeur. L'arrêt, la lecture directe et la sortie PAL
annulent les demandes en attente.

### Délai des impacts

`make test-impacts` rejoue une rafale à deux voix occupées, vérifie
l'ordre, l'expiration et la reprise, puis compare les déclenchements sous
une musique YM. Le [banc](../tests/impacts.rb) cale les cycles sur deux
impulsions YM du WAV à 48 kHz. Il repère le premier échantillon dont
l'amplitude absolue dépasse 2 000, au-dessus de la musique seule.
Ces délais relatifs au marqueur incluent la phase du signal. Ils ne
mesurent pas la latence des haut-parleurs.

| Chemin | Machine émulée | Demande en cycles | Délai observé |
| --- | --- | ---: | ---: |
| YM sur C | ST | 460 | 1,33 ms |
| YM sur C | STE | 460 | 0,10 ms |
| Remplacement DMA | STE | 812 | 60,78 ms |
| Attente d'une voix DMA | STE | 628 | 100,72 ms |

Dans cet essai à 6 258 Hz, le remplacement arrive juste après la production.
Les 378 octets d'avance représentent à eux seuls 60,4 ms. L'attente d'une
voix ajoute environ deux trames. Garder les impacts synchronisés à l'image
sur NG_YMFX et réserver la file aux sons qui supportent ce décalage.

### Panoramique expérimental

`make bench-pan` traite deux voix de 512 échantillons chacune à 6 258 Hz.
Le [prototype](../benchmarks/pan.s) calcule les gains linéaires gauche et
droit par voix, additionne en mots signés puis divise par deux pour
conserver la marge aux crêtes. Le banc contrôle chaque octet, les deux
crêtes simultanées, le niveau efficace du WAV et l'ordre des canaux avec
deux sons de fréquences différentes. Cinq positions communes donnent les
niveaux suivants, rapportés au canal gauche à pleine amplitude.

| Position | Gauche | Droite |
| --- | ---: | ---: |
| Gauche | 1,000 | 0,000 |
| Quart | 0,748 | 0,247 |
| Centre | 0,497 | 0,497 |
| Trois quarts | 0,246 | 0,746 |
| Droite | 0,000 | 0,997 |

Sur six blocs, NgMixFill mono prend 29 060 cycles en moyenne et au maximum.
La boucle stéréo prend 97 320 cycles en moyenne et 98 344 au maximum.
Pour la même durée, la sortie passe de 512 à 1 024 octets et le débit
de 6 258 à 12 516 octets par seconde. Le banc réutilise le tampon mono
pour un bloc isolé. Le mixeur continu reste mono.

### Fréquences et budget PAL

`make bench-mix-rates` assemble le [même essai](../benchmarks/mix_rates.s)
pour chaque valeur de NG_MIX_MODE. Deux voix actives lisent le même PCM
signé. Le banc vérifie le dernier tour complet du tampon, le débit réel
au curseur, le rejet d'une demande de fréquence différente et le rattrapage
après une mise à jour sautée. La file est activée et vide. Temps en cycles
68000 sous NeoST, STE PAL 1 Mio, hors génération des échantillons.

| Mode | Hz | Tampon en octets | Amorçage | Moyenne courante | Pire bloc courant | Rattrapage |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 6 258 | 1 024 | 23 272 | 7 832,7 | 8 148 | 14 876 |
| 1 | 12 517 | 2 048 | 44 272 | 14 706,0 | 15 216 | 28 876 |
| 2 | 25 033 | 4 096 | 86 272 | 28 201,5 | 29 092 | 56 876 |
| 3 | 50 066 | 8 192 | 170 552 | 56 740,9 | 57 264 | 112 876 |

Chaque ligne comprend un amorçage, 22 mises à jour ordinaires et un
rattrapage. À 50 066 Hz, l'amorçage dépasse une trame de 160 256 cycles.
Le prévoir pendant le chargement. Le rattrapage seul consomme 70,4 %
d'une trame. Garder le mode 0 par défaut et mesurer la scène complète
avant d'augmenter la fréquence. Ajouter au tampon 32 octets d'état du
mixeur et, si elle est activée, 32 octets pour la file.

## NG_ASSET

Le [manifeste](../README.md#asset-manifests) accompagne les banques NGB1
existantes. NGTool ouvre les fichiers `NOM.NGB` dans le répertoire du
manifeste. Les noms de banques ont au plus huit caractères, ceux des
ressources quinze, avec les mêmes règles ASCII que NGB1. Les noms des
ressources sont uniques dans tout le manifeste. La limite est de 4 096
entrées au total et de 1 Mio de texte. Les lignes vides et le texte
suivant `#` sont ignorés. Une scène est un bit parmi 32. Écrire la somme
des bits autorisés en décimal, par exemple 7 pour les scènes 1, 2 et 4.

Le compilateur vérifie le nombre, le nom et l'ordre des entrées par
banque. Utiliser RAW pour les octets opaques, PAL pour une palette de
32 octets et NGA1, NGD1, NGS1, NGF1, NGP1 ou NGR1 pour les formats du SDK. Les contrôles portent sur la structure de chaque fichier.
La correspondance entre une séquence et les poses d'une animation reste
à vérifier par l'appelant. Le CRC32 détecte un changement de contenu.
Il ne garantit pas la provenance des données.

Les deux sorties définissent pour chaque nom les constantes NG_ID_,
NG_OWNER_, NG_TYPE_, NG_SIZE_, NG_CRC_ et NG_MASK_ suivies du nom.
NG_BANK_ID_, NG_BANK_SIZE_, NG_BANK_CRC_ et NG_BANK_MASK_ décrivent
chaque banque, avec l'union des scènes de son contenu. Types et signatures
sont des longs en grand-boutiste, terminés par zéro pour RAW et PAL.
Les identifiants suivent l'ordre des lignes à partir de zéro. Régénérer
les deux sorties après modification des banques ou du manifeste.

### Chargement et durée de vie

Activer NG_ASSET avant `neost.i`. NG_BANK est inclus automatiquement.
Conserver les tables et des états distincts pendant toute la session.
Exemple avec le manifeste du README, hors interruption et avant la prise
de contrôle du MFP pour les appels GEMDOS.

```asm
    include "out/ids.i"
NG_ASSET equ 1
    section text
    include "include/asm/neost.i"
OuvreCommune
    lea Fichier,a0
    lea Memoire,a1
    lea Commune,a2
    lea NgTable_COMMON,a3
    move.l #NG_BANK_SIZE_COMMON,d0
    bsr NgAssetLoad
    tst.l d0
    bmi.s .fin
    move.l d3,Generation
.fin
    rts
LitPalette
    lea Commune,a2
    move.l Generation,d3
    move.l #NG_ID_COLORS,d0
    move.l #NG_TYPE_COLORS,d1
    moveq #1,d2
    bra NgAssetGet
    section data
    NgAssetTables
Fichier dc.b "COMMON.NGB",0
    section bss
Commune ds.b NG_ASSET_BYTES
Generation ds.l 1
Memoire ds.b NG_BANK_SIZE_COMMON
```

- **NgAssetLoad** prend le nom ASCIIZ en A0, un tampon libre pair en A1,
  sa capacité en D0.L, un état vide en A2 et le descripteur généré en A3.
  **NgAssetOpen** prend en A0 une banque paire déjà en mémoire et en D0.L
  sa longueur exacte. A2 et A3 sont identiques. Chaque chemin valide une
  fois le répertoire, les animations, la taille et le CRC32 de la banque.
  Succès avec D0.L nul et génération dans D3.L. Un échec rend −1 et laisse
  l'état inchangé. Le tampon de destination peut avoir été écrit.
- **NgAssetGet** prend l'identifiant global en D0.L, le type attendu en
  D1.L, un seul bit de scène en D2.L et la génération en D3.L. A2 désigne
  l'état. En cas de succès, D0.L vaut zéro, A1 pointe sur la ressource et
  D1.L donne sa longueur. Sinon D0.L vaut −1. Le contrôle utilise la
  table de la banque puis NgRessourceRapide, sans nouveau calcul du CRC.
- **NgAssetRelease** reçoit A2 et D3.L. Il rend −1 sur état vide,
  génération périmée ou lecture DMA active avec NG_DMA. Par prudence ce
  refus couvre toutes les banques. Terminer le son ou appeler NgDmaStop.
  Avec NG_BLITTER, la routine attend également NgBlitWait. Sur succès,
  D0.L vaut zéro et les pointeurs deviennent invalides. Garder l'état
  intact entre deux chargements. Sa génération passe au prochain long
  non nul à chaque ouverture réussie. Un pointeur brut déjà copié par
  l'appelant ne peut pas être révoqué.

Réserver 12 octets pairs initialement nuls par état. Ne jamais superposer
deux tampons actifs. Préparer B dans un état libre, conserver A si un
chargement ou un contrôle de type échoue, puis publier B à une frontière
de trame après les derniers accès à A. L'appelant contrôle cette bascule
et garde les banques partagées ouvertes. Sérialiser ces opérations. Avec
les pilotes matériels, effectuer la libération en superviseur.

Les entrées de chargement utilisent D0–D3, A0–A1, A4 et CCR. A2 et A3
sont conservés. Prévoir 104 octets de pile pour NgAssetOpen et 148 pour
NgAssetLoad, appels compris, hors pile TOS et interruptions. NgAssetGet
utilise D0–D1, D4–D5, A0–A1, A3 et CCR, avec 12 octets de pile.
NgAssetRelease utilise D0–D1, A3 et CCR, avec huit octets de pile au plus.

### Diagnostic et budget

Avec NG_ASSET_LOG, réserver `NgAssetUses dc.l NG_ASSET_TAG` suivi de
`ds.l NG_ASSET_COUNT` initialisé à zéro. Le premier long est le CRC32
du texte exact du manifeste. Chaque long suivant cumule les bits de
scènes demandés pour cet identifiant. Le relevé inclut les refus de
masque après validation de la banque, de la génération et du type.
Exporter NG_ASSET_LOG_BYTES octets dans l'ordre mémoire par rejeu.
`ngtool audit` combine les relevés. Une dépendance non déclarée donne
le code 2, une entrée jamais vue reste un avertissement. Aucun fichier
n'est supprimé. L'[essai](../tests/assets_scene.rb) extrait le relevé via
la sonde de l'émulateur.

Avec NG_ASSET_STATS, réserver deux longs pairs nuls NgAssetLive et
NgAssetPeak. Ils suivent les octets des banques validées simultanément.
Le pic exclut la capacité inutilisée des tampons et les zones extérieures
aux banques. `ngtool budget --transition` prend deux bits de scène,
compte une fois chaque banque et affiche les octets partagés, sortants
et entrants. Les NGB1 actuelles sont brutes, donc la taille sur disque
égale la taille en mémoire et leur décompression ne demande aucun espace.
La colonne RaidPack reste une estimation. Ajouter les réserves externes
avec --screens, --audio, --stack, --scratch et --reserve, sans compter
deux fois les zones déjà incluses dans la BSS du PRG.

Sur ST et STE émulés à 1 Mio, le scénario A → B → A relève le même pic
que le calcul hôte, 440 octets (96 communs, 304 pour A, 40 pour B).
Avec les diagnostics, la validation en RAM de A prend 52 596 cycles et
la recherche typée 592 cycles, préparation des registres comprise pour
la recherche. Un PRG de mesure qui inclut uniquement NG_BANK pèse
754 octets, soit 711 après RaidPack. Avec NG_ASSET, quatre descripteurs,
cinq entrées et trois états, il passe à 1 194 octets, 1 110 comprimés
et 36 de BSS. Avec journal et compteurs, il passe à 1 276 octets,
1 171 comprimés et 44 de BSS. Les banques sont exclues de ces tailles.

## NG_CUTSCENE

Compiler avec `ngtool cutscene script.txt --manifest assets.txt --scene 1 -o scene.ngc`.
Le bit de scène est une puissance de deux en décimal. Le compilateur vérifie
les banques et le masque de chaque ressource. Une ligne par instruction,
commentaires après `#`. Les opérations ont la forme `commande ID NOM` avec
ID consécutif de 1 à 256. `move` prend aussi X puis Y signés sur 16 bits.

| Événement D0.L | Commande | Type |
| --- | --- | --- |
| 1 | backdrop | RAW |
| 2 | dialogue | RAW |
| 3 | animate | NGA1 ou NGS1 |
| 4 | move | tout type |
| 5 | sound | NGF1 ou NGP1 |
| 6 | fade | RAW |
| 7 | wipe | RAW |

`wait ID` exige une opération antérieure et attend uniquement sa fin.
`delay N` attend 1 à 65535 pas. Aucun appel ni branchement.
NGC1 contient la signature, NG_ASSET_TAG.L, le bit.L, le nombre de lignes
utiles.W et le nombre d'opérations.W, puis 1 à 4096 enregistrements de
cinq mots big-endian (commande, ID, indice NG_ASSET, X, Y). Les codes 8
et 9 portent respectivement l'ID attendu et le délai dans le deuxième mot.
Les champs inutilisés valent zéro.

Inclure les identifiants avant neost.i. Réserver NG_CUT_BYTES (272 octets)
à une adresse paire dans A2. Le script reste résident et immuable.

- NgCutStart reçoit A0 pair, D0.L longueur et D1.L bit attendu. Retour
  D0.L zéro ou −1 sans toucher au contexte en cas d'erreur. Modifie D1–D2
  et A1. Contrôle structure, indices, tag et attentes. Le tag identifie
  le manifeste, sans garantir l'intégrité des instructions. Pour une banque
  dynamique, vérifier le type et la disponibilité avec NgAssetGet.
- NgCutTick ouvre un budget de huit instructions par pas logique et avance
  le délai. Appeler une fois avant le premier NgCutNext de chaque pas.
- NgCutNext renvoie D0.L zéro si bloqué, 1 à 7 pour une opération émise
  une seule fois (D1–D4.W ID, indice, X, Y), 8 après la dernière fin,
  9 après abandon ou 10 en pause. Modifie A0 et D0–D4. Les attentes
  satisfaites et les délais consomment aussi une instruction.
- NgCutComplete prend D1.W et renvoie D0.L zéro ou −1 si l'ID est absent
  ou déjà terminé. Les effets appartiennent au jeu. Ils peuvent se terminer
  dans le désordre, y compris pendant une pause.
- NgCutPause et NgCutResume gèlent puis reprennent les émissions et délais.
  NgCutSkip annule les attentes et invalide les opérations en cours.
  Les états terminaux restent stables. Arrêter les effets et vider leurs
  notifications avant de relancer un script, car les ID repartent à 1.

`make test-cutscene` rejoue une scène avec deux compteurs simulant le texte et
le déplacement, interrompt chaque opération et vérifie les 256 ID sur ST et
STE émulés. Coastal Radio utilise les pointeurs de sa banque intégrée et
des effets séquentiels. Les captures des deux versions sont comparées tous
les dix VBL jusqu'au fondu final. Le retour au bureau est contrôlé à part.

## NG_MENU

Interface expérimentale de [Coastal Radio](../examples/ui/menu.rb). Compiler
une page par appel à `NgUI.menu(title:, items:, font:)` dans
[tools/menu.rb](../tools/menu.rb). La police par défaut est NgUI::Font.new.
Activer NG_MENU et NG_FONT, puis NG_REPLAY pour NgActions ou NgReplayLit.
Le [menu de l'exemple](../examples/ui/menu.i) alimente NgActions avec
[NG_INPUT](#ng_input) pour partager la validation entre Entrée, Espace et Feu.
Le rendu utilise le même ordre de glyphes que le compilateur.

Chaque ligne porte un `id` unique de 1 à 32767, `label`, `x` et `y`
(24 à 192), puis `kind`. Une action `:action` renvoie son identifiant.
Une liste `:choice` a de 2 à 16 libellés dans `choices`. Un curseur
`:slider` varie de zéro à `max` inclus, avec un maximum de 1 à 15.
`initial` vaut zéro par défaut. Les valeurs sont dessinées à X=200.
Le champ `state` accepte `:normal`, `:hidden` (invisible), `:locked`
(grisé) et `:ste` (grisé sur ST). La navigation saute les lignes
invisibles et grisées. Une page sans choix accessible accepte le retour.

NGM1 est une page compilée de confiance intégrée au PRG par incbin,
paire, immuable et résidente. Les mots sont gros-boutistes. Après la
signature viennent le nombre de lignes (0 à 16) et le décalage du titre
sur un mot chacun. Chaque ligne contient deux octets (type et état)
puis cinq mots (ID, valeur initiale, maximum, décalage du libellé et
décalage de la table des valeurs). Chaque entrée de table est un décalage
sur un mot. Tous les décalages partent de la base NGM1. Les textes
contiennent un nombre de glyphes sur un mot puis le flux NgText.

Garder un contexte pair de NG_MENU_BYTES (40 octets) dans A2 pour chaque
page active. Conserver celui de la page parente pendant une sous-page.

- NgMenuInit reçoit A0 page, D0.B non nul sur STE. Retour D0.L zéro ou
  −1 pour une signature ou un nombre de lignes invalide. Les décalages
  internes sont garantis par le compilateur. Détruit D1–D4, A1 et CCR.
- NgMenuStep reçoit les appuis D2.B après NgActions ou NgReplayLit.
  Bits 0 à 3 pour haut, bas, gauche, droite, 6 pour retour et 7 pour
  validation. Les directions simultanées sont ignorées. La navigation
  verticale boucle, les réglages saturent. Retour D0.L −2 si la page
  doit être redessinée, −1 pour retour, zéro au repos ou l'ID validé.
  Détruit D2–D6, A0, A1 et CCR. NgMenuIndex.W vaut −1 sans sélection.
  NgMenuValues contient un mot par ligne dans l'ordre de compilation.
- NgMenuDraw reçoit A0 écran 320 × 200 restauré et A1 police. Préserve
  les registres hors CCR. Encres 15 pour le titre, 14 pour la sélection,
  11 pour les libellés et 5 pour les verrous. Réserver 116 octets de pile
  avec les retours et les appels de NG_FONT, hors interruptions.

`make menu` compile les six points de départ NGC1 et les deux pages.
La démo mesure en VBL le temps entre le début d'une transition et le
dernier caractère, hors pause de lecture. Elle conserve les trois
meilleurs scores et les trois temps les plus courts, à égalité dans
l'ordre d'arrivée. Le [profil](../examples/ui/profile.i) enregistre ces
deux classements et les réglages à la sortie du menu.

## NG_SAVE

Module expérimental pour deux copies alternées de données de taille
fixe. Appeler GEMDOS en mode utilisateur avant la prise de contrôle du
matériel, puis après sa restitution. Aucune entrée-sortie en interruption.
Réserver deux noms de fichiers GEMDOS distincts au sens du TOS, y compris
après conversion en 8.3, dans un répertoire existant. Garder le même
support, le même répertoire et un seul propriétaire jusqu'à la fin des
écritures. Le module ne détecte pas les changements de disquette.

Définir NG_SAVE et NG_SAVE_PAYLOAD avant l'inclusion. Pour P octets de
données, de 2 à 16 368 inclus par pas de deux, réserver NG_SAVE_BYTES
(30 + 2 × P) octets pairs par profil. Le contexte contient les données
du jeu à NG_SAVE_DATA, un tampon de lecture réutilisé pour la comparaison
et l'écriture, et les informations nécessaires au choix du fichier.
Ne modifier que les P octets à NG_SAVE_DATA. Remplir aussi les octets
inutilisés de manière déterministe. Aucun pointeur du jeu n'est relogé.

Le descripteur pair doit rester accessible et inchangé, comme ses deux
noms ASCIIZ et sa routine de validation. Exemple pour un mot de réglage
dans la [sonde](../tests/save.s).

```asm
Spec dc.l SlotA,SlotB,Check,'TEST'
     dc.w 3
SlotA dc.b 'A.SAV',0
SlotB dc.b 'B.SAV',0
```

Le premier long et le deuxième pointent vers les noms. Le troisième
pointe vers le validateur, le quatrième identifie le jeu. Le dernier
mot donne la version des données, à changer quand leur sens ou leur
taille évolue. Le validateur reçoit en A0 les P octets à examiner en
lecture seule. Il rend D0.L nul pour accepter, non nul pour refuser,
et préserve D3–D7 et A2–A6. Il vérifie les valeurs, les clés stables et
les relations entre champs propres au jeu.

- **NgSaveLoad** reçoit le descripteur en A0 et le contexte en A2. Avant
  l'appel, initialiser les P octets avec des valeurs par défaut valides.
  D0.L vaut 1 si une copie a été retenue ou 0 si les valeurs initiales
  sont conservées. NG_SAVE_GENERATION.L indique la génération retenue,
  zéro par défaut. NG_SAVE_LOCKED.W non nul indique que le profil ne
  peut être écrit, même si une copie valide a été chargée.
- **NgSaveCommit** reprend A2 après un chargement. D0.L vaut 1 après
  écriture complète et fermeture réussie, 0 sans changement ou −1 en
  cas de verrou, de données refusées ou d'erreur disque. Un refus du
  validateur permet de corriger les données et de réessayer. Après une
  erreur disque, recharger avant de tenter une nouvelle écriture.

Les deux appels modifient D0–D2, A0, A1 et CCR. Tester D0.L avec TST.L.
Réserver jusqu'à 52 octets de pile pour le chargement et 48 pour
l'écriture, retour de l'appelant inclus, hors TOS, interruptions et pile
interne du validateur. Le contexte est propre au programme en cours.

Le fichier comprend la signature longue du jeu, la version sur un mot,
la longueur totale sur un mot, la génération sur un long, les P octets
et un CRC32 IEEE sur un long. Les entiers sont gros-boutistes. Le CRC
couvre tous les octets précédents. Une lecture demande un octet de plus
pour repérer un fichier trop long. La taille exacte, le CRC et le
validateur doivent tous être corrects. Un fichier inaccessible ou une
signature ou version étrangère verrouille les deux écritures. Une copie
tronquée avec le bon début d'en-tête peut être remplacée.

La génération la plus récente l'emporte modulo 2³², pour un écart de
moins de 2³¹ écritures. À égalité, la première copie gagne. L'écriture
vise l'autre fichier, ou le premier si aucun n'est valide. Le CRC sert à
repérer les accidents de stockage. La redondance ne protège pas contre
la perte du support ni contre la corruption des deux copies.

## NG_RANDOM

Sélectionner NG_RANDOM et réserver NG_RANDOM_BYTES (8 octets pairs)
par simulation. Au démarrage, passer en A0 le contexte et en D1.L la
graine du jeu ou celle rendue par NgReplayOuvre. NgRandomInit initialise
les deux compteurs, y compris pour la graine zéro. Il détruit D0 et CCR.

NgRandomLogic et NgRandomVisual prennent le même A0 et avancent chacun
leur propre compteur. Résultat D0.L, D1 et CCR libres. Les trois appels
ne placent sur la pile que l'adresse de retour. Réserver le premier flux
aux décisions du jeu. Rendre un effet facultatif ne doit modifier ni
le nombre ni l'ordre de ces décisions. Sauvegarder les huit octets pour
reprendre les deux suites au milieu d'une scène. NGR1 reste inchangé.

## NG_PROFILE

`make bench-profile` assemble [le banc](../benchmarks/profile.s) en mode
68000 et produit `out/profile.json` sur ST et STE émulés, PAL, 1 Mio.
Aucune allocation dynamique dans le PRG. Les deux passages reprennent
le même NGR1 de 12 pas à 50 Hz et la graine $FEEDBEEF. Huit tirages
logiques par pas, puis zéro ou 24 tirages visuels. L'oracle Ruby vérifie
les deux compteurs et le score après chaque pas.

### VBL et timer B

Activer NG_MIX_VBL avec NG_DMA_MIX pour lire le curseur en VBL. Le
contexte EtatMix reste pair, avec deux octets supplémentaires inclus
dans NG_MIX_BYTES. Appeler NgMixCapture en superviseur après la mise
à jour vidéo, avant NgYm11 puis la publication du compteur VBL.
D1–D2, A0 et CCR libres, quatre octets de retour. Aucun accès DMA si
le mixeur est inactif. La lecture se répète jusqu'à deux mots identiques.
NgMixUpdate utilise le dernier relevé et reste dans la boucle principale.
L'appeler après la première VBL de lecture, avec le nombre réel de VBL
écoulées. Sans l'option, la lecture reste dans NgMixUpdate.

Le banc arme le timer B pour douze fins de ligne dès l'entrée en VBL,
puis exécute vidéo, curseur DMA et YM dans cet ordre fixé à l'assemblage.
Sur ST, la boucle principale recadre quatre lignes et copie une colonne
au CPU. Sur STE, la VBL programme le défilement matériel et la boucle
principale cale la copie Blitter sur le raster. Le banc vérifie que le
timer intervient effectivement pendant l'attente de fin du transfert.

`timer_b.max_delta` est le plus grand intervalle VBL → entrée du
gestionnaire sous charge moins le plus petit intervalle au repos, en
cycles. Ce retard relatif inclut la variation de prise en charge de
la VBL elle-même. La valeur globale `timer_irq_max_cycles` de NeoST
couvre aussi les autres timers et le démarrage.

### Interprétation du profil

La [sonde](../tests/probe.rb) recale les symboles texte VASM par l'adresse
de Vertical à chaque IRQ de niveau 4. Le [lecteur](../tools/profile.rb)
observe les fenêtres Tick → Checkpoint. Il empile BSR et JSR à l'entrée
de la cible, puis dépile après RTS. Un saut terminal reste attribué à
l'appelant. Une entrée sans symbole porte son décalage texte. L'IRQ
s'étend de la première instruction du gestionnaire à la reprise après
RTE. Les cycles antérieurs à cette première instruction restent dans
l'intervalle interrompu. Les exceptions synchrones et changements de
pile ne sont pas modélisés.

Par routine, les cumuls de temps propre, sous-appels hors interruptions
et interruptions s'additionnent au temps écoulé de ses appels. Médiane,
maximum et dépassements de 160256 cycles portent sur chaque durée
inclusive. Les coûts des lignes parent et enfant se recouvrent.
`worst` conserve le pas global, le passage, le pas local, le numéro de
VBL depuis le début de la trace et la graine. Le pic mémoire du banc
additionne texte, données, BSS et profondeur maximale observée par A7
depuis Tick, hors TOS, chargement et initialisation. La taille comprimée
est celle du flux RaidPack du PRG entier, sans décompacteur.

| NeoST | Médiane Tick | Maximum Tick | Écart maximal timer B | Timer pendant NgBlitWait |
| --- | ---: | ---: | ---: | ---: |
| ST TOS 1.04 | 45320 | 248244 | 20 | 0 / 26 |
| STE TOS 1.62 | 47570 | 247028 | 260 | 22 / 26 |

Sur les deux machines, le banc injecte volontairement un dépassement au
pas 7 de chaque passage. Rare est appelée deux fois, NgRandomLogic 192
fois à 168 cycles par appel. Le PRG mesure 12010 octets, le flux comprimé
3231, le pic observé 110954 dont 38 de pile. Les charges des deux chemins
vidéo diffèrent. Comparer les versions sur une même machine et distinguer
ces traces des mesures physiques qui restent à faire.

## Poses compilées

Le générateur [pose_compiler.rb](../tools/pose_compiler.rb) reprend
l'idée des [sprites compilés de GODLIB](RESERVOIR.md) pour les quatre plans
du ST. Il prend une NGA1 masquée, une pose à partir de zéro et un nom de
routine VASM unique. Largeur de 16 à 112 pixels par multiples de 16.
Inclure le résultat en section texte hors du chemin normal, après neost.i
avec NG_SPRITE. NG_SPRITE_GAUCHE doit couvrir la largeur.

Le nombre de phases vient de la banque. Avec 16 phases, conserver la
précision au pixel et laisser NG_SPRITE_PAIRS indéfini. Avec 8 phases
(`ngtool anim --shifts 8`), définir NG_SPRITE_PAIRS pour le cadrage.
La routine arrondit le bord gauche au pixel pair inférieur après retrait
du pivot, même pour un X négatif. Appliquer le même arrondi au décor
à restaurer. Le mode à huit phases convient aux pas de deux pixels.

- A0 pointe sur la page paire 320 × 200 de 32000 octets. A1 désigne la
  première phase de la pose masquée correspondante, paire et résidente.
  NgPose peut fournir cette adresse. Conserver les données de la même
  génération que le code.
- D0.W et D1.W donnent les coordonnées signées du pivot. La routine
  soustrait le pivot de la banque et rejette les poses entièrement hors
  écran. Aucune répétition à X=512. D0–D5, D7, A0, A1 et CCR libres.
  Quatre octets de pile pour le retour, hors interruptions.
- À l'intérieur, une table de huit ou seize déplacements sur un mot signé ou
  un long, selon la taille majorée par le générateur, sélectionne le
  code de phase. Les groupes vides ne génèrent aucune instruction. Un
  groupe opaque écrit directement deux longs. Les masques partiels
  utilisent AND et OR en omettant les opérations inutiles. Si les pixels
  visibles imposent zéro sur un plan et un sur l'autre, deux opérations
  sur mots évitent de lire et d'écrire deux fois la paire. Une séquence
  contiguë avance par (A0)+ après la dernière opération sur chaque adresse.
  Le générateur réserve D0–D5 et D7 aux constantes qui économisent des
  octets et réattribue chaque registre après sa dernière lecture.
- Au bord, la routine sélectionne la phase originale avant de rogner les
  lignes du haut ou du bas. Elle aligne ensuite X sur le groupe de seize
  et passe à Silhouette pour le cadrage horizontal. L'appelant garde la
  responsabilité du fond et de la sélection de page.
- Avec `--inside`, la routine refuse tout dessin partiellement ou
  entièrement hors page. A1 reste temporaire, sans donnée à fournir.
  Aucun besoin de NG_SPRITE, de Silhouette ou des phases masquées sur la
  cible. Même pivot, mêmes registres et même pile. Réserver cette version
  aux objets dont la cellule reste entièrement visible.

`make test-compiled` contrôle les masques, la forme sparse de NGTool,
les pivots et le rendu sur ST et STE émulés. `make bench-compiled ANIM=pose.nga FRAME=0`
mesure une pose sur la même machine de 1 Mio. Les trois chemins partagent
50 positions, dont seize abscisses au centre et sur chacun des deux côtés.
Huit cas supplémentaires vérifient le cadrage de la routine compilée.
Le test répète ces contrôles avec `INSIDE=1` pour la variante autonome.
L'oracle reconstruit les pixels à partir de la phase zéro sur un fond
non uniforme. Chaque moteur dispose d'une page avec gardes. La mémoire
du banc doit contenir simultanément les trois moteurs, leurs données,
les références par position et quatre pages.

Sur la pose de 32 × 13 du test, mesures des seize positions centrales
avant et après optimisation du générateur de poses. NeoST PAL,
ST et STE 1 Mio donnent les mêmes valeurs. La RAM de chaque variante
comprend le code et les données de dessin, hors page et pile. RaidPack
porte sur ces mêmes octets. Les cycles incluent le placement du pivot.

| Variante | RAM avant → après | RaidPack avant → après | Cycles moyens | Maximum |
|---|---:|---:|---:|---:|
| NG_SPRITE | 6 394 | 2 278 | 5 513 | 5 860 |
| NG_SPARSE | 4 108 | 2 150 | 5 110 | 5 568 |
| Compilée avec bords | 12 660 → 11 752 | 5 605 → 5 231 | 2 168 → 1 744 | 2 416 → 1 988 |
| Compilée avec `--inside` | 6 186 → 5 278 | 3 321 → 2 907 | 2 168 → 1 744 | 2 416 → 1 988 |

Le maximum de la version compilée représente 1,24 % des 160 256 cycles
d'une trame PAL au centre. Au bord la version complète reste à
3 517 cycles en moyenne. L'inclusion directe de silhouette.i sans
NG_SPRITE ni NG_CLIP conserve la boucle historique.

Avec huit phases, la même pose compilée occupe 6 008 octets de RAM et
3 036 après RaidPack avec cadrage, ou 2 656 et 1 656 avec `--inside`.
Les seize abscisses du test donnent alors huit positions distinctes.
Les deux variantes prennent 1 736 cycles en moyenne au centre et 1 992
au maximum. Le cadrage coûte en moyenne 3 501 cycles aux bords.

Ajouter `POSE_REPORT=out/avant.json` à `make bench-compiled`, puis
`POSE_BASELINE=out/avant.json POSE_REPORT=out/apres.json` au second
passage. Les écarts comparent la RAM, RaidPack et les cycles au centre
pour une même banque, pose, machine et méthode de dessin. Les bords sont
mesurés séparément. `max_frame_pct` exprime la part des 160 256 cycles
PAL consommée par le dessin central le plus lent, hors restauration.

Le [test des colonnes](../tests/sparse.rb) utilise une autre pose.
À seize phases, NgColumns passe de 4 073 à 4 057 cycles moyens à taille
constante (108 octets, 106 comprimés). Avec NG_STRIPS_FULL à 13 lignes,
NG_STRIPS_COMPACT et NG_STRIPS_SAVE, chaque colonne porte l'indice
du dessin. Le diviser par quatre donne l'entrée de la restauration
(24 et 6 octets de code par ligne). Le module passe de 780 à 754 octets,
de 368 à 366 comprimés, sans changer la réserve. Le dessin avec sauvegarde
reste à 3 928 cycles en moyenne. L'initialisation passe de 126 568 à
125 964 cycles et la restauration de deux poses superposées de 3 131 à
3 080 cycles.

Sans NG_STRIPS_SAVE, l'entrée directe supprime la table de sauts et
ramène la ligne à 20 octets. À 32 lignes, le code seul passe de 1 104 à
986 octets, de 393 à 337 après RaidPack. Sur la pose de 13 lignes
avec ce même plafond de 32, le dessin passe de 3 301 à 3 278 cycles.
L'initialisation passe de 125 800 à 126 152 cycles, surcoût amorti
en quinze dessins. Les banques de pixels restent identiques.

Le banc mesure aussi l'enregistrement et la copie des rectangles, des
bandes de lignes identiques et des colonnes par groupe écran. Les
colonnes sont essayées au CPU et via NgBlitTraces avec repli sur ST.
Les mesures de copie incluent la barrière, sans recouvrement. Voir
[les essais sur formes synthétiques](TRACES.md) pour les cas où les
bandes économisent suffisamment de copies pour amortir leur coût.
