# Valbrume — Megademo II

Tableau autonome pour ST et STE 1 Mo, écran couleur PAL 320 × 200, 16 couleurs.
La disquette démarre par AUTO. Espace rend la main au système.
Les dessins et la gigue « La porte d’ambre » sont originaux.

Depuis le répertoire neostmegademo2, avec Ruby, vasm 68000 et mtools installés, exécuter `./valbrume/build.sh`.
Le script produit `out/VALBRUME.PRG` et `out/Valbrume.st` (720 Kio).
Monter une copie de la disquette. La préparation des décalages au démarrage
prend plusieurs secondes.

## Défilement

| Plan | Trames par pixel |
| --- | ---: |
| Nuages hauts | 72 |
| Nuages bas | 48 |
| Sommets | 24 |
| Forêt | 12 |
| Château et ruine | 4 |
| Village et talus | 2 |
| Pont | 2 |
| Berge | 1 puis 2 |
| Muret et brasero | 1 |

La lune reste fixe. La nef et les corbeaux naviguent en sens inverse.
Les reflets sont prélevés sur le pont et les maisons toutes les deux trames.
Le 68000 compose le lointain en trois étapes et le publie à la quatrième
trame. Les vingt premières lignes du village utilisent des masques à seize
décalages pour laisser voir la falaise et la forêt entre les maisons.
Les talus couvrent toute la largeur dans les vingt lignes suivantes.
Le village et le pont partagent la même vitesse et sont mis à jour sur
des trames alternées. La brume sous les arches est peinte dans le pont.

## Vérification

Après construction, lancer `./valbrume/verify.sh` avec neost-headless et
les TOS 1.04 et 1.62 UK locaux. Prévoir environ 1,3 Go temporaires pour les
captures. Le script indique le répertoire de travail.
Sur 792 intervalles dans NeoST, les deux modèles ont donné 198 mises à jour
du lointain, 396 pas du village, 396 du pont, 528 de la berge et 792 du
muret. Le contrôle suit aussi les trois fenêtres du donjon tant qu’elles
sont visibles ensemble. Les 34 pas mesurés sur ST et 159 sur STE font
chacun un pixel, espacés de quatre trames. Le chargement commence à
des instants différents selon le TOS. Ces mesures portent sur les pixels affichés en émulation. La machine
physique reste à tester.
