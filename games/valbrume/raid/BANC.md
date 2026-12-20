# Banc de Valbrume

Pour le premier épisode, générer les banques avec `make valbrume-i` à la racine.
Depuis `games/valbrume`, lancer ensuite `VALBRUME_I=1 ruby raid/banc.rb`.
Le script utilise le même VASM, NeoST headless, mtools et
les ROM locales que le test du jeu. Il assemble dans un répertoire temporaire,
y installe un disque vide et un C isolé, et lit la trace au fil de l'eau.
Aucun fichier de jeu existant n'est monté en écriture.

Exemple pour étendre la recherche de limite sur 1040 ST

```sh
MACHINES=st SCENES=1 EXTRA="0 1 2 3 4 5" FRAMES=100 SHORT=1 ruby raid/banc.rb
```

| Variable | Sens |
| --- | --- |
| MACHINES | `st ste` avec 1 Mo, TOS UK 1.04 et 1.62 respectivement |
| SCENES | `1` deux gobelins, `2` roi, `3` course |
| EXTRA | figurants supplémentaires par rendu de la scène 1, de 0 à 6 |
| FRAMES | durée de l’échantillon en trames PAL, 40 par défaut |
| REPLAY | reprendre les mêmes entrées et fenêtres que la référence avec le PRG courant (30 trames) |
| ATTACK | en scène 2, maintenir la droite puis attaquer toutes les 15 trames |
| SHORT | si défini, ne garder que les postes principaux |

## Lecture

- `vbl` compte les interruptions de niveau 4 et `pages` les publications
  effectives par MOVEP.W. La fréquence en images par seconde est normalisée
  à 50 Hz. Une publication n’implique pas que les pixels aient changé.
- `ticks` compte les entrées dans TickRaid. Une boucle qui rattrape deux
  trames peut décaler ce compte de quelques unités aux bornes de la fenêtre.
- `TOTAL` va du premier TickRaid (Boucle dans la référence) jusqu’au retour d’Affiche, sans l’attente de publication.
  Les colonnes donnent le nombre d'échantillons complets puis la moyenne
  entière, le 95e centile au rang supérieur et le maximum, en cycles.
  Une page d’avance peut absorber un dépassement isolé.
- Les coûts sont inclusifs, du premier PC après BSR ou JSR jusqu'au PC
  après RTS. Les appels imbriqués et interruptions comptent donc aussi
  dans le temps de l’appelant. Ne pas additionner ces lignes. Une branche
  directe ou une entrée par continuité reste imputée à la routine appelante.
  PeintG et PeintRoi sont également chronométrés lorsqu’ils sont rejoints par branchement direct. Les appels sans symbole global sont désignés par leur adresse.
- Les répétitions mesurent la capacité du dessin. Un ennemi autonome demande
  aussi de l’IA, des collisions et de la
  mémoire. Le premier dépassement est propre aux poses et au parcours testé.

Ces mesures sont de grade D, sous NeoST, sans validation physique.
Les compteurs utilisent l'horloge de l'ordonnanceur avant l'instruction
(`src/core/Tracer.cpp:48-59` à `933223fc5`) et la durée de trame rapportée par
`src/headless/main_headless.cpp:4898` à la même révision. La première IRQ
verticale situe le texte relogé à partir du symbole Vertical de VASM.

## Référence avant modifications

PRG de 708 052 octets, SHA-256
`d0ea3ef97bdded8f789226293bcdac03d600fb7537f29a66d81aff6dff28355c`.
Sur 30 trames à partir de la trame 570 (deux gobelins) ou 495 (course)
sur ST, 500 trames plus tard sur STE, avec les commandes de l'ancien test,
chaque échantillon a produit 30 publications et 30 appels à Commandes.

| Machine et scène | TOTAL moyen | p95 | Maximum | Décor moyen |
| --- | ---: | ---: | ---: | ---: |
| ST, vague 2 | 126830 | 162508 | 169176 | 47811 |
| STE, vague 2 | 124810 | 162444 | 168552 | 47800 |
| ST, course | 127479 | 128952 | 129008 | 87143 |
| STE, course | 127501 | 129008 | 129064 | 87143 |

Le budget observé est de 160256 cycles. Les poses et commandes de ce
parcours diffèrent des scènes isolées. Ces valeurs donnent un ordre de
grandeur, pas un pourcentage de gain à conditions identiques.

## Mesures pendant l’intégration

Sur le parcours joystick du PRG normal, `REPLAY=1 ruby raid/banc.rb`
reproduit les entrées de la référence. Chaque séquence a affiché 30 pages
et exécuté 30 ticks sur les 30 VBL. La course demande toujours de recalculer
le décor entier.

| Machine et scène | TOTAL moyen | p95 | Maximum | PrepareFond moyen |
| --- | ---: | ---: | ---: | ---: |
| ST, vague 2 | 99329 | 140788 | 148456 | 28970 |
| STE, vague 2 | 99279 | 140728 | 147828 | 29388 |
| ST, course | 128043 | 129516 | 129572 | 87535 |
| STE, course | 128065 | 129572 | 129628 | 87535 |

Avec deux adversaires déjà proches, la première version du banc
donne les résultats suivants. Les fenêtres débutent aux trames 250 sur ST et
750 sur STE. Tous les essais ont traité 100 ticks. Dans ce premier essai, les dessins supplémentaires
reprennent le premier gobelin au même endroit, avec le même masque.

| Dessins ajoutés | Cycles moyens ST | Cycles moyens STE | Pages sur 100 VBL, ST et STE |
| ---: | ---: | ---: | ---: |
| 0 | 102201 | 101667 | 100 |
| 1 | 118323 | 117938 | 100 |
| 2 | 134676 | 134036 | 100 |
| 3 | 151134 | 150501 | 100 |
| 4 | 168339 | 167851 | 96 |

Sur cette séquence, trois dessins supplémentaires passent. Au quatrième,
l'affichage tombe à 48 images/s. Le joueur reste au repos, parfois invisible
pendant sa protection après blessure. Le test ne garantit donc pas cette
marge au milieu d’un combo ou d’un saut.

Enfin, `FRAMES=100 SCENES="2 3" ruby raid/banc.rb` a mesuré l’arène du roi
dans sa première version, qui redessinait les cinq pièces à chaque image,
puis la course seule. Chaque essai a traité 100 ticks.

| Scène | Cycles moyens ST | Cycles moyens STE | Pages sur 100 VBL, ST et STE |
| --- | ---: | ---: | ---: |
| Roi, composition complète | 210629 | 210976 | 76 |
| Course seule | 127572 | 127565 | 100 |

La composition complète du roi coûte à elle seule 111213 cycles en
moyenne sur ST. Le découplage est visible dans cet essai à 38 images/s
avec 50 pas de logique par seconde.

## Roi après optimisation

Avec la base intégrée au décor et quatre pièces mobiles peintes par des
routines spécialisées, `FRAMES=100 SCENES=2 ruby raid/banc.rb` a produit
100 pages et 100 ticks sur les 100 VBL de chaque machine.

| Machine | TOTAL moyen | p95 | Maximum | PeintRoi moyen | PrepareFond moyen |
| --- | ---: | ---: | ---: | ---: | ---: |
| ST | 138389 | 191612 | 192548 | 45447 | 52888 |
| STE | 138488 | 192144 | 192544 | 45415 | 52888 |

Le temps moyen de peinture du roi sur ST baisse de 59 %. Ce test laisse le
joueur immobile sous les coups. Les pics dépassent toujours le budget
d’une trame. Les 50 images/s mesurées pendant cette fenêtre ne garantissent
donc pas une cadence identique en attaquant ou en sautant.

En doublant la fenêtre (`FRAMES=200`), les deux machines conservent
200 publications et 200 ticks. Le coût total moyen est alors de
139688 cycles sur ST et 139673 cycles sur STE.

Pour mesurer un combat actif, `ATTACK=1 FRAMES=100 SCENES=2 ruby raid/banc.rb`
maintient la droite, puis donne une impulsion de Feu de quatre trames
toutes les quinze trames à partir de la 38e. La trace confirme les appels
à Contact. Le ST publie 97 pages (48,5 images/s) et le STE 98 (49 images/s)
pour 100 ticks dans les deux cas. Le coût total moyen atteint respectivement
154629 et 153147 cycles.

## Mesures finales avec restauration des figurants

La version finale du banc place les figurants à des abscisses distinctes.
Leurs attaques sont déphasées et chaque silhouette a sa propre zone
restaurée. Les deux gobelins d'origine gardent leur IA et leurs collisions.
La limite du scénario est de six figurants ajoutés, en plus du nain et
des deux ennemis. Les entrées du joueur restent au neutre dans cette scène.

```sh
FRAMES=100 SCENES=1 EXTRA="0 1 2 3 4" SHORT=1 ruby raid/banc.rb
```

| Figurants ajoutés | Cycles moyens ST | Cycles moyens STE | Images/s sur les deux machines |
| ---: | ---: | ---: | ---: |
| 0 | 102 201 | 101 667 | 50 |
| 1 | 128 181 | 127 320 | 50 |
| 2 | 154 616 | 153 515 | 49,5 |
| 3 | 182 844 | 181 906 | 44 |
| 4 | 214 159 | 212 129 | 37,5 |

Avec quatre figurants, le banc relève 99 pas sur ST et 100 sur STE
pendant ces 100 VBL. Le moteur rattrape le retard au dessin suivant.
Le joueur peut donc voir moins d'images que le nombre de pas simulés.

Le dernier rendu du roi restaure les intervalles utilisés par les pièces
mobiles, par bandes de quatre lignes. Sur le même combat actif de 100 VBL
(`ATTACK=1 FRAMES=100 SCENES=2 ruby raid/banc.rb`), les deux machines
affichent 100 pages pour 100 pas. Les moyennes atteignent 134 043 cycles
sur ST et 131 506 sur STE, avec un pic de 201 212 cycles sur les deux.
Les routines Couronnecorps, Couronnetete, Couronnemasse et Couronne0 à
Couronne4 correspondent aux pièces compilées du boss.

Le parcours final du jeu standard (`REPLAY=1 ruby raid/banc.rb`) donne
101 078 cycles par dessin sur ST et 101 028 sur STE dans la deuxième
vague. Chaque fenêtre couvre 30 VBL avec 30 pages publiées.

## Version avec score, parade et foudre

Mesures dans NeoST PAL, 1 Mo, avec 160 256 cycles par trame. Les colonnes
indiquent les cycles moyens et les pages présentées par seconde sur chaque
fenêtre. La course et la deuxième vague utilisent le binaire normal.

| Scène | VBL | ST | STE | Images/s ST et STE |
| --- | ---: | ---: | ---: | ---: |
| Deuxième vague | 30 | 103 321 | 103 244 | 50 |
| Course | 30 | 129 123 | 129 145 | 50 |
| Roi en attaque | 100 | 137 656 | 139 920 | 50 |
| Deux gobelins | 100 | 103 230 | 102 531 | 50 |
| Avec un figurant | 100 | 129 305 | 128 614 | 50 |
| Avec deux figurants | 100 | 155 840 | 155 135 | 49 |

Le roi atteint des pointes de 225 848 cycles sur ST et 236 716 sur STE.
La file de pages absorbe une partie de ces écarts. Les mesures ne préjugent
pas du débit d'une partie entière. Chaque fenêtre conserve un pas de jeu
par VBL en moyenne, y compris avec deux figurants supplémentaires.

```sh
REPLAY=1 SHORT=1 ruby raid/banc.rb
ATTACK=1 FRAMES=100 SHORT=1 SCENES=2 ruby raid/banc.rb
EXTRA='0 1 2' FRAMES=100 SHORT=1 SCENES=1 ruby raid/banc.rb
```

## Parcours complet après optimisation des chutes

`MESURE=1 ./raid/verify.sh` compile le jeu standard, identifie son adresse
de chargement à partir du vecteur VBL installé et relève trois mots de RAM
à chaque trame. Le compteur de pages mesure les images préparées, y
compris quand la pose reste identique. Les deux horloges donnent le retard
de la simulation au moment du prélèvement.

| Machine | Trames du premier Feu au bilan | Pas | Pages préparées | Images/s à 50 Hz | Retard maximal |
| --- | ---: | ---: | ---: | ---: | ---: |
| ST 1 Mo, victoire | 260 à 2 484 | 2 224 | 2 173 | 48,85 | 1 pas |
| STE 1 Mo, défaite | 760 à 2 796 | 2 036 | 1 993 | 48,94 | 1 pas |

Les deux parcours se séparent au roi. Sur le même parcours ST, la
version précédente produisait 2 085 pages, soit 46,88 images/s.
Le dessin direct des chutes évite d'évincer le nain du cache à chaque
trame. Les blocs visibles sont triés par ligne. Le miroir permute les
colonnes en inversant les bits 3 et 4 de leur déplacement en octets.
Les essais avec figurants omettent le logo de démarrage pour tenir
en mémoire. Ils démarrent directement dans la scène choisie.

Après allongement du repos en furie de 16 à 40 pas, le parcours ST utilise
quatre tirs au joystick. Le bilan de victoire est détecté
à la trame 2 172. Sur les 1 912 pas, 1 865 pages sont préparées (48,77
images/s). Le parcours STE de défaite conserve ses mesures. Dans les deux
cas, le retard maximal est d'un pas et la relance est vérifiée.

## Mines de Cendre

Après `./raid/build.sh`, lancer `ruby raid/epreuve.rb` dans
`games/valbrume`. La séquence utilise uniquement le joystick 1 émulé,
sans modification de la mémoire. Elle vérifie les cinq vagues, le renvoi
de la bombe, les vingt points de vie du Gardien puis la victoire.
Les sondes lisent le numéro de page, le temps logique et le compteur VBL
depuis la trame 400 (900 sur STE) jusqu'à la dernière trame avant le bilan.
Le chargement initial par GEMDOS est exclu.

| NeoST PAL, 1 Mo | Trames | Pas de jeu | Images/s | Retard maximal |
| --- | ---: | ---: | ---: | ---: |
| ST TOS 1.04 UK | 1 723 | 1 723 | 47,79 | 1 pas |
| STE TOS 1.62 UK | 1 723 | 1 723 | 47,88 | 1 pas |

Les deux caches du bestiaire occupent 24 800 octets de la banque de la
horde, à la suite des 48 poses de 1 440 octets. Chaque cache reçoit une
copie miroir et quatre décalages de la pose courante. Sur la disquette,
une seule phase de chaque bande de décor est stockée. Les quinze suivantes
sont calculées à l'entrée de l'acte. Le PRG de développement garde les
phases du village pour accélérer le démarrage des essais.

Pour vérifier les deux transitions, lancer `CAMPAGNE=1 ruby raid/epreuve.rb`.
Sur ST 1 Mo, le test rejoue les quinze vagues et les trois boss en NORMAL,
HARD et EASY. Il contrôle la protection, la fenêtre de parade, la vie au
début de chaque duel et les trois bilans (10 450, 19 800 puis 27 950 points).
Une défaite volontaire contre le roi en EASY vérifie le score de reprise. Les entrées du port 1 sont datées pour le chargement rapide
GEMDOS. Les accès par le lecteur A ont des durées différentes.

## Écran titre dans les champs

Le paysage occupe 17 792 octets dans les 18 560 octets d’Intact, qui sert
ensuite de cache de combat. Cette plage passe de la BSS aux données. Le
texte du PRG de développement passe de 27 564 à 27 748 octets. Sur la
disquette, le programme comprimé passe de 496 574 à 507 528 octets.

Avec NeoST PAL 1 Mo, lire Page, HorlogeJeu et SignalVbl sans entrée sur
les trames 300 à 599 du ST et 800 à 1 099 du STE, par GEMDOS. Sur ST,
l’ancien pont donnait 299 publications pour 299 intervalles. La première
version des champs en donnait 284. Conserver les lignes 80 à 127 de chaque
page évite de recopier 7 680 octets par rendu après le premier passage.
Le titre publie alors 299 pages en 299 intervalles de 160 256 cycles sur
les deux machines, sans retard logique observé.

La jauge de garde occupe les lignes 13 et 14 du cartouche du roi. Le test
de lecture du nom utilise les treize lignes du haut. Le parcours ST avance
sans parer et vérifie la défaite puis la relance. Le parcours STE enchaîne
les attaques et vérifie la victoire puis le passage au port. Pour la
campagne complète actuelle, les trois scores attendus sont 10 450,
19 800 et 27 950 points.

## Musique interactive

Avec les trois thèmes linéaires, le PRG brut occupe 28 482 octets de
texte, 724 472 de données et 182 264 de BSS. Le lecteur interactif
ajoute 524 octets de texte et 34 de BSS, réponses de combat comprises. Il garde la même zone de
partition et ne demande aucune lecture supplémentaire en combat.

Sur disquette, le PRG comprimé passe de 517 798 à 515 792 octets,
PORT.PAK de 135 680 à 141 824 et MINES.PAK de 61 440 à 67 072.
Il reste 3 072 octets libres. Sur le parcours de `MESURE=1 sh raid/verify.sh`,
NeoST PAL 1 Mo donne 48,23 images/s sur ST et 47,74 sur STE, avec un
retard logique maximal d’un top sur les deux machines.

`CAMPAGNE=1 ruby raid/epreuve.rb` compare le flux YM6 du ST aux notes
et aux volumes calculés sur l’hôte. Le parcours sans riposte couvre le
danger et la défaite. Les trois parcours victorieux couvrent le thème
normal, le calme, le duel, la furie et la victoire.


## Banques Hybrid 2,5D

Le contrôle de la banque active vérifie 11 923 blocs dans les deux sens.
Le PRG brut occupe 29 006 octets de texte, 725 336 de données et 182 298
de BSS. Pour le programme sur disquette, `--lazy` permet au compresseur
de différer une copie d’un octet si la suivante gagne au moins deux octets.
Le décodeur 68000 reste identique. Le PRG comprimé occupe 512 672 octets,
PORT.PAK 142 848 et MINES.PAK 68 096. Il reste 4 096 octets sur la disquette.

Sur le parcours direct des Mines en émulation PAL 1 Mo, le ST atteint
47,16 images/s et le STE 47,15, avec un retard maximal d’un top.

## RC6 — Deux épisodes indépendants

`ruby raid/voyage.rb` démarre chaque image séparément sur ST 1 Mio PAL
avec TOS 1.04. Le test lit les cartouches de la démo dans les captures
du Shifter. Sur le continent il lance la démo avec D, entre au port par
Droite + Feu, combat sur les quais et vérifie le texte de fin. Sur les
îles il attend la démo automatique, puis contrôle le rappel de l’histoire
en mer et l’apparition du tableau de bord du Kraken.

| Image 720 Kio | RAID.PRG | Banques | Octets libres avant sauvegarde |
| --- | ---: | --- | ---: |
| Continent.st | 475 012 | VAL 66 048 + PORT 138 752 | 28 672 |
| Iles.st | 474 954 | MER 58 880 + MINES 152 064 | 22 528 |

Les deux lanceurs occupent chacun 18 693 octets. La campagne conserve
les miroirs des 1 400 blocs les plus fréquents. Les autres sont inversés
à la demande. Le cache Intact contient la vue du port
pendant la démo. Le premier combat reprend cet espace pour restaurer le fond.

## RC11 — Défilement en jeu

Les six panoramas de 320 × 128 restent fixes. Deux frises de 256 pixels
défilent au quart et à la moitié de la vitesse du sol. Leurs crêtes
découpées occupent six et huit lignes de masque. Les 24 et 16 lignes
suivantes sont opaques. En forêt, la frise médiane reprend les racines
et le premier plan assombrit les branches au pied des combattants.
Les planches de `raid/art` passent par ImageMagick 7 puis par le générateur
Ruby qui choisit les encres et entrelace les quatre plans du Shifter.

En combat, les phases du pont laissent place à 32 Kio de décalages du
premier plan, aux lignes de travail et aux 8 Kio du chemin. Le 68000 calcule
d’abord la position visible, puis prépare les suivantes pendant l’attente
vidéo. Les pages qui partagent la même vue reprennent le fond intact.
Quand la caméra avance, le moteur vérifie les quatre rectangles mobiles
avant de conserver les lignes 84 à 125. Une pose aérienne dans cette zone
déclenche sa restauration.

`ruby raid/course.rb` rejoue les gestes de campagne en GEMDOS sur ST PAL
1 Mio avec TOS 1.04. Chaque changement d’image au Shifter compte une fois.
Les intervalles excluent les dialogues. Les sprints durent respectivement
1,10 et 0,90 seconde. Ces moyennes locales ne garantissent pas une cadence
minimale sur tout le niveau.

| Passage | Trames | RC10 (images/s) | RC11 (images/s) |
| --- | --- | ---: | ---: |
| Combat dans les champs | 300–459 | 39,4 | 39,1 |
| Course dans les champs | 470–524 | 20,9 | 42,7 |
| Combat en forêt | 780–959 | 43,6 | 43,6 |
| Course en forêt | 980–1024 | 35,6 | 47,8 |
| Combat du pont | 1250–1429 | 40,8 | 40,6 |

### Démo et disquettes

`ruby raid/voyage.rb` contrôle les sept vues du continent et les quatre vues
des îles. Le SDK prépare en RAM un ordre de transition de 250 octets par
vue avant compression. La VBL copie au plus douze pavés par passage pendant
42 trames. Chaque vue dure 680 VBL (13,6 secondes) avec la transition.
Chaque image publiée déplace la caméra d’un pixel. Entre les trames 4500
et 4600, le ciel reste en place, les deux frises avancent de 20 et 40 pixels
et le chemin de 80. Les onze moyennes sur douze secondes hors transition
vont de 34,3 à 48,8 images/s.

Au titre, trois pages servent à l’affichage. La quatrième contient les deux
escales du premier disque. Les 19 lignes basses de chaque escale occupent
les anciennes marges des panoramas. Le combat récupère les quatre pages.
`ruby raid/pont.rb` contrôle 128 paires de trames successives. Les arches
parcourent 43 pixels et le sol 86, sans recul ni saut de pixel.

Le rangement par colonnes des motifs et des tables de poses précède
RaidPack. Les disquettes de 720 Kio conservent 28 672 et 60 416 octets
libres avant sauvegarde. `ruby raid/chargements.rb` mesure la lecture et
la décompression avec le lecteur A émulé à vitesse normale.

## RC12 — Les vingt vagues avant le roi

Sur ST 1 Mio PAL, TOS 1.04, `ruby raid/course.rb` choisit Facile au
joystick et vérifie les cinq vagues de chaque décor, les trois dialogues
et la chute du roi. Les moyennes comptent les changements d’image à la
sortie du Shifter sur les fenêtres de jeu du script.

| Décor | Combat (images/s) | Course (images/s) |
| --- | ---: | ---: |
| Champs | 41,5 | 46,7 |
| Forêt | 43,3 | 43,8 |
| Ponts | 39,8 | 45,0 |
| Ville | 40,0 | 44,4 |

Avec les pignons masqués, `ruby raid/pont.rb` mesure 46 pixels pour les
arches et 92 pour le sol en 128 intervalles, sans recul ni saut.
`ruby raid/manette.rb` vérifie les quatre attaques, les hauteurs de
garde et les couleurs d’impact sur ST et STE. Les onze vues de la démo
mesurées par `ruby raid/voyage.rb` donnent de 37,4 à 48,7 images/s.
Les disquettes gardent respectivement 24 576 et 56 320 octets libres.

## RC14 — Défilement et combats à 50 Hz

Mesures dans NeoST sur 68000 PAL, 1 Mio, TOS UK 1.04 sur ST et 1.62
sur STE. La référence RC13 précède les changements de rendu. Le jeu reste
en 320 × 200 sur quatre plans. Aucun résultat n’a été relevé sur un Atari
physique. La capture locale `../../../media/valbrume/Valbrume-RC14.mp4` montre les combats et les ponts.

### Coût du dessin

`MACHINES="st ste" EXTRA=0 FRAMES=45 SCENES="1 2 3" ruby raid/banc.rb`
donne les moyennes suivantes pour TOTAL, en cycles par image calculée.
Chaque fenêtre couvre 45 VBL de 160 256 cycles.

| Scène | ST RC13 | ST RC14 | STE RC14 | Maximum ST RC14 |
| --- | ---: | ---: | ---: | ---: |
| Deux gobelins | 95 843 | 75 422 | 76 384 | 128 040 |
| Roi | 117 032 | 106 893 | 104 865 | 167 788 |
| Course | 175 754 | 130 745 | 130 667 | 137 336 |

La RC14 publie 45 pages dans chacune des six fenêtres. La course ST
passait par 41 publications en RC13. Le pic du roi dépasse une VBL,
ce que la page d’avance a absorbé sur cet échantillon.

### Parcours au joystick

`ruby raid/course.rb` couvre les vingt vagues du continent et le roi.
`ruby raid/epreuve.rb` entre directement dans la ville des îles, franchit
ses vingt vagues jusqu’au Gardien et renvoie une bombe par décor.
Les deux tests utilisent le PRG sous GEMDOS, en Facile. Les trois dialogues
et les chargements sont exclus. Un manque est une VBL sans changement de
page. La dernière colonne compare les images réellement sorties du Shifter,
y compris les poses tenues et les arrêts sur impact.

| Parcours | VBL d’action | Manques | Pages/s | Changements visibles/s |
| --- | ---: | ---: | ---: | ---: |
| Continent ST RC13 | 8 570 | 420 | 47,55 | 38,06 |
| Continent ST RC14 | 8 572 | 88 | 49,49 | 39,63 |
| Continent STE RC14 | 8 573 | 94 | 49,45 | 39,51 |
| Îles ST RC13 | 6 043 | 447 | 46,30 | 41,98 |
| Îles ST RC14 | 6 045 | 197 | 48,37 | 43,45 |
| Îles STE RC14 | 6 045 | 197 | 48,37 | 43,40 |

Sur ST, les manques diminuent de 79 % sur le continent et de 56 % sur
les îles. Sur les deux machines, le retard logique en action atteint au
plus un top sur le continent et deux sur les îles. Les trajectoires peuvent
varier de quelques tops à commandes identiques.

`ruby raid/pont.rb` suit 128 intervalles. Le sol avance de 128 pixels et
les arches de 64, sans saut ni recul. Sur les disquettes, `ruby raid/voyage.rb`
compare 600 intervalles par décor après le rideau. Les sept vues du I
donnent 50,0 changements/s et les quatre vues du II 49,8.

### Mémoire et disquettes

Le 68000 combine le décalage, le dessin et la mise en cache des poses de
Bram. Chaque index de gobelin ou de marin contient aussi les bornes du
rectangle à restaurer. Le jeu prépare les décalages du décor deux lignes
à la fois pendant l’attente de la VBL. Une phase encore incomplète est
terminée avant son premier affichage.

| Octets | RC13 | RC14 |
| --- | ---: | ---: |
| TEXT du PRG de test | 41 550 | 44 974 |
| DATA | 722 268 | 722 268 |
| BSS | 173 398 | 169 520 |
| Total des trois segments | 937 216 | 936 762 |
| Programme comprimé du I | 459 594 | 461 520 |
| Programme comprimé du II | 458 730 | 460 642 |

La RC14 laisse 22 528 octets libres sur le I et 54 272 sur le II avant
sauvegarde. Conserver les banques de la même version que le programme.

Lors de la mise au point, deux programmes 68000 ont comparé le rendu
de référence et le rendu optimisé dans NeoST. Le cache et les pixels de
Bram concordent sur 384 poses, 16 décalages et deux orientations. Pour
les chutes, les deux programmes de dessin produisent les mêmes écrans
après balayage des 16 décalages pour chaque âge et chaque orientation
avec les banques du continent et du port.

### Contrôle de la disquette

`DISQUETTE=1 ruby raid/course.rb` démarre le I par AUTO, passe le prologue,
joue au joystick et recherche le bandeau de victoire dans l’image finale.
Ce contrôle lit uniquement les images du Shifter, sans utiliser les adresses
du PRG de développement. Les captures RC14 affichent 32 700 points à la
victoire sur ST et STE. Voici le nombre de changements visibles par seconde
dans les fenêtres de combat du test.

| Machine | Champs | Forêt | Ponts | Ville |
| --- | ---: | ---: | ---: | ---: |
| ST | 48,0 | 48,9 | 41,2 | 45,0 |
| STE | 47,5 | 43,3 | 41,5 | 44,1 |

## RC15 — The Goblin Raid

Mesures en émulation NeoST, machines couleur de 1 Mio sans accélérateur.
La référence de la RC14 faisait intervenir moins d’adversaires et ne
comprenait ni archers ni sort de zone. Les trois scènes courtes servent
à isoler le coût des routines. Le parcours au joystick sert à estimer
la cadence sur une partie avec les nouvelles rencontres.

```sh
VALBRUME_I=1 SHORT=1 SCENES="1 2 3" EXTRA=0 FRAMES=30 ruby raid/banc.rb
ruby raid/campagne_i.rb
```

### Coût moyen en cycles sur trente tops PAL

| Machine | Deux combattants ennemis | Roi | Course |
| --- | ---: | ---: | ---: |
| ST | 74 953 | 108 432 | 131 165 |
| STE | 75 854 | 106 382 | 131 208 |

Chaque scène produit 30 pages en 30 tops pour un budget de 160 256 cycles
par top. Le maximum atteint 155 984 cycles face au roi. Ces échantillons
ne couvrent pas les plus grosses patrouilles ni la magie.

### Partie complète en Normal

Le parcours [route_i.rb](route_i.rb) part du titre sur ST sous TOS 1.04 UK.
Les 25 vagues et le roi sont vaincus sans reprise. Le score au retour au
menu vaut 39 450. À chaque VBL, la sonde observe le changement du numéro
de page et de l’empreinte vidéo. Les fenêtres retiennent les combats et
le déplacement avec une vague active, hors dialogues, chargements et menus.

| Zone | Tops observés | Pages publiées par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Champs | 2 078 | 48,05 | 39,41 |
| Forêt | 1 880 | 45,00 | 40,77 |
| Ponts | 1 950 | 41,97 | 38,28 |
| Ville | 1 816 | 43,31 | 39,07 |
| Roi | 475 | 49,05 | 31,37 |
| Quais | 1 790 | 48,49 | 42,88 |
| Ensemble | 9 989 | 45,56 | 39,62 |

Pendant les 472 tops d’orage, la scène de combat est suspendue. La
restitution du fond et le dessin des éclairs ramènent la publication
à 21,08 pages par seconde. Les changements de palette portent les
changements visibles à 26,27 par seconde pendant l’effet. Hors orage,
les deux moyennes sont de 46,77 et 40,29. En démonstration, les sept
fenêtres de douze secondes ont chacune présenté 50 changements par seconde.

### Mémoire et disque

Le programme de disquette avant compression contient 53 610 octets de
texte, 720 150 de données et 158 820 de BSS. La réduction des phases
de muret a libéré 8 704 octets. L’index compact de l’orbe en libère
3 400 supplémentaires. Les miroirs des chutes sont reconstruits au dessin.

| Fichier | Avant compression | Octets sur le disque hors arrondi FAT |
| --- | ---: | ---: |
| AUTO/BRAM.PRG | — | 25 053 |
| RAID.PRG | 778 130 | 468 824 |
| VAL.PAK | 98 304 | 95 744 |
| PORT.PAK | 217 420 | 131 072 |

L’image de 720 Kio laisse 7 168 octets libres avant les deux copies du
profil. Le premier affichage et le titre animé partagent le même blason.
Le test de disquette contrôle aussi les limites du sous-titre sur le ST
et le STE dans les deux fréquences vidéo.

## RC16 — Le moulin et les quais

Mesures du 20 décembre 2026 dans NeoST headless, 68000, 1 Mio, PAL à
50 Hz, TOS 1.04 UK sur ST et 1.62 UK sur STE. La sonde lit l'écran du
Shifter à chaque VBL. Une nouvelle image compte quand les pixels changent.
Ce ne sont pas des mesures sur machine physique.

### Port

Avec le niveau 5 sélectionné au démarrage sur une copie de Continent.st,
appuyer sur Feu aux trames 3600, 4490 et 4650 et relâcher aux trames
3609, 4500 et 4660. Mesurer de 5585 à 5849 inclus sur ST, soit
264 intervalles pendant le passage du bateau gobelin. Une trame PAL
vaut 160 256 cycles. Les intervalles incluent l'attente de la VBL.

| Dessin du navire d'Eira | Changements | Images/s | Cycles écoulés par nouvelle image |
| --- | ---: | ---: | ---: |
| Masque rectangulaire complet décalé à chaque rendu | 62 | 11,74 | 682 380 |
| Huit décalages et suppression des groupes vides | 150 | 28,41 | 282 051 |
| Ciel fixe sur chaque page | 196 | 37,12 | 215 855 |
| Cache des mâts et des haubans | 224 | 42,42 | 188 873 |

Le départ de Bram donne 194 changements en 259 intervalles, de 7500 à
7759 dans la capture consacrée au départ, soit 37,45 images/s.
`VALBRUME_I=1 ruby raid/voyage.rb` mesure les sept vues de la démo
à 50,0 images/s et le départ à 37,8 images/s entre 11930 et 12130.
Le test recompose les pixels du panorama, des deux frises, des mâts et
des voiles à partir des données planes. Une comparaison complémentaire
avec les dessins non décalés couvre les huit phases sur 272 images
d'Eira et 239 de Bram, y compris les éclats et la sortie par la droite.

- Les 108 lignes de `quais.dat` occupent 17 280 octets. On double 20
  lignes d'eau avant de dessiner les frises. L'ancien parcours lisait
  19 992 octets. Les frises occupent 8 000 octets, avec respectivement
  six et huit lignes masquées.
- `flotte.dat` occupe 8 448 octets dont 4 096 pour les bateaux,
  512 de masque et 3 840 de ciel. Les 16 lignes de mâts sont recomposées
  au changement de phase de la rade.
- Une seule phase de coque est stockée sur la disquette. Dans les 10 400
  octets réservés, Eira utilise 4 608 octets de silhouette et 5 120
  d'éclats. Bram utilise 7 744 octets de silhouette et 2 560 de cache.
  Les sept autres phases réemploient `Intact`, la fin de `Paysages` et,
  pour Bram, une partie de `Berges`, reconstruite au retour. Le suivi du
  cache et de la palette des voiles ajoute 10 octets de BSS.

### Prologue et disquette

Le moulin utilise un fond de 32 000 octets et un portrait de 4 480
octets. Les 28 poses d'Eira et les 14 poses de porteurs alimentent
un dictionnaire de 65 440 octets, 42 324 octets de listes et 12 682
octets de commandes. Les listes empruntent temporairement les deux
dernières pages vidéo. Les 424 images à quatre VBL ont été comparées
au rendu sur l'hôte, soit 27 136 000 pixels. Le test disquette vérifie
aussi la cadence à 50 et 60 Hz sur ST et STE.

Le programme brut avec lanceur occupe 55 710 octets de texte, 740 534
de données et 146 446 de BSS. La disquette de 720 Kio conserve 7 168
octets libres avant les sauvegardes.

| Fichier | Avant compression | Octets sur le disque hors arrondi FAT |
| --- | ---: | ---: |
| AUTO/BRAM.PRG | — | 25 053 |
| RAID.PRG | 800 702 | 466 854 |
| VAL.PAK | 98 304 | 95 744 |
| PORT.PAK (VBP9) | 220 748 | 132 608 |

Avec `VALBRUME_I=1 SHORT=1 SCENES="1 2 3" EXTRA=0 FRAMES=30 ruby raid/banc.rb`,
les trois scènes publient 30 pages en 30 VBL sur chaque machine.

| Cycles moyens de la routine mesurée | Deux gobelins | Roi | Course |
| --- | ---: | ---: | ---: |
| ST | 74 953 | 108 432 | 131 201 |
| STE | 75 854 | 106 382 | 131 244 |
