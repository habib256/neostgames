# NeoST Megademo II — Inside the Atari

[Megademo II, touche A](../../releases/MegademoII.st) · Planche locale `out/Tableaux.png` · [Découpage](docs/PLAN.md) · [Relevé de la carte mère](docs/CARTE.md)

Le catalogue de Megademo II lance directement chacun des 18 tableaux en boucle. Avec A, le montage entier se joue une fois avant Vibe et les quatre scènes de Scrolling. La version autonome Inside.st répète le montage sur ST ou STE couleur, PAL, 1 Mo. Le compteur de 30 000 trames donne dix minutes à 50 Hz hors chargement. La durée réelle dépend de la fréquence de balayage. Tout le programme est chargé au départ. Aucun flux vidéo sur la disquette.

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
- Les billes empilent les zones recouvertes pour les restituer dans l’ordre inverse. La loupe échantillonne par blocs de 2 × 2. Le plasma, le rotozoom et les gouttes travaillent sur 80 × 50 points. Les contours agrandis restent visibles.
- La partition YM2149 à 125 BPM occupe 46 948 octets, dictionnaires compris. Le lecteur suit les interruptions verticales, indépendamment du temps de dessin. Les événements servent aussi au logo et au clavier animé. Le piano ne requiert aucun périphérique MIDI.
- Sur le titre et la vague, le timer B commande les changements de fréquence en haut et en bas. Les rubans colorés passent dans les marges latérales par changement du fond. Les lettres restent dans les 320 pixels centraux. L’essai d’ouverture latérale a produit des trames noires et a été retiré.

## Contrôles et limites

Le banc complet échantillonne les images toutes les 100 trames sur ST TOS 1.04 UK et STE TOS 1.62 UK. Il recherche du mouvement et du signal audio dans chaque tableau, vérifie les marges verticales, retrouve le bureau de la pièce au second tour, puis contrôle la sortie vers GEM. Il ne garantit ni la continuité de chaque note ni la fluidité de chaque raccord.

Sur des extraits de 350 trames consécutives du ST émulé après saut de tableau, la loupe donne 54 images distinctes successives et le métal 70, soit 7,7 et 10 images par seconde. Les chiffres du [banc 3D](docs/CARTE.md) concernent uniquement les huit premières mesures de la carte mère. Aucun essai sur Atari physique.

Plusieurs raccords du scénario restent des fondus. Le boîtier tourne en projection parallèle, la caméra ne traverse pas encore ses couches. L’ombre précède l’automate mais ne referme pas la main sur le point. La sortie du texte par les coins reste à réaliser.
