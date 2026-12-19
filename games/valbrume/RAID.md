# Valbrume — Le raid des gobelins

Sur ST et STE couleur de 1 Mo, lancer `./raid/dev.sh` pour jouer dans
NeoST via le disque C temporaire. Pour la disquette, `./raid/build.sh`
produit `out/Raid.st` avec `AUTO/RAID.PRG` comprimé,
`PORT.PAK` et `MINES.PAK` à la racine. La promenade solo reste
accessible dans `out/Route.st`.

## Jouer

Feu ou Ctrl lance la partie. Le premier gobelin attaque de face.
Après sa chute, suivre la flèche vers la droite. Il faut faire avancer
la caméra de 92 pixels pour déclencher chaque nouvelle embuscade.
Les quatre suivantes opposent deux gobelins au nain sur une seule ligne.
Les huit gemmes orange représentent la vie du nain. Les vertes indiquent
celle de l'adversaire vivant le plus proche. La garde se tourne vers lui
à moins de 69 pixels. Le nain clignote pendant sa brève protection
après une blessure.

| Action | Joystick | Clavier |
| --- | --- | --- |
| Avancer, courir | Maintenir une direction | Flèches |
| Enchaîner trois coups | Trois impulsions de Feu au neutre | Ctrl |
| Coup haut ou bas | Haut ou bas avec Feu | Flèche et Ctrl |
| Coup d'épaule | Feu pendant la course | Ctrl pendant la course |
| Frappe chargée | Maintenir Feu au neutre, relâcher | Maintenir puis relâcher Ctrl |
| Parade de dernière seconde | Bas juste avant la lame | Flèche bas |
| Esquive | Double impulsion latérale | Deux appuis sur la même flèche |
| Saut, rebond | Haut, retomber sur le casque | Flèche haut |
| Frappe plongeante | Feu en vol | Ctrl en vol |
| Boule de forge | Charger puis pousser vers l'avant et relâcher | Espace |
| Niveau suivant après victoire ou revanche après défaite | Relâcher puis presser Feu | Ctrl |
| Quitter | | Échap |

## La Forteresse des Marées

Au titre, Feu commence à Valbrume. Droite + Feu lance directement
le port (flèche droite + Ctrl au clavier). Après la défaite du roi,
Feu permet de rejoindre le port en gardant son score. Relâcher le
bouton entre les deux combats. La revanche après une défaite repart
dans le niveau en cours. Pour revenir au début depuis le port, quitter
avec Échap et relancer.

Les boucaniers viennent de droite et les crabes de gauche. Bas + Feu
inflige quatre dégâts au crabe à portée de marteau. Le coup haut
passe au-dessus de sa carapace. Le Kraken de Fer garde le dernier quai.
Son œil cligne, sa queue ondule et son bras frappe le ponton. À mi-vie,
sauter les ondes ou les traverser avec une esquive.

## Les Mines de Cendre

Après la victoire sur le Kraken, relâcher Feu et appuyer à nouveau pour
descendre aux Mines avec son score. Au titre, Gauche + Feu lance directement
le troisième acte (flèche gauche + Ctrl). Après la victoire finale,
Feu relance les Mines.

| Adversaire | Tactique |
| --- | --- |
| Kobold | Bas + Feu le touche même pendant son esquive. Sauter sa lame. |
| Chauve-souris | Haut + Feu quand elle descend à portée. Se baisser pendant le piqué. |
| Renégat | Charger Feu au neutre au moins dix pas, puis lâcher face au bouclier. Un saut dans son dos permet de frapper sans charger. |
| Salamandre | Sauter la boule de feu et avancer pendant son repli. Viser bas. |
| Golem | Profiter de son armé lent. Le choc coûte deux gemmes. Les fissures révèlent les dégâts. |
| Artificier | Se tourner vers la bombe et frapper au marteau avant le contact pour la renvoyer. |

Le Gardien du Creuset ouvre son foyer entre deux frappes. S'approcher
pendant le repos, enchaîner les coups puis esquiver ou sauter quand les
pistons se lèvent. À mi-vie, les poings déclenchent une onde au sol.
Ses 28 calques comprennent les sections de la cuirasse, les poings, le
foyer, les fractures, les débris et l'explosion.

## Chargement

Les deux archives sont nécessaires aussi en lancement rapide, à côté
du PRG brut. Sur disquette, le premier programme se déplie sur place
et applique ses relogements. Pour changer de niveau, le jeu rend le
contrôle au TOS, réemploie les pages vidéo pour lire les blocs de chaque acte
alignés sur des secteurs de 512 octets et restaure le joystick après le
chargement. Chaque acte réutilise en RAM les zones du village, des combattants
et du roi. Un seul décor réside en mémoire. Les combats
ne font aucune lecture sur disque.

## Jouer pour le record

Trois touches réussies avec moins d'une seconde entre deux impacts
rapportent 100, 200 puis 300 points. La troisième invoque la foudre,
ajoute deux dégâts et interrompt l'autre gobelin à proximité.
Un coup reçu brise la série. Pendant les six premiers tops de Bas,
le nain au repos peut parer une lame. Garder Bas jusqu'au contact,
puis relâcher et riposter dans les 45 tops. La parade rapporte 250 points
et prépare directement la foudre. Le roi impose de sauter ou d'esquiver.

Un gobelin vaincu vaut 250 points, un passage sans blessure vers la vague
suivante 500 et le roi 2 000. Le record reste en mémoire entre les parties
jusqu'à la sortie du programme. Une sonnerie indique la pleine charge à
48 tops. La boule de forge inflige alors cinq dégâts. À partir de la
troisième vague, le gobelin de gauche attaque de plus loin en se jetant
sur le nain. Le ciel passe du jour au crépuscule puis à la nuit.

Le port joystick mémorise une pression brève entre deux lectures.
La fin des gestes accepte une frappe anticipée et le combo au neutre
peut conserver ses deux coups suivants. La touche de direction est prise
en compte dès la pression. Les bruitages YM2149 empruntent temporairement
la voix C de la musique.

## Vérifier

Après compilation, `ruby raid/manette.rb` teste le joystick seul sur ST et STE.
`./raid/verify.sh` rejoue les entrées sur les deux
machines dans NeoST sans interface. Le test lit les numéros de vague et
messages dans les captures toutes les douze trames. Les deux parcours
couvrent ensemble la victoire, la défaite et la relance. Les timings sont
calés sur TOS 1.04 et 1.62. Un changement de cadence peut demander de
recaler les entrées. Le dossier temporaire est nettoyé automatiquement.
Passer un répertoire dédié en argument pour garder les captures.

Les raccords des maisons et des berges sont lus circulairement. Le village
est conservé sur chaque page tant que la caméra reste fixe et que le héros
n'y a pas sauté. Le bandeau suit les changements de vie et de vague.
La marche des gobelins associe la pose au décalage sur deux pixels.
Les autres poses sont précalculées tous les quatre pixels. La teinte verte
de la peau utilise l'entrée de palette des reflets, variable pendant le combat du roi dans le
raid. Les flammes gardent leur cycle de couleurs.

## Le Roi Gobelin

Chaque passage vers la vague suivante rend une gemme, jusqu'à huit.
Après la cinquième vague, la vie du nain est restaurée et la caméra
se fixe. Le roi a vingt points de vie. Chaque gemme verte en représente
quatre. Quand il arme sa masse, s'éloigner ou esquiver. À mi-vie,
il devient rouge et ses impacts envoient une onde de feu au sol.
Sauter au-dessus ou la traverser pendant une esquive. En furie, le roi
attend 40 pas de jeu (0,8 s) après le retour de sa masse avant de réarmer.
Cela laisse 24 pas de plus pour riposter qu'auparavant.

La nouvelle charge du nain passe par les poses d'armé du marteau.
Le bras s'étend sur les quatre poses de frappe. Le centre du fer
utilisé par les collisions reste synchronisé avec le dessin.

## Moteur du raid

- La VBL incrémente un compteur indépendant de la musique. La boucle
  traite les pas en attente avant de produire une nouvelle image.
- Une page stable restaure les empreintes des acteurs, de l'orbe
  et de l'onde. Le défilement renouvelle les bandes du décor.
- Les gobelins ont deux flux de blocs, opaques et masqués. Le nain
  garde en mémoire sa dernière pose décalée. Les pièces du roi sont
  compilées en instructions de dessin directes par `raid/roi.rb`.
- Les deux banques sont embarquées dans le PRG. Les index et motifs de
  la horde sont permutés sur place avec les articulations et intervalles
  du roi. La permutation inverse prépare la revanche sans relecture de
  disquette et libère les 15 360 octets de l'ancienne zone de travail.
- La palette anime les flammes, la furie et les impacts. L'eau et
  les gemmes partagent le vert de la peau, y compris ses variations.
- `raid/BANC.md` détaille les mesures et la commande du banc.
  Le moteur est commun au ST et au STE. Les extensions matérielles
  particulières au STE ne sont pas utilisées.

## Dernier coup

Le nain et les gobelins partagent une trajectoire de 44 pas, avec dix
poses chacun. Le recul suit la direction du coup. Les corps passent
devant le parapet et le rendu borne le dessin et la restauration au bas
de la page. Le dernier gobelin finit sa chute avant l'entrée du roi.
Quand le roi tombe, la couronne rebondit et le gobelin est éjecté de
l'armure. Les messages de fin attendent la sortie des personnages.

Le générateur `raid/chute.rb` produit le dictionnaire des poses et
la trajectoire. `out/Cabrioles.gif` montre les trois séquences capturées
dans NeoST.

## Partie de référence

`out/Valbrume.mp4` montre les cinq vagues et la victoire sur le roi avant cet ajustement
avec la musique et les bruitages du ST dans NeoST. Le score à battre
est de 9 750 points. Le parcours de test vérifie aussi la parade et
la riposte foudroyante dans un essai séparé.

Pour mesurer le débit de la partie entière, lancer
`MESURE=1 ./raid/verify.sh`. Le détail est dans `raid/BANC.md`.
Pour reproduire le parcours des Mines au joystick 1 émulé, lancer
`ruby raid/epreuve.rb`. Ajouter `FILM=out/Mines.mp4` devant la commande
pour enregistrer le parcours ST avec le son du jeu (FFmpeg requis).

La disquette à trois niveaux laisse 176 128 octets libres. Sur 1 Mo, préférer
un démarrage sans accessoires résidents pour conserver assez de RAM.
