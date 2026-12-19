# NeoST Megademo II — Néon

Premier tableau autonome du nouvel univers cyberpunk. Le montage [Inside the Atari](SPECTACLE.md) reste disponible séparément. La disquette [Neon.st](out/Neon.st) démarre directement sur la ville. Espace rend la main à GEM.

## Construire et vérifier

Depuis ce dossier, avec Ruby, un compilateur C natif, vasm et mtools. Le test utilise NeoST headless et les deux TOS UK locaux. Le script donne le chemin des captures temporaires. Prévoir 1,3 Gio libres.

```sh
./neon/build.sh
./neon/verify.sh
work=$(mktemp -d)
cp out/Neon.st "$work/ville.st"
../build/neost --no-config ../roms/tos104uk.img "$work/ville.st"
```

## Les plans de la ville

| Plan | Déplacement vers la gauche sur douze trames |
|---|---:|
| Étoiles, nuages et cargos | 1 pixel |
| Horizon et lunes | 3 pixels |
| Tours intermédiaires | 6 pixels |
| Façades et enseignes | 12 pixels |
| Quai, silhouettes et panneau lumineux | 24 pixels |

La rame suspendue avance vers la droite de 24 pixels sur le même intervalle. Les dix-neuf lignes de reflet sont relues à rebours après la composition du train et avant le passage du feu. Trois rideaux de pluie superposent 132 traînées aux tours, aux enseignes et au métro. La palette rose suit la noire de la partition YM. Les seize mesures de la ville proviennent de musique.c. Le ciel boucle en 6 144 trames, la musique en 1 536.

Une aile volante plonge et remonte, puis le coupé ambre monte au-dessus des toits. Après le croisement du taxi et du coupé, un dirigeable traverse seul le haut du ciel. Le sommet de sa coque oscille entre les lignes 16 et 20. Pendant son passage, le moteur restaure le fond jusqu’à la ligne 16 toutes les deux trames. Le générateur vérifie les limites de chaque couloir et réserve deux véhicules au plus par image. Sur le quai, deux silhouettes noires de dos alternent toutes les quatre mesures. Le parapluie et la casquette passent devant le canal, sous la pluie, au rythme du défilement du quai. Les silhouettes utilisent quatre décalages de masque et l’encre 8 réservée au noir.

## Budget et mesures

Le générateur Ruby dessine les panoramas de 512 pixels. Le 68000 prépare les décalages au démarrage. Chaque transfert de dix registres lit cinq groupes de seize pixels. Il suffit de répéter quatre groupes à droite de chaque ligne et de choisir le point de retour à gauche une fois par bande.

Le timer B déclenche le dessin après le balayage des enseignes. Les façades avancent de **1 pixel par trame**. Sur les trames paires, le moteur actualise les tours et restaure le fond derrière elles. Les tours proches avancent de 1 pixel toutes les deux trames, l’horizon de 1 pixel toutes les quatre trames et le ciel de 1 pixel toutes les douze trames. Les trames impaires servent au métro, à son reflet et au quai. La rame traverse un tunnel dont la paroi est dessinée avec les voitures pour économiser un passage de masquage.

Le programme AUTO de 144 498 octets laisse 583 680 octets libres sur la disquette de 720 Kio. Texte, données et BSS totalisent 861 038 octets. Les tableaux suivants pourront réutiliser la zone des panoramas.

Essais dans NeoST sur ST 1 Mo avec TOS 1.04 UK et STE 1 Mo avec TOS 1.62 UK. Sur 1 536 transitions consécutives pour chaque modèle, le contrôle du déplacement horizontal relève 128 pas du ciel, 384 de l’horizon et 1 536 des façades. Chaque série conserve un intervalle constant. Le banc compare les composantes bleues de pixels espacés dans chaque bande. Il suit aussi les deux bords du panneau lumineux et les chaussures des passants sur quatre tours de 768 pixels. Leurs origines restent séparées de 96 pixels. Le quai et les deux masques se déplacent ensemble de quatre pixels vers la gauche toutes les deux trames. Le banc contrôle aussi la présence sonore par échantillons et le retour au bureau après Espace. Il ne couvre pas toutes les lignes ni un Atari physique.
