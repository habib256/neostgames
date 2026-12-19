# Banc YM2149

Lancer `make bench-ym` depuis le SDK avec les prérequis de `test-sparse`.
Le banc assemble deux programmes 68000. Le premier déclenche des pas par
les événements de NgSequenceUpdate. Le second utilise les impulsions de
NgReplayLit pour faire alterner pas et impacts. Il couvre le refus d'une
priorité inférieure, la préemption et le remplacement à priorité égale.

Chaque programme joue les mêmes 48 trames de musique deux fois après
un repère muet. La première lecture envoie directement R0 à R10. La
seconde décode les commandes, lance les effets, copie les onze octets,
mixe et écrit les registres. Le calcul de référence en Ruby part des
durées et des périodes sources. Il vérifie dans le journal YM6 chaque
registre de la musique puis du mélange, les directions de ports, le bruit
partagé, la reprise de C et le retour au silence. Un contrôle des cycles
entre deux appels repère une trame perdue. Les journaux sont temporaires.

## Temps et mémoire

ST et STE émulés, PAL 1 Mio, partitions synthétiques par défaut. Temps en
cycles, du début du traitement après réveil à la fin de l'écriture PSG.
Le pourcentage rapporte le pire coût à une trame entière de 20 ms.
Le délai d'interruption et le code de jeu sont exclus.

| Source | Musique seule | Avec commandes et effets, moyenne | Pic | Part de trame | NgPlayFx | NgYmFx |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Animation | 472 | 1 169,3 | 1 968 | 1,23 % | 632 | 60–396 |
| Rejeu | 472 | 1 270,3 | 2 076 | 1,30 % | 580–756 | 60–396 |

Les appels incluent BSR et RTS. NgPlayFx valide tous les pas. Le pic
mesuré pour ces deux effets de trois et quatre pas ne borne donc pas
le coût d'un effet arbitrairement long.

| Élément | Octets bruts | RaidPack |
| --- | ---: | ---: |
| Code NG_YMFX seul | 232 | 229 |
| Deux effets NGF1 concaténés | 58 | 55 |
| Code suivi des effets | 290 | 282 |

Compression gloutonne sans en-tête, décodeur ni programme de mesure.
Prévoir en plus 10 octets d'état par voix et 11 octets de copie par
mixage. Les curseurs NGS1 ou NGR1 sont à la charge de l'appelant.

## File et deuxième voix

Le modèle Ruby soumet neuf demandes en 48 trames. Les effets commencés
vont à leur terme. Les demandes sont classées par priorité puis ancienneté.
C est disponible pour les effets. B est utilisable en parallèle uniquement
si R9 reste nul pendant toute la durée prévue. Cette condition suppose
la partition connue à l'avance. Le modèle compte les départs possibles
sans simuler le partage du bruit.

Avec B occupée, trois demandes démarrent immédiatement sans file. Deux
places d'attente et une expiration au-delà de deux trames permettent
quatre départs, dont deux retardés de 20 et 40 ms. Cinq demandes expirent
ou sont rejetées. Avec B libre, le test vérifie que les deux premiers
effets démarrent ensemble. Ces deux politiques sans préemption sont des
simulations sur l'hôte. Le lecteur 68000 garde la priorité immédiate sur C,
qui évite de décaler les impacts. Aucune file n'est allouée dans le jeu.

## Enveloppe matérielle

La [fiche Yamaha du YM2149, pages 7 et 8](https://bitsavers.trailing-edge.com/components/yamaha/YM2149_199209.pdf#page=7)
décrit la sélection de l'enveloppe par le bit 4 des volumes et les registres
communs de période et de forme. Une sonde séparée après les deux lectures
sélectionne l'enveloppe sur A et C. Les écritures de R11, R12 et R13
(période 0x0134, forme 10) coûtent 108 cycles avec A1 déjà positionné.
Le journal doit indiquer la forme au premier pas puis 0xFF aux deux pas
suivants pour signaler l'absence de nouvelle écriture de R13. La sonde
coupe les volumes et rétablit le mélangeur, la période et la forme.

Réserver le pilotage de l'enveloppe à un seul propriétaire. Une réécriture
de forme ne restitue pas la phase précédente. NGF1 conserve ses volumes
fixes de 0 à 15. Le journal vérifie les écritures à la cadence vidéo.
La forme d'onde, les variations dans la trame et le matériel physique
restent à contrôler séparément.
