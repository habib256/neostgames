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
poses réelles avant de proposer un format. Ces essais ne couvrent ni
le débordement de liste en scène chargée ni le matériel physique.
