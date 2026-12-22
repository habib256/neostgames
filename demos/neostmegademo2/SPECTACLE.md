# NeoST Megademo II — Inside the Atari

Megademo II (`out/NeoST Megademo II.st`), touche A · Planche locale `out/Tableaux.png` · [Découpage](docs/PLAN.md) · [Relevé de la carte mère](docs/CARTE.md)

Le catalogue de Megademo II lance directement chacun des 18 tableaux en boucle. Avec A, le montage entier se joue une fois avant Vibe et les quatre scènes de Scrolling. La version autonome Inside.st répète le montage sur ST ou STE couleur, PAL, 1 Mo. Le compteur de 24 240 trames donne 8 min 04,8 s à 50 Hz hors chargement. La durée réelle dépend de la fréquence de balayage. Tout le programme est chargé au départ. Aucun flux vidéo sur la disquette.

| Touche | Commande |
|---|---|
| N ou + du pavé numérique | Tableau suivant |
| P | Figer ou reprendre l’horloge de la démo |
| Gauche et droite | Déplacer la caméra sur la carte mère, y compris en pause |
| Espace | Retour au menu de Megademo II ou au bureau sur Inside.st |

## Construction et essai

Depuis ce dossier, avec les outils du [travelling](docs/CARTE.md) et ImageMagick 7. Le banc complet utilise Ruby, NeoST headless et les deux TOS UK locaux. Il monte des copies et annonce le répertoire temporaire des captures.

```sh
./build.sh
./verify-suite.sh
work=$(mktemp -d)
cp out/Inside.st "$work/test.st"
"$NEOST_ROOT/build/neost" --no-config "$NEOST_ROOT/roms/tos104uk.img" "$work/test.st"
```

Le banc utilise `out/Inside.st` pour démarrer directement le spectacle. Sur la disquette principale de Megademo II, le chargeur décompresse `INSIDE.LZ` dans le même espace de travail que les autres programmes. Les trois pages de 64 Kio portent chacune leur palette et le numéro du tableau.

## Ce qui tourne sur le ST

- Le 68000 projette la carte mère et remplit ses faces. Après le premier travelling, la caméra survole la mémoire, le YM et le blindage avant de replonger vers les rangées de RAM. Les hauteurs et les pistes restent des interprétations du plan du STF.
- La pièce est une illustration originale générée pour ce disque. Les déformations de la vitre et les quatre plans utilisent la même image fixe. La coupe du lecteur, les rideaux et le logo sont construits par le générateur de décors.
- Les billes s’accumulent jusqu’à la fermeture des volets. La loupe échantillonne par blocs de 2 × 2. Le plasma, le rotozoom et les gouttes travaillent sur 80 × 50 points. Les contours agrandis restent visibles.
- La partition YM2149 à 125 BPM occupe 39 868 octets, dictionnaires compris. Le lecteur suit les interruptions verticales, indépendamment du temps de dessin. Les événements servent aussi au logo et au clavier animé. Le piano ne requiert aucun périphérique MIDI.
- Sur le titre et la vague, le timer B commande les changements de fréquence en haut et en bas. Dans Breaking Borders, on dessine 320 × 258 pixels. Les marges latérales reçoivent les changements de couleur du fond.

## Contrôles et limites

Le banc complet échantillonne les images toutes les 100 trames sur ST TOS 1.04 UK et STE TOS 1.62 UK. Il recherche du mouvement et du signal audio dans chaque tableau, vérifie les marges verticales, retrouve le bureau de la pièce au second tour, puis contrôle la sortie vers GEM. Il ne garantit ni la continuité de chaque note ni la fluidité de chaque raccord.

Les chiffres du [banc 3D](docs/CARTE.md) concernent uniquement les huit premières mesures de la carte mère. Aucun essai sur Atari physique.

## Décors et animation

Le générateur décrit les fonds fixes dans `decors-scenes.h`. Le 68000 décompresse le décor dans le tampon de travail au changement de fond. Memory City conserve huit décalages de deux pixels dans les pages vidéo et fait défiler trois bandes à des vitesses différentes. Les trois pages mémorisent séparément les zones à restaurer pour le processeur, le lecteur de disquettes et les deux silhouettes du théâtre.

Le gros plan du 68000 encadre la rotation des couches, de la trame 336 à la trame 1 199 incluse. Le piano montre les quatorze pas à venir des trois voix. Le robot s’arrête à la trame 1 110 et son ombre poursuit le mouvement. The Great Wave reprend les torsades de Breaking Borders autour du générique.

Plusieurs raccords du scénario restent des fondus. Le boîtier tourne en projection parallèle, la caméra ne traverse pas encore ses couches. L’ombre précède l’automate mais ne referme pas la main sur le point. La sortie du texte par les coins reste à réaliser.

## Shifter et Rotozoom

Shifter (8) combine deux fronts indépendants. Leur pente, leur décalage et leur courbure changent avec le temps. Le 68000 prépare 80 valeurs horizontales, une onde diagonale et 50 couples de décalages au lieu de recalculer les sinus pour les 4 000 points. L’assembleur additionne les ondes par paires et range deux couleurs par octet.

Rotozoom (9) suit une trajectoire de 1 536 trames. La caméra accélère, freine puis change de sens. Le centre de rotation dérive avant de rejoindre le via du circuit. Le générateur prépare les coordonnées et les pas en virgule fixe Q8.8. Les quatre répétitions horizontales de la tuile économisent un décalage par point. Deux copies fournissent les demi-octets de poids fort et faible. Les deux tableaux utilisent la même conversion déroulée vers les quatre plans ST, par blocs de 4 × 4 pixels.

Après la construction, lancer `ruby demos/neostmegademo2/cadence.rb` depuis la racine avec VASM et NEOST_ROOT exportés. Sur ST émulé, entre les trames 551 et 701 du lancement direct, Shifter passe de 31 à 55 changements d’image et Rotozoom de 23 à 52. Ce sont des échantillons de trois secondes, hors chargement. Le contrôle des billes compare les silhouettes, sans compter les variations de couleur.

Les 150 intervalles représentent 24 038 400 cycles PAL. Les estimations par changement visible incluent le temps des interruptions et de la présentation. Le banc ne chronomètre pas isolément les routines. Sur STE, les deux extraits optimisés donnent également 55 et 52 changements.

| Tableau sur ST | Changements/s avant | Après | Cycles par changement avant | Après |
|---|---:|---:|---:|---:|
| Shifter | 10,3 | 18,3 | 775 000 | 437 000 |
| Rotozoom | 7,7 | 17,3 | 1 045 000 | 462 000 |

Entre la première version à deux poses et cette passe, le tampon de travail passe de 131 074 à 33 002 octets. L’ensemble des sections de SHOW.PRG passe de 773 606 à 724 400 octets. Le flux INSIDE.LZ passe de 119 438 à 136 201 octets, principalement pour les nouvelles tables de positions et de rotation.

## Transferts et animation des billes

Unlimited Bobs (10) alterne deux pages de 64 Kio. Chaque page contient deux images aux décalages 0 et 32 256. La palette commence à 64 512 et les compteurs à 65 024. La séquence des images est A0, B0, A1, B1. Au retour sur A0, la bille suivante occupe la position attendue sur la courbe. Le Shifter prend la nouvelle adresse à la VBL avant la réutilisation de l’ancienne page. La pause arrête également l’alternance.

Une bille permanente rejoint la courbe à chaque image pendant 1 408 trames, sans retrait ni copie de tout l’écran. Chaque phase accumule donc 352 empreintes. Trois billes mobiles ouvrent la marche. Seules leurs zones recouvertes sont restaurées, soit trois fois 256 octets par phase. Les 128 dernières trames nettoient les quatre images par bandes depuis les bords supérieur et inférieur. La loupe utilise un fond indépendant et reprend les trois pages du montage.

Four Planes (7) sépare les quatre poids binaires de la pièce, les colore successivement puis les rassemble avant l’ouverture en stores. Le générateur prépare quatre phases horizontales par plan, de quatre en quatre pixels, avec des marges et sept lignes de bouclage. Les 185 472 octets de cette table permettent de couvrir la page en 100 bandes de huit lignes sans effacement préalable. Les bandes recomposent les seize couleurs d’origine pendant la réunion des plans.

### Mesures

Depuis la racine, exporter VASM et NEOST_ROOT comme indiqué dans CLAUDE.md puis lancer `ruby demos/neostmegademo2/transferts.rb`. Le banc compare les pages mot pour mot et contrôle les passages par les routines matérielles. Cycles mesurés dans NeoST sur STE 1 Mo, TOS 1.62, sélection automatique et attente de fin incluses dans la colonne Blitter.

| Opération | 68000 direct | Blitter |
|---|---:|---:|
| Empiler une empreinte | 1 572 | 1 304 |
| Restaurer une empreinte | 1 572 | 1 300 |
| Transférer une bande d’un plan | 2 868 | 1 620 |

Le pilote vérifie Blitmode avant de prendre le MFP. Sur ST sans Blitter, le test de disponibilité ajoute 28 cycles par appel. Les transferts matériels exclusifs sont limités à 128 ou 160 mots pour laisser les interruptions passer entre deux blocs. Les registres sont rendus avant le retour au menu. Pour forcer le 68000, utiliser `OPTIONS=-DSANS_BLITTER=1 sh assemble.sh` dans ce dossier après une construction complète. Relancer `sh assemble.sh` sans option pour rétablir la sélection automatique.

Le programme Inside, les données et le BSS occupent 891 456 octets, sous la limite de 916 000 octets du chargeur. Le flux INSIDE.LZ occupe 207 638 octets. Voir les [tailles sur disque](docs/COMPRESSION.md).

## Breaking Borders

Les deux torsades avancent en sens opposés de deux pixels par trame. Le 68000 publie une seule image par VBL. Pour chaque bloc de 16 pixels, le générateur calcule l’enveloppe de la position courante et des deux positions possibles trois trames auparavant, quand la même page était affichée. La boucle assembleur ne réécrit que 33 lignes par bloc sur les 64 disponibles. La nouvelle silhouette efface ainsi la précédente, même dans les marges. Les maillons suivent la phase de la face qui les porte, même au passage d’un bloc à l’autre. Les 128 phases communes aux deux torsades occupent 34 048 octets, décalages compris.

Entre les torsades, la gravure occupe 288 × 112 pixels sur deux plans. Chaque image demande 8 064 octets de copie. Sept versions de la gravure, espacées d’un pixel et protégées par neuf lignes vides en haut et en bas, occupent 65 520 octets. Pendant les ondulations, une fenêtre de 112 mots avance à chaque trame dans une table de 1 600 mots. Pour chaque ligne, le déplacement signé réunit le choix de la version horizontale et le décalage vertical. Le 68000 peut donc déplacer le titre sur deux axes avec une seule lecture de décalage par ligne.

Le retournement en perspective utilise 96 tables pour les 192 angles. Après un demi-tour, la projection est symétrique par rapport à l’axe horizontal. Le 68000 lit alors les mêmes décalages en sens inverse. Les trois pages sont initialisées au noir avant l’ouverture.

Le timer B lit 110 paires de couleurs par trame. La première dessine les trois rubans jusque dans les marges, la seconde éclaire le chrome. Hors fondus, la phase suit la VBL à 50 Hz indépendamment des torsades. Pendant la publication, le masque d’interruption passe au niveau 5 pour laisser le timer B de niveau 6 commander la fréquence au bord inférieur. La VBL de niveau 4 attend la fin de l’échange.

Les trois indicateurs de la bordure haute utilisent les valeurs des registres 8, 9 et 10 du YM2149. Chaque niveau sélectionne un masque de six mots, sur quinze segments. Les plans fixes dessinent les repères éteints et le premier plan allume les segments. Les valeurs sont celles de la partition, sans mesure du signal analogique.

Dans la bordure basse, le texte de 128 caractères défile à deux pixels par trame. Les huit décalages de deux pixels et les vingt colonnes de garde permettent une copie continue des sept lignes. La boucle du texte dure 384 trames et tombe quatre fois dans les 1 536 trames du tableau.

Le contrôle `controle-bordures.rb` suit les pixels cuivre de chaque torsade sur 1 470 images consécutives. Dans la partie commune à deux images, chaque pixel doit se retrouver décalé d’exactement deux colonnes dans le bon sens. Le contrôle vérifie aussi les deux marges et suit les positions des pixels de l’ombre du titre pour isoler le mouvement de la gravure des variations de palette. Le test vérifie les sept lignes de texte à chaque décalage et compare les segments allumés aux trois volumes décodés dans la partition.
