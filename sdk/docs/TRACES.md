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
| Dense | Rectangle | 1 | 16 / 14 | 1 776 | 684 | 12 900 | 13 584 | 13 688 |
| Dense | Lignes | 32 | 256 / 135 | 1 776 | 20 336 | 16 248 | 36 584 | 36 688 |
| Dense | Bandes | 1 | 8 / 8 | 1 776 | 620 | 12 900 | 13 520 | 13 624 |
| Clairsemée | Rectangle | 1 | 16 / 14 | 1 776 | 684 | 12 900 | 13 584 | 13 688 |
| Clairsemée | Lignes | 28 | 224 / 133 | 378 | 17 792 | 6 585 | 24 377 | 24 520 |
| Clairsemée | Bandes | 8 | 64 / 54 | 378 | 4 848 | 4 425 | 9 273 | 9 416 |

Le chronométrage commence avec A0 et A2 prêts. L’enregistrement inclut
la lecture de la table, les appels et la remise en place du fond dans A1.
La restauration couvre l’appel à NgRestaureTraces jusqu’au retour.
Le dessin et les contrôles sont exclus. Le banc vérifie chaque entrée
alignée sur seize pixels avant la copie, puis la remise à zéro du compteur,
les 32 lignes restaurées et deux lignes de garde.

Sur la diagonale, les lignes économisent 79 % des octets mais coûtent
79 % de cycles supplémentaires au total. Les huit bandes économisent
32 % des cycles face au rectangle. Le gain dépend des répétitions de
l’intervalle horizontal. Une pente qui change à chaque ligne perd cet
avantage. Garder le rectangle par défaut et mesurer les bandes sur des
poses réelles avant de proposer un format.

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
| ST (repli) | 22 637,5 / 23 260 | 22 895,2 / 23 432 | 22 854,2 / 23 432 |
| STE (matériel demandé) | 22 596 / 22 596 | 19 858,5 / 20 472 | 15 745 / 15 800 |

Sur STE, le lancement prend 844 cycles, la préparation 8 059 et
l'attente résiduelle 6 842 en moyenne. Le partage du bus ralentit la
préparation (4 792 cycles seule). Le chevauchement réduit tout de même
le temps total de 21 % face à l'attente immédiate et de 30 % face au
68000 seul. Le débit du bloc complet passe de 0,071 à 0,102 octet par
cycle. Les mesures incluent les interruptions éventuelles.

### Choix par opération

Sur STE émulé, un appel bloquant forcé donne les coûts suivants. Le temps
de lancement à fin inclut le transfert, les tests de disponibilité et
le retour final. Le reste comprend la sélection et la programmation.
Les dimensions sont en groupes de seize pixels × lignes.

| Copie | 68000 | Blitter | Dont lancement à fin |
| --- | ---: | ---: | ---: |
| 1 × 16 | 1 612 | 1 776 | 1 220 |
| 1 × 32 | 3 020 | 2 928 | 2 372 |
| 1 × 64 | 5 836 | 5 232 | 4 676 |
| 1 × 200 | 17 804 | 15 024 | 14 468 |
| 16 × 2 | 1 940 | 2 928 | 2 372 |
| 7 × 32 | 13 004 | 16 752 | 16 196 |
| Liste saturée, page entière | 153 656 | 290 888 | 290 336 |

La sélection automatique coûte 108 cycles supplémentaires sur la colonne
de 64 lignes. Elle absorbe donc le petit gain observé à 32 lignes.
On réserve le Blitter automatique à une seule colonne d'au moins 64 lignes.
Les autres formes conservent le 68000. Pour mesurer un autre partage du
travail, demander le mode 2 et décaler l'attente jusqu'au premier accès
aux pixels. Une copie de page entière en mode partagé dépasse une trame.

Sur la diagonale, les seize phases donnent en moyenne 4 613,5 cycles
avec le Blitter (1 704 hors transfert et attente, maximum total de copie
5 080), contre 4 466 avec le 68000 sous interruptions. En ajoutant les
4 848 cycles d'enregistrement de la référence, on estime le total Blitter
à 9 461,5 cycles contre 9 273 pour la référence sans IRQ (4 425 de copie).

Les [essais séparés](../benchmarks/blitter_ops.i) restent hors du pilote.
L'effacement de page prend 79 104 cycles par MOVEM et 145 272 au Blitter.
Un sprite aligné de 16 × 16, masque étendu aux quatre plans, demande
2 376 cycles sur 68000 contre 3 952 en deux passes matérielles AND et OR.

Le PRG minimal avec NG_RESTORE et NG_TRACES passe de 924 à 1 330 octets
avec NG_BLITTER, de 835 à 1 207 après RaidPack. La BSS passe de 64 468
à 64 504 octets, pages incluses. Tous ces chiffres concernent NeoST
avec 1 Mio. Les seuils restent à vérifier sur matériel physique.
