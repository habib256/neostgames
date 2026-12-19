# Banc Pack68

Depuis la racine, suivre [l’installation du SDK](../../sdk/tools/pack68/UTILISATION.md).
Pour la sonde, préparer une compilation CMake Unix Makefiles de NeoST
avec la cible neost-moira-bare et libneost_core.a. Conserver les variables
PACK68_HOME et VASM définies pendant l’installation.

```sh
export NEOST_ROOT="$(cd ../neost && pwd)"
sh tools/pack68/probe.sh
ruby sdk/tools/pack68/test.rb
ruby sdk/tools/pack68/bench.rb banque.bin lz4-fastest zx0
# Après la construction de Megademo II et des banques de Vibe
ruby demos/neostmegademo2/scrolling/corpus68.rb > "$PACK68_HOME/results.jsonl"
```

Le dernier script accepte aussi un sous-ensemble de codecs en arguments.
La sonde utilise le 68000 de Moira en RAM plate, sans attente vidéo, disque,
TOS ni interruption. Elle compte les cycles jusqu’au RTS et compare chaque
octet au tampon d’entrée avant compression. La pile indiquée correspond
à l’écriture la plus basse observée. La sonde interdit les écritures hors
sortie et pile. Ce test ne certifie pas toutes les lectures mémoire.
Pour un PRG, on simule une page de base minimale, on exécute le chargeur
jusqu’au retour à $10000 et on compare TEXT, DATA et BSS avec une image
relogée indépendamment en Ruby. On ne lance pas le programme original.

## Megademo II, sept flux filtrés

SHOW, VIBE, SPARK, NEON, VALBRUME, FORGES et GIVRE totalisent 2 238 554
octets. Mesures des flux seuls, hors tables, remplissage, restauration des
prédictions, relogement et lecture disque. Les décodeurs sont comptés une
fois et peuvent être partagés. Chaque ligne a passé sept comparaisons.

| Format | Flux (octets) | Décodeur (octets) | Pile max observée | Cycles | Secondes à 8 MHz |
|---|---:|---:|---:|---:|---:|
| lz4-fastest | 448 784 | 3 720 | 6 | 37 888 474 | 4,74 |
| lz4-normal | 448 784 | 178 | 6 | 66 074 926 | 8,26 |
| lz4-smallest | 448 784 | 72 | 8 | 83 687 584 | 10,46 |
| zx0 | 356 436 | 82 | 8 | 98 740 362 | 12,34 |
| deflate | 325 935 | 918 | 2 888 | 143 081 992 | 17,89 |
| arj7 | 345 375 | 786 | 11 494 | 145 444 480 | 18,18 |
| strinkler | 304 272 | 160 | 3 084 | 872 973 630 | 109,12 |
| lzma | 262 006 | 10 634 | 16 864 | 1 762 935 804 | 220,37 |

LZ4-fastest produit environ 462 Kio/s en sortie, ZX0 177 Kio/s et le
décodeur C LZMA1 9,9 Kio/s. À 8 MHz, ZX0 coûte 7,61 secondes de plus que
LZ4-fastest pour 92 348 octets économisés. En première approximation, sans
recouvrement ni coût fixe et décodeurs déjà résidents, ZX0 devient plus
rapide au total sous environ 12 140 octets/s de lecture effective.
Mesurer les pistes et les transitions sur ST avant de choisir un chargeur.

Le niveau 1 de STrinkler réduit MEGA2.PRG de 31 820 à 22 644 octets,
avec 65 906 064 cycles jusqu’au point d’entrée. L-Packer en LZ4 donne
27 288 octets et 6 926 112 cycles. Sur SCROLL.PRG, STrinkler agrandit
le programme de 783 à 884 octets. Garder l’original dans ce cas.

## Rejouer le choix sans recompresser

Les [56 mesures](corpus.jsonl) contiennent les empreintes des programmes
filtrés. Le débit est une hypothèse ajustable.

```sh
ruby sdk/tools/pack68/choose.rb 12000 16384 < tools/pack68/corpus.jsonl
```

À 12 000 octets/s, le modèle propose LZ4-fastest pour FORGES, GIVRE et
VALBRUME, ZX0 pour NEON, SHOW et SPARK et ARJ 7 pour VIBE. Ce plan totalise
384 860 octets en comptant les trois routines et les gardes, et 74 379 952
cycles. À 20 000 octets/s il retient uniquement LZ4-fastest.
