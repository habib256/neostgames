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

Le compacteur exige un programme relogeable sans symboles et une BSS suffisante. Le chargeur copie son décodeur en fin de mémoire, restitue TEXT et DATA, inverse le filtre, applique les relogements, efface la BSS puis passe la main au programme. Les zones ne changent donc aucune adresse.

### Comparer les filtres

```sh
ruby tools/pack.rb "$VASM" jeu.prg essai.prg --dense --auto-filters
ruby tools/pack.rb "$VASM" jeu.prg essai.prg --dense 56036:245760:640:0
ruby tools/pack.rb "$VASM" jeu.prg essai.prg --optimal --auto-filters
```

Le deuxième exemple suppose la disposition décrite ci-dessus. Choisir au
plus un mode parmi `--lazy`, `--optimal`, `--dense` et `--dense-deep`.
Tous acceptent la prédiction. L'option `--rasters` reste réservée à Dense.

Avec `pack.rb --dense-deep`, `dense.rb --deep` ou
`NgDense.compress(octets, deep:true)`, le générateur
calcule d'abord la solution normale à 96 candidats et trois passes par
tranche. Il compare ensuite les sept passes à 512 candidats et garde la
meilleure taille en bits, tables comprises. Ce travail supplémentaire se
fait sur l'hôte. Le format, le lecteur et la mémoire du 68000 restent
identiques. Une tranche brute peut toujours servir de dictionnaire.

Avec `--auto-filters`, le compacteur essaie le flux ordinaire, les deltas
de pas 2, 4, 8, 10 et 160, les paires de pixels et la séparation des
octets forts et faibles. Sans régions il traite
DATA si ce segment existe et commence à une adresse paire, sinon TEXT et
DATA ensemble. Si des régions sont fournies, il essaie aussi les paramètres
demandés et les voisins 0, −5 et +4 avec les pas indiqués, lorsque la
géométrie le permet. Il compare un filtre à la fois sur les régions
admissibles. Les groupes incomplets en fin de région restent inchangés
en mode paires. Chaque variante passe par le même codeur.

Pour les données sur mots, `Prediction.split_words` rapproche les octets
de même poids par blocs. Les trois tailles essayées sont 2 048, 8 192
et 16 384 octets. L'inverse [NgInterleave](CONTRATS.md#ng_interleave)
réutilise un demi-bloc de BSS après les relogements stockés. Un candidat
dont la réserve chevaucherait le chargeur est exclu. Les derniers octets
qui ne remplissent pas un bloc restent dans l'ordre initial.

Le choix porte sur la taille du **PRG assemblé**, tables, code et alignement
compris. La première variante garde la priorité à égalité. Le chargeur
dispose de 1 024 octets hors flux. Les variantes trop grandes sont écartées.
La table des paires est construite après la copie des données, juste après
les relogements en mémoire. Elle réutilise la BSS initiale. Vérifier
les [marges de dépliage](CONTRATS.md) et le temps de démarrage avant de
retenir le fichier. L'essai automatique optimise les octets sur disque.

Pour conserver les constructions existantes, en RaidPack ordinaire ou
`--lazy` avec des zones manuelles et sans recherche automatique, le flux
filtré utilise le parseur historique. Le gain doit couvrir la table et
128 octets de réserve avant l'assemblage du candidat.

### RaidPack optimal

Sur l'hôte, `RaidPack.compresse(octets, optimal: true)` utilise un outil
C99. Pour plusieurs blocs, appeler `RaidPack.with_optimal { |encode| ... }`
et appliquer `encode.call(octets)` à chacun. Le programme cherche le plus
petit flux compatible avec des copies de 4 à 65 535 octets, des distances
de 1 à 65 535 et le dernier jeton obligatoire. Les distances coûtent
toutes deux octets. La plus longue copie disponible à chaque position
suffit donc à représenter les choix plus courts. Le calcul du chemin de
coût minimal tient compte des extensions de longueur par 255. Le format
et le décodeur 68000 restent identiques. Mesurer aussi les cycles, car
deux découpages de même taille peuvent avoir des durées différentes.

Pour une banque **interne de confiance** qui partage son tampon avec la
sortie, préparer les réservations sur l'hôte.

```ruby
flux = RaidPack.compresse(original, optimal: true)
taille = flux.bytesize
zone = RaidPack.in_place_bytes(flux)
stockage = flux + (taille.odd? ? "\0".b : ''.b)
```

Le calcul suit l'avance maximale de l'écriture sur la lecture, y compris
avant les derniers littéraux. La zone est arrondie au multiple de 16
supérieur ou égal (`alignment:` pair configurable). Déplacer `stockage`
en fin de zone par mots en partant de la fin. Appeler Decompacte avec
A0 au premier octet ainsi déplacé, D0.L = `taille` sans bourrage, A1 au
début de la zone. La taille brute doit être connue. La routine avance A0
et A1, détruit A2–A3, D0–D3 et CCR. Utiliser DecompacteSur avec des
tampons distincts pour une banque RaidPack venant du disque.

Avec `NG_PACK_FAST` dans le programme, ou `--fast-raid` pour le PRG
autoextractible, les suites de seize octets sont déroulées. Les accès
restent séquentiels, y compris à distance un. Le code de Decompacte passe
de 74 à 180 octets. Avec DecompacteSur, l'ensemble passe de 250 à 496
octets. Les registres et tailles de tampon sont identiques. Ce réglage
se combine avec les trois parseurs RaidPack.

Dans le lecteur interne rapide, la longueur commande directement le
saut dans une suite de seize MOVE.B. Une copie de quatre octets évite
le saut indexé. Pour les longueurs étendues, D3.L compte les groupes
complets, D0.W détermine l'entrée du premier groupe. Le [test
68000](../tests/raid_fast.rb) déplie 45 séquences sur adresses impaires,
avec des distances de un à trois et des extensions de longueur par 255.
Pour le même flux de 3 993 octets donnant 7 743 octets, le temps passe
de 137 656 à 119 604 cycles sur ST et STE émulés et le code de 208 à
180 octets. Les accès restent séquentiels. Le lecteur borné seul
(`NG_PACK_SAFE_ONLY`, `NG_PACK_FAST`) reste identique à 316 octets.

Pour les PRG, `--fast-raid` accélère également la copie vers le haut
et l'effacement final de la BSS par blocs de 32 octets. Ces deux changements
ajoutent 62 octets aux 106 du décodeur rapide. Les seize derniers
octets de code s'exécutent sur la pile du TOS. Le premier bloc est effacé
avant la boucle pour gérer aussi une BSS de taille paire non multiple de
32. Le [banc de démarrage](../README.md#measuring-boot-time) compare les
PRG sur disquette jusqu'à l'installation de la VBL.

Pour une banque incorporée, les dimensions ci-dessous sont des constantes
fournies par le générateur. `Stockage` inclut le bourrage, `Utile` l'exclut.

```asm
    include "asm/common/pack_move.i"
    lea Banque+Stockage,a0
    lea Banque+Zone,a1
    NgPackMove Stockage
    movea.l a1,a0
    lea Banque,a1
    move.l #Utile,d0
    bsr Decompacte
```

Pour les flux externes, [NgDenseSafe](CONTRATS.md#ng_dense_safe) accepte
la sortie de `NgDense.compress`. Si une prédiction a été appliquée avant
compression, appeler son inverse uniquement après le succès du décodeur,
avec la table de confiance correspondant à cette taille exacte.

### Choisir pour une ressource externe

[select.rb](../tools/select.rb) évalue les variantes brutes, les écarts
sur mots, les paires de pixels, la séparation des octets et, sur indication
du pas de ligne, des colonnes de groupes planaires. Les colonnes donnent
deux variantes supplémentaires après conversion en paires. La conversion
large économise des décalages au prix d'une table plus grande. La réserve
est commune aux étapes successives. Le générateur retient le maximum
de leurs besoins. Il assemble le lecteur réel de chaque combinaison.

Pour un chargeur intégré, limiter les essais avec `--codecs` et
`--filters`, ou les arguments Ruby `codecs:` et `filters:`. Les listes
utilisent les noms du rapport. Par exemple, `--codecs lazy-fast,optimal-fast
--filters plain,pairs-wide` compare quatre possibilités. La sélection se
fait avant l'assemblage. Un filtre exigeant une géométrie incompatible
avec la ressource ne produit aucun candidat.

Le filtre `delta-4+bytes` applique les différences entre mots espacés de
quatre octets, puis sépare les quatre octets de chaque enregistrement.
Chaque pas pair demandé jusqu’à 32 766 peut fournir cette variante si
la taille est un multiple du pas et reste sous 131 072 octets inclus.
La restitution utilise un tampon de la taille du bloc. L’option Ruby
`Prediction.columns(data,4,delta:4)` produit le même rangement.
`Prediction.masked_pairs` sépare les masques des groupes de dix octets
avant de transformer les quatre plans en couples de pixels.
`Prediction.shared` retire un intervalle uniquement après comparaison
octet par octet avec la ressource qui restera en mémoire.

Le calcul des colonnes graphiques se limite à des bandes de 4 Kio au plus. Une
dernière bande partielle reste en ordre linéaire. Les deux formes du
décodeur RaidPack acceptent les flux classiques, avec anticipation ou
optimaux. Dense utilise toujours le lecteur borné. À configuration
identique, le programme de mesure déduplique les couples flux/lecteur.
Il vérifie chaque octet après exécution des instructions produites.

Par défaut, comparer le fichier aligné et le code du lecteur. En présence
de plafonds, écarter les dépassements de RAM puis de temps de dépliage
et de conversion. Avec `--fastest`, minimiser la durée observée sur la
plus lente des deux machines. Avec `--read-kib D`, minimiser la somme de
cette durée et de `1000 × (octets du fichier + code) / (1024 × D)` en ms.
Ce modèle suppose une seule lecture de chaque octet et aucune attente de
piste. Choisir D d'après le support cible. À coût égal, le lecteur le plus
petit avec son fichier passe en premier, puis la durée si connue et la RAM.

Le [banc](../benchmarks/select.rb) embarque une copie de contrôle du bloc
original et fractionne les essais pour 1 Mio. Il peut demander de scinder
une ressource même si le jeu seul tiendrait en RAM. Utiliser de préférence
le niveau de découpage réellement chargé par le jeu.

### Banque résidente

Avec [`--bank`](CONTRATS.md#banques-ngb1-à-lecteurs-partagés), les
entrées peuvent employer des formats différents, y compris les deux
lecteurs RaidPack. Le coût inclut un seul répertoire NGB1 et les routines
partagées. Le fichier reste en mémoire. Réserver la plus grande sortie et
la plus grande zone de travail, réutilisées à chaque appel.

Pour chronométrer seulement une entrée critique, employer par exemple
`--limit-ms EAST=100`. Ajouter `--max-ms 500` donne un plafond de 500 ms
à toutes les autres. Le plus strict des deux plafonds prévaut. Les mesures
de chaque candidat couvrent le même corps de lecteur et les mêmes appels
relatifs que dans la banque, hors recherche de l'entrée. Les coûts de
`--fastest` et `--read-kib` supposent une décompression de chaque entrée.
Le [test ST et STE](../tests/selected_bank.rb) exerce le fichier et
l'include finaux avec des lecteurs mélangés.

### Ordre des octets

Le décodeur de `pack.rb` attend des distances en gros-boutiste. Le format LZ4 standard utilise l’ordre inverse. Les deux décodeurs peuvent partager la routine de prédiction.


### Choix à l’échelle de la disquette

[NgSelect::Storage](../tools/storage.rb) traite les petits lots dont
le jeu fournit le lecteur. Chaque entrée de `variants` donne un tableau
de possibilités, chacune avec `bytes` (bourrage individuel compris)
et `ms` (durée du lecteur). Chaque fichier regroupe des lots définis
par leur entête en octets et la liste des noms de ressources.

```ruby
plan = NgSelect::Storage.select(variants,
  files: { scenes: [[512, [:sky, :ground]], [0, [:dialogue]]] },
  sector: 512, cluster: 1024, weights: { dialogue: 3 }, budget: 65536) do |selection|
  sizes = selection.values.map { |v| v.fetch(:bytes) }
  NgSelect::Storage.place(sizes, [16384, 32768, 24576], variable: 2, fragment: true)
end
```

Le sélecteur arrondit chaque lot en secteurs puis chaque fichier en grappes.
Il minimise le temps pondéré sous le budget. Sans budget, l’espace alloué
prime. Le bloc Ruby peut contrôler plusieurs implantations successives et
renvoyer `nil` si l’une échoue. Le placement accepte des tailles paires,
réduit l’occupation de la réserve variable et permet de partager au plus
une ressource entre plusieurs réserves. Les triplets de `parts` donnent
l’indice de la réserve, le décalage et la longueur, dans l’ordre du flux.
Le lecteur doit réunir les fragments avant le dépliage. La recherche
énumère les combinaisons et convient donc à de petits ensembles.
