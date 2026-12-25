# La traversée de Valbrume

`out/Route.st` démarre une promenade jouable en solo sur ST ou STE couleur
de 1 Mo. Le nain marche sur le muret au premier plan. La caméra suit le
personnage au-delà des abscisses 130 et 189. Le paysage boucle dans les
deux sens. La musique de Valbrume continue à l’arrêt.

| Mouvement | Joystick | Clavier |
| --- | --- | --- |
| Marcher et courir | Maintenir pour marcher, doubler l’impulsion pour courir | Flèches, même geste |
| Sauter et corriger le vol | Haut puis direction | Flèches |
| Marcher baissé | Diagonale basse | Bas et direction |
| Esquive basse ou retrait | Avant puis bas-avant, ou deux fois arrière | Même geste avec les flèches |
| Frapper ou enchaîner | Feu bref au neutre | Ctrl |
| Coup haut ou bas | Haut ou bas avec Feu | Flèche et Ctrl |
| Marteau plongeant | Feu en vol | Ctrl en vol |
| Armer et frapper | Maintenir Feu au neutre puis relâcher | Maintenir Ctrl puis relâcher |
| Boule de forge | Maintenir Feu puis avancer et relâcher, ou X sur manette NeoST | Espace |
| Quitter | | Échap |

Le nain reprend la banque active de la salle, avec ses couleurs adaptées
à la palette de Valbrume. La posture signale la charge. Le menu des
gestes d’occasion, la jauge, l’échelle et le partenaire de combat restent
dans la salle. Les maisons, le pont et les braseros sont décoratifs.

## Construction et contrôle

Depuis `games/valbrume`, lancer `./traversee/build.sh` pour reconstruire
les dessins, les tables et le disque, ou `./traversee/dev.sh` pour lancer
aussi le PRG via un lecteur GEMDOS temporaire. Après construction,
`./traversee/verify.sh` teste sur les deux modèles émulés la garde, le
saut, l’orbe et le déplacement du muret dans les deux sens.

Le château et les montagnes restent fixes. La caméra fait défiler le
village au quart de sa vitesse, le pont à la moitié, la berge aux deux
tiers et le muret à pleine vitesse. Les bandes comportent seize décalages
précalculés. Quatre pages permettent de présenter les images à la VBL.
Les encres 9 et 15 animent l’eau et les lumières à des rythmes différents.

Sur le bord gauche du suivi, le dessin aligné lit les quatre blocs de
chaque ligne à rebours, comme dans le Raid. Un tampon de dix octets
suffit pour retourner les blocs absents de la banque miroir. Le rempart
avance de deux pixels à chacune des 64 puis 72 trames PAL mesurées dans
NeoST, sur ST et STE 1 Mo. Ce contrôle ne mesure pas toutes les actions.

| Mesure | Avant | Avec le dessin aligné à gauche |
| --- | ---: | ---: |
| PRG brut en octets | 697 584 | 697 974 |
| PRG comprimé en octets | 339 252 | 339 362 |
| TEXT + DATA + BSS en octets | 828 524 | 828 918 |
| Cycles moyens de la routine `Affiche` | 158 925 | 129 086 |
| Maximum observé en cycles | 163 196 | 133 132 |
| Images distinctes au retour sur 72 intervalles | 71 | 72 |

La trace ST PAL couvre les trames 664 à 683 du scénario de
`traversee/verify.sh`, interruptions comprises. On compte respectivement
18 et 20 appels complets entre l'entrée dans `Affiche` et le retour
à la boucle. Une trame PAL dure 160 256 cycles.
