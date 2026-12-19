# Entre les broches — essai du premier travelling

La [disquette de travail](out/Travelling.st) lance le passage en boucle. [Capture vidéo ST avec son](out/Travelling.mp4). Ce prototype isolé couvre huit mesures du tableau *Inside the Atari*. Le [montage complet](SPECTACLE.md) prolonge le trajet sur 32 mesures.

## Quelle carte ?

La géométrie de `carte.c` reprend le [plan du 1040 STF C103088](https://www.atarimuseum.de/bilder/st/mb_1040stf_neu2.PNG) daté du 8 décembre 2019, identifié dans [Atarimuseum, Aufbau, Mainboard-Versionen](https://www.atarimuseum.de/1040st.htm). Relevé manuel sur le dessin de 756 × 422 pixels, origine en haut à gauche, connecteurs à l’arrière. Le dessin reste chez son auteur. Aucune image du musée ne figure dans les ressources.

| Repère | Coordonnées retenues sur le plan en pixels |
|---|---|
| Contour | De (56, 35) à (636, 360), retrait à gauche pour la cartouche et à droite sous le lecteur |
| RAM | 4 colonnes de 8 boîtiers, origine (136, 66), pas (33, 16) |
| MMU et GLUE | Supports carrés en (165, 239) et (382, 273) |
| 68000 | Boîtier horizontal de (188, 316) à (285, 343), sous les quatre petits circuits |
| Shifter | (290, 184), à gauche dans le blindage central laissé ouvert |
| YM2149 | (525, 84), sous les connecteurs arrière |
| ROM | Deux boîtiers à gauche de la MMU, en (94, 249) et (94, 324) |

[F] Ce relevé est une interprétation graphique. Il manque la photographie orthogonale d’un exemplaire avec référence et révision lisibles, des vues latérales et le schéma correspondant pour contrôler les dimensions, le brochage et les marquages. Les hauteurs, pistes, couleurs, lettrages et impulsions sont artistiques. Les composants discrets ne sont pas tous représentés. La comparaison de mouvement avec Simulcra reste ouverte.

## Reproduire

Depuis ce dossier, avec un compilateur C natif, GCC et binutils m68k-elf, mtools et vasm Motorola. Le script utilise le vasm local de la première démo ou celui du PATH. La variable VASM permet de choisir un autre exécutable. Le contrôle utilise Ruby, le headless du dépôt et les TOS UK 1.04 et 1.62 locaux. Prévoir 2 Gio temporaires pour les captures.

```sh
./voyage-build.sh
./verify.sh
work=$(mktemp -d)
cp 'out/Travelling.st' "$work/test.st"
../build/neost --no-config ../roms/tos104uk.img "$work/test.st"
```

**P** suspend ou reprend la trajectoire. Les flèches gauche et droite décalent la caméra, même en pause. Le décalage est conservé à la reprise. La partition continue pendant la pause. Espace revient au bureau.

## Ce que calcule le 68000

Dans `carte.c`, seize positions et inclinaisons guident la caméra sur huit mesures. La commande latérale modifie son abscisse avant projection. La profondeur et la hauteur d’une rangée de sommets sont calculées une fois, puis les abscisses sont projetées avec le même facteur de perspective. Les volumes sont dessinés du fond vers l’avant. Les petites pièces lointaines perdent leurs flancs et leurs broches se réduisent à des points. Le tri est adapté à cet axe de vue, sans rotation libre ni tampon de profondeur.

`faces.s` remplit les faces par trapèzes opaques, avec masques de bord sur les quatre plans. Les pistes fines utilisent un seul plan. `voyage.s` gère trois écrans de 320 × 200 pixels. Le timer B module les reflets du métal et le vernis tous les dix balayages. Une pulsation du cuivre suit les noires. `partition.c` compose les huit mesures de *Sous tension* pour le YM2149. Son flux de registres occupe 8 448 octets.

Le programme AUTO de 25 440 octets laisse 703 488 octets libres sur la disquette de 720 Kio. Le modèle, les masques de remplissage et les positions de caméra remplacent les 192 images compressées de l’ancien essai. La capture MP4 est un enregistrement de NeoST et reste extérieure au disque.

## Optimisation du dessin

Quand la carte couvre le champ, le 68000 efface directement la page en vert. Ailleurs, le vernis se dessine sur un seul plan. Le processeur projette les traits du marquage par rangées et les grave sur le quatrième plan. Les composants éloignés utilisent des rectangles projetés et moins de pistes. Les contacts proches conservent leur pente, avec une largeur constante à mi-hauteur. Les changements de niveau de détail peuvent rester visibles.

## Mesures dans NeoST

Deux boucles de 768 trames chacune sur NeoST PAL, 1 Mo, avec la même partition et le même trajet.

| Machine | Premier tour | Deuxième tour | Plus longue tenue |
|---|---:|---:|---:|
| ST, TOS 1.04 UK | 197 images, 12,83 i/s | 198 images, 12,89 i/s | 5 trames |
| STE, TOS 1.62 UK | 198 images, 12,89 i/s | 198 images, 12,89 i/s | 5 trames |

La version précédente donnait 89 à 90 images par tour, avec une tenue maximale de 12 trames. Le contrôle exige désormais au moins 192 images par tour et au plus six trames consécutives sans changement de géométrie.

Le contrôle échantillonne le canal rouge une ligne sur cinq pour ignorer la pulsation du cuivre. Il vérifie également la pause, le déplacement latéral en pause, la présence du son et le retour GEM. Aucun essai sur machine physique.
