# Givre — Megademo II

Le soleil descend derrière les crêtes. Deux cabines rouges traversent le
massif au-dessus des sapins, du clocher et des chalets. « Dernière benne »
accompagne la scène sur les trois voix du YM.

## Lancement

Sur la disquette [Scrolling](../SCROLLING.md), la touche **4** lance Givre.
Espace ramène au menu. La version autonome démarre par AUTO et Espace
rend la main au système.

Depuis `neostmegademo2`, exécuter `./givre/build.sh` avec Ruby, vasm 68000
et mtools. Le script produit `out/GIVRE.PRG` et `out/Givre.st` (720 Kio).
Monter une copie de la disquette dans une configuration ST ou STE de 1 Mio
en couleurs, avec un TOS PAL. Le calcul des décalages précède l’affichage.

## Défilement

| Élément | Trames par pixel | Sens |
| --- | ---: | --- |
| Cimes et ciel | 12 | Gauche |
| Pylône | 8 | Gauche |
| Cabines | 4 | Droite |
| Bosquets de sapins | 4 | Gauche |
| Village | 2 | Gauche |
| Barrière | 1 | Gauche |

Le programme compose les 124 lignes du paysage supérieur dans un tampon
et les transfère ensemble toutes les quatre trames. La neige continue de
tomber entre deux transferts. Pour effacer les flocons qui se chevauchent,
le programme restaure les pixels en ordre inverse du dessin. Les gros
flocons occupent deux lignes. Le village est redessiné avec sa propre
neige toutes les deux trames.

## Contrôle de cadence

Lancer `./givre/verify.sh` après la construction. Le test utilise
`../build/neost-headless`, les TOS UK 1.04 et 1.62 locaux et une copie de
l’image autonome. Il supprime ses captures après chaque machine. Prévoir
environ 87 Mo temporaires.

Sur ST et STE émulés, le contrôle observe **20 pas des cimes, 120 du village
et 240 de la barrière** en 240 intervalles. Il compare deux images de suite
aux lignes 37, 153 et 185, puis vérifie la régularité des pas détectés.
La comparaison majoritaire tolère le passage des flocons. Elle ne mesure
ni les cabines ni chaque flocon individuellement. La vérification sur un
Atari physique reste à faire.
