# Banc de Valbrume

Depuis `games/valbrume`, générer les banques avec `./raid/build.sh`, puis lancer
`ruby raid/banc.rb`. Le script utilise le même VASM, NeoST headless, mtools et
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
