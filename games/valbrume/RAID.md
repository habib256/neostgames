# Valbrume — Le raid des gobelins

Sur ST et STE couleur de 1 Mo, lancer `./raid/dev.sh` pour jouer dans
NeoST via le disque C temporaire. Pour la disquette, `./raid/build.sh`
produit `out/Raid.st` avec `AUTO/RAID.PRG` comprimé,
`PORT.PAK` et `MINES.PAK` à la racine. La promenade solo reste
accessible dans `out/Route.st`.

## Le matin du raid

Bram et la princesse Eira doivent se marier au crépuscule. À la forge,
ils ont une façon bien à eux de se dire « je suis là ». Trois petits coups
de marteau suffisent, même quand le feu couvre leurs voix.

Le matin des noces, les hommes du Roi Gobelin surgissent sur le chemin.
Ils renversent Bram et emportent Eira. « Bram, écoute ! » Les trois coups
retentissent. Deux traînards s'arrêtent pour se moquer du nain et vendent
la mèche. Le roi a besoin du talent de forgeronne d'Eira pour équiper son
armée. Lorsque Bram se relève, les deux bavards détalent à travers les
champs en direction de Valbrume.

La disquette et le lancement rapide `raid/dev.sh` jouent le prologue
une seule fois. Feu ou Ctrl passe au titre. Relâcher puis appuyer de
nouveau pour jouer. La capture locale avec son est dans `media/valbrume/trois-coups.mp4` à la racine du dépôt.

Le montage dure 361 poses de quatre tops PAL, soit 28,88 secondes.
Les masques, la vallée et les listes de dessin occupent les 151 200
octets des quinze décalages du décor avant leur calcul. Pendant le film,
les deux dernières pages vidéo accueillent les listes. À la fin du film
ou en cas de passage anticipé, le 68000 génère les décalages avant
d’afficher le titre. Le binaire de développement `out/AVENTURE.PRG`
suit ce parcours, tandis que `out/RAID.PRG` garde l’entrée directe
au titre pour les bancs de mesure.

## Choisir la difficulté

Au titre, appuyer sur **Bas** au joystick ou sur la **flèche bas** du clavier.
Le cartouche en haut à gauche passe de NORMAL à HARD, puis à EASY et revient
à NORMAL. Relâcher entre deux pressions. Feu ou Ctrl lance la partie au niveau
affiché. Le choix reste actif pendant les trois actes, y compris en accès direct.

| Mode | Soins entre les vagues | Parade | Protection après blessure | Vie au début de chaque boss |
| --- | --- | --- | --- | --- |
| EASY | 2 gemmes | 9 tops | 1,30 s | 8 gemmes |
| NORMAL (par défaut) | 1 gemme | 6 tops | 0,84 s | 8 gemmes |
| HARD | Aucun | 4 tops | 0,60 s | 6 gemmes |

Un top PAL dure 20 ms. Les soins sont plafonnés à huit gemmes.
En EASY, après une défaite contre un boss, relâcher puis presser Feu
pour reprendre le duel avec le score d'entrée dans l'arène. Le boss
retrouve toute sa vie. Dans les autres cas, une défaite renvoie au début
de l'acte en cours avec un score nul.

## Jouer

Sur l’écran titre, le héros poursuit les deux gobelins sur un chemin de terre.
Haut + Feu (ou flèche haut + Ctrl) mène directement au Roi Gobelin.
Feu ou Ctrl lance la partie. Le premier gobelin attaque de face.
Hors de portée, le nain range son marteau. Après quatre secondes sans commande,
il se tourne vers le joueur et le salue. Toute commande interrompt le geste.
Le bouclier protège du côté où le nain regarde au début de la charge.
Relâcher Feu le range sans frapper. Une attaque dans le dos reste dangereuse.

Après sa chute, suivre la flèche vers la droite. Il faut faire avancer
la caméra de 92 pixels pour déclencher chaque nouvelle embuscade.
Les quatre suivantes opposent deux gobelins au nain sur une seule ligne.
Les huit gemmes orange représentent la vie du nain. Les vertes indiquent
celle de l'adversaire vivant le plus proche. La garde se tourne vers lui
à moins de 69 pixels. Le nain clignote pendant sa brève protection
après une blessure.

| Action | Joystick | Clavier |
| --- | --- | --- |
| Marcher | Maintenir une direction | Flèches |
| Courir | Avant, neutre, avant maintenu | Deux appuis sur la flèche avant, maintenir le second |
| Estoc au poignard | Feu bref au neutre | Ctrl bref |
| Estoc haut, estoc bas, balayage | Trois impulsions de Feu au neutre | Ctrl |
| Coup haut ou bas | Haut ou bas avec Feu | Flèche et Ctrl |
| Coup d'épaule | Feu pendant la course | Ctrl pendant la course |
| Frappe chargée | Maintenir Feu au neutre, relâcher | Maintenir puis relâcher Ctrl |
| Bouclier frontal | Charger au neutre, tirer en arrière puis maintenir Feu | Ctrl puis flèche arrière, garder Ctrl enfoncé |
| Parade de dernière seconde | Bas juste avant la lame | Flèche bas |
| Esquive basse ou retrait | Avant puis bas-avant, ou deux fois arrière | Même geste avec les flèches |
| Saut, rebond | Haut, retomber sur le casque | Flèche haut |
| Frappe plongeante | Feu en vol | Ctrl en vol |
| Boule de forge | Charger puis pousser vers l'avant et relâcher | Espace |
| Niveau suivant après victoire ou revanche après défaite | Relâcher puis presser Feu | Ctrl |
| Quitter | | Échap |

Sur un appui bref, le nain ramène le poignard à la ceinture puis
fait une fente. La pointe parcourt 30 pixels. Le coup peut toucher
jusqu’à 64 pixels entre les deux personnages grâce aux 10 pixels de
projection du corps. Le nain reprend son appui après la frappe.

Au repos, Bram respire en huit poses de seize tops PAL (2,56 s par cycle).
Ses épaules montent avant le casque et la barbe, les bottes restent au sol.
Au bout de quatre secondes de repos, le nain se tourne vers le joueur
et le salue pendant 3,84 secondes. Toute commande interrompt le geste
immédiatement. Après le salut, il reprend son souffle et attend une nouvelle période de repos avant de saluer à nouveau.

## La Forteresse des Marées

Sur le pont, Bram trouve les ordres du roi. Eira a déjà pris la mer
pour les Mines de Cendre. Le Kraken doit empêcher quiconque de la suivre.
Après chaque victoire, le récit reste affiché jusqu'au prochain appui sur Feu.

Au titre, Feu commence à Valbrume. Droite + Feu lance directement
le port (flèche droite + Ctrl au clavier). Après la défaite du roi,
Feu permet de rejoindre le port en gardant son score. Relâcher le
bouton entre les deux combats. Pour revenir au début depuis le port, quitter
avec Échap et relancer.

Les boucaniers viennent de droite et les crabes de gauche. Bas + Feu
inflige quatre dégâts au crabe à portée de marteau. Le coup haut
passe au-dessus de sa carapace. Le Kraken de Fer garde le dernier quai.
Son œil cligne, sa queue ondule et son bras frappe le ponton. À mi-vie,
sauter les ondes ou les traverser avec une esquive.

## Les Mines de Cendre

Le Kraken vaincu, trois coups montent d'une conduite sous le quai.
Bram reconnaît le marteau d'Eira. Il frappe trois fois en réponse.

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

<details>
<summary>Après le dernier combat</summary>

Quand le Gardien s'effondre, Eira rejoint Bram. Elle a fondu le fer
du roi pour couler une cloche. Au crépuscule, le jour de leurs noces,
ils la font sonner trois fois. Tout Valbrume entend leur secret.

</details>

## Chargement

Les deux archives sont nécessaires aussi en lancement rapide, à côté
du PRG brut. Sur disquette, le premier programme se déplie sur place
et applique ses relogements. Pour changer de niveau, le jeu rend le
contrôle au TOS, réemploie les pages vidéo pour lire les blocs de chaque acte
alignés sur des secteurs de 512 octets et restaure le joystick après le
chargement. Chaque acte réutilise en RAM les zones du village, des combattants
et du roi. Un seul décor réside en mémoire. Les combats
ne font aucune lecture sur disque.

## Musique interactive

Le motif des trois coups ouvre le pont. Au port, la flûte répond aux
cordes pincées. Dans les Mines, une attaque à l’octave et une basse
syncopée évoquent les coups d’enclume.

À chaque temps, le jeu choisit un arrangement selon la situation.
Le délai maximal est de 24 trames PAL, soit 0,48 s à 125 noires par minute.
Les impacts et les trois coups d’Eira restent indépendants de ce tempo.

| Situation | Ce qu’on entend |
| --- | --- |
| Titre, prologue ou embuscade | Thème de l’acte sur 24 mesures |
| Vague terminée | Les percussions se taisent, le chant continue sur des cordes pincées |
| Deux gemmes ou moins en combat | La basse bat par paires |
| Entrée dans l’arène | Thème de huit mesures propre à chaque boss |
| Boss en furie ou Bram à deux gemmes ou moins dans l’arène | La basse double la cadence, les percussions se resserrent |
| Victoire | Les trois coups ouvrent une phrase ascendante de quatre mesures |
| Défaite | Une réponse descendante accompagne la chute et l’attente de la revanche |

Les gestes réussis ont leur propre rythme. Dès la double croche suivante
(120 ms au maximum), la voix B joue deux notes de cloche pour une parade,
quatre notes ascendantes pour le troisième coup d’une série ou quatre notes
descendantes pour une rupture de garde. Chaque note suit l’accord de sa
mesure. La rupture de garde est prioritaire, puis la série, puis la parade.
La basse continue et le bruitage de frappe reste immédiat sur la voix C.

Les trois variantes du thème d’acte partagent le même chant. Le duel
et la furie partagent aussi leur position dans la partition. Seul un
changement de forme relance la première mesure sur le prochain temps.

`raid/generators/partition.rb` regroupe les motifs identiques de six
trames. Les voix A (basse) et C (chant) partagent un dictionnaire.
La voix B porte les arpèges, les percussions et le mélangeur.
`raid/asm/partition.i` reconstitue les onze registres YM2149 à chaque VBL
avant les bruitages. La partition tient dans les 25 344 octets prévus par
acte. Les banques VBP4 et VBM4 la remplacent au chargement du décor.
Garder le PRG et les deux fichiers PAK de la même compilation.

Le test de campagne compare les registres capturés par NeoST à la
partition avant compression et contrôle les changements de temps.
Pendant un bruitage, il vérifie les voix A et B qui restent musicales.

## Jouer pour le record

Trois touches réussies avec moins d'une seconde entre deux impacts
rapportent 100, 200 puis 300 points. La troisième invoque la foudre,
ajoute deux dégâts et interrompt l'autre gobelin à proximité.
Un coup reçu brise la série. Pendant la fenêtre de parade,
le nain au repos peut parer une lame. Garder Bas jusqu'au contact,
puis relâcher et riposter dans les 45 tops. La parade rapporte 250 points
et prépare directement la foudre. Contre le roi, la parade déclenche une riposte immédiate.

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

Après la cinquième vague, la caméra se fixe et Bram commence le duel
avec six ou huit gemmes selon la difficulté. Le roi a vingt points de vie. Chaque gemme verte en représente
quatre. Approcher sous sa masse et frapper au poignard. Avant + Feu
permet ici de donner un coup d’épaule sans élan.

Les six petits segments sous THE KING représentent sa garde.
Une pointe en retire un, le coup d’épaule et le balayage deux,
une parade parfaite trois et le marteau chargé quatre.
Appuyer sur Bas juste avant l’impact et le maintenir déclenche
une riposte automatique. À distance, elle peut manquer sa cible.

Quand la garde cède, le roi tombe à genoux pendant deux secondes
de jeu. Maintenir Feu, puis relâcher pour asséner un coup de marteau
avec quatre dégâts supplémentaires et un éclair. Sa garde se reforme
au lever. Le roi change de séquence à douze points de vie, puis entre
en furie à cinq. Les rafales sont alors suivies de 65 tops de répit.

| Indice | Menace | Réponse |
| --- | --- | --- |
| Masse levée | Écrasement, deux cœurs | Esquiver ou contrer |
| Arme près du sol | Balayage | Sauter |
| Torse en avant | Charge | Esquiver |
| Masse qui remonte | Seconde frappe | Garder le bouclier |
| Genou levé | Coup de botte | Reculer |
| Masse abattue devant lui | Onde au sol | Sauter |
| Hache ramenée en arrière | Lancer | Lever le bouclier |
| Arme suspendue | Feinte | Attendre la descente pour contrer |

Le test `CAMPAGNE=1 ruby raid/epreuve.rb` joue les trois actes dans chaque mode sur ST.
Le duel direct vérifie aussi la victoire sans orbe, la rupture et le
blocage des huit attaques sur ST et STE.

## Moteur du raid

- La VBL incrémente un compteur indépendant de la musique. La boucle
  traite les pas en attente avant de produire une nouvelle image.
- Une page stable restaure les empreintes des acteurs, de l'orbe
  et de l'onde. Le défilement renouvelle les bandes du décor.
- Les gobelins ont deux flux de blocs, opaques et masqués. Le nain
  garde en mémoire sa dernière pose décalée. Les pièces du roi sont
  compilées en instructions de dessin directes par `raid/generators/roi.rb`.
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

Le générateur `raid/generators/chute.rb` produit le dictionnaire des poses et
la trajectoire. `out/Cabrioles.gif` montre les trois séquences capturées
dans NeoST.

## Partie de référence

La vidéo locale `../../media/valbrume/Valbrume.mp4` montre les cinq vagues et la victoire sur le roi avant cet ajustement
avec la musique et les bruitages du ST dans NeoST. Le score à battre
est de 9 750 points. Le parcours de test vérifie aussi la parade et
la riposte foudroyante dans un essai séparé.

Pour mesurer le débit de la partie entière, lancer
`MESURE=1 ./raid/verify.sh`. Le détail est dans `raid/BANC.md`.
Pour reproduire le parcours des Mines au joystick 1 émulé, lancer
`ruby raid/epreuve.rb`. La capture existante est dans `../../media/valbrume/Mines.mp4`. Ajouter `FILM=out/Mines.mp4` devant la commande
pour enregistrer le parcours ST avec le son du jeu (FFmpeg requis).

La disquette à trois niveaux laisse 152 576 octets libres. Sur 1 Mo, préférer
un démarrage sans accessoires résidents pour conserver assez de RAM.

### Cadence visuelle PAL

Sur le titre, le sol progresse d’un pixel par VBL. La course change de pose tous les deux pixels. Le nain est aligné sur un groupe de 16 pixels pour utiliser le dessin direct. En jeu, la garde respire sur 128 tops et la pleine extension arrive au 17e top de charge. Le seuil du coup lourd reste à 10. Les quatre poses de réception durent deux tops chacune et une nouvelle commande peut les interrompre.
