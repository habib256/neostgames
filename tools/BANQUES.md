# Choix de compression sur ST et STE

## Refaire les mesures

Depuis la racine, partir d'une construction complète. Pour conserver
une révision précise, passer à [bench_banks.rb](bench_banks.rb) un dossier
contenant PORT.PAK, marees.dat, marees.i et continent/VAL.PAK de la même
construction. Par défaut le script lit games/valbrume/out. Il ne réécrit
aucune banque.

```sh
export VASM="$PWD/tools/bin/vasmm68k_mot" NEOST_ROOT="$(cd ../neost && pwd)"
SIZES_ONLY=1 OPTIMAL=1 ruby tools/bench_banks.rb
REFERENCE=1 ruby tools/bench_banks.rb
REFERENCE=1 FAST=1 OPTIMAL=1 DETAIL=1 ruby tools/bench_banks.rb
REFERENCE=1 BATCH=Market FAST=1 OPTIMAL=1 ruby tools/bench_banks.rb
```

Le premier appel suffit pour les tailles, sans émulateur. Les autres
contrôlent tous les octets dépliés sur les deux machines. BATCH accepte
Port, Lighthouse, Districts, Val ou Market. Market désigne le premier
quartier pris séparément. Ne pas l'ajouter au total des six quartiers.
Par défaut, la première colonne correspond aux flux effectivement lus.
REFERENCE=1 les réencode avec anticipation et profondeur 256 pour
retrouver la comparaison initiale après passage à RaidPack optimal.

## Valbrume I, port VBPC et vallée VBV2

La troisième série consignée dans le [banc du jeu](../games/valbrume/raid/BANC.md)
modifie les données fournies au compresseur. Les lots RaidPack optimaux
occupent 90 624 octets pour le port, 41 472 pour le phare, 75 776 pour les
six quartiers et 53 760 pour la vallée. Le fichier du port contient en
outre les six portraits en un lot de 15 360 octets. Ce lot est exclu des
quatre groupes mesurés ici pour garder le même périmètre que ci-dessous.
Les données du port utilisent les dix chutes de Bram présentes
dans le premier acte. Le contrôle 68000 se lance avec
`ruby games/valbrume/raid/transport.rb` après la construction.

## Mesures précédentes, port VBPB et vallée VBVA

Lot principal de 14 flux, cinq flux pour le phare, six quartiers et
quatre flux pour la vallée. Le banc conserve les transformations déjà
appliquées par le jeu, les limites des blocs et l'ordre des ressources.
Pour le port et la vallée, ajouter 512 octets d'index. Le phare possède
un index de 20 octets. Aligner chaque quartier au mot, puis chacun des
quatre lots sur un secteur de 512 octets.

| Lot | Référence | RaidPack optimal | Dense | Gain Dense sur la référence |
|---|---:|---:|---:|---:|
| Port principal | 109 568 | 108 544 | 87 040 | 22 528 |
| Phare | 44 544 | 43 008 | 32 768 | 11 776 |
| Six quartiers | 75 264 | 74 752 | 56 832 | 18 432 |
| Vallée | 57 856 | 57 856 | 51 200 | 6 656 |
| **Total en octets** | **287 232** | **284 160** | **227 840** | **59 392** |

Les quatre lots reconstruits avec RaidPack optimal occupent déjà
284 160 octets. Il reste donc 56 320 octets (55 Kio) à gagner en
Dense à partir de cette version. Les 58 Kio depuis la référence
incluent les 3 Kio déjà gagnés. Ces deux estimations précèdent
l'intégration du lecteur, la signalisation du format et les éventuels
changements de répartition
en RAM. NgDenseSafe seul pèse 794 octets de TEXT. La disquette garde sa
capacité. Une économie sur les flux libère des secteurs. Le tableau
n'inclut ni les autres ressources ni les métadonnées du système de fichiers.

### Décompression seule

NeoST, 68000, PAL 1 Mio, TOS 1.04 et 1.62. Pour chaque lot, somme du
BSR au retour sur les blocs indépendants, interruptions masquées.
Résultats identiques sur ST et STE. Une trame de 160 256 cycles vaut
20 ms. Exclure les lectures, le contrôle d'intégrité et la remise en
ordre des données propres au jeu. Les quartiers se chargent à la demande.

| Lot | RaidPack de référence | Rapide, même flux | Optimal + rapide | Dense borné |
|---|---:|---:|---:|---:|
| Port principal | 1 634,80 ms | 1 305,56 ms | 1 261,17 ms | 3 400,24 ms |
| Phare | 828,87 ms | 668,63 ms | 642,10 ms | 1 481,84 ms |
| Six quartiers | 1 047,45 ms | 785,04 ms | 756,70 ms | 2 261,78 ms |
| Vallée | 484,17 ms | 297,60 ms | 283,55 ms | 1 510,76 ms |
| **Total** | **3 995,28 ms** | **3 056,84 ms** | **2 943,52 ms** | **8 654,61 ms** |
| Marché seul | 163,68 ms | 117,84 ms | 112,47 ms | 391,67 ms |

Le marché contient déjà les pixels par paires. Pour retrouver les quatre
plans à partir de ces 27 600 octets, il faut aussi former la table et
convertir 3 450 groupes. Le sélecteur peut inclure ce coût en partant du
fichier planaire original. Le premier profil des quatre lots donne les
cycles bruts ci-dessous pour les lecteurs bornés.

| Lot | Référence | Optimal + rapide | Dense | Pic de référence | Pic Dense |
|---|---:|---:|---:|---:|---:|
| Port | 13 099 300 | 10 105 508 | 27 245 472 | 82 067 | 82 174 |
| Phare | 6 641 548 | 5 144 984 | 11 873 652 | 43 372 | 45 684 |
| Quartiers | 8 393 020 | 6 063 316 | 18 123 164 | 41 471 | 43 464 |
| Vallée | 3 879 528 | 2 272 052 | 12 105 388 | 45 834 | 48 890 |

Les pics en octets correspondent au plus grand couple entrée utile et
sortie d'un seul bloc, plus la réserve de 5 408 octets pour Dense, hors
code, pile et alignement. Remplacer l'entrée par tout le lot si le jeu
le garde en RAM. La réserve est réutilisable après chaque bloc.

### Décider par bloc

Par rapport à RaidPack optimal + rapide, Dense récupère le temps CPU
supplémentaire par les seules lectures si le débit effectif tombe sous
9,82 Kio/s pour le port, 11,91 pour le phare, 11,63 pour les quartiers
ou 5,30 pour la vallée. Ces seuils divisent les octets de différence sur
disque par les secondes supplémentaires. Ils supposent des lectures
séquentielles, une seule décompression et les mêmes attentes de piste.
Un bloc résident déplié à chaque visite favorise le décodeur rapide.

Sur VBPB, les blocs 2 et 4 (depuis zéro) occupent 173 et 280 octets avec
RaidPack optimal, contre 256 et 294 en Dense. RaidPack est aussi plus
rapide sur ces deux blocs. Les blocs 5 et 6 gagnent ensemble 9 130 octets
utiles en Dense et ajoutent environ 908 ms de calcul. Vérifier l'arrondi
du lot complet avant de changer ces deux entrées.

Les résultats de l'ancienne révision VBPA restent distincts. Son lot
principal brut de 230 104 octets donnait 114 563 octets en RaidPack,
113 149 en optimal et 91 062 en Dense, avant alignement. Les mêmes
mesures sur VBPB donnent 109 051, 107 565 et 86 236. Les trois autres
lots ont les mêmes flux. Ces économies ne s'additionnent pas.

## Sélection à la construction

Sur une ressource autonome, le [sélecteur du SDK](../sdk/README.md#choosing-a-codec-for-an-external-asset)
peut comparer les transformations, le code du lecteur et le temps de
conversion final. Voici un essai du marché avec une limite de 64 Kio
et 300 ms. Ces plafonds sont des paramètres d'exemple.

```sh
mkdir -p out/bench
ruby sdk/tools/select.rb --columns 160 --sector 512 --name Market \
  --ram 65536 --max-ms 300 --report out/bench/market.json \
  games/valbrume/out/port/market.dat out/bench/MARKET
```

Sur les 27 600 octets planaires du marché VBPB, 77 des 91 combinaisons
respectent les 64 Kio et ont été vérifiées octet par octet. Les 14 autres
regroupent les octets après les différences par pas de 2 ou 8. Elles
demandent au moins 71 084 octets et sont éliminées avant le chronométrage.
Les deux machines donnent les mêmes durées
pour ces trois choix. Le temps va du JSR au retour, préparation des
tables et restitution des plans comprises. Les lectures restent à part.

| Objectif | Choix | PAK aligné | Lecteur | Total | Pic RAM | Cycles | Durée |
|---|---|---:|---:|---:|---:|---:|---:|
| Vitesse | Optimal rapide, plans directs | 15 360 | 380 | 15 740 | 43 360 | 670 192 | 83,64 ms |
| Taille sous 300 ms | Optimal rapide, paires et table de 4 Kio | 13 824 | 608 | 14 432 | 46 148 | 2 382 056 | 297,28 ms |
| Taille seule | Dense, paires et table de 1 Kio | 10 752 | 1 046 | 11 798 | 44 842 | 4 910 424 | 612,82 ms |

Les plans directs évitent toute conversion. Ils conviennent à un décor
souvent réaffiché. Pour le choix intermédiaire, la marge avant 300 ms
est inférieure à une trame. Prévoir séparément les interruptions du jeu.
Avec Dense, la table de conversion reprend la réserve du décodeur.
Pour comparer ces objectifs sur le même poste, ajouter
`--reuse out/bench/market.json` et remplacer `--max-ms 300` par
`--fastest` ou l'omettre pour minimiser la taille.

Le PAK et son include sont liés. Cette paire se charge par le
[contrat du SDK](../sdk/docs/CONTRATS.md#blocs-sélectionnés-à-la-construction).
Le format historique de PORT.PAK attend RaidPack. Une intégration dans
ce conteneur doit versionner l'index, partager les décodeurs, conserver
les contrôles de sommes et vérifier les réserves du jeu.

### Six décors dans une banque NGB1 résidente

Cet essai repart des six images planaires de 27 600 octets. On lit une
seule fois la banque et on réutilise la même sortie à chaque changement
de quartier. Le premier appel mesure quatre combinaisons par entrée
sur ST et STE. Le second réutilise ces mesures, en imposant 100 ms au
marché seul. Chaque commande produit une banque et son include.

```sh
port=games/valbrume/out/port
mkdir -p out/bench
set -- --bank --name Port --filters plain,pairs-wide \
  --codecs optimal-fast,dense --sector 512 --ram 120000 \
  "MARKET=$port/market.dat" "YARD=$port/yard.dat" "FORGE=$port/forge.dat" \
  "GROTTO=$port/grotto.dat" "LOCK=$port/lock.dat" "BEACON=$port/beacon.dat"
ruby sdk/tools/select.rb --max-ms 300 --report out/bench/port.json \
  "$@" out/bench/QUART
ruby sdk/tools/select.rb --limit-ms MARKET=100 --reuse out/bench/port.json \
  --report out/bench/mixte.json "$@" out/bench/MIXTE
```

Le total compte le PAK arrondi au secteur et le code partagé de l'include.
Le pic de RAM comprend le fichier exact, le code, la sortie, le travail
et la pile du lecteur. L'accès au répertoire par NG_BANK est commun au
jeu et exclu de ces chiffres. Les temps additionnent un appel de chaque
lecteur, remise en ordre comprise, hors disque et interruptions.

| Politique | PAK exact | Code | Total | Pic RAM | Calcul des six |
|---|---:|---:|---:|---:|---:|
| Vitesse | 85 896 | 700 | 86 716 | 114 216 | 628,63 ms |
| 300 ms par décor | 84 448 | 928 | 85 408 | 117 092 | 842,27 ms |
| 330 ms par décor | 74 442 | 1 008 | 75 760 | 107 166 | 1 865,59 ms |
| 100 ms au marché seul | 61 506 | 1 786 | 63 738 | 96 336 | 2 877,80 ms |
| Taille seule | 56 790 | 1 486 | 58 318 | 91 320 | 3 370,64 ms |

À 300 ms, seul le marché peut conserver les paires de pixels. À 330 ms,
les six décors y passent avec RaidPack optimal rapide. Le plafond
réservé au marché donne un lecteur RaidPack direct à 83,64 ms et cinq
lecteurs Dense avec paires entre 498,85 et 586,39 ms. La comparaison
octet par octet des banques à 300 ms et mixte emploie les fichiers
NGB1 et les lecteurs finaux. À 24 Kio/s, le modèle de lecture retient
les six plans directs. À 8 Kio/s, il choisit six flux Dense.

Une deuxième recherche de taille sans restriction de lecteurs, avec
`--columns 160`, retient Dense et la petite table de paires. Le code
partagé pèse 1 446 octets au lieu de 6 × 1 046. Avec `--dense-deep`,
le fichier passe de 56 790 à 56 556 octets sans changer son occupation
de 56 832 octets sur disque. Le total reste à 58 278 octets. Les six
dépliages de la variante approfondie prennent ensemble 3 572,15 ms.

### De la lecture du fichier au premier décor

Le [banc sur disquette](../sdk/benchmarks/bank_disk.rb) construit une
copie de 720 Kio pour chaque essai. Il amorce le PRG de test dans AUTO
avec le lecteur normal de NeoST et compare les 165 600 octets produits
aux fichiers d'origine. Le programme conserve les six sorties pour
cette vérification. La RAM de ce banc est donc supérieure à celle du
jeu qui réutilise la même zone. Après les deux commandes précédentes,
en gardant la valeur de `port`, lancer par exemple

```sh
for bank in QUART MIXTE; do
  ruby sdk/benchmarks/bank_disk.rb Port "out/bench/$bank" \
    "MARKET=$port/market.dat" "YARD=$port/yard.dat" "FORGE=$port/forge.dat" \
    "GROTTO=$port/grotto.dat" "LOCK=$port/lock.dat" "BEACON=$port/beacon.dat"
done
```

Le programme est déjà chargé au début de la mesure. Chaque cellule
donne les **trames ST / STE** à 50 Hz. La lecture inclut ouverture,
lecture, fermeture et validation de la banque entière. Les deux autres
colonnes partent du même instant et incluent cette lecture. Chaque
décor est déplié une fois, dans l'ordre des arguments. Le compteur
du TOS inclut les interruptions et arrondit à la trame.

| Politique | Lecture seule | Marché disponible | Six décors disponibles |
|---|---:|---:|---:|
| Vitesse, plans directs | 392 / 396 | 397 / 401 | 425 / 429 |
| Débit modélisé de 10,7 Kio/s | 387 / 391 | 392 / 396 | 429 / 433 |
| 300 ms par décor | 380 / 384 | 396 / 400 | 424 / 428 |
| 330 ms par décor | 349 / 353 | 365 / 369 | 445 / 449 |
| 100 ms au marché seul | 278 / 282 | 283 / 287 | 426 / 430 |
| Dense, paires et table de 4 Kio | 265 / 259 | 295 / 289 | 437 / 432 |
| Dense approfondi, paires et table de 1 Kio | 265 / 259 | 297 / 291 | 448 / 442 |

La banque mixte donne accès au marché en **5,66 s sur ST et 5,74 s
sur STE**, soit 2,26 s plus tôt que le profil à 300 ms. Après six
dépliages, elle demande deux trames de plus. Si les autres quartiers
reviennent souvent, leur coût de dépliage revient à chaque visite.
La limite de 300 ms concerne le calcul sans interruption. Dans le
programme complet, le compteur du marché indique 16 trames (320 ms)
pour ce profil. Les écarts de lecture entre machines et entre placements
de fichiers justifient un dernier essai sur la disquette du jeu.

## Essais sur des versions antérieures

**Valbrume II**. Sur un CLIMB.PRG autonome de 432 407 octets, le premier
vecteur VBL installé par le jeu arrive aux trames ci-dessous. Démarrage
AUTO depuis des copies de disquettes normales dans NeoST, sans accélérer
le lecteur. Après 20 trames, 20 à droite et 20 au neutre, la tour bouge
et la durée lue reste de deux VBL, avec un décalage d'une trame possible
au départ. Le lanceur de campagne possède sa propre chaîne ZX0.

| Variante | PRG | ST | STE |
|---|---:|---:|---:|
| RaidPack avec anticipation | 276 878 | 2 082 | 2 584 |
| Optimal + rapide | 274 154 | 2 059 | 2 560 |
| Dense | 238 274 | 2 192 | 2 693 |
| Dense et séparation par 16 Kio | 226 558 | 2 153 | 2 655 |

**Valbrume III**. Sur une banque de 549 706 octets dépliée sur place
dans 549 712 octets, contrôle intégral des données en RAM. Les durées
arrondies à la trame excluent le disque. La dernière variante réserve
aussi 4 096 octets temporaires. Le dernier octet de bourrage éventuel
est exclu de la longueur passée au décodeur.

| Variante | Flux | Déplacement | Dépliage | Remise en ordre |
|---|---:|---:|---:|---:|
| Anticipation | 255 800 | 29 | 137 | 0 |
| Optimal | 247 776 | 28 | 132–133 | 0 |
| Optimal + rapide | 247 776 | 28 | 107 | 0 |
| Optimal + rapide et séparation par 8 Kio | 211 766 | 24 | 108 | 46 |

## Démarrage des jeux

Chaque comparaison ci-dessous conserve les mêmes données de jeu et
inclut le code de décompression. Le [banc du SDK](../sdk/benchmarks/boot.rb)
démarre une copie en lecture seule de la disquette avec le lecteur à
vitesse normale dans NeoST, ST et STE PAL à 1 Mio. Il s'arrête à la
première trame où le vecteur VBL pointe sur les instructions du jeu après
relogement. Cette durée inclut le TOS. Le premier affichage complet et
la cadence en jeu sont des mesures distinctes.

| Jeu et variante | PRG brut | AUTO | TEXT + DATA + BSS | Trame ST | Trame STE |
|---|---:|---:|---:|---:|---:|
| Étincelle, colonnes contiguës | 15 943 | 8 694 | 111 392 | 285 | 786 |
| Étincelle, table reconstruite | 15 579 | 8 508 | 109 168 | 285 | 785 |
| Montée autonome, anticipation | 456 995 | 284 244 | 944 880 | 1 824 | 2 325 |
| Montée, optimal rapide, séparation par 8 Kio, ancien chargeur | 456 995 | 269 912 | 944 880 | 1 767 | 2 268 |
| Montée, même flux et nouveau chargeur | 456 995 | 269 974 | 944 880 | 1 713 | 2 213 |
| Montée de 2edbd45, anticipation | 457 852 | 284 712 | 946 450 | 1 815 | 2 316 |
| Montée de 2edbd45, optimal rapide, séparation par 8 Kio | 457 852 | 270 418 | 946 450 | 1 704 | 2 204 |
| Valbrume III, banque avec anticipation | 368 784 | 368 784 | 867 750 | 2 026 | 2 526 |
| Valbrume III, banque optimale rapide et séparation par 8 Kio | 324 083 | 324 083 | 868 028 | 1 824 | 2 325 |

**Étincelle** réutilise la source des sprites pour deux tampons de
restauration et conserve Dense pour son petit programme. La table de
phases est construite au démarrage. Voir les [cycles par image](../games/etincelle/README.md#performance).

**Valbrume II** utilise `--optimal --fast-raid --auto-filters` pour la
montée seule. Avec le même flux, le déplacement par blocs et l'effacement
de la BSS par MOVEM coûtent 62 octets et gagnent 54 et 55 trames.
Par rapport à `--lazy`, le gain total est de 14 270 octets et 2,22 s
sur ST, 2,24 s sur STE. La version issue de `2edbd45` économise
14 294 octets avec les mêmes gains de temps. La campagne utilise son
propre lanceur. Relancer le sélecteur après une modification du jeu.
Sur le PRG brut de 440 286 octets de `7d98c0c`, il choisit la séparation
par 16 Kio et réduit le programme dans AUTO de 275 338 à 260 338 octets.

**Valbrume III** intègre la banque directement au PRG. Le flux de 204 097
octets occupe 204 098 octets avec bourrage, contre 249 080 auparavant.
La zone de dépliage reste de 486 112 octets. La remise en ordre emprunte
4 096 octets au futur décor. Le chargeur et les relogements ramènent le
gain net à 44 701 octets. Il faut 278 octets résidents supplémentaires.
Le banc compare les 486 102 octets restitués à la banque d'origine sur
chaque machine. Le gain de 202 et 201 trames représente 4,04 s et 4,02 s.

### Gain du décodeur RaidPack interne et de la remise en ordre

Sur les mêmes sources de jeux que dans `578f80a`, le [saut selon la
longueur](../sdk/docs/PREDICTION.md#raidpack-optimal) dans RaidPack
et les déplacements fixes de MOVEP dans NgInterleave réduisent encore
le temps de démarrage. Les flux sont identiques. Les valeurs de cette
table incluent le coût des deux routines, sans additionner de gains
théoriques de compression.

| Programme | AUTO avant → après | RAM avant → après | Trame ST | Trame STE |
|---|---:|---:|---:|---:|
| Montée autonome | 270 418 → 270 386 | 946 450 → 946 450 | 1 704 → 1 687 | 2 204 → 2 188 |
| Valbrume III | 324 083 → 324 050 | 868 028 → 867 996 | 1 824 → 1 804 | 2 325 → 2 305 |

Sur les deux machines, la banque de 486 102 octets est identique après
dépliage et remise en ordre. En prenant les versions avec anticipation
comme référence, la montée gagne 14 326 octets et 2,56 s. Valbrume III
gagne 44 734 octets et 4,44 s sur ST, 4,42 s sur STE, pour 246 octets
résidents supplémentaires. Les tailles évoluent avec les contenus des
jeux. Comparer les variantes à partir du même programme ou de la même banque.

À la racine du dépôt, `make bench-boot` reconstruit ces trois disquettes
et lance les mesures. Prévoir un compilateur C99 sur l’hôte et les deux
ROM locales. Pour mesurer un seul jeu déjà construit, exporter les chemins
puis exécuter la commande Ruby correspondante.

```sh
export VASM="$PWD/tools/bin/vasmm68k_mot" NEOST_ROOT="$(cd ../neost && pwd)"
e=games/etincelle/out
m=games/valbrume2/montee/out
d=games/valbrume3/out
ruby sdk/benchmarks/boot.rb "$e/Etincelle.st" "$e/SPARK.PRG" "$e/spark.lst" Vbl
ruby sdk/benchmarks/boot.rb "$m/Montee.st" "$m/CLIMB.PRG" "$m/montee.lst" Vertical
ruby sdk/benchmarks/boot.rb "$d/Descent.st" "$d/SNOW.PRG" "$d/glisse.lst" Vbl "Banque=$d/banque.bin"
```
