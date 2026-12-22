# Une disquette pour Megademo II

Le menu permet de lancer séparément 23 entrées de démonstration et Étincelle. Vibe regroupe les quatre formes. Les sept exécutables totalisent 2 669 029 octets. Le chargeur commun utilise **LZ4 Fastest pour six programmes et ZX0 pour Vibe**. Les flux occupent 551 781 octets. Le programme AUTO de 36 103 octets inclut les deux routines, les tables, la musique et l’illustration. La disquette de 720 Kio contient aussi les crédits et licences dans PACK68.TXT. Après allocation FAT, il reste **133 120 octets libres**.

## Mesures de référence avant les nouveaux arrangements YM

Les comparaisons ci-dessous portent sur la version de 420 424 octets de flux comprimés, avec 264 192 octets libres. Les temps de lecture dépendent de la disposition des fichiers sur cette disquette.

Chaque ligne correspond à un PRG complet, y compris les informations de relogement. Les tailles des flux excluent les tables intégrées à AUTO. Les temps sont exprimés en trames PAL émulées. Le total va du début des lectures à la restitution du PRG, avant relogement. L’ouverture du fichier, la présentation de l’image d’attente, l’effacement de la BSS et l’initialisation de la scène restent hors mesure.

La colonne « Avant » donne le temps total de la version précédente, avec son décodeur LZ4 et les mêmes prédictions.

| Programme | PRG | Codec | Flux | Avant | Lecture | Décodage | Inversion | Après |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| Inside the Atari | 223 543 | LZ4 Fastest | 78 912 | 446 | 376 | 27 | 0 | 403 |
| Vibe | 372 993 | ZX0 | 112 148 | 813 | 536 | 177 | 25 | 738 |
| Néon | 144 581 | LZ4 Fastest | 45 455 | 276 | 233 | 19 | 0 | 252 |
| Valbrume | 410 036 | LZ4 Fastest | 31 376 | 336 | 233 | 38 | 55 | 326 |
| Forges | 560 413 | LZ4 Fastest | 68 272 | 545 | 393 | 56 | 83 | 532 |
| Givre | 427 861 | LZ4 Fastest | 59 593 | 470 | 334 | 45 | 52 | 431 |
| Étincelle | 99 127 | LZ4 Fastest | 24 668 | 163 | 148 | 11 | 0 | 159 |

Vibe avec LZ4 Fastest demande 728 trames. ZX0 coûte 10 trames de plus (0,20 s à 50 Hz) pour 28 360 octets économisés. Le choix privilégie ici la place. ZX0 demanderait 431 trames pour Inside, 297 pour Néon et 209 pour Étincelle. LZ4 Fastest raccourcit les trois attentes. Les gains sont sensibles à la rotation de la disquette et à la position des secteurs.

### Reproduire les mesures

Installer [Pack68](../../../sdk/tools/pack68/UTILISATION.md) une fois, puis lancer ces commandes depuis la racine du dépôt avec les outils de la démo. Le cache par défaut est `~/.cache/pack68`. La première compression ZX0 peut prendre plusieurs minutes. Les reconstructions réutilisent les blocs après contrôle SHA-256 des données, du codec, du compresseur, du décodeur et du flux.

```sh
make megademo2
export NEOST_ROOT="$(cd ../neost && pwd)"
cd demos/neostmegademo2
ruby mesure.rb
ruby mesure.rb --compare VIBE INSIDE NEON SPARK
sh verify-menu.sh
```

Le banc [mesure.rb](../mesure.rb) place un seul fichier à la même position sur une disquette temporaire par variante. Il lance NeoST en ST 1 Mio, TOS UK 1.04, sans accélération FDC. Le chargeur de test relève le compteur de trames, s’arrête avant le relogement, puis le banc compare la RAM au PRG complet, octet par octet. Les sept comparaisons passent. Les valeurs sont des observations de l’émulateur sur ces images. Une autre position sur la disquette, une autre rotation initiale ou une machine physique peuvent donner des durées différentes.

Les lectures se font en quatre blocs. À huit blocs, Néon demandait 343 trames de lecture et Inside 496, contre 233 et 385 à quatre blocs. Forges reste à 383. Le chargeur affiche deux cases après chaque lecture, puis une pour le décodage et une pour la reconstruction. L’illustration originale [course.png](../course.png), produite avec ImageGen, est convertie par [attente.rb](../attente.rb). Elle utilise l’écran physique existant.

## Prédiction sans perte

1. [banques.rb](../scrolling/banques.rb) repère chaque banque par ses octets dans le PRG assemblé. La construction échoue si elle manque ou si plusieurs emplacements correspondent.
2. Pour une bande de décor, on prévoit chaque mot d’un plan à partir de la phase précédente, décalée d’un pixel. Le bit entrant vient du même plan dans le groupe voisin. Quatre mots séparent les groupes, cinq avec un masque. Un XOR ne garde que les corrections, y compris les bords et les détails réellement animés. La première phase reste entière.
3. Pour les particules de Vibe et les flocons de Givre, on soustrait au mot courant le mot occupant la même place dans la trame précédente, modulo 65 536. Les deux nappes de neige ont des pas distincts.
4. Le générateur vérifie l’inverse, compare les deux compressions LZ4 et compte les octets de la table. Le décodeur remet les mots en place dans l’ordre croissant. Le catalogue associe à chaque fichier la routine à appeler, sans détection de format dans le flux.
5. Le chargeur reconstitue le PRG avant le relogement. Code et données partagent le tampon de 916 000 octets avec la source comprimée placée en haut. La construction vérifie séparément le pic de décompression et la taille finale avec BSS. La BSS peut recouvrir l’ancien flux après sa consommation.

Les routines [Pack68](../../../tools/pack68/MESURES.md) partagent la convention A0 source paire, A1 destination paire, D0.L taille du flux, D0–D7 et A0–A6 volatils. La garde de huit octets est en RAM après le tampon. Les routines occupent 3 720 et 82 octets et les mesures de pile sont de 6 et 8 octets hors interruptions. La version Scrolling autonome conserve son décodeur compact.

Le format des blocs LZ4 suit la [spécification LZ4](https://github.com/lz4/lz4/blob/dev/doc/lz4_Block_format.md). Les distances sont lues en petit-boutiste. Les tables privées du SDK sont en gros-boutiste. Les blocs et commandes du chargeur sont destinés aux images construites ensemble. Ne pas mélanger les fichiers .LZ de Scrolling et de Megademo II.

## Autres méthodes essayées sur l’hôte

| Méthode sur sept PRG séparés | Sans filtre | Avec les mêmes prédictions |
|---|---:|---:|
| LZ4 brut, niveau 12 | 993 365 | 448 784 |
| DEFLATE avec enveloppe zlib, niveau 9 | 843 471 | 366 512 |
| LZMA1 brut, préréglage 9 | 628 985 | 262 006 |

Ces essais de taille ont été faits avec Ruby Zlib et xz. Le [banc Pack68](../../../tools/pack68/MESURES.md) mesure séparément les temps CPU des huit variantes.

## Exécutables TOS autonomes

Le SDK sait aussi produire un PRG autoextractible. L’option de prédiction est indépendante du catalogue Megademo II. Voir le [contrat des filtres](../../../sdk/docs/PREDICTION.md). Sur la variante Vibe de ce montage, le PRG passe de 372 993 à 270 014 octets avec le compacteur standard du SDK et à 155 396 octets avec prédiction. La version autoextractible a démarré sous NeoST ST 1 Mio et rendu la main au bureau. La disquette de la collection emploie le chargeur commun pour éviter d’embarquer un décodeur autonome dans chaque scène.

## Recherche dans les outils Atari et 68000

Les références suivantes décrivent des stratégies et des implémentations. Les mesures du tableau principal utilisent le code du dépôt. Aucun binaire du projet n’a été envoyé à un service distant.

| Source | Apport pour le projet |
|---|---|
| [Cyber Paint, annexe C](https://www.atarimania.com/st/files/cyber_paint_1_0_antic.pdf#page=153) et [formats graphiques ST](https://atari-wiki.co.uk/index.php?title=ST_Picture_Formats) | Cyber Paint compare une image aux différences XOR avec la précédente et exploite des parcours par plan. Pour les banques prédécalées on peut aussi prévoir le mouvement avant le XOR. |
| [Format des programmes TOS](https://www.exxosforum.co.uk/atari/mirror/toshyp/005005.html) | Le premier décalage est relatif à TEXT. La valeur 1 avance de 254 octets sans effectuer de correction. La restitution des données doit précéder les corrections d’adresses. |
| [L-Packer, Arnaud Carré](https://github.com/arnaud-carre/L-Packer) | Très bonne piste pour un comparatif sur PRG et données brutes. Il met en concurrence DEFLATE, ZX0 et LZ4. Dans ce projet on compare déjà deux représentations par fichier, en comptant les tables. |
| [LZ4-68k](https://github.com/arnaud-carre/lz4-68k) et [FC8, optimisation 68K](https://www.bigmessowires.com/2016/04/28/optimizing-assembly-fast-68k-decompression/) | Étudier le compromis taille du décodeur et débit. Les trois variantes LZ4-68k permettent notamment de chiffrer ce compromis sur un même exemple ST. Les facteurs publiés ne sont pas ceux de Megademo II. |
| [Salvador](https://github.com/emmanuel-marty/salvador) et [unZX0 68000](https://github.com/emmanuel-marty/unzx0_68000) | Couple compresseur hôte et décodeur sans tables. Le décodeur est proposé sous licence zlib. À comparer sur les décors filtrés avec la même position FAT. |
| [GUP, Hans Wessels](https://github.com/HansWessels/gup) | ARJ mode 7 utilise Huffman avec un dictionnaire de 64 Kio. Les modes n0, n1 et n2 offrent d’autres compromis. Le projet fournit des décodeurs C et 68000. |
| [STrinkler](https://github.com/arnaud-carre/STrinkler) et [Shrinkler](https://github.com/askeksa/Shrinkler) | Candidats pour de petites intros. L’auteur du port ST avertit du coût de restitution sur les gros exécutables. |
| [UPX, rubrique Atari/TOS](https://github.com/upx/upx/blob/devel/doc/upx.1), [PackFire](https://github.com/hitchhikr/packfire) et [nrvpack](https://www.exxosforum.co.uk/forum/viewtopic.php?t=8312) | Comparateurs pour des exécutables autonomes. Vérifier la préservation des options d’en-tête, les symboles, la mémoire temporaire et le retour GEM. UPX retire notamment les informations de débogage. |
| [ICE 2.4, unice68](https://sc68.atari.org/apidoc/group__unice68__devel.html) et [inventaire des anciens compacteurs](https://temlib.org/AtariForumWiki/index.php/Packer/Depacker) | Pistes pour relire des archives ICE et Atomik. Identifier la version avant de choisir la routine. Les licences et autorisations de redistribution sont à examiner outil par outil. |

Les [mesures Pack68](../../../tools/pack68/MESURES.md) comparent les huit décodeurs sur ces sept programmes filtrés.
