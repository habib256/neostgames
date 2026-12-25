# Pistes pour le SDK à partir de Reservoir Gods

Analyse des sources [GODLIB](https://github.com/ReservoirGods/GODLIB/tree/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9)
et [TOOLS.RG](https://github.com/ReservoirGods/TOOLS.RG/tree/6e1830ae927741043240bedd46f8034092d8f396).
Les propositions ci-dessous sont indépendantes de leur code.

## Masques et coût des décalages

Dans GODLIB, [Sprite_MaskCreate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/SPRITE.C#L101-L149)
peut déduire la transparence du OU des plans. Cette convention effacerait
l'encre zéro opaque du SDK. On retient plutôt le principe de
[Sprite_GetRegion](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/SPRITE.C#L1047-L1125),
qui lit le masque pour déterminer les limites visibles.
[Sprite_FlipH](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/SPRITE.C#L993-L1019)
retourne aussi les bits du masque. L'atlas applique le miroir aux pixels
indexés avant le décalage. Le rectangle visible sert au dessin et à la
restauration du fond. Les collisions restent indépendantes.

Depuis le SDK, `make atlas ANIM=walk.nga PAL=walk.pal` produit une
[page autonome](../README.md#sprite-masks-and-horizontal-shifts).
`ngtool phases` vérifie les variantes stockées avant la reconstruction
des aperçus depuis la phase zéro. Pour chaque ligne, le premier groupe
reçoit du vide à gauche et le dernier recueille le débordement à droite.
Un masque à `$ffff` laisse le fond intact, un masque nul remplace les
seize pixels. Dans les autres cas le 68000 combine le fond et les plans.
Le [test de l'atlas](../tests/atlas.rb) reconvertit une planche avec deux
noirs d'indices différents, un trou transparent et une pose vide.

### Comparaison sur la même pose

`make test-compiled` mesure la seconde pose du [test](../tests/compiled.rb)
sur ST et STE émulés avec 1 Mio. Les deux machines donnent les cycles
ci-dessous aux positions centrales, du calcul de l'origine au retour du
dessin, hors restauration. La pose de 32 × 13 pixels comporte 130 pixels
visibles répartis dans 39 groupes, débordement compris.

| Décalage en pixels | Vides | Mixtes | Opaques | Silhouette | NgSparse | Code compilé |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 19 | 17 | 3 | 4 920 | 4 416 | 1 332 |
| 1 | 15 | 24 | 0 | 5 500 | 5 112 | 1 528 |
| 5 | 12 | 27 | 0 | 5 848 | 5 556 | 1 904 |
| 6 | 12 | 27 | 0 | 5 860 | 5 568 | 1 964 |
| 9 | 15 | 24 | 0 | 5 608 | 5 220 | 1 964 |

Les décalages 1 et 9 ont les mêmes comptes, mais les instructions
compilées dépendent aussi de la valeur des plans. Le classement par
densité seul ne suffit donc pas pour choisir un moteur. Sur cette pose,
code et données occupent respectivement 6 394, 4 108 et 11 752 octets,
soit 2 278, 2 150 et 5 231 après RaidPack. Le code compilé conserve
les données masquées pour les bords.

Le générateur examine les deux plans de chaque long. Pour un plan à
remplir et un autre à effacer, un OR.W et un AND.W touchent chacun un
seul mot. Les registres peuvent partager les masques avec les opérations
longues. Avec la table de sauts relative au PC, cette spécialisation
ramène la moyenne au centre de 2 168 à 1 744 cycles et le maximum
de 2 416 à 1 988. Aux bords, la moyenne reste à 3 517 cycles.
Avec `INSIDE=1`, la pose compilée autonome conserve les mêmes temps au
centre et occupe 5 278 octets (2 907 comprimés). Elle disparaît dès que
la cellule dépasse un bord.
Pour répéter la comparaison,
utiliser `make bench-compiled ANIM=walk.nga FRAME=0 PHASES=1` avec une
banque masquée à seize phases. Le [banc simple](../benchmarks/anim.rb)
accepte aussi huit phases et les banques sparse. Il commence directement
à l'appel de la routine de dessin, une fois l'origine préparée.

## Sprites en colonnes

L'idée de délimiter le masque visible s'applique à deux échelles.
`ngtool anim --trim` calcule le rectangle commun de toutes les poses,
pivot inclus. [NgColumns](CONTRATS.md#ng_columns) examine ensuite chaque
colonne de seize pixels à chaque décalage. Le 68000 ignore les extrémités
vides et lit directement un masque long et deux longs de couleur dans
un dictionnaire partagé. Les trous intérieurs passent par la même boucle.
Une pose très dense ou très irrégulière peut donc favoriser le moteur
classique. Le [banc](../README.md#column-sprites) permet de trancher.

### Empreinte et temps de dessin

`make test-sparse` sur ST et STE PAL émulés de 1 Mio utilise la
[pose initiale](../tests/ngfixture.rb) de 32 × 13 pixels. Moyennes aux
seize positions X = 80 à 95, du BSR au retour, sans restauration.
L'index de pose est inclus dans NgColumns. Le masqué reçoit la pose
déjà choisie. Tailles en octets pour une pose seule, code et données
ensemble, hors en-tête TOS. La BSS s'ajoute à la taille brute en RAM.

| Phases | Variante | Données | Code + données | Après RaidPack | BSS | Cycles moyens |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 8 | Masqué | 3 120 | 3 272 | 1 225 | 0 | 5 534,5 |
| 8 | Colonnes directes | 1 684 | 1 792 | 1 470 | 0 | 4 071,5 |
| 8 | Colonnes compactes | 982 | 1 208 | 902 | 1 164 | 4 071,5 |
| 16 | Masqué | 6 240 | 6 392 | 2 066 | 0 | 5 552,75 |
| 16 | Colonnes directes | 2 948 | 3 056 | 2 400 | 0 | 4 072,75 |
| 16 | Colonnes compactes | 1 430 | 1 640 | 1 269 | 1 920 | 4 072,75 |

La forme directe minimise ici la RAM, mais ses indices se compriment
moins bien que les masques. La forme compacte réutilise quatorze ou
quinze bits de chaque mot d'un groupe déjà chargé, quand c'est possible.
La reconstruction prend 29 152 cycles à huit phases et 39 200 à seize
sur cette banque de test qui contient aussi une pose vide. Le dessin ne
décompresse rien. VASM 1.9d avec `-m68000 -Ftos -no-opt -nosym` émet
108 octets pour NgColumns (106 comprimés), 226 / 183 avec l'initialisation
à huit phases et 210 / 184 à seize phases. Le code est partagé entre banques.

### Recadrage et chargement

Sur une planche synthétique de 256 cellules 64 × 64 à seize phases,
l'encre occupe X = 16 à 44, Y = 16 à 47 autour du pivot (32,32).
Le recadrage en 32 × 32 réduit la NGA1 masquée de 13 108 240 à
3 933 200 octets (3 395 103 à 3 061 067 après RaidPack sur cet essai).
La NGA1 sparse passe de 3 777 552 à 3 662 864 octets. Ces tailles mesurent
la conversion hôte. Il faut encore segmenter une telle banque pour 1 Mio.

NgPose charge les dimensions et le pivot par MOVEM. NG_ANIM passe de
60 à 50 octets de TEXT (62 à 52 après RaidPack). Le validateur calcule
une fois le pas masqué et ne compte que les bits présents des cartes
sparse, sans leur bourrage. NG_BANK passe de 722 à 698 octets de TEXT
(697 à 677 comprimés). `make test-motion` mesure 23 192 cycles contre
85 752 sur sa série de contrôles valides et invalides. Ces deux changements
ne demandent aucune RAM supplémentaire.

### Colonnes contiguës et sauvegarde des pixels

[Graphic_ChunkList](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/GRAPHIC/GRAPHIC.C#L529-L589)
conserve la hauteur et l'emplacement d'une colonne. [NgStrips](CONTRATS.md#ng_strips)
utilise les bornes du masque pour préparer à la fois le dessin et la
réservation de la sauvegarde. Avec NG_STRIPS_SAVE le dessin pousse les
anciens pixels avant de les remplacer. La lecture en ordre inverse
restitue aussi les recouvrements entre objets. Le jeu peut ainsi réutiliser
la mémoire d'une troisième page pour préparer davantage de décalages.

Sur la pose 32 × 13 ci-dessus à seize phases, lancer
`make bench-anim ANIM=pose.nga COLUMNS=1 STRIPS=1 UNROLL=13` puis
ajouter `CACHE=1`. Une seule pose, sans sauvegarde, ST et STE 1 Mio.
Les tailles brutes et comprimées incluent le code et la banque.
La RAM inclut aussi le tampon de travail. La part de trame PAL additionne
la préparation par décalage et le dessin moyen sur 160 256 cycles.

| Variante | Brut | RaidPack | RAM | Init | Préparation | Dessin moyen / max | Part PAL |
|---|---:|---:|---:|---:|---:|---:|---:|
| Masqué | 6 392 | 2 066 | 6 392 | 0 | 0 | 5 553 / 5 948 | 3,46 % |
| Colonnes compactes | 1 640 | 1 269 | 3 560 | 39 200 | 0 | 4 073 / 4 712 | 2,54 % |
| Colonnes contiguës | 1 176 | 566 | 5 938 | 117 356 | 0 | 3 368 / 3 860 | 2,10 % |
| Deux phases en cache | 1 210 | 595 | 1 922 | 160 | 8 023 | 3 384 / 3 876 | 7,12 % |

Le dernier essai demande un nouveau décalage à chaque fois. Le cache
convient aux poses occasionnelles ou aux préparations réparties entre
deux mises à jour. Pour les objets qui changent de phase à chaque trame,
préparer toutes les phases si le budget le permet. La sauvegarde demande
au plus 242 octets par dessin de cette pose et une sentinelle par couche.
Le [test](../tests/sparse.rb) compare les pixels, le découpage aux bords
et la restauration après superposition à huit et seize phases.

### Table de phases reconstruite au chargement

Avec `COMPACT=1 FULL=1` au lieu de `UNROLL=13`, le générateur
remplace les seize offsets longs de chaque pose par un mot. Le 68000
prépare les pointeurs et les indices de saut avant le premier dessin.
Après cette opération, tous les octets de la banque source au-delà des
huit premiers sont réutilisables, par exemple pour sauver le fond.
Voici deux poses à seize phases sans sauvegarde, avec les mêmes conventions
que ci-dessus. La RAM indiquée garde toute la source.

| Pose | Code | Brut | RaidPack | RAM | Init | Dessin moyen / max | Part PAL |
|---|---:|---:|---:|---:|---:|---:|---:|
| 16 × 16 | 722 | 1 124 | 540 | 4 928 | 93 648 | 2 591,5 / 3 448 | 1,62 % |
| 32 × 28 | 1 010 | 1 964 | 671 | 14 294 | 294 808 | 7 823,75 / 8 784 | 4,88 % |

Avec sauvegarde, sur la pose 32 × 13 de `make test-sparse`, la moyenne
à huit phases passe de 4 151,5 à 3 941,5 cycles par dessin. L'initialisation
passe de 59 048 à 61 392 cycles. À seize phases, face à la boucle déroulée
sur dix lignes, la moyenne passe de 4 169,25 à 3 947,25 cycles et
l'initialisation de 121 348 à 125 800. Le surcoût initial est donc amorti
en douze et vingt et un dessins respectivement, hors restauration.

## Cadrage des sprites sur les quatre bords

Dans GODLIB, [Graphic_4BP_DrawSprite_Clip](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/GRAPHIC/GRF_4.C#L841-L889)
distingue la pose entière de celle dont il faut calculer le rectangle
source visible. Le SDK reprend cette idée pour la page ST de 320 × 200.
Les [deux nouvelles entrées](CONTRATS.md#ng_clip) partagent le calcul
des lignes visibles et gardent les boucles de dessin existantes. La hauteur
complète reste nécessaire pour trouver la phase et la fin de la carte sparse.
En haut de l'écran, le moteur masqué saute dix octets par groupe écarté.
Le moteur sparse avance de dix octets par bit à 1 de la partie écartée
de la carte, puis reprend la lecture au bit exact de la première ligne.

### Coût du cadrage

Depuis le SDK, lancer `make test-sparse` puis `make test-clip`. Les moyennes
portent sur la même pose de 32 × 13 pixels aux abscisses 80 à 95, appel et
retour compris, hors restauration. Le premier test donne déjà au moteur
l'adresse de la ligne. Le second fournit la base de page et Y = 73.
Les maxima aux bords portent sur 32 autres positions de cette pose, coupée
en haut ou en bas, avec des décalages horizontaux variés. NeoST donne les
mêmes cycles sur ST et STE PAL émulés avec 1 Mio.

| Moteur | Phases | Moyenne sans NG_CLIP | Moyenne avec NG_CLIP | Surcoût | Maximum au centre avec NG_CLIP | Maximum aux bords |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Masqué | 8 | 5 534,5 | 5 662,5 | 128 | 6 060 | 4 636 |
| Masqué | 16 | 5 552,75 | 5 680 | 127,25 | 6 060 | 4 628 |
| Sparse | 8 | 4 998 | 5 258 | 260 | 5 736 | 5 888 |
| Sparse | 16 | 5 026 | 5 286 | 260 | 5 740 | 5 884 |

À seize phases, le chemin masqué avec NG_CLIP coûtait 5 816,75 cycles
au centre, le chemin sparse 5 386,75. La duplication du masque en
registres et les calculs évités au centre ajoutent six octets de TEXT
au premier et quatre au second. Sans NG_CLIP, la boucle sparse passe de
5 110,75 à 5 026 cycles sans changer de taille.

Une pose sparse partiellement visible peut donc coûter davantage qu'une
pose entière. Si le jeu garantit le cadrage vertical et connaît déjà
l'adresse de la ligne, il peut conserver Silhouette ou NgSparse.

Taille en octets de la seule section TEXT, brute puis comprimée par
RaidPack, sans en-tête TOS ni données de pose. Assemblage VASM avec
`-m68000 -Ftos -no-opt -nosym`, NG_SPRITE_PAIRS pour huit phases.
La sélection des deux moteurs partage une seule copie de NgClipRows.

| Moteur | Phases | Sans NG_CLIP | Avec NG_CLIP |
| --- | ---: | ---: | ---: |
| Masqué | 8 | 152 / 150 | 274 / 272 |
| Masqué | 16 | 152 / 150 | 270 / 267 |
| Sparse | 8 | 220 / 204 | 392 / 367 |
| Sparse | 16 | 222 / 206 | 390 / 365 |
| Les deux | 8 | 372 / 348 | 574 / 541 |
| Les deux | 16 | 374 / 350 | 572 / 538 |

Aucune donnée supplémentaire par pose. Le seul besoin temporaire ajouté
est l'adresse de retour de quatre octets sur la pile. La [sonde](../tests/clip.rb)
reconstruit les pixels attendus depuis l'image source et vérifie aussi
les gardes mémoire, les dimensions invalides, les coordonnées extrêmes et
le saut de 199 lignes sur une pose de 320 × 200.
La [visionneuse](../examples/preview/preview.s)
applique ce cadrage aux mouvements manuels et aux déplacements NGS1.

## Transitions

Le module [WIPE de GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/WIPE/WIPE_S.S)
décrit 39 effets par masques. Le SDK propose 39 motifs originaux calculés
sur sa grille de 20 × 25 pavés. Il ne reprend ni les masques ni les routines
de GODLIB. Chaque jeu exporte sa sélection avec `NgUI.wipe_compact`.

## Quatrième lecture pour la version 1.0

J'ai relu les deux révisions indiquées en tête de ce document après les
bancs 0.9. Les dernières mesures recommandent de garder les bandes et
les sprites compilés dans les bancs. Les gains suivants concernent surtout
le temps perdu à diagnostiquer une version, une entrée ou une ressource.

### 1. Faire voyager les tests avec le convertisseur

[GOD_TEST](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/GOD_TEST/GOD_TEST.C#L15-L70)
utilise une liste commune pour déclarer, nommer et lancer ses tests.
[UT_BASE](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/BASE/TEST/UT_BASE.C#L49-L77)
vérifie les largeurs de types et [l'ordre des octets](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/BASE/TEST/UT_BASE.C#L225-L241).
[LinkFile_Relocate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/LINKFILE/LINKFILE.C#L663-L676)
convertit le champ de version avant d'examiner les dossiers.

**Application immédiate.** Le SDK vérifie désormais la largeur des arguments
du pont C dans [camera.c](../examples/scroll/camera.c). Un même
[test de compatibilité](../tests/compat.rb) peut prendre comme argument le
convertisseur décompressé de chaque archive. Il vérifie sept productions
octet par octet et le refus d'une signature NGA2 inconnue. La
[liste de distribution](../distribution/FILES) sert aussi à constituer la
copie isolée testée. Un fichier oublié devient donc détectable avant livraison.

Il faut aussi tester le support final. [UT_DISK](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/DRIVE/TEST/UT_DISK.C#L56-L103)
exerce la recherche d'une place libre et écrit un bloc de huit secteurs.
Le [test ST du SDK](../tests/disque.sh) relit 4097 octets pour couvrir
le début du secteur suivant et vérifie que la saturation du disque laisse
l'image précédente intacte.

### 2. Comparer les ressources de développement et la banque finale

[ASCOT](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/ASCOT/README.TXT#L78-L112)
travaille sur des fichiers individuels, puis les regroupe avant compression.
Pour Coastal Radio, la banque et la table de pointeurs viennent déjà du
[même générateur](../examples/ui/script.rb). Le test actuel compare le
rendu historique au rendu scripté. Une ressource rarement affichée peut
encore échapper aux captures.

**Premier essai recommandé.** Construire sur l'hôte un relevé de chaque
nom, type, longueur et contenu source, puis rouvrir NGB1 et comparer
chaque entrée avec le fichier d'origine. Signaler le premier nom divergent
et son décalage. Échanger deux textes de même taille et modifier un octet
de palette sans changer la longueur. La commande doit refuser les deux
cas. Garder la lecture par répertoire sur l'hôte pour éviter un second
chargeur et des accès GEMDOS supplémentaires en jeu.

### 3. Transformer une panne en point de rejeu

[Except_ShowRegisters](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/EXCEPT/EXCEPT.C#L279-L335)
affiche les registres, le PC, la base du texte, leur différence et une
partie de la pile. [Except_Main](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/EXCEPT/EXCEPT.C#L259-L272)
reste ensuite dans une boucle. La priorité du SDK est de préserver le
retour bureau et les vecteurs.

**Essai sur l'hôte.** Réutiliser la base VBL de [probe.rb](../tests/probe.rb)
et la pile d'appels de [NG_PROFILE](../tools/profile.rb). À l'échec,
conserver les huit derniers PC relatifs, la routine appelante, le dernier
pas complet, la graine et le CRC du PRG. Distinguer une étiquette Echec
d'un plantage avant le premier point de contrôle. Tester deux bases de
chargement, un symbole absent et une sortie normale. Le rapport doit
retrouver le même décalage aux deux bases et refuser un listing périmé.
Aucun nouveau gestionnaire d'exception sur le 68000 dans ce premier essai.

### 4. Partager une action entre plusieurs commandes

Dans GODLIB, [Input_Init](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/INPUT/INPUT.C#L63-L81)
associe les touches aux actions et
[Input_UpdateStatus](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/INPUT/INPUT.C#L126-L158)
distingue appui, maintien et relâchement.
[Input_CombinedUpdate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/INPUT/INPUT.C#L394-L454)
recopie successivement les états non nuls de chaque source. L'ordre des
sources peut donc changer le résultat.

[NG_INPUT](CONTRATS.md#ng_input) calcule le maintien commun à chaque
événement IKBD. Une touche affectée à une action incrémente son compteur
au premier appui et le décrémente au relâchement. Le OU du clavier et
du joystick donne les huit maintiens. On retient les bits qui passent de
0 à 1 jusqu'à la lecture suivante. L'index construit au démarrage évite
de parcourir la table de commandes en interruption.

- Dans le [menu](../tests/menu_video.rb), appuyer sur Feu deux trames
  après Entrée pouvait valider la page suivante. Le traitement spécial
  de cette combinaison disparaît. La même règle couvre le manche tenu
  vers le bas puis la flèche bas.
- Dans [PAD](../tests/entrees.rb), Espace maintenue une trame entre deux
  lectures espacées de huit trames passait inaperçue sur ST émulé. Le
  témoin réagit maintenant à l'impulsion sur les deux machines.
- Dans la [visionneuse](../examples/preview/preview.s), un tir à droite
  suivi d'un déplacement à gauche conserve l'appui sur Feu et la direction
  actuelle. La [sonde](../tests/input.s) compare les trois octets
  maintien, appui et relâchement sur 14 pas en direct puis au rejeu.
  NgActions et le format NGR1 restent inchangés.

Sur ST et STE émulés, PAL 1 Mio, `ruby tests/input.rb` relève de 132 à
348 cycles par événement clavier, 180 par état du manche et 152 par
lecture. Ces mesures comprennent le BSR et le RTS, hors décodage série
et entrée en interruption. Le compteur de touches et l'index portent le
bloc à 270 octets contre 131 pour l'ancien tableau avec paquet, manche
et front feu.

Tailles en octets relevées avec VASM 1.9d, `-m68000 -Ftos -no-opt -nosym`.
Chaque cellule donne la valeur avant puis après intégration. RaidPack
porte sur le PRG entier, sans enveloppe.

| Exemple | Texte | Données | BSS | PRG | RaidPack |
| --- | ---: | ---: | ---: | ---: | ---: |
| PAD | 1 160 → 1 328 | 0 → 0 | 32 476 → 32 614 | 1 244 → 1 407 | 1 037 → 1 199 |
| Coastal Radio avec menu | 3 968 → 4 084 | 77 034 → 77 042 | 65 144 → 65 284 | 81 508 → 81 626 | 18 769 → 18 881 |

### 5. Conserver les préférences et scores sans figer la mémoire du jeu

[ACHIEVE](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ACHIEVE/ACH_MAIN.C#L145-L206)
distingue version, identifiant de jeu, construction et compteur de
sauvegarde. [Les tests REGISTRY](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/REGISTRY/TEST/UT_REGIS.C#L145-L165)
vérifient le nombre de notifications et la valeur reçue.

Le [classement de GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ACHIEVE/ACH_MAIN.C#L531-L568)
choisit le sens de tri et maintient ensemble les valeurs et les noms.
Dans [Coastal Radio](../examples/ui/profile.i), une clé de deux lettres
identifie chaque scène. La démo associe ces clés à trois scores
décroissants et trois temps croissants. Le numéro affiché est retrouvé
dans la liste des scènes au moment du dessin. Les égalités conservent
l'ordre d'arrivée.

Le module facultatif [NG_SAVE](CONTRATS.md#ng_save) gère les deux fichiers,
leur identité, la génération et le CRC. Le jeu reste responsable du sens
de ses données. Il contrôle ici les trois réglages, les longueurs et le
tri des classements, les clés de scène et les cases inutilisées. Un ST
conserve la préférence de couleurs du STE sans l'activer. Aucun accès
GEMDOS pendant une scène. La comparaison à la sortie évite aussi une
écriture quand le joueur annule sa modification ou pousse un curseur
déjà en butée.

Le [test de sauvegarde](../tests/save.rb) produit des fichiers de référence
en Ruby, avec le CRC de zlib. Il altère les données avec et sans recalcul
du CRC. Il simule une écriture interrompue, un compteur qui revient à zéro,
un autre jeu, une autre version et une unité en lecture seule. La
[sonde minimale](../tests/save.s) enchaîne plusieurs enregistrements
dans une même session avec un seul mot de données. Le format des données
du menu reste privé et le module expérimental.

Pour 34 octets utiles, le contexte de 98 octets remplace les 28 octets
des deux classements. Chaque copie occupe 50 octets avant allocation par
le système de fichiers. Mesures du menu avec VASM 1.9d sans optimisation
et RaidPack sur le PRG entier, sans enveloppe.

| Version de Coastal Radio | Texte | Données | BSS | PRG | RaidPack |
| --- | ---: | ---: | ---: | ---: | ---: |
| Classements en mémoire | 4 084 | 77 042 | 65 284 | 81 626 | 18 881 |
| Profil persistant | 4 970 | 77 042 | 65 354 | 82 535 | 19 652 |

### 6. Montrer les erreurs de transparence aux graphistes

[MASKMAKE](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/MASKMAKE/MAIN.C#L75-L95)
inverse le OU des quatre plans. Cette convention assimile le zéro à la
transparence. Dans NGTool, l'indice zéro peut représenter un noir opaque.
Le masque provient de la transparence PNG explicite ou du masque NGA1.
La [vue de diagnostic et les mesures](#masques-et-coût-des-décalages)
permettent de vérifier les trois chemins de dessin.

## Troisième lecture pendant NG_DMA

Révisions identiques à celles de la deuxième lecture. Les constats sur
Reservoir Gods viennent du code source. Les mesures ST et STE viennent du
SDK sous NeoST. Le modèle d'avance ci-dessous s'exécute sur l'hôte.

### 1. Séparer avance DMA et délai des impacts

Dans [AudioMixer_Enable](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L185-L214),
la fréquence, le nombre de canaux et une cadence de 50 Hz déterminent une
quantité de travail de deux trames. Le [chemin lent](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L445-L509)
remplace la distance calculée au curseur par une quantité fixe. Garder
l'idée d'un **plafond** par appel. Déterminer les octets nécessaires à
partir du curseur de lecture et de l'avance visée.

Le [modèle du SDK](../benchmarks/dma_margin.rb) compare une politique
simple qui écrit la partie entière de la fréquence divisée par 50 à une
politique qui rétablit trois blocs d'avance, avec deux blocs de travail
au maximum par appel. Un bloc vaut la fréquence divisée par 50, arrondie
au supérieur. Le tampon contient huit blocs. Le test simule 10 000 trames
PAL, dont une sans production à la trame 51. Il ne reproduit ni les
horloges physiques ni le code de GODLIB.

| Hz mono | Première rupture avec quota fixe | Avance minimale avec curseur | Plus gros rattrapage |
| ---: | ---: | ---: | ---: |
| 6 258 | trame 807 | 128 octets | 250 octets |
| 12 517 | trame 748 | 253 octets | 500 octets |
| 25 033 | trame 764 | 502 octets | 1 001 octets |
| 50 066 | trame 3 141 | 1 004 octets | 2 002 octets |

Avec le curseur, aucune rupture sur ces quatre essais. Trois appels
consécutifs manqués déclenchent bien l'alarme. À 6 258 Hz, écrire 125
octets à chaque trame perd huit octets par seconde même sans retard.
En revanche, remplir trois blocs en avance peut ajouter environ **60 ms**
à un événement inséré après les sons déjà préparés. Mesurer le délai
jusqu'au premier échantillon audible, en plus du délai de mise en file.

[HotPot](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/A_SPL.C#L262-L368)
décrémente la durée de validité des demandes et utilise une valeur initiale
de 30 mises à jour. [AudioMixer_PlaySampleDirect](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L321-L356)
préfère une voix libre puis celle qui a le moins d'octets restants.
Pour le SDK, départager les voix de même priorité par durée restante.
Réserver le délai aux ambiances. Pour les impacts, comparer une voix
YM immédiate au remplacement d'une voix DMA, toutes deux sous musique.

### 2. Contrôler le panoramique par la sortie audio

[MIXER](https://github.com/ReservoirGods/GODLIB.SPL/blob/80f62d45c12550936f6513d3e2178b4b49b278b1/MIXER/MIXER.C#L182-L232)
expose gauche, centre, droite et plusieurs lois. Dans
[AudioMixer_MixerSampleActivate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L258-L285),
les lignes 282–283 réécrivent les gains choisis par le switch. La
sélection affichée ne suffit donc pas à établir les gains appliqués.
Dans le futur banc stéréo, capturer une même impulsion à cinq positions.
Contrôler la symétrie gauche/droite, l'énergie au centre et la saturation
de deux crêtes simultanées. Ajouter les curseurs de lecture et d'écriture
à la représentation du tampon pour relier chaque décrochage à sa trame.

### 3. Fermer les accès aux banques avant de les recycler

[GODLIB publie puis efface les pointeurs des clients](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ASSET/ASSET.C#L52-L106).
Le SDK a désormais deux consommateurs matériels qui peuvent survivre à
l'appelant. Produire dans NGTool une table fixe des références par scène.
À la sortie de A, refuser de nouveaux départs sur A, attendre NgBlitWait,
terminer ou arrêter le son, puis invalider les références propres à A.
Conserver celles de la banque commune. En diagnostic, ajouter un numéro
de génération et des [gardes de début et fin](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/MEMORY/MEMORY.C#L706-L744).
Tester une ancienne référence après A → B → A à la même adresse.

[PACKCHEK](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/PACKCHEK/MAIN.C#L66-L97)
consigne taille disque et taille décompressée. Étendre le budget de
transition avec une ligne par banque et une colonne de mémoire temporaire.
Contrôler la taille effectivement produite au décompactage avant publication.

Le [sélecteur de banques](PREDICTION.md#banque-résidente) reprend ce
principe pour plusieurs ressources à déplier successivement. Un lecteur
Dense peut ainsi amortir son code sur plusieurs entrées. Le rapport JSON
distingue les flux, l'arrondi au secteur, les routines partagées et
les tampons. Pour mesurer la part des lectures et des changements de
piste, le [banc sur disquette](../benchmarks/bank_disk.rb) charge le
fichier avec NgChargeBanque et compare les sorties aux originaux.

### 4. Rendre un rejeu indépendant des effets visuels

[GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/RANDOM/RANDOM.C#L106-L141)
permet plusieurs états de tirage, mais leur initialisation dépend de
l'ordre de création. Dériver un état logique et un état visuel de la
graine NGR1 et de deux identifiants fixes. Rejouer avec puis sans
particules et comparer positions, collisions et score à chaque pas.
Conserver le format actuel de [NgReplayNote](../asm/common/replay.i),
qui compresse déjà les suites d'actions identiques. Le
[journal des octets modifiés du noyau](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/KERNEL/KERNEL.C#L753-L805)
devient intéressant si le SDK adopte des entrées analogiques ou plusieurs
joueurs. Mesurer alors les deux encodages sur le même parcours.

### 5. Deux idées de portée limitée

- [La liste bornée de rappels VBL](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/VBL/VBL.C#L83-L124)
  suggère de fixer à l'assemblage l'ordre vidéo, lecture du curseur et YM.
  Garder le mixage dans la boucle principale. Mesurer le pire retard du
  timer B avec défilement, musique et Blitter simultanés.
- [Les classements de GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ACHIEVE/ACH_MAIN.C#L531-L568)
  acceptent un tri croissant ou décroissant. Essayer une table fixe pour
  scores et chronos dans Coastal Radio, avec égalités stables et refus
  d'une entrée hors classement. Attendre un second usage avant extraction.

## Deuxième lecture après le jalon 0.6

Le SDK dispose maintenant des [séquences et du rejeu](../README.md#sequence-editor-and-collision-overlay),
de [mesures de restauration](TRACES.md), d'un [banc YM](YM.md) et de
[texte, fondus et transitions](CONTRATS.md#ng_font). Cette lecture ajoute
les [exemples GODLIB.SPL](https://github.com/ReservoirGods/GODLIB.SPL/tree/80f62d45c12550936f6513d3e2178b4b49b278b1) et le [jeu HotPot](https://github.com/ReservoirGods/GAMES.RG/tree/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE)
aux deux dépôts cités en tête. Les liens fixent les révisions examinées.
Il s'agit d'une lecture des sources, sans compilation des projets Reservoir
Gods. Les mesures citées viennent du SDK. Les noms de cibles proposés
ci-dessous restent des suggestions.

| Ordre | Proposition | Premier résultat vérifiable |
| --- | --- | --- |
| Avant 0.7 | Contrôler la restitution du matériel | Détecter un vecteur oublié malgré un bureau visuellement correct |
| 0.7 | Choisir le Blitter par opération | Même page de 32 000 octets, seuil mesuré par géométrie |
| 0.7 | Mesurer la marge du tampon DMA | Lecture continue lors du bouclage et de la fin de deux sons |
| 0.8 | Décrire les ressources par scène | Échec de chargement sans perte de la scène en cours |
| 0.8 | Compiler les attentes de scénario | Fin normale et interruption déterministes |
| 0.9 | Attribuer le temps aux symboles | Distinguer une routine fréquente d'un pic isolé |
| Expériences | Menus compilés et sprites spécialisés | Deux consommateurs puis décision sur le coût |

### 1. Contrôler le retour au bureau avant toute accélération

[COCOON](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/COCOON/MAIN.C#L416-L449) encadre le lancement d'un programme
par deux relevés, puis [journalise les différences](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/COCOON/MAIN.C#L650-L750).
Il distingue les familles de machines. C'est l'idée la plus utile à court
terme. [Le test de la démo](../tests/coast.rb) compare déjà des captures
après sortie normale et anticipée. Une capture ne révèle pas une interruption
qui pointe encore dans le programme terminé.

**Point précis dans le SDK.** La table de [SauveSysteme](../asm/common/systeme.i#L9-L35)
occupe 13 longs et 11 octets, soit **63 des 64 octets** réservés dans
[la visionneuse](../examples/preview/preview.s). Ajouter un mot dans la
sauvegarde sans changer les appelants dépasserait ce tampon. Le vecteur
IKBD et son masque sont [gérés séparément](../asm/common/ikbd.i#L4-L34),
comme les [registres de défilement STE](../examples/scroll/scroll.s#L30-L40).
Conserver un état distinct pour chaque extension et dériver la taille de
la sauvegarde commune des deux listes d'adresses à l'assemblage.

**Premier essai proposé, `test-restore`.** Un petit programme de test
relève les valeurs stables juste avant la prise de contrôle et juste après
la restitution, avant de rendre la main au bureau. Comparer les vecteurs
VBL, clavier et timers, les masques MFP, la palette et la configuration
vidéo avec des masques par machine. Contrôler l'arrêt du DMA si le test
l'a démarré. Exclure les compteurs libres et les lectures à effet de bord.
Garder un octet témoin après chaque tampon. Exercer fin normale, Échap
pendant un effet et échec d'initialisation. Vérifier le détecteur avec une
différence simulée dans la copie du relevé. Ne jamais laisser un vecteur
volontairement invalide dans TOS.

### 2. Blitter : séparer présence, activation et rentabilité

[GODLIB sélectionne des fonctions par opération](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/GRAPHIC/GRAPHIC.C#L170-L207).
Même en mode accéléré, certaines entrées conservent la même fonction.
[L'exemple BLITTER1](https://github.com/ReservoirGods/GODLIB.SPL/blob/80f62d45c12550936f6513d3e2178b4b49b278b1/BLITTER/BLITTER1.C#L143-L177) bascule à la volée
et mémorise la position précédente pour chaque page logique.
[System_CalcBLT](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SYSTEM/SYSTEM.C#L754-L767) teste le bit 0 de
`Blitmode(-1)`. Selon la [documentation XBIOS](https://freemint.github.io/tos.hyp/en/xbios_special.html),
ce bit indique l'activation et le bit 1 la présence. La fonction est
officiellement disponible à partir de TOS 1.02. Rapporter séparément
ces deux bits et le chemin réellement choisi. Garder la copie 68000 sur
réponse incertaine ou matériel désactivé.

[Blitter_CopyBox](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/BLITTER/BLITTER.C#L141-L229) gère les masques,
le décalage et quatre passages par plan. [NgRestaureTraces](../asm/common/traces.i#L109)
copie des groupes entiers déjà alignés. Essayer d'abord une copie des
quatre plans contigus, sans décalage, puis traiter les sprites séparément.
Pour chaque cas, compter programmation, transfert et attente de fin.

| Cas de test à ajouter à bench-traces | Pourquoi |
| --- | --- |
| 1 × 32 et 16 × 2 groupes × lignes | Même volume de 256 octets, géométrie différente |
| Un rectangle puis huit bandes sur la diagonale existante | Comparer coût de lancement et octets évités |
| Liste saturée, copie de 32 000 octets | Garder la boucle MOVEM comme référence |
| Copie avec effet YM et entrée joystick | Relever aussi le retard maximal des interruptions |

Sur la [diagonale du banc](TRACES.md), le 68000 prend déjà 9 273 cycles
pour huit bandes contre 13 584 pour le rectangle. À géométrie inchangée,
les 4 848 cycles d'enregistrement des bandes restent dus. Les 4 425 cycles
de restauration laissent **environ 553 cycles par bande**, tous frais de
copie compris, pour égaler la référence en moyenne. C'est un seuil à
battre, sans présumer du résultat du Blitter. Comparer aussi les pires
trames et les octets de garde.

### 3. DMA : visualiser l'avance et tester les limites du tampon

[Le programme MIXER](https://github.com/ReservoirGods/GODLIB.SPL/blob/80f62d45c12550936f6513d3e2178b4b49b278b1/MIXER/MIXER.C#L168-L232) rend le tampon visible
et permet de changer le panoramique. [HotPot](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/A_SPL.C#L262-L315)
sépare demandes de sons et disponibilité du lecteur. Ses
[priorités et durées de validité](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/A_SPL.C#L325-L368)
donnent une piste pour les sons que l'on peut retarder. Pour les impacts,
garder la priorité immédiate étayée par [nos essais YM](YM.md).

**Détail important.** L'entrée [AudioMixer_Vbl](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER_S.S#L87-L105)
appelle AudioMixer_Slow. [Le chemin C](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L445-L509)
calcule une distance au curseur DMA puis réaffecte une taille fixe à
`ringSize` ligne 467. La boucle découpe ensuite le travail aux limites
du tampon et des deux échantillons, en remplaçant une voix terminée par
du silence. Ce découpage est réutilisable comme principe. Il reste à
mesurer comment maintenir l'avance réelle en cas de retard.

**Essai proposé.** Commencer par une sortie mono et deux sources courtes
de longueurs différentes. Enregistrer position de lecture, position
d'écriture, avance minimale en octets, retards et cycles par bloc.
Distinguer plein et vide avec un compteur de production. Provoquer la fin
des deux sources avant, sur et après le retour au début du tampon. Retarder
un remplissage d'une trame. Comparer les octets mixés à une référence hôte
puis vérifier la sortie WAV et le silence final. Sur ST sans DMA, rejouer
les mêmes événements en YM. Le journal YM6 seul ne couvre pas le DMA.

### 4. Générer la liste des ressources réellement nécessaires

[HotPot active des sections par masque](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/RESOURCE.C#L135-L214).
Une ressource reste chargée tant qu'une section active l'utilise.
[Resource_LogGenerate](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/RESOURCE.C#L515-L544) parcourt
les sections et journalise les fichiers. [GODLIB suit le pic d'allocation](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/MEMORY/MEMORY.C#L240-L253).
Ce sont trois idées complémentaires pour NG_ASSET.

Proposer à NGTool un manifeste ordonné avec identifiant, type, banque,
taille et scènes utilisatrices. Générer les constantes VASM et C depuis
la même source. Croiser la liste déclarée et les accès relevés sur plusieurs
rejeux. Signaler les ressources jamais observées sans les supprimer
automatiquement. Un embranchement rare peut expliquer leur absence.

Pour une transition A vers B, calculer le maximum simultané des octets
communs, des ressources propres à A et B, des écrans, du son et de la
mémoire temporaire. Compter une banque commune une seule fois.
[NgChargeBanque](../asm/common/banque.i#L90-L147) attend déjà une zone
libre. Valider B dans cette zone, basculer seulement après succès et
attendre que les anciens pointeurs vidéo et audio soient libérés avant
de réutiliser A. Tester fichier tronqué, mauvais type, manque de place
et transition annulée pendant un son.

### 5. Des attentes explicites pour les scènes

[Le moteur de scènes](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/CUTSCENE/CUT_SYS.C#L143-L176) distingue animation,
déplacement, fondu et délai. [La boucle](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/CUTSCENE/CUT_SYS.C#L206-L245)
met à jour les objets puis avance le script jusqu'à une attente. Attention,
les commandes [d'attente du son et du texte](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/CUTSCENE/CUT_SYS.C#L306-L369)
ont des branches vides dans cette révision.

Pour une première version, compiler sur l'hôte des commandes linéaires.
Chaque départ d'effet renvoie un identifiant. Une attente désigne
l'opération précise et sa fin, y compris si elle est interrompue.
Borner les commandes immédiates par pas logique et refuser à la compilation
les attentes sans producteur. Éviter la récursion au premier essai.
Utiliser [Coastal Radio](../examples/ui/ui.s) comme référence, puis une
seconde scène avec dialogue et mouvement simultanés. Rejouer chaque sortie
anticipée et vérifier page, palette, silence et prochaine scène.

### 6. Deux outils de diagnostic complémentaires

[Profiler_HBL](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/PROFILER/PROFILES.S#L33-L47) échantillonne le compteur
ordinal dans un tampon circulaire de 32 Kio. [PROST](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/PROST/MAIN.C#L45-L93)
associe un exécutable et un profil pour produire un rapport.
Pour NG_PROFILE, commencer par exploiter [les traces et symboles VASM](../tests/probe.rb)
sur l'hôte. Produire par routine le nombre d'appels, la médiane, le maximum
et le numéro de la pire trame avec la graine du rejeu. Séparer temps propre,
sous-appels et interruptions. Un échantillonnage donne une distribution,
pas le nombre exact de cycles d'un appel. Réserver la sonde HBL à une
expérience sur machine réelle où son coût et les conflits raster sont mesurés.

### 7. Deux expériences à garder hors du chemin critique

- **Menus compilés.** [FEBUILD](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/FEBUILD/MAIN.C#L21-L43) transforme
  une description en données. [FED](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/FE/FED.H#L181-L230) sépare visibilité,
  verrouillage, listes et réglages. Essayer trois contrôles avec NG_FONT
  et NgActions. Un choix absent du matériel doit être distingué d'un choix
  visible mais verrouillé. Tester une page sans aucun choix actif, les
  touches maintenues et le retour à la sélection précédente.
- **Sprites compilés.** [AsmSprite](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/ASPRITE.C#L398-L490)
  produit des instructions selon les valeurs rencontrées. Le code observé
  manipule des pixels de 16 bits. Pour nos quatre plans, expérimenter
  une génération VASM sur l'hôte qui élimine les groupes vides et simplifie
  les groupes opaques. Limiter l'essai à deux poses fréquentes entièrement
  visibles, avec repli sur Silhouette aux bords. Mesurer code, banque,
  taille RaidPack et cycles sur les seize phases avant toute intégration.

## Première lecture et essais initiaux

[Les sprites RLE](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/RSPRITE.C)
alternent sauts et pixels. NgSparse conserve le groupe planaire de seize
pixels et remplace les groupes vides par des bits. Une pose de 32 × 13
à 16 décalages occupe 3 528 octets contre 6 240. Sous NeoST, ST et STE
1 Mio donnent environ 5 111 cycles contre 5 553 dans le cas entièrement
visible du banc. Le résultat dépend de la densité et du cadrage.
Garder le format masqué par défaut.

## État des pistes aux versions 0.2 et 0.3

NGTool 0.2 couvre les trois premières pistes avec `budget`, `bench-anim`,
`anim` et les routines NG_ANIM et NG_TRACES. La version 0.3 ajoute
la visionneuse interactive, NG_REPLAY et les banques NGB1. Les commandes
sont décrites dans le [README](../README.md) et les registres dans
[CONTRATS.md](CONTRATS.md).

1. **Comparer les coûts par pose.**
   [PACKCHEK](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/PACKCHEK/MAIN.C#L78-L94)
   relève les tailles sur disque et après décompression. Ajouter à la
   génération un rapport des octets résidents, des octets comprimés avec le
   même codec, du code et des cycles. Une économie de RAM ne prédit pas
   le gain sur disquette. Mesurer aussi des poses opaques et hors champ.
2. **Exporter plusieurs poses depuis une feuille.**
   [BSBMAKER](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/BSBMAKER/MAIN.C#L288-L306)
   décrit cadres, pas, masque et pivot. Commencer par une grille et produire
   les offsets longs des poses, leurs dimensions et le point d'ancrage.
   [BSBVIEW](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/BSBVIEW/BSBVIEW.C#L112-L158)
   inspire une boucle de prévisualisation sur la cible. Vérifier la stabilité
   du pied au changement de pose et les deux bords de l'écran.
3. **Restaurer le fond par page.**
   [Graphic_ChunkList](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/GRAPHIC/GRAPHIC.C#L529-L589)
   conserve offset et hauteur par colonne de seize pixels. Comparer à des
   rectangles de largeur variable. Borner la liste, restaurer la page entière
   en cas de saturation et tester deux objets qui se croisent puis disparaissent.
   L'offset zéro est valide. Garder un compteur explicite.
4. **Rejouer les actions logiques.**
   [Kernel_Main](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/KERNEL/KERNEL.C#L225-L330)
   sélectionne les entrées avant la mise à jour. Capturer après fusion clavier
   et joystick, conserver les impulsions courtes, la graine et le pas logique.
   Comparer des états de jeu à intervalles fixes sur ST et STE.
5. **Regrouper les ressources par scène.**
   [MAKELINK](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/MAKELINK/MAIN.C)
   regroupe un dossier. [LinkFile_FileLoadAt](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/LINKFILE/LINKFILE.C#L337-L377)
   permet au client de fournir le tampon. Préférer un manifeste ordonné,
   vérifier la capacité et les bornes avant lecture et mesurer le pic de RAM
   lors d'un changement de scène avec ressources communes.
