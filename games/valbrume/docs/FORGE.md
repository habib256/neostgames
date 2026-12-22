# Motion Forge

Depuis la racine, `make run-forge` construit et ouvre `games/valbrume/out/Forge.html`. Node 20 suffit pour l’éditeur autonome. Il n’utilise aucun sprite de référence en entrée.

## Manipuler la pose

- Choisir **Guard**, **Walk**, **Run** ou **Charged smash**. La lecture démarre à mi-vitesse. **Space** bascule la lecture, les crochets changent d’image.
- **Rig** affiche les pivots. Le vert indique le premier plan et le violet les profondeurs négatives. Cliquer sur un point puis le déplacer, ou sélectionner un contrôle et utiliser les flèches. Maj affine le déplacement par huitièmes de pixel. Les coordonnées de cible sont arrondies au 1/256 lors d’un glissement. L’inspecteur accepte les décimales.
- Les bottes et les mains ont des cibles indépendantes du bassin. Une cible hors de portée devient orange et le membre conserve ses longueurs. Les genoux et les coudes pivotent autour de l’axe du membre. Les valeurs d’angle sont en degrés. **Weapon** règle le manche par son angle et son inclinaison en profondeur. **Head** inclut le décalage des tresses.
- **Path** montre la trajectoire du contrôle. **Onion** affiche la pose précédente. Les aperçus à droite restent sans guides. Au-delà du zoom adapté, utiliser la molette ou le pavé tactile pour déplacer le cadre, Maj pour le défilement horizontal.
- Déplacer un contrôle crée une clé. Les losanges désignent les clés déplaçables. Un dépôt sur une autre clé les échange. La courbe choisie s’applique jusqu’à la clé suivante. La dernière rejoint la première. **Frame ticks** règle la durée de l’image en tops de 20 ms pour la prévisualisation à vitesse normale. **All** applique cette durée à la séquence.
- **Plant feet** verrouille les appuis de marche et de course. Les points verts indiquent les contacts. Désactiver le verrouillage pour déplacer un pied en appui. La courbe **Flow** adoucit les transitions entre clés.
- **Save rig** et **Open rig** conservent les quatre séquences et leurs paramètres. **Export strip** produit un PNG transparent du mouvement courant.

## Marche et course libres

Le marteau suit le harnais en marche et en course. La main avance avec la jambe opposée. Dans les deux ateliers, déplacer la main laisse le marteau dans le dos. Pour corriger son angle dans Forge, sélectionner **Weapon**. Les anciens projets de squelette conservent leur prise en main.

Les poings suivent des arcs définis par rapport aux épaules. La marche laisse le bras descendre, la course ramène le poing devant le torse. Le genou se replie en profondeur au passage de la jambe libre. Sur les deux cycles, son centre reste au plus bas sur la ligne 35. Les semelles en appui atteignent la ligne 43. Le test vérifie les pixels de chaque appui et laisse cette ligne vide pendant la suspension. Sur l’écran titre, la position de la caméra sélectionne les 32 poses de course à raison de deux pixels par image.

Dans chaque demi-cycle de seize images, examiner le contact à 0, la flexion à 4, le passage à 8 et la poussée vers 12. En course, les deux pieds quittent le sol après 10. En garde et en frappe, le marteau suit la main. Le passage entre les deux prises se fait au changement de geste, sans ajouter de délai à la commande.

## Générer les banques

Le squelette et le tampon de profondeur sont dans `sdk/tools/rig/`. Les dimensions, courbes et pièces du nain sont dans `games/valbrume/animations/forge/`. Le solveur calcule la géométrie XYZ de chaque pose. Le dessin applique une profondeur par pièce, reconstruit les volumes et place le casque, les plaques et la barbe sur la grille ST. Les pièces utilisent des motifs de profil. Le modèle ne permet pas une rotation complète du personnage.

Pour préparer les 96 poses par défaut, utiliser `make bake-forge`. Pour compiler un projet sauvegardé, fournir son chemin.

```sh
make bake-forge RIG="$HOME/Downloads/forge.json"
```

Le résultat `games/valbrume/out/forge-edits.json` s’ouvre dans Motion Studio pour les finitions pixel par pixel. Les quatre gestes sont remplacés dans cette copie, les autres retouches existantes sont conservées. Garder le projet de squelette séparément, les retouches de finition sont aplaties.

Pour installer volontairement la copie dans les sources du jeu, sauvegarder d’abord le projet de retouches existant. L’import remplace `animations/edits.json`.

```sh
make import-animations EDITS=games/valbrume/out/forge-edits.json
make valbrume
make test-valbrume
```

La chronologie du jeu, sa logique et ses collisions restent celles du code 68000. Contrôler les impacts après modification. Les lignes actives retouchées sont stockées avec des extrémités communes. Le lecteur 68000 conserve le même format de décalage signé. Le gain varie selon les motifs. Une compilation réussie ne garantit pas que TOS pourra charger une nouvelle banque en 1 Mo.

## Contrôles de référence

`make test-forge` contrôle les longueurs des segments, les cibles inaccessibles, les profondeurs, les limites du sprite, les contacts de marche à raison d’un pixel par pose et les quatre positions du marteau aux images 9 à 12. Le banc de jeu en émulation complète ces vérifications.

## Mettre à jour Valbrume

Depuis la racine, `make update-valbrume` reconstruit l’atelier, les prototypes et le jeu. La commande vérifie les banques, le joystick, le parcours des trois actes sur ST et les Mines sur ST et STE. Elle remplace ensuite `out/tests/Valbrume.st` localement. Les tests requièrent NeoST, TOS 1.04 et 1.62 dans l’environnement de développement. Pour compiler uniquement le jeu, `make valbrume` suffit.

La campagne et l’atlas appellent `animations/hybrid/bank.js` directement avec Node 20. Les 170 poses comprennent la garde (16), la marche et la course (32 chacune), le saut de combat et la frappe chargée (16 chacune), la chute de face (10), le repos (8), le salut face caméra (24) et le saut libre de l’atlas (16). Les autres gestes Ruby reprennent le profil, la barbe et l’épaulière de `profil.json`. Les retouches explicites de `animations/edits.json` restent prioritaires. Une retouche pixel ne déplace pas les collisions. Modifier le point du fer dans le générateur pour changer le contact du coup chargé.

Pour examiner les gestes dans Pixel Workshop, les suffixes `#idle`, `#hello`,
`#leap` et `#jump` ouvrent respectivement le repos, le salut, le saut libre et le
saut de combat. Le saut libre de `hybrid/leap.js` utilise le squelette 2,5D
et le marteau au harnais. Le saut de combat garde le marteau en main.

Le 68000 choisit la pose de saut de combat selon la vitesse verticale. Les images de réception commencent au contact avec le sol. La frappe chargée tient la pose 5 (origine zéro) jusqu’au relâchement. Le héros suit sa parabole de mort sans reboucler sur la première pose. Les ennemis conservent leurs cycles.

Les lignes de sprite les plus fréquentes sont prioritaires dans le dictionnaire. La campagne et la traversée conservent 3 600 blocs miroir de dix octets. Chaque bloc supplémentaire est retourné au décodage par une table de 256 octets. Sur les 11 831 blocs de cette version, la réduction des données est de 82 054 octets. La commande `make test-valbrume` contrôle les deux sens et les poses entrelacées après compilation.

## Essai KayKit

Lancer `make run-kaykit` pour ouvrir le comparateur local. Le menu sélectionne l’une des cinq prises. Espace suspend la lecture, les flèches permettent le pas à pas. Les deux sprites sont lus au même indice et à la cadence de la prise, initialement ralentie de moitié. La hauteur du saut est simulée dans le comparateur. La campagne conserve sa physique.

`make kaykit` régénère `out/KayKit.html` et `out/kaykit-edits.json` sans réseau. Ouvrir la copie JSON dans Motion Studio pour les retouches. Cette copie remplace les cinq pistes concernées et conserve les autres retouches du projet. Elle ne modifie ni les sources de campagne ni la disquette. Avant toute intégration, recaler les impacts et les collisions, contrôler la trajectoire de mort et mesurer les banques sur ST 1 Mo.

Les positions proviennent de [KayKit Adventurers 1.0, Kay Lousberg](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/tree/672074b73ba276876a19e8816ecdc5241817ab47), sous CC0. La licence accompagne les données dans `animations/kaykit/LICENSE.txt`. Pour reproduire les données depuis cette révision, exécuter depuis la racine du projet en renseignant la variable KAYKIT avec le chemin du dépôt KayKit.

```sh
node games/valbrume/animations/kaykit/extract.js "$KAYKIT/addons/kaykit_character_pack_adventures/Characters/gltf/Barbarian.glb"
```

Le lecteur GLB du SDK prend en charge les transformations locales par translation, quaternion et échelle, avec des pistes linéaires flottantes. La correspondance des joints et les corrections des appuis sont spécifiques à ce squelette. Les mouvements sont échantillonnés selon le nombre de poses des banques de Valbrume. La direction de la hache guide le marteau et le sol du jeu impose la vitesse des pieds en appui. Les maillages ne sont pas inclus.

## Atelier hybride

`make run-hybrid` ouvre `out/Hybrid.html`. À droite, les motifs dessinés dans `animations/hybrid/cels.js` suivent les axes KayKit avec les corrections de poses de `paint.js`. À gauche, sélectionner le premier rendu KayKit ou les poses de référence du jeu. Les deux côtés avancent au même rythme. Cliquer sur une vignette pour examiner le contact, utiliser **Silhouette** pour contrôler les masses et **Export sprite strip** pour récupérer le PNG transparent sans décor.

`make hybrid` prépare aussi `out/hybrid-edits.json` pour Motion Studio. Les 106 poses sont composées à partir de motifs en pixels et de clés communes. Le lecteur simule la hauteur du saut. La campagne utilise sa propre intégration de la vitesse verticale.

`make hybrid-disk` construit `out/Hybrid.st`, une disquette de démonstration autonome pour ST couleur PAL 1 Mo, avec le lecteur 68000, VASM et mtools. Les touches 1 à 5 sélectionnent la marche, la course, le saut, la frappe et la chute. Espace suspend ou reprend la lecture. Les flèches horizontales suspendent et avancent ou reculent d’une pose. Échap quitte. Le lecteur compare KayKit et le rendu hybride à mi-vitesse. Les lignes identiques sont partagées et les images sont doublées à l’affichage. Maintenir F pour armer le marteau et relâcher pour frapper.

## Pixel Workshop

`make run-hybrid` ouvre `out/Hybrid.html`. Choisir le personnage et le mouvement ou sélectionner **Play all** pour enchaîner les 111 animations à la vitesse choisie. Le suffixe `#all` démarre le défilement automatique. **Loop motion** revient à la répétition du geste courant. Le panneau gauche propose KayKit sur cinq gestes du nain et la vue miroir sur les autres séquences. L’export PNG respecte la taille de chaque cellule.

## Squelettes Hybrid 2,5D

Les 111 séquences des 14 personnages couvrent 1 255 poses de présentation,
répétitions et trajectoires comprises. **Skeleton** superpose les pivots
au sprite de droite. Les traits violets signalent les profondeurs négatives.
Les racines orange peuvent être indépendantes, notamment pour les pièces
mécaniques et les accessoires détachés. Les guides restent hors du PNG.

- Les neuf cycles directs de Bram utilisent les clés de `bank.js`. Les autres gestes fournissent les extrémités des membres, les rayons et les motifs locaux dans `dwarf.rb`. Le rendu reconstruit les volumes entre pivots, puis place l’armure et la barbe avec un retard à la pointe.
- Brisecroc et la Sentinelle partagent les articulations de `goblin.js`. Au port et dans les Mines, `parts.js` rattache les accessoires aux membres. Une correction de la main entraîne l’arme. Les membranes des ailes suivent l’épaule, le coude et la pointe dans `bat.js`.
- Les boss combinent des pièces rigides dessinées en pixels et des chaînes mobiles. Le jeu déplace les pièces indépendamment. Le comparateur rejoue le montage dans `boss.js`. Les orbes, tirs et ondes ont leurs propres pivots. Les effets calculés en jeu restent en assembleur.
- `make hybrid` régénère `out/skeletons.json` avec l’atlas et intègre ces données dans `out/Hybrid.html`. Le test vérifie les coordonnées, les liens, l’absence de cycles et le déplacement des descendants. `make update-valbrume` ajoute le contrôle des 560 poses des banques active et de réserve, des miroirs et du jeu avant la copie de la disquette.

Les textures locales et certaines clés proviennent des dessins Ruby.
Le calcul se fait sur l’hôte. Seuls les motifs compilés et leurs tables
sont chargés par le ST.

## Comparer un dessin

Depuis la racine, `make migration` crée `out/Migration.html` et `out/migration.json` dans le dossier du jeu. Le premier compare l’atlas à sa silhouette ou à une proposition sur les mêmes poses et permet de retourner les deux dessins. Le second recense les formats, les générateurs, les boîtes de collision disponibles et les effets hors atlas.

Ajouter une entrée dans `animations/hybrid/candidates.js` pour enregistrer un essai. Le SDK appelle le dessinateur à chaque pose avec une cellule transparente et un tampon de profondeur. Le dessinateur peut renvoyer des articulations XYZ nommées selon la morphologie. `bat.js` montre le cas des ailes. Les essais ne remplacent aucun dessin du jeu.

Avant intégration, retrouver les indices physiques dans le générateur indiqué. Les pas et les attaques peuvent partager un dessin. Les poses de chute des Mines en 96 × 108 sont des trajectoires de présentation issues d’une cellule de 48 × 48. Les boss en 160 × 120 sont des compositions de pièces mobiles. Conserver les pièces, les ancrages et les fenêtres de contact. Pour les projectiles, tester les décalages et rotations de palette séparément. Après raccordement, vérifier les deux orientations, le budget mémoire, les trois actes et le port joystick avec `make update-valbrume`.
