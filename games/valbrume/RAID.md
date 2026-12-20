# Valbrume — Le raid des gobelins

La RC16 se concentre sur le premier disque, **The Goblin Raid**, pour ST et STE couleur avec 1 Mio. Depuis la racine, `make valbrume-i` génère `out/Continent.st` et sa copie `out/Raid.st` dans le dossier du jeu. `make run-valbrume-i` démarre le même épisode par GEMDOS. Le TOS détermine la fréquence vidéo. Les entrées et les actions suivent les tops à 50 ou 60 Hz.

Voir [le guide de la RC16](SERMENTS.md) pour les commandes, les modes, les runes et la sauvegarde. Les sections historiques sur les autres actes et leurs mesures restent disponibles pour les anciennes versions.

## Le matin du raid

Bram et la princesse Eira doivent se marier au crépuscule. À la forge,
ils ont une façon bien à eux de se dire « je suis là ». Trois petits coups
de marteau suffisent, même quand le feu couvre leurs voix.

Le matin des noces, Bram ouvre la porte de son moulin et rejoint Eira.
Au-delà des blés et des sapins, le soleil éclaire les tours de Valbrume
dans la brume. La mer se devine derrière la ville. Eira lève le poignet
et frappe trois fois ses bracelets. Le gros plan reprend son visage
de l’écran de titre. Une étoile marque le contact à chaque tintement.
Trois cœurs se posent entre les amoureux avant l’arrivée de la patrouille.

Deux gobelins renversent Bram. Ils passent la corde autour d’Eira,
serrent le nœud, lui attachent les chevilles et la soulèvent ensemble
pour l’emporter sur leurs épaules. Deux traînards s'arrêtent pour se
moquer du nain et vendent la mèche. Le roi a besoin du talent de
forgeronne d'Eira pour équiper son armée. Lorsque Bram se relève,
les deux bavards détalent à travers les champs en direction de Valbrume.

La disquette et le lancement rapide `raid/dev.sh` jouent le prologue
une seule fois. Feu ou Ctrl passe au titre. Relâcher puis appuyer de
nouveau pour ouvrir le menu. [Voir le signal d’Eira dans NeoST](../../docs/valbrume-rc16.png).

Les 424 poses durent quatre tops chacune, soit 33,92 secondes à 50 Hz
ou 28,27 secondes à 60 Hz. Le décor, le médaillon et les listes de
dessin occupent provisoirement les décalages du village, des berges et
des arches. Pendant le film, les deux dernières pages vidéo accueillent
les listes. Le dictionnaire des masques est commun à toutes les poses.
À la fin du film ou en cas de passage anticipé, le 68000 charge VAL.PAK
et génère les décalages avant d’afficher le titre. Le binaire de
développement `out/AVENTURE.PRG` suit ce parcours, tandis que
`out/RAID.PRG` garde l’entrée directe au titre pour les bancs de mesure.

## Du menu au titre

Dans le menu, **Title Screen** ou **Échap** réaffiche le titre sans rejouer
le prologue. Depuis les quais, le jeu relit les décors de la vallée et
conserve le niveau choisi, les niveaux ouverts et les réglages. Après une
partie, la visite peut demander une lecture supplémentaire de VAL.PAK
pour réinstaller ses images dans les pages vidéo libérées.

## Choisir la difficulté

Au titre, **Feu**, **Ctrl** ou **Entrée** ouvre le menu. Haut et bas déplacent le curseur. Sur **Difficulty**, gauche et droite changent de difficulté. Sur **Level**, les mêmes directions sélectionnent un niveau débloqué. Valider sur **Start Game** ou **Level**. Pour un entraînement sans enjeu, choisir **Combat School**.

| Mode | Soins entre les vagues | Parade | Protection après blessure | Vie au début de chaque boss |
| --- | --- | --- | --- | --- |
| EASY | 2 gemmes | 9 tops | 1,30 s | 8 gemmes |
| NORMAL (par défaut) | 1 gemme | 6 tops | 0,84 s | 8 gemmes |
| HARD | Aucun | 4 tops | 0,60 s | 6 gemmes |

Un top PAL dure 20 ms. Les soins sont plafonnés à huit gemmes.
Une partie comprend trois reprises en plus de la jauge courante. Une reprise restaure le score et les cristaux de l'entrée dans la vague ou dans le duel. L'épuisement des reprises suivi d'un nouveau KO déclenche le panneau **Game Over** puis le menu. Un bouton resté enfoncé ne valide pas le choix suivant.

## Jouer

Au titre, D ou 30 secondes sans commande lancent la démo des paysages. Son compteur attend 1 500 tops en PAL et 1 800 en NTSC. Une direction revient au titre et Feu ouvre le menu. Pour affronter le roi en entraînement, choisir le mode **King Duel**. Les trois dialogues dans la vallée suspendent les combats pendant 200 tops chacun. Feu permet de les passer.

Hors de portée, le nain range son marteau. Après quatre secondes sans commande,
il se tourne vers le joueur et le salue. Toute commande interrompt le geste.
Une fois le bouclier sorti, relâcher la direction arrière et garder Feu.
Haut protège la tête, Bas les jambes et le neutre le torse. Gauche ou droite
retourne Bram sans ranger le bouclier. Les diagonales changent le côté et
la hauteur en même temps.
Relâcher Feu le range sans frapper. Une attaque dans le dos reste dangereuse.

Après sa chute, suivre la flèche vers la droite. Il faut faire avancer
la caméra de 92 pixels pour déclencher chaque nouvelle embuscade.
Chaque étape comprend cinq vagues. Dans les champs, la forêt, sur les ponts et en ville, jusqu’à quatre gobelins entrent progressivement par les bords. Deux attaques peuvent être armées en même temps. Le jeu espace les contacts d’au moins douze tops. Les archers portent uniquement un arc et cèdent au premier coup. Une flèche se bloque à hauteur de poitrine, face au tireur. Elle tombe ensuite hors de l’écran. Sur une parade précise, relâcher Feu en poussant vers l’archer pour bondir, puis frapper en vol.

Le premier adversaire vaincu de la vague laisse une fiole. Rouge, elle rend trois points jusqu’au plafond de huit. Bleue, elle ajoute un cristal sur les trois possibles. **M** ou Bas seul suivi d’arrière + Feu lance le marteau céleste. Une, trois ou cinq colonnes de foudre accompagnent son impact. Les ennemis ayant achevé leur entrée perdent deux, quatre ou six points selon la réserve. Le roi en perd deux, trois ou quatre.

| Geste du gobelin | Délai avant le choc à 50 Hz | Réponse possible |
| --- | --- | --- |
| Revers haut | 12 tops, 240 ms | Garde haute, ramper ou coup de pied bas |
| Estoc | 16 tops, 320 ms | Garde médiane ou saut |
| Balayage | 24 tops, 480 ms | Garde basse ou saut |
| Frappe lourde | 34 tops, 680 ms | Interrompre ou lever le bouclier, puis riposter |

Le gobelin fixe sa direction en armant. La frappe lourde coûte deux
cœurs et laisse 28 tops entre le contact et la fin de la récupération.
Une gerbe en trois phases marque le contact pendant neuf tops. Elle est
blanche sur le bouclier, rouge sur Bram et dorée sur l’adversaire.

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
| Remontant | Haut + Feu | ↑ + Ctrl |
| Coup de pied vers le bas | Bas + Feu | ↓ + Ctrl |
| Coup d'épaule | Feu pendant la course | Ctrl pendant la course |
| Frappe chargée | Maintenir Feu au neutre, relâcher | Maintenir puis relâcher Ctrl |
| Bouclier frontal | Charger au neutre, tirer en arrière puis maintenir Feu | Ctrl puis flèche arrière, garder Ctrl enfoncé |
| Parade de dernière seconde | Bas juste avant la lame | Flèche bas |
| Esquive basse ou retrait | Avant puis bas-avant, ou deux fois arrière | Même geste avec les flèches |
| Saut, rebond | Haut, retomber sur le casque | Flèche haut |
| Frappe plongeante | Feu en vol | Ctrl en vol |
| Boule de forge | Charger puis pousser vers l'avant et relâcher | Espace |
| Niveau suivant après victoire ou revanche après défaite | Relâcher puis presser Feu | Ctrl |
| Marteau céleste | Bas, puis arrière + Feu | M |
| Revenir au menu | | Échap |
| Sauver et quitter | Choisir Quit et valider | Choisir Quit et valider |

Pendant le saut, Feu engage le marteau dans le sens où regarde Bram.
La pose du sommet est commune aux deux animations. En descente, le jeu
rejoint la phase du geste la plus proche. La réception termine l’arc.
La tête du marteau détermine le contact aux poses 4 et 5 (indexées à
partir de zéro). Le coup inflige quatre points avant les modificateurs
et enlève quatre points de garde au roi. Un seul choc par saut.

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

Dans le I, Bram poursuit les gobelins dans les champs, la forêt, les ponts
et la ville. Après la défaite du roi, relâcher Feu et appuyer à nouveau
pour rejoindre les quais. Le port devient alors sélectionnable dans **Level**.

Bram reconnaît Eira sur le bateau gobelin. Trois coups lui parviennent
depuis le large. Il doit se frayer un chemin jusqu’à son propre bateau.
Les boucaniers viennent de droite et les crabes de gauche. Bas + Feu
inflige quatre dégâts au crabe à portée de marteau. Le coup haut
passe au-dessus de sa carapace. Le départ de Bram conclut le I.

## Archives des anciens parcours

Le II commence en pleine mer. Après 320 tops PAL de navigation tranquille,
le Kraken de Fer attaque. À mi-vie, sauter les ondes ou les traverser
avec une esquive.

## Les Mines de Cendre

Après la victoire sur le Kraken, relâcher Feu et appuyer à nouveau pour
débarquer dans la ville portuaire des îles. La prairie et la montagne
mènent aux anciennes mines naines envahies par les gobelins.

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

Sur disquette, `AUTO/BRAM.PRG` affiche le blason, Bram et Eira devant le moulin, la disquette et le message d’attente pendant les lectures de `RAID.PRG`. L’exécutable de lancement occupe 25 053 octets. L’écran de 320 × 200 comprend un cartouche entre les colonnes 98 et 221. Le sous-titre avec son ombre occupe les colonnes 101 à 218. Le même blason figure au titre animé.

Pour les lectures suivantes, l’écran TOS montre le prochain paysage. Le jeu conserve les trois ciels nécessaires au retour depuis les quais. Après ce retour, le lanceur réinstalle la banque du val, la progression et les réglages sans rejouer le prologue. Aucune lecture disquette n’interrompt les combats.

### Les quais

Dans la démo, les cordages défilent deux fois plus vite que le clapot.
Le masque de chaque frise découvre les reflets du plan précédent.
Pendant le combat et les deux départs, les mâts et les haubans laissent
voir les remparts. Au loin, [Eira répond par trois éclats de bracelet](../../docs/valbrume-port-rc16.png).
Bram remporte les cinq vagues du port et part à sa poursuite.

### Historique de la compression

[GodPack](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/PACKER/GODPACKP.C)
de Reservoir Gods enchaîne RLE et LZ77b. Sur la banque de Bram de la RC3.1,
un essai RLE avant RaidPack ne gagnait que 16 octets sur les 103 550 octets
de motifs. La RC4 trie les motifs similaires séparément dans chaque groupe
de résidence, réindexe les lignes et range les octets par colonnes avant
RaidPack. Le 68000 rétablit les mots dans leur ordre de lecture en utilisant
les pages vidéo encore libres, puis reconstruit 36 000 octets de reflets
à partir des 3 600 premiers blocs. Aucun travail supplémentaire en combat.

À contenu identique, la réorganisation ramène le PRG comprimé de 468 796
à 440 462 octets et le démarrage de 2 769 à 2 659 VBL sur ST émulé.
Le test `ruby animations/hybrid/check.rb` compare chaque référence de
motif et la résidence des miroirs à la banque de développement.

Pour changer de niveau, le jeu rend le contrôle au TOS et réemploie les
pages vidéo comme tampon de 128 000 octets. Après le secteur d’index,
les blocs comprimés sont contigus dans chaque lot. Seule la fin du lot
est alignée sur 512 octets. Le port demande deux lectures de données,
la mer et les Mines une chacune. Chaque bloc conserve sa somme de contrôle et ses limites
de sortie. Utiliser les archives de la même version à côté du PRG, y
compris en lancement rapide. Les combats ne lisent pas la disquette.

Mesures NeoST ST 1 Mio, TOS 1.04, PAL 50 Hz, sans accélération du lecteur.
`ruby raid/chargements.rb [disquette.st]` mesure les changements de vecteur
VBL. Le démarrage inclut le TOS. Les transitions vont du retour au TOS
à la reprise du jeu depuis les raccourcis du titre.

| Étape | RC2 | RC4 | Gain |
| --- | ---: | ---: | ---: |
| Démarrage jusqu’au prologue | 54,80 s | 53,18 s | 81 VBL |
| Port | 20,98 s | 18,68 s | 115 VBL |
| Mines | 12,68 s | 10,38 s | 115 VBL |

Le PRG comprimé passe de 493 286 à 440 462 octets, le port de 140 800 à
137 216 et les Mines de 66 048 à 62 976. Le gain net sur la disquette,
lanceur et arrondis du système de fichiers compris, atteint 49 152 octets.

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
acte. Sur le premier disque, PORT.PAK (format VBP9) la remplace au
chargement des quais.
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
suivante 500 et le roi 2 000. Une sonnerie indique la pleine charge à
48 tops. La boule de forge inflige alors cinq dégâts. À partir de la
troisième vague, certains gobelins se jettent sur le nain pour allonger
leur portée. Les deux dernières vagues ajoutent des feintes.

### Record et difficulté

**Échap** rend la main au menu. **Quit** écrit le meilleur score, la difficulté et le plus haut niveau de Story ouvert sur une copie inscriptible. En lancement rapide avec `make run-valbrume-i`, les sauvegardes restent dans `.local/raid/continent/`. Quitter directement NeoST risque de perdre la progression de la session.

[Le code 68000](raid/asm/record.i) lit VALBRM1.SAV et VALBRM2.SAV au lancement. Les écritures ont lieu en mode utilisateur hors du combat. La version 3 ajoute le niveau atteint sur un mot à l’octet 26, puis le CRC32 IEEE à l’octet 28. Les profils V1 de 20 octets, V2 de 30 octets et V3 de 32 octets sont lus en ordre Motorola. Une sauvegarde antérieure valide reste disponible pendant l’écriture suivante. Une signature inconnue bloque toute réécriture.

### Commandes

Le port joystick mémorise une pression brève entre deux lectures.
La fin des gestes accepte une frappe anticipée et le combo au neutre
peut conserver ses deux coups suivants. La touche de direction est prise
en compte dès la pression. Les bruitages YM2149 empruntent temporairement
la voix C de la musique.

## Vérifier

Depuis la racine, `make test-valbrume-i` lance les contrôles du disque I. Les scripts `raid/manette.rb` et `raid/patrouilles.rb` vérifient les gestes et les rencontres. `raid/aventure.rb` couvre les reprises, l’école, les fioles, le retour au menu et les profils. `raid/campagne_i.rb` rejoue toute la campagne en Normal par la manette sur ST PAL. `raid/disquette.rb` démarre le disque sur ST et STE en PAL et en NTSC. `raid/voyage.rb` vérifie la démo, les changements de plan et le générique du port sur une copie du disque.

Les raccords des maisons et des berges sont lus circulairement. Le village
est conservé sur chaque page tant que la caméra reste fixe et que le héros
n'y a pas sauté. Le bandeau suit les changements de vie et de vague.
La marche des gobelins associe la pose au décalage sur deux pixels.
Les quatre attaques ont chacune quatre poses et deux décalages par sens.
Le jeu arrondit alors l'abscisse au multiple de huit le plus proche.
La teinte verte
de la peau utilise l'entrée de palette des reflets, variable pendant le combat du roi dans le
raid. Les flammes gardent leur cycle de couleurs.

## Le Roi Gobelin

Après la cinquième vague de la ville, la caméra se fixe et Bram commence le duel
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
| Masse levée | Écrasement, deux cœurs | Garde haute ou contre |
| Arme près du sol | Balayage | Garde basse ou saut |
| Torse en avant | Charge | Garde médiane ou esquive |
| Masse qui remonte | Seconde frappe | Garder le bouclier haut |
| Genou levé | Coup de botte | Garde médiane ou recul |
| Masse abattue devant lui | Onde au sol | Garde basse ou saut |
| Hache ramenée en arrière | Lancer | Lever le bouclier |
| Arme suspendue | Feinte | Garde haute ou contre à la descente |

Le test `CAMPAGNE=1 ruby raid/epreuve.rb` joue la campagne réunie dans les trois difficultés sur ST.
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

## Partie de référence des versions précédentes

La vidéo locale `../../media/valbrume/Valbrume.mp4` montre les cinq vagues et la victoire sur le roi avant cet ajustement
avec la musique et les bruitages du ST dans NeoST. Le score à battre
est de 9 750 points. Le parcours de test vérifie aussi la parade et
la riposte foudroyante dans un essai séparé.

Pour mesurer le débit de la partie entière, lancer
`MESURE=1 ./raid/verify.sh`. Le détail est dans `raid/BANC.md`.
Pour reproduire le parcours des Mines au joystick 1 émulé, lancer
`ruby raid/epreuve.rb`. La capture existante est dans `../../media/valbrume/Mines.mp4`. Ajouter `FILM=out/Mines.mp4` devant la commande
pour enregistrer le parcours ST avec le son du jeu (FFmpeg requis).

La RC4 laisse 76 800 octets libres avant les sauvegardes. Dans
`salle/banques.rb`, `pose_raid?` écarte 74 poses de la banque de campagne.
Leurs indices restent valides et renvoient à la garde. La salle conserve
les 560 poses originales. Les banques du
port et des Mines utilisent la compression différée de RaidPack. Une fois
le titre quitté, le pont réutilise les 10 240 octets du logo en fin de DATA
puis la zone contiguë en BSS. Les tirs des Mines suivent leurs deux caches
de silhouettes dans la banque de la horde. Sur 1 Mo, préférer
un démarrage sans accessoires résidents pour conserver assez de RAM.

### Cadence visuelle PAL

La capture locale `../../media/valbrume/Valbrume-RC14.mp4` montre les
combats dans les champs, les ponts puis leur passage en démo. Le sol
avance d’un pixel par trame dans cette démo, les arches d’un pixel toutes
les deux trames. Le ciel et les plans les plus lointains restent fixes.

Pour mesurer les combats, lancer `ruby raid/course.rb` pour le continent
et `ruby raid/epreuve.rb` pour les îles. Le [banc](raid/BANC.md) distingue
les changements de page vidéo et les changements visibles, car Bram peut
tenir une pose pendant plusieurs trames ou marquer une pause à l’impact.

Sur le titre, le sol progresse d’un pixel par VBL. La course change de pose tous les deux pixels. Le nain est aligné sur un groupe de 16 pixels pour utiliser le dessin direct. En jeu, la garde respire sur 128 tops et la pleine extension arrive au 17e top de charge. Le seuil du coup lourd reste à 10. Les quatre poses de réception durent deux tops chacune et une nouvelle commande peut les interrompre.
