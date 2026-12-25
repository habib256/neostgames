# Coût de restauration du fond

Lancer `make bench-traces` depuis le SDK avec les prérequis de
`test-sparse`. Le banc génère deux poses NGA1 Sparse de 96 × 32 pixels.
La première est opaque. La seconde dessine une diagonale en escalier
de douze pixels de large avec quatre lignes vides. Les deux ont les mêmes
bornes. Le programme dessine chaque pose à Y = 1 et X = 80 à 95.

- **Rectangle** utilise la table NGD1 de NGTool et appelle NgTracePose.
- **Lignes** appelle NgTrace pour chaque ligne non vide, du premier au
  dernier pixel opaque inclus.
- **Bandes** regroupe sur l’hôte les lignes consécutives de même intervalle
  horizontal et appelle NgTrace une fois par bande.

Les deux dernières tables sont expérimentales. Chaque entrée contient
quatre mots (X, Y, largeur, hauteur). Le nombre d’entrées est immédiat dans
le programme. NGD1 inclut son en-tête de huit octets. La liste de travail
commune réserve 194 octets par page pour 32 entrées. Le fond et la page
occupent chacun 32 000 octets.

## Mesures NeoST

Moyennes sur seize phases, identiques sur ST et STE émulés avec 1 Mio.
Les colonnes de temps sont en cycles 68000. La taille des tables est
donnée en octets bruts puis comprimés séparément avec RaidPack.

| Pose | Méthode | Entrées | Table | Octets copiés | Enregistrement | Restauration | Total moyen | Pire total |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Dense | Rectangle | 1 | 16 / 14 | 1 776 | 616 | 12 892 | 13 508 | 13 612 |
| Dense | Lignes | 32 | 256 / 135 | 1 776 | 18 160 | 15 992 | 34 152 | 34 256 |
| Dense | Bandes | 1 | 8 / 8 | 1 776 | 552 | 12 892 | 13 444 | 13 548 |
| Clairsemée | Rectangle | 1 | 16 / 14 | 1 776 | 616 | 12 892 | 13 508 | 13 612 |
| Clairsemée | Lignes | 28 | 224 / 133 | 378 | 15 888 | 6 361 | 22 249 | 22 392 |
| Clairsemée | Bandes | 8 | 64 / 54 | 378 | 4 304 | 4 361 | 8 665 | 8 808 |

Le chronométrage commence avec A0 et A2 prêts. L’enregistrement inclut
la lecture de la table, les appels et la remise en place du fond dans A1.
La restauration couvre l’appel à NgRestaureTraces jusqu’au retour.
Le dessin et les contrôles sont exclus. Le banc vérifie chaque entrée
alignée sur seize pixels avant la copie, puis la remise à zéro du compteur,
les 32 lignes restaurées et deux lignes de garde.

Sur la diagonale, les lignes économisent 79 % des octets mais coûtent
65 % de cycles supplémentaires au total. Les huit bandes économisent
36 % des cycles face au rectangle. Le gain dépend des répétitions de
l’intervalle horizontal. Une pente qui change à chaque ligne perd cet
avantage. Garder le rectangle par défaut et mesurer les bandes sur des
poses réelles avant de proposer un format.

Les branchements courts et le calcul de l'index par additions économisent
68 cycles par enregistrement sur ces six cas. Le pas de ligne plus court
économise huit cycles par rectangle restauré. Les huit bandes passent
ainsi de 9 273 à 8 665 cycles. En cas de saturation, le 68000 utilise
quatre MOVEM avec déplacements fixes. Sans IRQ, `make test-traces` passe
de 153 000 à 150 600 cycles pour 32 000 octets, soit 0,212 octet par
cycle. NG_TRACES seul passe de 350 à 326 octets de TEXT, de 319 à 314
après RaidPack, à pile et BSS identiques.

### Copie déroulée

Avec NG_TRACE_UNROLL, le nombre de groupes sélectionne le point d'entrée
dans une suite de vingt paires de MOVE.L. L'assemblage du module seul
passe de 326 à 412 octets et de 314 à 327 comprimés. Aucune BSS
supplémentaire. Comparer `make bench-traces` et `make bench-traces UNROLL=1`.
`make test-traces UNROLL=1` contrôle les vingt largeurs en bas de page.

| Restauration seule | Boucle | Déroulée |
| --- | ---: | ---: |
| Rectangle 96 × 32, 1 776 octets en moyenne | 12 892 | 10 512 |
| Huit bandes de la diagonale | 4 361 | 4 186 |
| Vingt-huit lignes de la diagonale | 6 361 | 6 586 |
| Deux petits rectangles de test-traces | 664 | 676 |

Le rectangle passe de 0,138 à 0,169 octet par cycle. Sur les petites
traces, le calcul du saut peut absorber le gain. Garder la boucle
compacte par défaut. La copie de secours passe de 150 600 à 150 604
cycles à cause de la portée des branchements.

## Copie et travail en parallèle

`make bench-blitter`, inclus dans `make bench-traces`, compare les mêmes
listes sur ST et STE avec YM à la VBL et joystick sur interruption.
Le [banc](../benchmarks/blitter.s) contrôle 32 000 octets, les gardes,
deux objets qui se croisent puis disparaissent, la saturation et la
restitution des quinze mots du pilote après abandon en cours de copie.
La visionneuse alterne les deux chemins par F1 sur trois pages.

Le test suivant restaure une colonne de 16 × 200 pixels (1 600 octets)
et prépare huit traces. Moyenne et maximum sur seize répétitions, en cycles.
Aucun de ces blocs ne dépasse les 160 256 cycles d'une trame émulée.
Ce contrôle porte sur le bloc mesuré, sans dessin ni attente de VBL.

| Machine | 68000 direct | Copie bloquante puis préparation | Lancement, préparation, attente |
| --- | ---: | ---: | ---: |
| ST (repli) | 22 126,2 / 22 704 | 22 302 / 22 876 | 22 302,5 / 22 880 |
| STE (matériel demandé) | 22 126 / 22 700 | 19 272,8 / 19 284 | 15 490,2 / 15 564 |

Sur STE, le lancement prend 844 cycles, la préparation 7 153 et
l'attente résiduelle 7 493,2 en moyenne. Le partage du bus ralentit la
préparation (4 248 cycles seule). Le chevauchement réduit tout de même
le temps total de 20 % face à l'attente immédiate et de 30 % face au
68000 seul. Le débit du bloc complet passe de 0,072 à 0,103 octet par
cycle. Les mesures incluent les interruptions éventuelles.

### Choix par opération

Sur STE émulé, un appel bloquant forcé donne les coûts suivants. Le temps
de lancement à fin inclut le transfert, les tests de disponibilité et
le retour final. Le reste comprend la sélection et la programmation.
Les dimensions sont en groupes de seize pixels × lignes.

| Copie | 68000 | Blitter | Dont lancement à fin |
| --- | ---: | ---: | ---: |
| 1 × 16 | 1 604 | 1 776 | 1 220 |
| 1 × 32 | 3 012 | 2 928 | 2 372 |
| 1 × 64 | 5 828 | 5 232 | 4 676 |
| 1 × 200 | 17 796 | 15 024 | 14 468 |
| 16 × 2 | 1 932 | 2 928 | 2 372 |
| 7 × 32 | 12 996 | 16 752 | 16 196 |
| Liste saturée, page entière | 151 260 | 290 892 | 290 340 |

La sélection automatique coûte 108 cycles supplémentaires sur la colonne
de 64 lignes. Elle absorbe donc le petit gain observé à 32 lignes.
On réserve le Blitter automatique à une seule colonne d'au moins 64 lignes.
Les autres formes conservent le 68000. Pour mesurer un autre partage du
travail, demander le mode 2 et décaler l'attente jusqu'au premier accès
aux pixels. Une copie de page entière en mode partagé dépasse une trame.

Sur la diagonale, les seize phases donnent en moyenne 4 669,2 cycles
avec le Blitter (1 786,2 hors transfert et attente, maximum total de copie
5 080), contre 4 361 avec le 68000 sous interruptions. En ajoutant les
4 304 cycles d'enregistrement de la référence, on estime le total Blitter
à 8 973,2 cycles contre 8 665 pour la référence sans IRQ (4 361 de copie).

Les [essais séparés](../benchmarks/blitter_ops.i) restent hors du pilote.
L'effacement de page prend 79 104 cycles par MOVEM et 145 268 au Blitter.
Un sprite aligné de 16 × 16, masque étendu aux quatre plans, demande
2 376 cycles sur 68000 contre 3 952 en deux passes matérielles AND et OR.

Le PRG minimal avec NG_RESTORE et NG_TRACES passe de 924 à 1 330 octets
avec NG_BLITTER, de 851 à 1 223 après RaidPack. La BSS passe de 64 468
à 64 504 octets, pages incluses. Tous ces chiffres concernent NeoST
avec 1 Mio. Les seuils restent à vérifier sur matériel physique.
