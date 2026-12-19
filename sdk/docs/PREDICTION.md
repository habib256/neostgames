# Prédiction avant compression

Le filtre s’applique à des mots 16 bits en gros-boutiste. Il conserve tous les octets et les positions dans le fichier, ce qui permet de le placer entre l’assemblage et le compacteur choisi. Il faut appliquer l’inverse après la décompression et avant de corriger les adresses du programme.

## Banques de données

```ruby
require_relative 'tools/prediction'
original = File.binread('positions.bin')
filtre = Prediction.new(original)
filtre.ajouter(0, original.size, 640, 0)
File.binwrite('positions.delta', filtre.encoder)
File.binwrite('positions.tbl', filtre.table)
```

Dans cet exemple chaque pose contient 320 mots de position. Compresser ensuite le fichier delta avec le codeur de son choix. Conserver la table en clair avec le décodeur. Comparer les tailles en comptant la table et le code supplémentaire.

| Argument de `ajouter` | Unité et sens |
|---|---|
| Début | Octets depuis le début de la banque |
| Longueur | Octets de la région à prédire |
| Pas | Octets entre deux phases successives, de 2 à 65 534 |
| Voisin | Distance signée en mots vers le même plan du groupe voisin. Zéro pour le delta arithmétique, +4 pour une bande quatre plans vers la gauche, −5 pour un sprite avec masque vers la droite |

Les trois premiers arguments sont pairs. Les régions sont disjointes. La valeur absolue du voisin est limitée à 127 et sa distance en octets doit rester inférieure au pas. La première phase et les mots sans voisin restent bruts. Le filtre vérifie l’aller-retour sur l’hôte. Un éventuel dernier octet isolé hors région est conservé.

Sur 68000, inclure `asm/common/prediction.i`. A0 pointe sur la table paire produite par l’outil et A1 sur la base paire du fichier déplié. Appeler `bsr NgRestaurePredictions`. A0, A2 à A4 et D0 à D3 sont modifiés. Le traitement se fait sur place sans allocation. La table de confiance est une suite de décalages longs et de trois mots (pas, déplacement en octets, nombre de mots moins un), terminée par un décalage long nul. Le générateur scinde les plages après 65 536 mots. La routine ne valide pas les tables fournies par des tiers.

## PRG autoextractible

Depuis le SDK, utiliser `ruby tools/pack.rb /chemin/vasmm68k_mot source.prg cible.prg`. Pour demander une prédiction, ajouter un argument décimal `début:longueur:pas:voisin` par région. Par exemple `56036:245760:640:0` désigne 384 poses de 320 mots à l’offset 56 036. Cet offset est **relatif au début de TEXT**, donc retirer 28 à la position dans le fichier PRG. Le déterminer sur le binaire exact à compacter. Ne jamais viser les relogements.

Le compacteur exige un programme relogeable sans symboles et une BSS suffisante. Il garde le flux ordinaire si le gain ne couvre pas la table et la réserve de 128 octets pour le code d’inversion. Sans zones supplémentaires, il suit le chemin historique. Le chargeur copie son décodeur en fin de mémoire, restitue TEXT et DATA, inverse la prédiction, applique les relogements, efface la BSS puis passe la main au programme.

Le décodeur de `pack.rb` attend des distances en gros-boutiste. Le format LZ4 standard utilise l’ordre inverse. Les deux décodeurs peuvent partager la routine de prédiction.
