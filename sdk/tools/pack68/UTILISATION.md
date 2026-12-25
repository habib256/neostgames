# Pack68 pour Atari ST

Le SDK de base reste inchangé. Pack68 est un outil facultatif de construction
sur l’hôte. Les décodeurs produits sont du code 68000 indépendant du TOS.
Ne fournir que des données de construction de confiance. Les décodeurs
assembleur ne contrôlent pas les limites d’un flux corrompu.

## Installation

Prévoir Git, CMake, Make, C/C++17, Ruby 3.2 ou supérieur, VASM Motorola,
xz et m68k-elf-gcc avec binutils et libgcc. Utiliser un cache dédié, hors
de l’arbre du projet. Les cinq révisions sont fixées dans setup.sh.
Le premier lancement les télécharge. Les suivants réutilisent ces révisions.

```sh
export PACK68_HOME="$HOME/.cache/pack68"
export VASM="$PWD/tools/bin/vasmm68k_mot"
sh sdk/tools/pack68/setup.sh
```

Le contrôle sur processeur émulé se branche en option via un exécutable
nommé probe dans le cache. Le banc et les tests en ont besoin. Sans lui,
les commandes data et prg restent utilisables hors du projet, **sans
validation 68000**. Les champs cycles et stack seront alors absents.

```sh
ruby sdk/tools/pack68/test.rb
ruby sdk/tools/pack68/bench.rb banque.bin lz4-fastest zx0 arj7
ruby sdk/tools/pack68/pack.rb data lz4-fastest banque.bin bloc
ruby sdk/tools/pack68/pack.rb prg auto INTRO.PRG PETIT.PRG
```

Le répertoire ou le fichier de sortie doit être nouveau. Les chemins
d’entrée restent intacts. Le banc sans liste de codecs essaie les huit
variantes. ZX0 et DEFLATE peuvent demander plusieurs minutes sur l’hôte.
Les lignes JSON contiennent les tailles en octets, les cycles et la pile
observée, adresse de retour comprise pour les données.

### Réutiliser un bloc comprimé

`Pack68.cached_stream('zx0', donnees, chemin)` renvoie les octets utiles
et les conserve dans le fichier indiqué. Le répertoire parent doit exister.
Le chargeur réserve les huit octets de garde séparément. Le fichier voisin
`.sha256` dépend des données, du codec, de L-Packer, du décodeur et du
flux produit. L'absence de l'un des deux fichiers ou un écart d'empreinte
relance la compression. Seuls les codecs explicites de L-Packer sont admis.
Chaque production décide combien de blocs garder.

## Choisir un format

- Données avec L-Packer — auto compare LZ4, ZX0 et DEFLATE selon la taille
  calculée par L-Packer. Pour imposer un décodeur, utiliser lz4-smallest,
  lz4-normal, lz4-fastest, zx0 ou deflate. La sélection auto utilise
  lz4-normal quand LZ4 gagne. Les douze octets d’en-tête LP sont retirés.
- Autres données — arj7 extrait une entrée GUP de méthode 7 après contrôle
  des CRC. Le stockage sans compression est refusé. strinkler utilise le
  niveau 1. lzma utilise le format brut LZMA1 de xz au préréglage 9.
- PRG/TOS autonomes — auto, lz4, zx0, deflate ou strinkler. Utiliser des
  exécutables classiques sans symboles, sans dépendance aux attributs
  spéciaux de l’en-tête ni à la séparation TEXT/DATA. Les outils externes
  réécrivent l’en-tête. L-Packer peut refuser un programme trop petit.
  Le SDK réserve huit octets de BSS supplémentaires pour son nettoyage par
  groupes de huit. Pour STrinkler, le SDK corrige les deux déplacements
  relatifs au début des données après contrôle de la signature du chargeur.
  Vérifier ensuite sous TOS les appels système, la mémoire et le retour bureau.

## Appeler une routine produite par data

```asm
    include "bloc/sizes.i"
    lea     flux,a0
    lea     sortie,a1
    move.l  #Pack68Size,d0
    move.l  #Pack68Output,d1
    jsr     decoder
    ; Suite de l'appelant, hors des données et du décodeur
    rts
    even
decoder:
    incbin  "bloc/decode.bin"
    even
flux:
    incbin  "bloc/data.bin"
    section bss
    even
sortie:
    ds.b    Pack68Output
```

Garder code, source, sortie et pile pairs et disjoints. Considérer D0-D7,
A0-A6 et CCR détruits. A7 est rétabli au retour. Pour LZMA seulement,
D0 vaut zéro en cas de succès. Le manifeste donne le SHA-256 de la sortie
attendue. Pack68Size exclut les huit zéros ajoutés au fichier pour les
lectures anticipées et la terminaison ARJ. Ne pas les retirer. Les chiffres
de pile sont des mesures, prévoir de la marge pour l’appelant et les
interruptions. Réserver au moins 32 Kio disponibles pour LZMA, 16 Kio pour
ARJ 7, 8 Kio pour DEFLATE et STrinkler et 1 Kio pour les autres routines
en plus des besoins du programme. LZMA réutilise la sortie comme dictionnaire.
Aucun décodeur n’inverse automatiquement les prédictions ni ne reloge de PRG
en mode data. Restaurer les prédictions avant tout relogement.

## Provenance

Aucun binaire tiers n’est inclus dans le SDK. Vérifier les licences et
conserver les avis applicables à la redistribution des routines générées.

- [L-Packer](https://github.com/arnaud-carre/L-Packer) et [LZ4-68k](https://github.com/arnaud-carre/lz4-68k) d’Arnaud Carré, MIT. Consulter aussi les crédits des composants intégrés. Les routines ZX0 et DEFLATE sont extraites du bootstrap Atari sans affichage de la révision indiquée.
- [STrinkler](https://github.com/arnaud-carre/STrinkler) d’Arnaud Carré. Le décodeur de Blueberry/Loonies porte une autorisation dans normal.asm. Ne pas en déduire une licence générale du projet.
- [GUP](https://github.com/HansWessels/gup) de Hans Wessels, voir COPYING (GPL v2) et arj_m7f.s.
- [7-Zip](https://github.com/ip7z/7zip), LzmaDec.c d’Igor Pavlov, domaine public. La compilation utilise aussi libgcc.

## Choisir pour une collection de banques

Concaténer les lignes JSON de bench.rb en donnant un nom distinct par
entrée. Utiliser les mêmes codecs sur chaque fichier pour les comparer
équitablement. Le sélecteur essaie tous les sous-ensembles de décodeurs,
puis minimise la durée calculée pour une lecture de chaque banque. Il
compte une fois chaque décodeur utilisé, les flux et leurs huit octets de
garde. Il écarte les mesures dont la pile observée excède le budget
indiqué. Garder une marge indépendante pour la pile réelle.

```sh
ruby sdk/tools/pack68/choose.rb 12000 16384 < results.jsonl
```

Le premier argument fixe le débit effectif en octets/s à 8 MHz. Zéro
minimise uniquement la taille. Le second argument est le plafond de pile
mesurée en octets. La sortie JSON décrit le plan à fournir à pack.rb data.
Le modèle ignore les arrondis FAT, déplacements de tête, tables et coûts
communs. Les résultats supposent que les décodeurs restent résidents.
