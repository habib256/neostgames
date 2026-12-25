# Banc de Valbrume

## Version 1.1 · transport et composition des décors

Construire avec `make valbrume-i`. Les deux images de la version 1.1 occupent 720 Kio. Depuis la première publication, la taille du code en mémoire a augmenté de 992 octets. Le lanceur et les deux banques conservent leur taille. Les tailles des banques incluent le remplissage des secteurs. L’espace libre provient de la FAT avant la première sauvegarde.

| Octets | Deuxième série | 1.1 initiale | 1.1 avec duel et Home Run |
| --- | ---: | ---: | ---: |
| BRAM.PRG | 23 050 | 23 112 | 23 112 |
| RAID.PRG comprimé | 392 480 | 393 120 | 395 338 |
| VAL.PAK | 57 856 | 53 760 | 53 760 |
| PORT.PAK | 243 200 | 223 232 | 223 232 |
| Libres | 12 288 | 36 864 | 33 792 |
| Texte | 86 996 | 87 068 | 88 060 |
| Données | 726 022 | 725 484 | 725 484 |
| BSS | 148 966 | 148 966 | 148 966 |
| Total en RAM | 961 984 | 961 518 | 962 510 |
| Marge sous le plafond de 965 034 octets | 3 050 | 3 516 | 2 524 |

Les quatre lots du port prennent respectivement 90 624, 41 472, 15 360 et 75 776 octets. La réserve du roi passe de 25 726 à 25 188 octets malgré l'agrandissement de la grotte. Les trois fragments du marché occupent 2 480, 898 et 10 274 octets. Le programme de la 1.1 initiale prend 962 494 octets sans optimisation VASM. Autoriser les branches courtes et les formes immédiates courtes dans les zones sélectionnées économise 976 octets. Le démarrage, la VBL, la musique, le prologue et la décompression restent assemblés avec les optimisations désactivées.

### Mesure du rendu sur NeoST, PAL, 1 Mio

Lancer `VALBRUME_I=1 SCENES=3 FRAMES=80 ruby raid/banc.rb` dans le dossier du jeu. Le banc porte sur les premières foulées de Bram. La préparation du fond inclut les phases manquantes calculées immédiatement. Le budget est de 160 256 cycles par trame.

| Mesure | ST avant | ST après | STE après |
| --- | ---: | ---: | ---: |
| Cycles par image | 148 232 | 140 511 | 142 228 |
| 95e centile | 181 500 | 178 668 | 185 984 |
| Maximum | 294 760 | 297 340 | 237 852 |
| Préparation du fond | 103 471 | 95 862 | 97 649 |
| Dessin aligné de Bram | 22 479 | 22 206 | 22 222 |

La moyenne sur ST baisse de 5,2 %. Des pointes dépassent encore le budget. Sur 300 VBL, le ST passe de 298 à 299 changements visibles et le STE reste à 298. Les deux atteignent X = 189, caméra = 37 538 et horloge = 337, avec un top de retard au maximum. À instant fixe, trois empreintes d’écran sur ST et deux sur STE divergent de la deuxième série dans les onze premiers relevés. Toutes les empreintes suivantes correspondent. Le test des frises vérifie séparément les pixels sur les raccords et les inversions du sens de marche.

### Vérifications en émulation

Depuis le dossier du jeu, après la construction et avec les chemins de VASM et NeoST exportés, lancer les contrôles suivants.

```sh
ruby raid/frises.rb
ruby raid/transport.rb
VALBRUME_I=1 ruby raid/disquette.rb
VALBRUME_I=1 ruby raid/voyage.rb
MACHINE=st ruby raid/traversee_test.rb out/Continent.st
```

Le démarrage, le prologue, le menu et la sortie passent sur ST et STE à 50 et 60 Hz. Sur ST PAL, les onze panoramas de la visite changent à chaque trame sur les intervalles mesurés. Le contrôle compare les cinq plans à six reprises par décor. Les 76 comparaisons de données en mémoire couvrent aussi le second chargement du port. Sur une copie de la disquette, les 47 rencontres mènent au générique. Le contrôle vérifie ensuite les 74 octets du profil par sa taille et son CRC, puis retrouve les rangs, les médailles et le niveau débloqué après redémarrage.

### Coûts isolés des lecteurs

Sur le lot de référence de 182 317 octets, les sommes de contrôle du port et des quartiers prennent 5 381 224 cycles contre 8 752 416 sur ST et STE, soit 421 ms de moins. Le lecteur de la grotte passe de 2 507 588 à 944 112 cycles, soit 195 ms de moins. Ces deux mesures excluent le FDC et la génération des phases. Les conversions supplémentaires des autres banques ont aussi un coût. Les durées isolées ne prédisent donc pas le temps de chargement total.

## Deuxième série après la RC30 · banques et défilement

Construire avec `make valbrume-i`. La colonne « Avant » correspond à la première série ci-dessous. Les deux disquettes ont 80 pistes et 720 Kio. Les fichiers gagnent 6 793 octets. L'arrondi aux grappes de 1 Kio laisse six grappes libres supplémentaires. Le programme conserve les mêmes 47 rencontres et le même format de sauvegarde.

| Octets | Avant | Après |
| --- | ---: | ---: |
| BRAM.PRG | 25 057 | 23 050 |
| RAID.PRG comprimé | 394 194 | 392 480 |
| VAL.PAK | 57 856 | 57 856 |
| PORT.PAK | 246 272 | 243 200 |
| Libres avant sauvegarde | 6 144 | 12 288 |
| Texte | 86 822 | 86 996 |
| Données | 726 882 | 726 022 |
| BSS | 148 966 | 148 966 |
| Total en RAM | 962 670 | 961 984 |
| Marge sous le plafond de 965 034 octets | 2 364 | 3 050 |

Le programme autonome pèse 819 245 octets avant compression. Sur ce même fichier, `--dense --rasters` donne 394 162 octets et `--dense-deep --rasters` en donne 392 480. Le gain de 1 682 octets vient de la recherche sur l'hôte. Le décodeur embarqué et ses 5 408 octets de travail restent identiques.

Les banques externes restent en RaidPack. Avec le découpage optimal des jetons, le lot principal du port occupe 108 544 octets, le phare 43 008, les adieux 16 896 et les six quartiers 74 752, alignements compris. Le placement des quartiers réduit la réserve partagée avec le roi de 26 586 à 25 726 octets. Les 29 blocs restitués, les six portraits et la peinture du lanceur sont identiques à la première série.

### Décompression et conversion

Sur ST et STE émulés en PAL, le [banc du sélecteur](../../../sdk/benchmarks/select.rb) contrôle chaque octet après exécution du lecteur assemblé. La mesure comprend l'initialisation des tables et le retour aux quatre plans. Elle exclut les lectures du lecteur A et la création des phases suivantes.

| Image, format et lecteur | Cycles | Durée |
| --- | ---: | ---: |
| Marché, anticipation RaidPack et table SDK de 1 Kio | 3 083 536 | 384,8 ms |
| Marché, optimal rapide et table SDK de 1 Kio | 2 673 216 | 333,6 ms |
| Marché, optimal rapide et table SDK de 4 Kio | 2 382 056 | 297,3 ms |
| Lanceur, optimal rapide et table SDK de 1 Kio | 3 359 736 | 419,3 ms |
| Lanceur, optimal rapide et table SDK de 4 Kio | 3 015 776 | 376,4 ms |

Pour le marché, la seule décompression du flux en paires passe de 163,7 à 112,5 ms sur ST. Le passage à la table large économise ensuite 36,3 ms sur le lecteur complet. Le lanceur économise de la place avec les paires, au prix d'une conversion. Sur le même banc, sa peinture en plans bruts avec le lecteur optimal rapide demande 124,5 ms et 24 558 octets avec le lecteur, contre 22 373 octets avec les paires larges.

### Rendu sur NeoST, PAL, 1 Mio

Le banc 3 démarre la mesure 36 VBL après l'installation du vecteur vertical, désormais à la trame 193 sur ST et 694 sur STE. Sur 300 VBL, les deux machines terminent à X = 189, caméra = 37 538 et horloge = 337, avec un retard maximum d'un top.

| Mesure | Avant | Après |
| --- | ---: | ---: |
| ST, pages sur 300 VBL | 296 | 299 |
| ST, changements visibles sur 300 VBL | 295 | 298 |
| STE, pages sur 300 VBL | 297 | 298 |
| STE, changements visibles sur 300 VBL | 296 | 298 |
| ST, cycles moyens par image sur 80 VBL | 155 716 | 148 232 |
| ST, 95e centile | 218 180 | 181 500 |
| ST, préparation du fond par image | 110 727 | 103 471 |

Le 95e centile dépasse encore les 160 256 cycles d'une VBL. Pour reproduire la mesure des cycles, lancer `VALBRUME_I=1 SCENES=3 FRAMES=80 MACHINES=st ruby raid/banc.rb` depuis le dossier du jeu. Le [contrôle des frises](frises.rb) compare les 256 abscisses des quatre décors sur un fond alterné, puis les 16 phases des bandes avec raccord, des berges, des toits et de leurs masques. La forêt possède deux lignes entièrement opaques et la ville cinq.

Les copies de la disquette ont passé le démarrage, le prologue, le menu, la difficulté, l'entrée en jeu et le retour au bureau sur ST et STE à 50 et 60 Hz. Sur ST PAL, les bancs 28 à 30 ont vérifié les transitions. Le banc 19 a contrôlé les trois coups, les douze réponses, les six portraits et le retour au menu. La disquette publiée dans `releases` reste celle de la RC30.

Sur la construction de contrôle précédant le passage d'un appel de `CopieRoute` en adressage absolu, la visite des onze lieux donne 50 changements visibles par seconde pour chacun des onze intervalles de 450 VBL. Le test vérifie les cinq plans de chaque vue puis le départ d'Eira. La campagne intégrale et les essais sur machine physique restent à effectuer.

## Première série après la RC30

Les tailles ci-dessous viennent des fichiers FAT et des sections du programme 68000. La construction utilise `make valbrume-i`. La disquette publiée reste la référence de la RC30.

| Octets | RC30 | Développement |
| --- | ---: | ---: |
| BRAM.PRG | 25 057 | 25 057 |
| RAID.PRG comprimé | 408 364 | 394 194 |
| VAL.PAK | 57 856 | 57 856 |
| PORT.PAK | 251 904 | 246 272 |
| Image de disquette | 755 712 | 737 280 |
| Libres avant sauvegarde | 5 120 | 6 144 |
| Texte | 86 004 | 86 822 |
| Données | 726 882 | 726 882 |
| BSS | 147 532 | 148 966 |
| Total en RAM | 960 418 | 962 670 |

Les fichiers gagnent 19 802 octets avant arrondi aux grappes. La disquette passe de 82 à 80 pistes. Sur une machine de 1 Mio, le programme garde 2 364 octets sous le plafond de `raid/memoire.rb`, qui inclut déjà la réserve de pile. Bram conserve les deux derniers dessins décalés. La clé combine l'adresse des lignes partagées, le décalage et le sens. Pendant le film du phare, la table de grossissement des visages occupe le deuxième emplacement.

En course, les pièces hautes des champs, des bois et de la ville se restaurent depuis le panorama fixe. Les frises et les arches privilégient les phases à venir dans le sens de la caméra. Le découpage aux bords utilise une table de 240 octets pour les cinq groupes de chaque ligne de sprite. Pour le roi, le générateur sépare les groupes selon les plans à colorer et regroupe les plages opaques par une, deux ou trois colonnes.

### Comparaison en émulation

NeoST, 68000, 1 Mio, PAL, TOS 1.04 UK sur ST et 1.62 UK sur STE. Le banc 3 démarre en pleine course dans les champs, avec une pièce à hauteur de saut. Les 300 VBL mesurées commencent 36 trames après l'installation du vecteur vertical. Chaque changement d'empreinte vidéo compte pour une nouvelle image. Les quatre parcours finissent à X = 189, caméra = 37 538 et horloge = 337, avec au plus un top de retard pendant la mesure.

| Changements sur 300 VBL | RC30 | Développement |
| --- | ---: | ---: |
| ST, pages | 267 | 296 |
| ST, images | 266 | 295 |
| STE, pages | 266 | 297 |
| STE, images | 265 | 296 |

Cycles par appel sur ST pendant les 80 premières VBL de chaque banc. Une VBL représente 160 256 cycles. Les mesures de l'image complète incluent les sous-routines. Le nombre d'images terminées peut varier dans une fenêtre.

| Scène et mesure | RC30 | Développement |
| --- | ---: | ---: |
| 3 · Course, moyenne par image | 215 785 | 155 716 |
| 3 · Course, 95e centile | 340 484 | 218 180 |
| 3 · Préparation du fond, moyenne | 168 301 | 110 727 |
| 2 · Duel, moyenne par image | 131 334 | 115 860 |
| 2 · Dessin du roi, moyenne | 71 292 | 56 556 |
| 2 · Pose décalée de Bram, moyenne | 26 589 | 25 719 |
| 11 · Dessin des adversaires, moyenne | 62 377 | 59 377 |
| 12 · Dessin des adversaires, moyenne | 71 578 | 68 740 |

Le banc 3 conserve des pointes au-delà d'une VBL. La mesure porte sur la course dans les champs et ne garantit pas 50 images par seconde sur tout le jeu. Le test `raid/objets.rb` vérifie la cadence de cette course, puis le ramassage pendant un saut avec une flèche en vol et l'absence de pièce fantôme sur les quatre pages.

Sur l'hôte, la comparaison des deux programmes après inversion des filtres retrouve les quatre images, les chutes, les index des tireurs et les 1 653 groupes de masques et de couleurs des 19 calques du roi. Les 14 blocs décodés du port correspondent aussi à la RC30. Les 136 704 derniers octets de la banque, qui contiennent le phare, les adieux et les quartiers, restent identiques.

Sur des copies de la disquette, ST et STE ont passé le démarrage, le prologue, le menu, le changement de difficulté, l'entrée en jeu et le retour au bureau à 50 et 60 Hz. Sur ST PAL, les bancs 28 à 30 ont vérifié les sorties et les entrées de scène. Le banc 19 a contrôlé les cloches, les réponses, les six portraits et le retour au menu après le générique. La campagne complète et le matériel physique restent à contrôler pour cette construction.

## RC29 · campagne et défilement

Image de 720 Kio, 4 096 octets libres avant sauvegarde. SHA-256 de la disquette `fe59bf650c1c6bdeee2d8fa553c8f6ad5bb3fdfd95628dfc134bac770cd86b59`.

| NeoST 1 Mio, Normal, PAL | Rencontres | K.-O. | Marché | Grotte | Fins de partie | Rangs |
| --- | --- | --- | --- | --- | --- | --- |
| ST | 47/47 | 6 | 1 | 0 | 0 | SBBSBBABBBB |
| STE | 47/47 | 5 | 1 | 0 | 0 | SBBABBAABBB |

Sur les deux machines, le pilote bat le roi et le capitaine. Les trois coups de cloche et les douze réponses précèdent le générique. Les deux redémarrages retrouvent les rangs et les exploits enregistrés. Ces essais automatisés ne mesurent pas la difficulté au joystick.

Pendant la visite ST PAL, le Shifter change de page 50 fois par seconde dans les champs, la forêt, la cité et les quais. Les ponts passent de 48,3 à 49,4 pages par seconde. Les six quartiers du port passent de 48,0–48,4 à 49,1–49,4. Mesure sur 450 VBL par décor, hors combat. Le test `raid/voyage.rb` compare aussi cinq bandes sur six intervalles de 50 VBL par lieu. Les déplacements observés correspondent aux phases de la caméra dans les onze décors.

## RC28 · campagne sur disquette

Image de 720 Kio, 4 096 octets libres avant sauvegarde. SHA-256 de la disquette `b1f8f3a5a8e18b1ffa1b33a2a87c702b0d40b642e07edb0f04e2b48bfb875322`.

| NeoST 1 Mio, Normal, PAL | Rencontres | K.-O. | Marché | Grotte | Fins de partie | Rangs |
| --- | --- | --- | --- | --- | --- | --- |
| ST | 47/47 | 4 | 1 | 0 | 0 | SBBABBABBBB |
| STE | 47/47 | 4 | 1 | 0 | 0 | SBBABBABBBB |

Les deux parcours battent le roi et le capitaine, sonnent trois fois et obtiennent les douze réponses. Les rangs et le masque des exploits $0448 sont relus après redémarrage. Le démarrage, le prologue, le menu et la sortie ont aussi été testés à 60 Hz.

Le relevé ST communiqué pour la RC27 indiquait 16 K.-O. et deux fins de partie sur 55 rencontres. La santé, les formations et la longueur du port changent ensemble. Cette comparaison ne permet donc pas d’attribuer l’écart à un seul changement.

### Essai au joystick à réaliser

Faire jouer cinq personnes en Normal sans guide. Relever les gestes découverts dans les champs, les hésitations devant les chevrons, les blessures et reprises par vague au marché et dans la grotte. Demander ensuite à chacune comment lancer une vague, projeter un gobelin et reconnaître une attaque haute. Vérifier si le son distingue assez clairement le choc chargé du coup simple.

## Lancer le banc de performances

Pour le premier épisode, générer les banques avec `make valbrume-i` à la racine.
Depuis `games/valbrume`, lancer ensuite `VALBRUME_I=1 ruby raid/banc.rb`.
Le script utilise le même VASM, NeoST headless, mtools et
les ROM locales que le test du jeu. Il assemble dans un répertoire temporaire,
y installe une disquette d'amorçage et un C isolé, et lit la trace au fil de l'eau.
Aucun fichier de jeu existant n'est monté en écriture.

Pour reproduire les fenêtres de 80 VBL, le banc du premier épisode utilise le niveau de difficulté initial du jeu, le dossier AUTO et la même table de miroirs que la disquette (13 600 octets). Depuis `games/valbrume`, avec `NEOST_ROOT` et `VASM` exportés, lancer

```sh
VALBRUME_I=1 MACHINES=st SCENES="3 2 12 11 1" EXTRA=0 FRAMES=80 ruby raid/banc.rb
```

## Progression et sauvegarde sur le Continent

Après compilation, lancer `ruby raid/maitrise.rb` depuis `games/valbrume`.
Les bancs 38 et 39 comparent les réactions à la projection et à la parade
dans les champs. Le banc 38 vérifie aussi sur la capture les cinq cœurs,
le compteur 3/5 et la consigne de projection. Le banc 40 contrôle la chute depuis le pont et le banc
22 les deux issues de la poursuite au marché.

Le catalogue racine de Continent.st occupe trois secteurs, soit 48 entrées.
Le budget impose quatre grappes libres avant la première sauvegarde.
Avec deux Kio libres, le jeu pouvait
atteindre le générique sans enregistrer le profil. Pour contrôler le disque,
lancer `MACHINE=st ruby raid/traversee_test.rb out/Continent.st` puis
répéter avec `MACHINE=ste`. Vérifier la relecture des exploits après
redémarrage sur les deux machines.

## Recul des patrouilles et cadence

Sur le banc 5 de `raid/patrouilles.rb`, sauter à droite au top 40 puis
maintenir la droite au top 80. Le tireur recule pendant que son abscisse
écran reste à 226. Les captures ST et STE montrent quatre appuis successifs
au niveau des bottes. Le banc 12 de `raid/artificier.rb` contrôle également
le recul après séparation des adversaires sur le pont.

La simulation conserve quatre mots sur la pile entre le suivi de caméra
et la résolution des contacts. Dans le premier épisode en GEMDOS, la
réserve des miroirs de Bram passe de 100 à 10 octets pour tenir sur 1 Mo.
Le lanceur garde sa réserve habituelle. Sur la première disquette, le jeu
comprimé passe de 405 294 à 405 386 octets. Il reste 4 096 octets libres.
Les deux banques VAL.PAK et PORT.PAK sont identiques à celles de la RC26.4.

Le PRG brut des vingt vagues précalcule les miroirs du tireur et réemploie
6 140 octets des escales pour les chutes. Le texte passe de 51 368 à
51 486 octets, les données de 708 194 à 716 864 et le BSS reste à 169 352.
Sur NeoST PAL, 1 Mo, avec les mêmes gestes du parcours de développement,
les pages publiées passent de 45,99 à 47,02 par seconde sur ST et de
46,00 à 47,04 sur STE. La cible de 49 reste hors d’atteinte sur ce trajet.
Le plus long arrêt atteint trois VBL sur ST et deux sur STE. Le retard
logique maximal reste de deux tops en combat.

Sur 25 VBL ST à partir de la trame 7 040, à 160 256 cycles par VBL,
le coût moyen d’une image complète passe de 207 527 à 200 570 cycles
et le pic de 278 356 à 247 688. Le traitement des adversaires passe
de 2 530 à 2 802 cycles par top. La scène publie 20 pages contre 19.

## Vérifier toute la traversée

Après la compilation, depuis `games/valbrume`, utiliser la disquette et les sources correspondant à la même version. La sonde retrouve les adresses à partir de la liste d’assemblage et de la VBL. Elle mesure le démarrage en lecture seule, puis joue sur une copie temporaire inscriptible avec le joystick et le clavier.

```sh
ruby raid/traversee_test.rb out/Continent.st
MACHINE=ste ruby raid/traversee_test.rb out/Continent.st
```

Le parcours en mode normal à 50 Hz vérifie les 47 rencontres, la défaite du roi, la seconde garde du capitaine, les trois coups au phare, les douze réponses et le générique. Il compte les K.-O. et les fins de partie. Utiliser `TRACE=1` pour retrouver les décisions du pilote. Ce parcours ne visite pas toutes les variantes d’une rencontre.

Pour isoler la projection, le rebond, le renvoi de bombe de la démo et les six quartiers, lancer `ruby raid/rythme.rb`.

## Exploits et disquette

Le programme du premier épisode emploie les calques compacts du roi dans les deux versions. Les effets de la hache et de l’onde occupent la réserve du roi avant le chargement du port. La version disquette comprimée passe de 411 554 à 404 224 octets, exploits et sauvegarde inclus. La disquette de 720 Kio garde 10 240 octets libres avant les deux copies du profil.

Sur la copie reconstruite, le [bilan ST](../../../docs/valbrume-bilan.png) donne 109 750 points, les rangs `SBBAABAAABB` et six K.-O. Le STE donne 111 100 points, les rangs `SBBAABABABB` et sept K.-O. Les deux pilotes terminent les 55 rencontres sans épuiser les reprises. Après Quit et redémarrage, chacun retrouve ses onze rangs et le masque $0448 (ville, chantier et phare).

## Après RC25, rythmes et rangs

Le pilote vérifie aussi les deux poses du salut et recalcule le rang à chacune des onze sorties. Sur la disquette reconstruite avec `make valbrume-i`, les deux parcours NeoST PAL avec 1 Mio atteignent le générique avec les rangs `SBBAABAAABB` sur ST et `SBBABBAAABB` sur STE, six K.-O. et aucune fin de partie prématurée. La séquence du phare compte trois coups et douze réponses. Les anciens parcours à dates fixes de la RC25 ne sont pas recalés sur ces sorties.

| Mesure du pilote ST à 50 Hz | Avant les retouches | Après |
| --- | ---: | ---: |
| Objets et bonus sur les trajets à pied | 97 | 86 |
| Temps avec un objet actif dans les six quartiers | 223,1 s | 199,6 s |
| Dont grotte | 52,3 s | 42,9 s |
| Temps avec un ennemi vivant dans les six quartiers | 232,0 s | 224,7 s |
| K.-O. sur toute la campagne | 7 | 6 |

Les temps incluent les reprises. Chaque intervalle de la trace est attribué au premier état observé. Les différences de combat incluent l’effet des décisions du pilote. Le ressenti au joystick et la découverte spontanée des gestes restent à évaluer avec des joueurs.

`ruby raid/objets.rb` couvre le renvoi du tonneau. `ruby raid/breches.rb` contrôle les six effets locaux et la reprise à la fonderie. La [planche de captures](../../../docs/valbrume-exploits.png) montre les compteurs, le bois, la fonderie avant et après la charge et les deux poses de salut.

L’image de 720 Kio contient un RAID.PRG compressé de 411 554 octets. Il reste 3 072 octets avant la sauvegarde, soit 1 024 après allocation des deux copies du profil. La commande `tools/disks.rb check` compare le contenu à la copie locale de la RC26.4 et signale un écart sans échouer.

## Rangs, exploits et interception

Depuis la racine, `make test-valbrume-story` enchaîne la construction, les tests de raccord, les choix du marché et les traversées sur ST et STE. Le pilote compare les onze records en Normal aux rangs calculés à chaque sortie et vérifie que le premier rang en Hard reste vierge. Le lanceur transporte les 33 rangs, le bourrage et les trois masques d’exploits entre les octets 166 et 205 de la page de base, avant l’entête à 228. Le pilote compare le bilan du générique au parcours, choisit Quit, vérifie le CRC puis redémarre la copie pour relire les résultats.

Les bancs 32 à 36 de `raid/merites.rb` sélectionnent les passages du chantier au phare. Le banc 37 place une flamme entre Bram et son adversaire pour vérifier les dégâts, l’étourdissement et la disparition du piège. `PROFILE_ONLY=1 ruby raid/aventure.rb` vérifie la migration, la reprise et le rejet d’une copie au CRC erroné ou au rang invalide.

Pendant une interception, le délai de l’éclaireur commande les 80 pixels du trait. La pause de 70 tops du test fige ce délai, les compteurs et la sentinelle. À la reprise, le test attend l’arrivée effective des renforts.

La [capture du moulin](../../../docs/valbrume-rang-s.mp4) vient de NeoST en ST PAL. Le montage raccourcit l’attente après la pause et prolonge la dernière image du menu. Sur la sortie YM6 du jeu, le rang S fait entendre les périodes 239, 190, 159 et 119 sur la voix C. La dernière note décroît de 13 à 10 puis à 7. Ce relevé vérifie le déclenchement et l’enveloppe. Il reste à écouter l’équilibre avec la musique sur matériel réel.

## Mesurer les performances

Exemple pour étendre la recherche de limite sur 1040 ST

```sh
MACHINES=st SCENES=1 EXTRA="0 1 2 3 4 5" FRAMES=100 SHORT=1 ruby raid/banc.rb
```

| Variable | Sens |
| --- | --- |
| MACHINES | `st ste` avec 1 Mo, TOS UK 1.04 et 1.62 respectivement |
| SCENES | `1` deux gobelins, `2` roi, `3` course |
| SCENES avec VALBRUME_I=1 | `9` lancer en cloche, `10` roulement, `11` forêt à trois, `12` ponts à quatre, `13` mèche courte, `14` mèche longue |
| EXTRA | figurants supplémentaires par rendu de la scène 1, de 0 à 6 |
| FRAMES | durée de l’échantillon en trames PAL, 40 par défaut |
| REPLAY | reprendre les mêmes entrées et fenêtres que la référence avec le PRG courant (30 trames) |
| ATTACK | en scène 2, maintenir la droite puis attaquer toutes les 15 trames |
| SHORT | si défini, ne garder que les postes principaux |

## Lecture

- `vbl` compte les interruptions de niveau 4 et `pages` les publications
  effectives par MOVEP.W. La fréquence en images par seconde est normalisée
  à 50 Hz. Une publication n’implique pas que les pixels aient changé.
- `ticks` compte les entrées dans TickRaid. Une boucle qui rattrape deux
  trames peut décaler ce compte de quelques unités aux bornes de la fenêtre.
- `TOTAL` va du premier TickRaid (Boucle dans la référence) jusqu’au retour d’Affiche, sans l’attente de publication.
  Les colonnes donnent le nombre d'échantillons complets puis la moyenne
  entière, le 95e centile au rang supérieur et le maximum, en cycles.
  Une page d’avance peut absorber un dépassement isolé.
- Les coûts sont inclusifs, du premier PC après BSR ou JSR jusqu'au PC
  après RTS. Les appels imbriqués et interruptions comptent donc aussi
  dans le temps de l’appelant. Ne pas additionner ces lignes. Une branche
  directe ou une entrée par continuité reste imputée à la routine appelante.
  PeintG et PeintRoi sont également chronométrés lorsqu’ils sont rejoints par branchement direct. Les appels sans symbole global sont désignés par leur adresse.
- Les répétitions mesurent la capacité du dessin. Un ennemi autonome demande
  aussi de l’IA, des collisions et de la
  mémoire. Le premier dépassement est propre aux poses et au parcours testé.

Ces mesures sont de grade D, sous NeoST, sans validation physique.
Les compteurs utilisent l'horloge de l'ordonnanceur avant l'instruction
(`src/core/Tracer.cpp:48-59` à `933223fc5`) et la durée de trame rapportée par
`src/headless/main_headless.cpp:4898` à la même révision. La première IRQ
verticale situe le texte relogé à partir du symbole Vertical de VASM.

## Référence avant modifications

PRG de 708 052 octets, SHA-256
`d0ea3ef97bdded8f789226293bcdac03d600fb7537f29a66d81aff6dff28355c`.
Sur 30 trames à partir de la trame 570 (deux gobelins) ou 495 (course)
sur ST, 500 trames plus tard sur STE, avec les commandes de l'ancien test,
chaque échantillon a produit 30 publications et 30 appels à Commandes.

| Machine et scène | TOTAL moyen | p95 | Maximum | Décor moyen |
| --- | ---: | ---: | ---: | ---: |
| ST, vague 2 | 126830 | 162508 | 169176 | 47811 |
| STE, vague 2 | 124810 | 162444 | 168552 | 47800 |
| ST, course | 127479 | 128952 | 129008 | 87143 |
| STE, course | 127501 | 129008 | 129064 | 87143 |

Le budget observé est de 160256 cycles. Les poses et commandes de ce
parcours diffèrent des scènes isolées. Ces valeurs donnent un ordre de
grandeur, pas un pourcentage de gain à conditions identiques.

## Mesures pendant l’intégration

Sur le parcours joystick du PRG normal, `REPLAY=1 ruby raid/banc.rb`
reproduit les entrées de la référence. Chaque séquence a affiché 30 pages
et exécuté 30 ticks sur les 30 VBL. La course demande toujours de recalculer
le décor entier.

| Machine et scène | TOTAL moyen | p95 | Maximum | PrepareFond moyen |
| --- | ---: | ---: | ---: | ---: |
| ST, vague 2 | 99329 | 140788 | 148456 | 28970 |
| STE, vague 2 | 99279 | 140728 | 147828 | 29388 |
| ST, course | 128043 | 129516 | 129572 | 87535 |
| STE, course | 128065 | 129572 | 129628 | 87535 |

Avec deux adversaires déjà proches, la première version du banc
donne les résultats suivants. Les fenêtres débutent aux trames 250 sur ST et
750 sur STE. Tous les essais ont traité 100 ticks. Dans ce premier essai, les dessins supplémentaires
reprennent le premier gobelin au même endroit, avec le même masque.

| Dessins ajoutés | Cycles moyens ST | Cycles moyens STE | Pages sur 100 VBL, ST et STE |
| ---: | ---: | ---: | ---: |
| 0 | 102201 | 101667 | 100 |
| 1 | 118323 | 117938 | 100 |
| 2 | 134676 | 134036 | 100 |
| 3 | 151134 | 150501 | 100 |
| 4 | 168339 | 167851 | 96 |

Sur cette séquence, trois dessins supplémentaires passent. Au quatrième,
l'affichage tombe à 48 images/s. Le joueur reste au repos, parfois invisible
pendant sa protection après blessure. Le test ne garantit donc pas cette
marge au milieu d’un combo ou d’un saut.

Enfin, `FRAMES=100 SCENES="2 3" ruby raid/banc.rb` a mesuré l’arène du roi
dans sa première version, qui redessinait les cinq pièces à chaque image,
puis la course seule. Chaque essai a traité 100 ticks.

| Scène | Cycles moyens ST | Cycles moyens STE | Pages sur 100 VBL, ST et STE |
| --- | ---: | ---: | ---: |
| Roi, composition complète | 210629 | 210976 | 76 |
| Course seule | 127572 | 127565 | 100 |

La composition complète du roi coûte à elle seule 111213 cycles en
moyenne sur ST. Le découplage est visible dans cet essai à 38 images/s
avec 50 pas de logique par seconde.

## Roi après optimisation

Avec la base intégrée au décor et quatre pièces mobiles peintes par des
routines spécialisées, `FRAMES=100 SCENES=2 ruby raid/banc.rb` a produit
100 pages et 100 ticks sur les 100 VBL de chaque machine.

| Machine | TOTAL moyen | p95 | Maximum | PeintRoi moyen | PrepareFond moyen |
| --- | ---: | ---: | ---: | ---: | ---: |
| ST | 138389 | 191612 | 192548 | 45447 | 52888 |
| STE | 138488 | 192144 | 192544 | 45415 | 52888 |

Le temps moyen de peinture du roi sur ST baisse de 59 %. Ce test laisse le
joueur immobile sous les coups. Les pics dépassent toujours le budget
d’une trame. Les 50 images/s mesurées pendant cette fenêtre ne garantissent
donc pas une cadence identique en attaquant ou en sautant.

En doublant la fenêtre (`FRAMES=200`), les deux machines conservent
200 publications et 200 ticks. Le coût total moyen est alors de
139688 cycles sur ST et 139673 cycles sur STE.

Pour mesurer un combat actif, `ATTACK=1 FRAMES=100 SCENES=2 ruby raid/banc.rb`
maintient la droite, puis donne une impulsion de Feu de quatre trames
toutes les quinze trames à partir de la 38e. La trace confirme les appels
à Contact. Le ST publie 97 pages (48,5 images/s) et le STE 98 (49 images/s)
pour 100 ticks dans les deux cas. Le coût total moyen atteint respectivement
154629 et 153147 cycles.

## Mesures finales avec restauration des figurants

La version finale du banc place les figurants à des abscisses distinctes.
Leurs attaques sont déphasées et chaque silhouette a sa propre zone
restaurée. Les deux gobelins d'origine gardent leur IA et leurs collisions.
La limite du scénario est de six figurants ajoutés, en plus du nain et
des deux ennemis. Les entrées du joueur restent au neutre dans cette scène.

```sh
FRAMES=100 SCENES=1 EXTRA="0 1 2 3 4" SHORT=1 ruby raid/banc.rb
```

| Figurants ajoutés | Cycles moyens ST | Cycles moyens STE | Images/s sur les deux machines |
| ---: | ---: | ---: | ---: |
| 0 | 102 201 | 101 667 | 50 |
| 1 | 128 181 | 127 320 | 50 |
| 2 | 154 616 | 153 515 | 49,5 |
| 3 | 182 844 | 181 906 | 44 |
| 4 | 214 159 | 212 129 | 37,5 |

Avec quatre figurants, le banc relève 99 pas sur ST et 100 sur STE
pendant ces 100 VBL. Le moteur rattrape le retard au dessin suivant.
Le joueur peut donc voir moins d'images que le nombre de pas simulés.

Le dernier rendu du roi restaure les intervalles utilisés par les pièces
mobiles, par bandes de quatre lignes. Sur le même combat actif de 100 VBL
(`ATTACK=1 FRAMES=100 SCENES=2 ruby raid/banc.rb`), les deux machines
affichent 100 pages pour 100 pas. Les moyennes atteignent 134 043 cycles
sur ST et 131 506 sur STE, avec un pic de 201 212 cycles sur les deux.
Les routines Couronnecorps, Couronnetete, Couronnemasse et Couronne0 à
Couronne4 correspondent aux pièces compilées du boss.

Le parcours final du jeu standard (`REPLAY=1 ruby raid/banc.rb`) donne
101 078 cycles par dessin sur ST et 101 028 sur STE dans la deuxième
vague. Chaque fenêtre couvre 30 VBL avec 30 pages publiées.

## Version avec score, parade et foudre

Mesures dans NeoST PAL, 1 Mo, avec 160 256 cycles par trame. Les colonnes
indiquent les cycles moyens et les pages présentées par seconde sur chaque
fenêtre. La course et la deuxième vague utilisent le binaire normal.

| Scène | VBL | ST | STE | Images/s ST et STE |
| --- | ---: | ---: | ---: | ---: |
| Deuxième vague | 30 | 103 321 | 103 244 | 50 |
| Course | 30 | 129 123 | 129 145 | 50 |
| Roi en attaque | 100 | 137 656 | 139 920 | 50 |
| Deux gobelins | 100 | 103 230 | 102 531 | 50 |
| Avec un figurant | 100 | 129 305 | 128 614 | 50 |
| Avec deux figurants | 100 | 155 840 | 155 135 | 49 |

Le roi atteint des pointes de 225 848 cycles sur ST et 236 716 sur STE.
La file de pages absorbe une partie de ces écarts. Les mesures ne préjugent
pas du débit d'une partie entière. Chaque fenêtre conserve un pas de jeu
par VBL en moyenne, y compris avec deux figurants supplémentaires.

```sh
REPLAY=1 SHORT=1 ruby raid/banc.rb
ATTACK=1 FRAMES=100 SHORT=1 SCENES=2 ruby raid/banc.rb
EXTRA='0 1 2' FRAMES=100 SHORT=1 SCENES=1 ruby raid/banc.rb
```

## Vérification du continent sur ST et STE

Depuis `games/valbrume`, `MESURE=1 sh raid/verify.sh` rejoue les gestes de
`traverse_continent` en Facile. Le test lit le blason, les vingt numéros de
vague, le nom du roi et le bilan dans les captures. Sur ST, Feu ouvre le
port après la victoire. Sur STE, le joueur laisse le roi gagner et Feu
relance la partie. Un essai ST séparé contrôle les rubans de parade et de
riposte. Sans `MESURE=1`, les mêmes contrôles visuels tournent sans sonde.

| Machine PAL 1 Mio | Du premier Feu au bilan visible | Pages préparées | Pages/s | Retard maximal |
| --- | ---: | ---: | ---: | ---: |
| ST, victoire | 260 à 8 720 | 7 384 | 43,64 | 3 pas |
| STE, défaite | 760 à 9 880 | 8 051 | 44,14 | 3 pas |

Les sondes relèvent chaque VBL. Le bilan correspond à la première capture
qui le montre, avec un intervalle de 40 VBL entre deux captures. Ces débits
incluent les trois récits à image fixe. Pour isoler le combat, utiliser
`ruby raid/course.rb`.

## Ancien parcours de cinq vagues après optimisation des chutes

Le banc identifie l'adresse de chargement à partir du vecteur VBL
installé et relève trois mots de RAM
à chaque trame. Le compteur de pages mesure les images préparées, y
compris quand la pose reste identique. Les deux horloges donnent le retard
de la simulation au moment du prélèvement.

| Machine | Trames du premier Feu au bilan | Pas | Pages préparées | Images/s à 50 Hz | Retard maximal |
| --- | ---: | ---: | ---: | ---: | ---: |
| ST 1 Mo, victoire | 260 à 2 484 | 2 224 | 2 173 | 48,85 | 1 pas |
| STE 1 Mo, défaite | 760 à 2 796 | 2 036 | 1 993 | 48,94 | 1 pas |

Les deux parcours se séparent au roi. Sur le même parcours ST, la
version précédente produisait 2 085 pages, soit 46,88 images/s.
Le dessin direct des chutes évite d'évincer le nain du cache à chaque
trame. Les blocs visibles sont triés par ligne. Le miroir permute les
colonnes en inversant les bits 3 et 4 de leur déplacement en octets.
Les essais avec figurants omettent le logo de démarrage pour tenir
en mémoire. Ils démarrent directement dans la scène choisie.

Après allongement du repos en furie de 16 à 40 pas, le parcours ST utilise
quatre tirs au joystick. Le bilan de victoire est détecté
à la trame 2 172. Sur les 1 912 pas, 1 865 pages sont préparées (48,77
images/s). Le parcours STE de défaite conserve ses mesures. Dans les deux
cas, le retard maximal est d'un pas et la relance est vérifiée.

## Mines de Cendre

Après `./raid/build.sh`, lancer `ruby raid/epreuve.rb` dans
`games/valbrume`. La séquence utilise uniquement le joystick 1 émulé,
sans modification de la mémoire. Elle vérifie les cinq vagues, le renvoi
de la bombe, les vingt points de vie du Gardien puis la victoire.
Les sondes lisent le numéro de page, le temps logique et le compteur VBL
depuis la trame 400 (900 sur STE) jusqu'à la dernière trame avant le bilan.
Le chargement initial par GEMDOS est exclu.

| NeoST PAL, 1 Mo | Trames | Pas de jeu | Images/s | Retard maximal |
| --- | ---: | ---: | ---: | ---: |
| ST TOS 1.04 UK | 1 723 | 1 723 | 47,79 | 1 pas |
| STE TOS 1.62 UK | 1 723 | 1 723 | 47,88 | 1 pas |

Les deux caches du bestiaire occupent 24 800 octets de la banque de la
horde, à la suite des 48 poses de 1 440 octets. Chaque cache reçoit une
copie miroir et quatre décalages de la pose courante. Sur la disquette,
une seule phase de chaque bande de décor est stockée. Les quinze suivantes
sont calculées à l'entrée de l'acte. Le PRG de développement garde les
phases du village pour accélérer le démarrage des essais.

Pour vérifier les deux transitions, lancer `CAMPAGNE=1 ruby raid/epreuve.rb`.
Sur ST 1 Mo, le test rejoue les quinze vagues et les trois boss en NORMAL,
HARD et EASY. Il contrôle la protection, la fenêtre de parade, la vie au
début de chaque duel et les trois bilans (10 450, 19 800 puis 27 950 points).
Une défaite volontaire contre le roi en EASY vérifie le score de reprise. Les entrées du port 1 sont datées pour le chargement rapide
GEMDOS. Les accès par le lecteur A ont des durées différentes.

## Écran titre dans les champs

Le paysage occupe 17 792 octets dans les 18 560 octets d’Intact, qui sert
ensuite de cache de combat. Cette plage passe de la BSS aux données. Le
texte du PRG de développement passe de 27 564 à 27 748 octets. Sur la
disquette, le programme comprimé passe de 496 574 à 507 528 octets.

Avec NeoST PAL 1 Mo, lire Page, HorlogeJeu et SignalVbl sans entrée sur
les trames 300 à 599 du ST et 800 à 1 099 du STE, par GEMDOS. Sur ST,
l’ancien pont donnait 299 publications pour 299 intervalles. La première
version des champs en donnait 284. Conserver les lignes 80 à 127 de chaque
page évite de recopier 7 680 octets par rendu après le premier passage.
Le titre publie alors 299 pages en 299 intervalles de 160 256 cycles sur
les deux machines, sans retard logique observé.

La jauge de garde occupe les lignes 13 et 14 du cartouche du roi. Le test
de lecture du nom utilise les treize lignes du haut. Le parcours ST avance
sans parer et vérifie la défaite puis la relance. Le parcours STE enchaîne
les attaques et vérifie la victoire puis le passage au port. Pour la
campagne complète actuelle, les trois scores attendus sont 10 450,
19 800 et 27 950 points.

## Musique interactive

Avec les trois thèmes linéaires, le PRG brut occupe 28 482 octets de
texte, 724 472 de données et 182 264 de BSS. Le lecteur interactif
ajoute 524 octets de texte et 34 de BSS, réponses de combat comprises. Il garde la même zone de
partition et ne demande aucune lecture supplémentaire en combat.

Sur disquette, le PRG comprimé passe de 517 798 à 515 792 octets,
PORT.PAK de 135 680 à 141 824 et MINES.PAK de 61 440 à 67 072.
Il reste 3 072 octets libres. Sur le parcours de `MESURE=1 sh raid/verify.sh`,
NeoST PAL 1 Mo donne 48,23 images/s sur ST et 47,74 sur STE, avec un
retard logique maximal d’un top sur les deux machines.

`CAMPAGNE=1 ruby raid/epreuve.rb` compare le flux YM6 du ST aux notes
et aux volumes calculés sur l’hôte. Le parcours sans riposte couvre le
danger et la défaite. Les trois parcours victorieux couvrent le thème
normal, le calme, le duel, la furie et la victoire.


## Banques Hybrid 2,5D

Le contrôle de la banque active vérifie 11 923 blocs dans les deux sens.
Le PRG brut occupe 29 006 octets de texte, 725 336 de données et 182 298
de BSS. Pour le programme sur disquette, `--lazy` permet au compresseur
de différer une copie d’un octet si la suivante gagne au moins deux octets.
Le décodeur 68000 reste identique. Le PRG comprimé occupe 512 672 octets,
PORT.PAK 142 848 et MINES.PAK 68 096. Il reste 4 096 octets sur la disquette.

Sur le parcours direct des Mines en émulation PAL 1 Mo, le ST atteint
47,16 images/s et le STE 47,15, avec un retard maximal d’un top.

## RC6 — Deux épisodes indépendants

`ruby raid/voyage.rb` démarre chaque image séparément sur ST 1 Mio PAL
avec TOS 1.04. Le test lit les cartouches de la démo dans les captures
du Shifter. Sur le continent il lance la démo avec D, entre au port par
Droite + Feu, combat sur les quais et vérifie le texte de fin. Sur les
îles il attend la démo automatique, puis contrôle le rappel de l’histoire
en mer et l’apparition du tableau de bord du Kraken.

| Image 720 Kio | RAID.PRG | Banques | Octets libres avant sauvegarde |
| --- | ---: | --- | ---: |
| Continent.st | 475 012 | VAL 66 048 + PORT 138 752 | 28 672 |
| Iles.st | 474 954 | MER 58 880 + MINES 152 064 | 22 528 |

Les deux lanceurs occupent chacun 18 693 octets. La campagne conserve
les miroirs des 1 400 blocs les plus fréquents. Les autres sont inversés
à la demande. Le cache Intact contient la vue du port
pendant la démo. Le premier combat reprend cet espace pour restaurer le fond.

## RC11 — Défilement en jeu

Les six panoramas de 320 × 128 restent fixes. Deux frises de 256 pixels
défilent au quart et à la moitié de la vitesse du sol. Leurs crêtes
découpées occupent six et huit lignes de masque. Les 24 et 16 lignes
suivantes sont opaques. En forêt, la frise médiane reprend les racines
et le premier plan assombrit les branches au pied des combattants.
Les planches de `raid/art` passent par ImageMagick 7 puis par le générateur
Ruby qui choisit les encres et entrelace les quatre plans du Shifter.

En combat, les phases du pont laissent place à 32 Kio de décalages du
premier plan, aux lignes de travail et aux 8 Kio du chemin. Le 68000 calcule
d’abord la position visible, puis prépare les suivantes pendant l’attente
vidéo. Les pages qui partagent la même vue reprennent le fond intact.
Quand la caméra avance, le moteur vérifie les quatre rectangles mobiles
avant de conserver les lignes 84 à 125. Une pose aérienne dans cette zone
déclenche sa restauration.

`ruby raid/course.rb` rejoue les gestes de campagne en GEMDOS sur ST PAL
1 Mio avec TOS 1.04. Chaque changement d’image au Shifter compte une fois.
Les intervalles excluent les dialogues. Les sprints durent respectivement
1,10 et 0,90 seconde. Ces moyennes locales ne garantissent pas une cadence
minimale sur tout le niveau.

| Passage | Trames | RC10 (images/s) | RC11 (images/s) |
| --- | --- | ---: | ---: |
| Combat dans les champs | 300–459 | 39,4 | 39,1 |
| Course dans les champs | 470–524 | 20,9 | 42,7 |
| Combat en forêt | 780–959 | 43,6 | 43,6 |
| Course en forêt | 980–1024 | 35,6 | 47,8 |
| Combat du pont | 1250–1429 | 40,8 | 40,6 |

### Démo et disquettes

`ruby raid/voyage.rb` contrôle les sept vues du continent et les quatre vues
des îles. Le SDK prépare en RAM un ordre de transition de 250 octets par
vue avant compression. La VBL copie au plus douze pavés par passage pendant
42 trames. Chaque vue dure 680 VBL (13,6 secondes) avec la transition.
Chaque image publiée déplace la caméra d’un pixel. Entre les trames 4500
et 4600, le ciel reste en place, les deux frises avancent de 20 et 40 pixels
et le chemin de 80. Les onze moyennes sur douze secondes hors transition
vont de 34,3 à 48,8 images/s.

Au titre, trois pages servent à l’affichage. La quatrième contient les deux
escales du premier disque. Les 19 lignes basses de chaque escale occupent
les anciennes marges des panoramas. Le combat récupère les quatre pages.
`ruby raid/pont.rb` contrôle 128 paires de trames successives. Les arches
parcourent 43 pixels et le sol 86, sans recul ni saut de pixel.

Le rangement par colonnes des motifs et des tables de poses précède
RaidPack. Les disquettes de 720 Kio conservent 28 672 et 60 416 octets
libres avant sauvegarde. `ruby raid/chargements.rb` mesure la lecture et
la décompression avec le lecteur A émulé à vitesse normale.

## RC12 — Les vingt vagues avant le roi

Sur ST 1 Mio PAL, TOS 1.04, `ruby raid/course.rb` choisit Facile au
joystick et vérifie les cinq vagues de chaque décor, les trois dialogues
et la chute du roi. Les moyennes comptent les changements d’image à la
sortie du Shifter sur les fenêtres de jeu du script.

| Décor | Combat (images/s) | Course (images/s) |
| --- | ---: | ---: |
| Champs | 41,5 | 46,7 |
| Forêt | 43,3 | 43,8 |
| Ponts | 39,8 | 45,0 |
| Ville | 40,0 | 44,4 |

Avec les pignons masqués, `ruby raid/pont.rb` mesure 46 pixels pour les
arches et 92 pour le sol en 128 intervalles, sans recul ni saut.
`ruby raid/manette.rb` vérifie les quatre attaques, les hauteurs de
garde et les couleurs d’impact sur ST et STE. Les onze vues de la démo
mesurées par `ruby raid/voyage.rb` donnent de 37,4 à 48,7 images/s.
Les disquettes gardent respectivement 24 576 et 56 320 octets libres.

## RC14 — Défilement et combats à 50 Hz

Mesures dans NeoST sur 68000 PAL, 1 Mio, TOS UK 1.04 sur ST et 1.62
sur STE. La référence RC13 précède les changements de rendu. Le jeu reste
en 320 × 200 sur quatre plans. Aucun résultat n’a été relevé sur un Atari
physique. La capture locale `../../../media/valbrume/Valbrume-RC14.mp4` montre les combats et les ponts.

### Coût du dessin

`MACHINES="st ste" EXTRA=0 FRAMES=45 SCENES="1 2 3" ruby raid/banc.rb`
donne les moyennes suivantes pour TOTAL, en cycles par image calculée.
Chaque fenêtre couvre 45 VBL de 160 256 cycles.

| Scène | ST RC13 | ST RC14 | STE RC14 | Maximum ST RC14 |
| --- | ---: | ---: | ---: | ---: |
| Deux gobelins | 95 843 | 75 422 | 76 384 | 128 040 |
| Roi | 117 032 | 106 893 | 104 865 | 167 788 |
| Course | 175 754 | 130 745 | 130 667 | 137 336 |

La RC14 publie 45 pages dans chacune des six fenêtres. La course ST
passait par 41 publications en RC13. Le pic du roi dépasse une VBL,
ce que la page d’avance a absorbé sur cet échantillon.

### Parcours au joystick

`ruby raid/course.rb` couvre les vingt vagues du continent et le roi.
`ruby raid/epreuve.rb` entre directement dans la ville des îles, franchit
ses vingt vagues jusqu’au Gardien et renvoie une bombe par décor.
Les deux tests utilisent le PRG sous GEMDOS, en Facile. Les trois dialogues
et les chargements sont exclus. Un manque est une VBL sans changement de
page. La dernière colonne compare les images réellement sorties du Shifter,
y compris les poses tenues et les arrêts sur impact.

| Parcours | VBL d’action | Manques | Pages/s | Changements visibles/s |
| --- | ---: | ---: | ---: | ---: |
| Continent ST RC13 | 8 570 | 420 | 47,55 | 38,06 |
| Continent ST RC14 | 8 572 | 88 | 49,49 | 39,63 |
| Continent STE RC14 | 8 573 | 94 | 49,45 | 39,51 |
| Îles ST RC13 | 6 043 | 447 | 46,30 | 41,98 |
| Îles ST RC14 | 6 045 | 197 | 48,37 | 43,45 |
| Îles STE RC14 | 6 045 | 197 | 48,37 | 43,40 |

Sur ST, les manques diminuent de 79 % sur le continent et de 56 % sur
les îles. Sur les deux machines, le retard logique en action atteint au
plus un top sur le continent et deux sur les îles. Les trajectoires peuvent
varier de quelques tops à commandes identiques.

`ruby raid/pont.rb` suit 128 intervalles. Le sol avance de 128 pixels et
les arches de 64, sans saut ni recul. Sur les disquettes, `ruby raid/voyage.rb`
compare 600 intervalles par décor après le rideau. Les sept vues du I
donnent 50,0 changements/s et les quatre vues du II 49,8.

### Mémoire et disquettes

Le 68000 combine le décalage, le dessin et la mise en cache des poses de
Bram. Chaque index de gobelin ou de marin contient aussi les bornes du
rectangle à restaurer. Le jeu prépare les décalages du décor deux lignes
à la fois pendant l’attente de la VBL. Une phase encore incomplète est
terminée avant son premier affichage.

| Octets | RC13 | RC14 |
| --- | ---: | ---: |
| TEXT du PRG de test | 41 550 | 44 974 |
| DATA | 722 268 | 722 268 |
| BSS | 173 398 | 169 520 |
| Total des trois segments | 937 216 | 936 762 |
| Programme comprimé du I | 459 594 | 461 520 |
| Programme comprimé du II | 458 730 | 460 642 |

La RC14 laisse 22 528 octets libres sur le I et 54 272 sur le II avant
sauvegarde. Conserver les banques de la même version que le programme.

Lors de la mise au point, deux programmes 68000 ont comparé le rendu
de référence et le rendu optimisé dans NeoST. Le cache et les pixels de
Bram concordent sur 384 poses, 16 décalages et deux orientations. Pour
les chutes, les deux programmes de dessin produisent les mêmes écrans
après balayage des 16 décalages pour chaque âge et chaque orientation
avec les banques du continent et du port.

### Contrôle de la disquette

`DISQUETTE=1 ruby raid/course.rb` démarre le I par AUTO, passe le prologue,
joue au joystick et recherche le bandeau de victoire dans l’image finale.
Ce contrôle lit uniquement les images du Shifter, sans utiliser les adresses
du PRG de développement. Les captures RC14 affichent 32 700 points à la
victoire sur ST et STE. Voici le nombre de changements visibles par seconde
dans les fenêtres de combat du test.

| Machine | Champs | Forêt | Ponts | Ville |
| --- | ---: | ---: | ---: | ---: |
| ST | 48,0 | 48,9 | 41,2 | 45,0 |
| STE | 47,5 | 43,3 | 41,5 | 44,1 |

## RC15 — The Goblin Raid

Mesures en émulation NeoST, machines couleur de 1 Mio sans accélérateur.
La référence de la RC14 faisait intervenir moins d’adversaires et ne
comprenait ni archers ni sort de zone. Les trois scènes courtes servent
à isoler le coût des routines. Le parcours au joystick sert à estimer
la cadence sur une partie avec les nouvelles rencontres.

```sh
VALBRUME_I=1 SHORT=1 SCENES="1 2 3" EXTRA=0 FRAMES=30 ruby raid/banc.rb
ruby raid/campagne_i.rb
```

### Coût moyen en cycles sur trente tops PAL

| Machine | Deux combattants ennemis | Roi | Course |
| --- | ---: | ---: | ---: |
| ST | 74 953 | 108 432 | 131 165 |
| STE | 75 854 | 106 382 | 131 208 |

Chaque scène produit 30 pages en 30 tops pour un budget de 160 256 cycles
par top. Le maximum atteint 155 984 cycles face au roi. Ces échantillons
ne couvrent pas les plus grosses patrouilles ni la magie.

### Partie complète en Normal

Le parcours [route_i.rb](route_i.rb) part du titre sur ST sous TOS 1.04 UK.
Les 25 vagues et le roi sont vaincus sans reprise. Le score au retour au
menu vaut 39 450. À chaque VBL, la sonde observe le changement du numéro
de page et de l’empreinte vidéo. Les fenêtres retiennent les combats et
le déplacement avec une vague active, hors dialogues, chargements et menus.

| Zone | Tops observés | Pages publiées par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Champs | 2 078 | 48,05 | 39,41 |
| Forêt | 1 880 | 45,00 | 40,77 |
| Ponts | 1 950 | 41,97 | 38,28 |
| Ville | 1 816 | 43,31 | 39,07 |
| Roi | 475 | 49,05 | 31,37 |
| Quais | 1 790 | 48,49 | 42,88 |
| Ensemble | 9 989 | 45,56 | 39,62 |

Pendant les 472 tops d’orage, la scène de combat est suspendue. La
restitution du fond et le dessin des éclairs ramènent la publication
à 21,08 pages par seconde. Les changements de palette portent les
changements visibles à 26,27 par seconde pendant l’effet. Hors orage,
les deux moyennes sont de 46,77 et 40,29. En démonstration, les sept
fenêtres de douze secondes ont chacune présenté 50 changements par seconde.

### Mémoire et disque

Le programme de disquette avant compression contient 53 610 octets de
texte, 720 150 de données et 158 820 de BSS. La réduction des phases
de muret a libéré 8 704 octets. L’index compact de l’orbe en libère
3 400 supplémentaires. Les miroirs des chutes sont reconstruits au dessin.

| Fichier | Avant compression | Octets sur le disque hors arrondi FAT |
| --- | ---: | ---: |
| AUTO/BRAM.PRG | — | 25 053 |
| RAID.PRG | 778 130 | 468 824 |
| VAL.PAK | 98 304 | 95 744 |
| PORT.PAK | 217 420 | 131 072 |

L’image de 720 Kio laisse 7 168 octets libres avant les deux copies du
profil. Le premier affichage et le titre animé partagent le même blason.
Le test de disquette contrôle aussi les limites du sous-titre sur le ST
et le STE dans les deux fréquences vidéo.

## RC16 — Le moulin et les quais

Mesures du 20 décembre 2026 dans NeoST headless, 68000, 1 Mio, PAL à
50 Hz, TOS 1.04 UK sur ST et 1.62 UK sur STE. La sonde lit l'écran du
Shifter à chaque VBL. Une nouvelle image compte quand les pixels changent.
Ce ne sont pas des mesures sur machine physique.

### Port

Avec le niveau 5 sélectionné au démarrage sur une copie de Continent.st,
appuyer sur Feu aux trames 3600, 4490 et 4650 et relâcher aux trames
3609, 4500 et 4660. Mesurer de 5585 à 5849 inclus sur ST, soit
264 intervalles pendant le passage du bateau gobelin. Une trame PAL
vaut 160 256 cycles. Les intervalles incluent l'attente de la VBL.

| Dessin du navire d'Eira | Changements | Images/s | Cycles écoulés par nouvelle image |
| --- | ---: | ---: | ---: |
| Masque rectangulaire complet décalé à chaque rendu | 62 | 11,74 | 682 380 |
| Huit décalages et suppression des groupes vides | 150 | 28,41 | 282 051 |
| Ciel fixe sur chaque page | 196 | 37,12 | 215 855 |
| Cache des mâts et des haubans | 224 | 42,42 | 188 873 |

Le départ de Bram donne 194 changements en 259 intervalles, de 7500 à
7759 dans la capture consacrée au départ, soit 37,45 images/s.
`VALBRUME_I=1 ruby raid/voyage.rb` mesure les sept vues de la démo
à 50,0 images/s et le départ à 37,8 images/s entre 11930 et 12130.
Le test recompose les pixels du panorama, des deux frises, des mâts et
des voiles à partir des données planes. Une comparaison complémentaire
avec les dessins non décalés couvre les huit phases sur 272 images
d'Eira et 239 de Bram, y compris les éclats et la sortie par la droite.

- Les 108 lignes de `quais.dat` occupent 17 280 octets. On double 20
  lignes d'eau avant de dessiner les frises. L'ancien parcours lisait
  19 992 octets. Les frises occupent 8 000 octets, avec respectivement
  six et huit lignes masquées.
- `flotte.dat` occupe 8 448 octets dont 4 096 pour les bateaux,
  512 de masque et 3 840 de ciel. Les 16 lignes de mâts sont recomposées
  au changement de phase de la rade.
- Une seule phase de coque est stockée sur la disquette. Dans les 10 400
  octets réservés, Eira utilise 4 608 octets de silhouette et 5 120
  d'éclats. Bram utilise 7 744 octets de silhouette et 2 560 de cache.
  Les sept autres phases réemploient `Intact`, la fin de `Paysages` et,
  pour Bram, une partie de `Berges`, reconstruite au retour. Le suivi du
  cache et de la palette des voiles ajoute 10 octets de BSS.

### Prologue et disquette

Le moulin utilise un fond de 32 000 octets et un portrait de 4 480
octets. Les 28 poses d'Eira et les 14 poses de porteurs alimentent
un dictionnaire de 65 440 octets, 42 324 octets de listes et 12 682
octets de commandes. Les listes empruntent temporairement les deux
dernières pages vidéo. Les 424 images à quatre VBL ont été comparées
au rendu sur l'hôte, soit 27 136 000 pixels. Le test disquette vérifie
aussi la cadence à 50 et 60 Hz sur ST et STE.

Le programme brut avec lanceur occupe 55 710 octets de texte, 740 534
de données et 146 446 de BSS. La disquette de 720 Kio conserve 7 168
octets libres avant les sauvegardes.

| Fichier | Avant compression | Octets sur le disque hors arrondi FAT |
| --- | ---: | ---: |
| AUTO/BRAM.PRG | — | 25 053 |
| RAID.PRG | 800 702 | 466 854 |
| VAL.PAK | 98 304 | 95 744 |
| PORT.PAK (VBP9) | 220 748 | 132 608 |

Avec `VALBRUME_I=1 SHORT=1 SCENES="1 2 3" EXTRA=0 FRAMES=30 ruby raid/banc.rb`,
les trois scènes publient 30 pages en 30 VBL sur chaque machine.

| Cycles moyens de la routine mesurée | Deux gobelins | Roi | Course |
| --- | ---: | ---: | ---: |
| ST | 74 953 | 108 432 | 131 201 |
| STE | 75 854 | 106 382 | 131 244 |

## RC17 — Eira, bouclier et ripostes

Mesures du 21 décembre 2026 avec NeoST headless, 1 Mio, PAL à 50 Hz,
TOS 1.04 UK sur ST et 1.62 UK sur STE. Depuis la racine du dépôt,
`make test-valbrume-i` reconstruit uniquement le premier épisode. Les
commandes suivantes partent du dossier du jeu avec `NEOST_ROOT` défini.

### Combat sur ST

`ruby raid/campagne_i.rb` joue en Normal au joystick par GEMDOS. Les
25 vagues et le roi donnent 40 750 points, huit gemmes et trois reprises
au retour du port. Le test vérifie la rupture de garde, la magie conservée
après l'orage, la riposte en vol et les deux cas du bonus sans blessure.
Les compteurs excluent les menus, les dialogues et les lectures du TOS.
Une page publiée peut conserver la pose précédente. Un changement de
palette peut modifier l'image sans publication d'une nouvelle page.

| Fenêtre | VBL | Pages publiées par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Hors orage | 8 938 | 46,43 | 40,04 |
| Orage | 537 | 27,37 | 31,84 |
| Ensemble | 9 475 | 45,35 | 39,57 |

Avec la restauration complète du décor, les orages du parcours précédent
occupaient 543 VBL à 20,53 pages par seconde. Chaque page conserve désormais
les positions du marteau, des éclairs et des 64 étincelles. Les phases à
cinq colonnes restent les plus coûteuses. Sur la disquette, les sept vues
de la démo tournent à 50,0 changements par seconde et le départ du navire
à 36,8 dans la fenêtre de `VALBRUME_I=1 ruby raid/voyage.rb`.

La commande `VALBRUME_I=1 SHORT=1 SCENES="1 2 3" EXTRA=0 FRAMES=30 ruby raid/banc.rb`
donne 30 publications en 30 VBL sur chaque machine.

| Cycles moyens de la routine mesurée | Deux gobelins | Roi | Course |
| --- | ---: | ---: | ---: |
| ST | 75 372 | 108 733 | 131 481 |
| STE | 76 275 | 106 686 | 131 524 |

### Prologue, mémoire et disquette

`ruby raid/controle_moulin.rb` démarre une disquette en lecture seule et
compare les 424 images à la composition directe des dessins. Chaque
contact de bracelet, le clin d'œil et la prise sur les épaules des
gobelins sont inclus. Le contrôle porte sur 27 136 000 pixels.

Les cadres et les lignes de Bram passent de 38 400 à 24 456 octets.
L'archer a son propre cache de 2 060 octets et laisse intacts les coureurs
du titre. Il reste 25 600 octets sur la disquette avant sauvegarde.

| Fichier | Avant compression | Octets sur le disque hors arrondi FAT |
| --- | ---: | ---: |
| AUTO/BRAM.PRG | — | 25 053 |
| RAID.PRG | 796 199 | 472 144 |
| VAL.PAK | 98 304 | 95 744 |
| PORT.PAK (VBPA) | 223 794 | 108 032 |

La banque du port gagne 24 Kio par rapport à la RC16. Sur deux
compilations intermédiaires avec le même départ au port, entre le
retour au vecteur VBL du TOS et la réinstallation de celui du jeu,
la lecture passe de 920 à 760 VBL, soit de 18,40 à 15,20 secondes.
La RC17 prend 751 VBL sur ce trajet, de la trame 4 392 à la trame
5 143 avec le lecteur à sa vitesse normale.

### Partie sur lecteur A

`ruby raid/campagne_st.rb` joue du démarrage AUTO jusqu’au choix **Quit**
sur une copie inscriptible du disque. Aucun profil initial, instantané
ou accès à la RAM du jeu n’est nécessaire. Le combat de la dernière rue
dure plus longtemps que dans le parcours GEMDOS. Les gestes sont adaptés
au dernier archer et au chargement du port. Sur cette partie, la sauvegarde
V3 contient 32 400 points au passage du roi, le niveau 5 ouvert et
40 350 points de record. Le test compare les 32 octets, CRC compris.

On peut aussi passer le chemin d’une copie vierge en argument aux deux
contrôles `raid/campagne_st.rb` et `raid/controle_moulin.rb`.

## RC18 — Artificier et départ des vagues

Sur NeoST, ST PAL 1 Mio, TOS 1.04 UK, le 21 décembre 2026,
`ruby raid/campagne_i.rb` et `ruby raid/campagne_st.rb` jouent les mêmes
combats. Le second tient compte du chargement des quais sur le lecteur A.
La partie en Normal traverse les 25 vagues et le duel. Elle valide
24 départs à gauche, un renvoi de bombe sur les ponts, la fuite du lanceur
dans le bois et le départ du navire. Le profil écrit par **Quit** garde
34 800 points au passage du roi et 44 050 au retour du port. Les trois
reprises restent intactes.

Le relevé GEMDOS sépare les attentes volontaires du combat. La ligne des
bombes est un sous-ensemble des combats hors orage. Les menus, les écrans
de récit et les chargements sont exclus.

| Fenêtre | VBL | Pages par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Combat hors orage | 5 180 | 43,20 | 39,42 |
| Dont mèche ou explosion visible | 429 | 38,11 | 38,81 |
| Répit et marche entre les vagues | 4 550 | 48,92 | 32,27 |
| Orage | 260 | 24,62 | 28,08 |
| Ensemble | 9 990 | 45,33 | 35,87 |

Pour isoler le coût des lanceurs, exécuter depuis `games/valbrume`

```sh
VALBRUME_I=1 SHORT=1 SCENES="9 10 11 12" EXTRA=0 FRAMES=144 ruby raid/banc.rb
```

Le banc ne déplace pas Bram. Les deux machines exécutent 144 tops par
fenêtre. Les colonnes de cycles portent sur la moyenne de la routine
`TOTAL`, avec le TOS 1.62 UK sur STE.

| Scène | Cycles ST | Cycles STE | Pages sur 144 VBL, ST et STE |
| --- | ---: | ---: | ---: |
| 9 · Cloche | 84 735 | 82 971 | 143 |
| 10 · Roulement | 85 884 | 85 792 | 143 |
| 11 · Forêt à trois | 138 072 | 136 945 | 140 |
| 12 · Ponts à quatre | 174 370 | 173 388 | 131 |

`ruby raid/artificier.rb` suit les positions des deux lancers en PAL et
NTSC sur ST et STE. Sur ST PAL, il lit aussi les quatre témoins de la
coque dans chaque image du premier lancer et vérifie le clignotement
final. Les bancs 13 et 14 contrôlent les deux autres longueurs de mèche.
`ruby raid/aventure.rb` couvre le maintien de la gauche avant le signal,
le ramassage à droite, l’attente au-delà des 30 secondes de la démo,
la marche interrompue, le clavier et le départ en courant.

Le lecteur A conserve 13 312 octets libres sur 720 Kio. Une construction
depuis un dossier sans banques générées reproduit les quatre fichiers du
disque, octet pour octet.

## RC19 — Du moulin au phare

Sur ST émulé, TOS 1.04 UK, 1 Mio et lecteur A à vitesse normale,
`ruby raid/campagne_st.rb` joue en Normal à partir d'une disquette
vierge. Le premier appui au titre tombe à la trame 4 423, le début du
combat à 4 485 et le générique à 48 619. Il s’écoule 14 min 44 s entre
le premier appui et le générique, dont 11 min 21 s depuis l’apparition
du navire d’Eira. Les 55 vagues, les 148 obstacles ou bonus et le roi
rapportent 107 900 points dans ce parcours. **Quit** écrit le niveau 11
et le score dans un profil de 34 octets.

Le parcours GEMDOS de `ruby raid/campagne_i.rb` utilise le dessin compact
du roi et d’autres gestes pour les patrouilles. Il finit avec 108 300
points. Les lignes ci-dessous excluent les dialogues et les cinématiques.
Le décompte des bombes est inclus dans les combats. Une page publiée peut
reprendre la même pose. Le Shifter peut aussi changer la palette sans
changer de page.

| Situation | Trames PAL | Pages/s | Images distinctes/s |
| --- | ---: | ---: | ---: |
| Ensemble | 40 399 | 42,54 | 39,41 |
| Passages du port | 18 267 | 41,28 | 42,54 |
| Combat | 13 312 | 41,65 | 39,40 |
| Dont mèche ou explosion visible | 1 391 | 37,06 | 38,79 |
| Attente du départ à gauche | 8 154 | 48,38 | 33,47 |
| Orage | 666 | 23,20 | 26,65 |

### Démo et départ

Le test `ruby raid/rythme.rb` suit la démo déclenchée par D. Il vérifie
l’ordre des onze décors et des quatre passes de combat, les gestes de
Bram, le record et l’arrivée du générique après exactement trois minutes
à une VBL près. Les 817 tops des combats gardent la cadence du jeu.
Chaque passe laisse 1,5 seconde pour observer les positions avant le premier geste (75 tops en PAL et 90 en NTSC).
Les deux premières courses durent 15 secondes chacune. Les neuf suivantes
se partagent le temps restant.

Les trois premières passes conservent la quatrième page pour les quartiers.
Une seule phase de chaque frise est calculée dans les arches. La vue des
quais y occupe temporairement 18 560 octets. Les tables des rideaux
tiennent dans la réserve du roi jusqu’au passage au port. Le programme
comprimé du premier disque occupe 405 516 octets, avec 3 072 octets libres.


`VALBRUME_I=1 ruby raid/voyage.rb` mesure neuf secondes après le rideau
de chaque vue. Sur la disquette PAL, les champs, la forêt, la ville et
les quais défilent à 50 images distinctes/s. Le pont atteint 48,8 et les
six derniers quartiers de 48,6 à 48,9. La phase des toits est préparée
par moitiés, puis composée une fois pour les trois pages. Le départ de
Bram tient 35,5 images distinctes/s pendant quatre secondes, grande
voile comprise. Six captures de chaque bateau sont recomposées et
comparées au pixel près. Le [tour complet](../../../docs/valbrume-rc19.png)
par V demande 6 000 tops PAL ou 7 200 NTSC.

### Occupation du disque

| Fichier | Octets |
| --- | ---: |
| AUTO/BRAM.PRG | 25 053 |
| RAID.PRG en mode dense | 408 172 |
| VAL.PAK | 59 392 |
| PORT.PAK avec les six quartiers | 185 344 |
| Espace libre sur 720 Kio | 50 176 |

La même image TOS de 818 884 octets demande 490 986 octets en mode
`--lazy`. Les 82 814 octets gagnés couvrent le lot de 77 312 octets
des six quartiers. La taille texte, données et BSS reste de 963 090
octets. Sur ce ST, la base à `$b606` laisse 6 120 octets avant `$f8000`.

### Coût du décompactage

Sur ST PAL émulé, TOS 1.04 UK et 1 Mio, le lancement via GEMDOS
d’`AVENTURE.PRG` permet d’écarter le temps de rotation et de recherche
du lecteur. On relève la première trame où le vecteur `$70` pointe sur
`Vertical`. L’écart avec le programme brut comprend le démarrage du
décompacteur, le relogement et l’initialisation de la BSS. Le débit
correspond aux 807 440 octets du programme brut divisés par ce délai.

| Version de développement | Octets | Trame | Surcoût à 160 256 cycles/trame | Débit effectif |
| --- | ---: | ---: | ---: | ---: |
| Brute | 807 440 | 242 | — | — |
| `--lazy` | 484 446 | 532 | 46,47 Mcycles | 136 Kio/s |
| `--dense` | 404 632 | 989 | 119,71 Mcycles | 52,8 Kio/s |

Le mode dense coûte ici 457 trames supplémentaires par rapport à
`--lazy`, soit 9,14 s à 50 Hz. La disquette lit aussi moins de secteurs.
Les changements de décor en cours de jeu utilisent les banques et ne
relancent jamais le décompacteur de l’exécutable.

## RC20 — Les deux chemins du port

Sur ST PAL 1 Mio dans NeoST, le parcours Normal de `campagne_i.rb` prend les réserves à chaque embranchement. Il atteint le menu avec 102 950 points et trois reprises. Les 54 départs demandent un déplacement vers la droite. Le roi s’ajoute aux 55 vagues. Le capitaine et son renfort appartiennent à la dernière vague.

| Séquence | Trames | Pages par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Jeu actif | 42 431 | 46,10 | 40,76 |
| Passages | 18 292 | 48,17 | 47,84 |
| Combat | 12 875 | 41,96 | 39,50 |
| Dont bombes | 1 588 | 37,03 | 38,35 |
| Répit et déplacements entre vagues | 10 485 | 49,17 | 30,92 |
| Orage | 779 | 24,97 | 28,11 |

Les 18 détours contiennent 89 des 148 objets et occupent 10 824 trames sur ce parcours. Cela représente 3 min 36 s de marche et de franchissements à 50 Hz. Le temps total économisé en courant dépend aussi de la vie et des cristaux sacrifiés. Les deux parcours du marché et la reprise après une course sont couverts par `choix.rb` sur ST et STE.

Au phare, le test attend la seconde garde, l’arrivée de l’artificier et le dernier coup. Il maintient Feu 80 tops pour vérifier que Bram envoie un seul signal, puis donne deux impulsions. Le bateau reste au quai pendant les 120 tops de réponse.

Sur une copie inscriptible de la disquette RC20, le parcours de `campagne_st.rb` a atteint le générique puis le menu et enregistré le niveau 11 avec 106 400 points et 32 950 points à la sortie du duel royal. Les captures du départ donnent 34,25 changements visibles par seconde. Les enchaînements du parcours disquette diffèrent de ceux du parcours GEMDOS.

## RC21 — Interceptions et riposte du capitaine

Sur NeoST, ST PAL 1 Mio, le parcours Normal de `campagne_i.rb` a terminé les 55 vagues, les 54 départs à droite et les 148 objets avec 102 750 points, sans reprise. Le parcours de `campagne_st.rb` depuis une copie de la disquette a enregistré le niveau 11 et 105 800 points. Le navire a affiché 34,25 changements visibles par seconde.

| Séquence | Trames | Pages par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Jeu actif | 42 296 | 46,11 | 40,76 |
| Passages | 18 292 | 48,16 | 47,84 |
| Combat | 12 689 | 41,99 | 39,49 |
| Dont bombes | 1 488 | 36,66 | 37,97 |
| Répit et déplacements entre vagues | 10 485 | 49,17 | 30,91 |
| Orage | 830 | 25,18 | 28,43 |

### Comparaison au phare

À partir du même état avant l’entrée du capitaine, Bram a huit cœurs et sa foudre en réserve. Après 530 tops, la séquence de la RC20 (14 frappes simples, course vers le tireur puis cinq frappes) a laissé trois gemmes au capitaine et cinq cœurs à Bram. Deux estocs, deux coups bas et un orage déclenché après l’entrée du tireur ont permis d’embarquer au top 237 avec huit cœurs. Cette mesure compare deux suites d’entrées précises. Elle ne prédit pas le temps de découverte du combat par un joueur.

### Marché et quartiers

Le banc `choix.rb` part d’un profil ouvrant le marché. Il vérifie la rupture de garde, le renvoi de bombe et la parade suivie du bond. Il contrôle aussi la reprise après KO et le bonus du chemin à pied. Un essai complémentaire à partir d’instantanés des six quartiers a laissé expirer chaque défi. Les dix-huit courses ont donné l’alerte et chaque quartier a proposé les trois adversaires.

## RC22 — Vallée, port et lumière

Sur NeoST en ST PAL 1 Mio, le parcours Normal au joystick de `campagne_i.rb` a terminé les 55 vagues, les 54 départs à droite et les 148 objets sans reprise. Le score au menu est de 105 000 points. Sur la copie de disquette, `campagne_st.rb` a retrouvé le niveau 11 et 104 150 points après la sortie. Les gestes de combat diffèrent entre les deux parcours.

| Séquence GEMDOS | VBL | Pages par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Partie active | 42 296 | 46,19 | 40,73 |
| Passage | 18 293 | 48,16 | 47,82 |
| Combat | 13 283 | 42,56 | 39,44 |
| Bombe | 1 481 | 36,97 | 37,51 |
| Orage | 803 | 25,84 | 29,39 |

Le départ du navire sur disquette donne 35,25 changements visibles par seconde. La première capture de la série vient après la réponse d’Eira. Les six positions vérifiées par reconstruction complète correspondent aux tops 39, 88, 138, 188, 239 et 289.

Pour la [critique](../CRITIQUE-RC22.md), on prend séparément tous les tops où `Port == 1`, `Quartier > 0` et `Bilan == 0`. Sur les 32 498 relevés, 19 492 ont un `ObjetPort` actif, 7 947 ont au moins un des quatre compteurs de vie ennemi positif, 1 200 sont en dialogue et 3 048 attendent une avance. Ces mesures portent sur le trajet à pied. La classe « Passage » du tableau utilise un filtre différent.

### Le garde de la herse

État commun après la vague 5 des ponts sur ST PAL, en Normal, avec 22 100 points, cinq cœurs et deux cristaux. Les dates partent de la sauvegarde de l’émulateur au top 6 498 du parcours GEMDOS. Maintenir Droite du top 1 au top 39, puis comparer les trois suites. Les pressions ordinaires durent quatre tops et commencent tous les quinze tops.

| Suite | Mort du garde | AvanceRaid | Score final | Cœurs |
| --- | ---: | ---: | ---: | ---: |
| Feu à partir du top 262, 20 impulsions | 413 | 463 | 23 950 | 6 |
| Feu à 262 et 277, Bas + Feu à 308 durant 6 tops, puis Feu à partir de 338 | 319 | 373 | 23 650 | 6 |
| Même suite avec Haut + Feu à 308 | 321 | 375 | 23 650 | 6 |

Les trois essais mesurent l’ouverture de la marche à droite. Les trois gagnent la prime technique au top 276 sur l’armé lourd. La rupture de garde ne peut plus rapporter cette prime sur la même fiche. Ce résultat porte sur un rythme précis et ne garantit pas la réussite de frappes à une cadence quelconque.

## RC23 — Raccourcis et score du garde

Les deux parcours complets utilisent uniquement le joystick sur NeoST ST PAL 1 Mio. Le [parcours GEMDOS](campagne_i.rb) a terminé les 55 vagues, les 54 départs à droite et les 148 objets avec les trois reprises et 94 400 points. Le [parcours sur disquette](campagne_st.rb) a sauvegardé 95 850 points au niveau 11, dont 30 600 à la mort du roi. Les six images du navire correspondent aux tops 42, 92, 143, 192, 242 et 293. Le départ donne 35,5 changements visibles par seconde.

Les deux parcours complets prennent tous les détours. Le [test des raccourcis](breches.rb) part séparément de six profils débloqués. Il vérifie une ouverture dans chaque quartier et la reprise à la fonderie. Sur la première vanne de la fonderie, le crabe et le mousse restent à quatre et trois points de vie. Le lanceur est absent, y compris à la reprise. Dans la grotte, la première plongée ramène les deux adversaires de quatre à trois points chacun. Au phare, le test frappe la cloche de la deuxième vague. Un autre essai depuis la fin de la quatrième vague a confirmé la foudre en réserve au premier contact avec le capitaine.

### Même duel de la herse, nouveau barème

Reprise du protocole RC22 depuis un instantané de la nouvelle campagne au top 6 498. Bram entre avec 19 600 points, cinq cœurs et deux cristaux. Les trois suites conservent leurs dates de frappe et terminent avec six cœurs.

| Geste | Marche disponible au top | Gain RC22 | Gain RC23 |
| --- | ---: | ---: | ---: |
| Feu toutes les 15 VBL | 463 | 1 850 | 1 550 |
| Deux estocs, coup bas | 373 | 1 550 | 1 750 |
| Deux estocs, remontant | 375 | 1 550 | 1 750 |

Les six points de vie valent 600 points. Les trois suites obtiennent l’interruption, les 250 points de victoire et les 500 points de vague intacte. La rupture donne 200 points supplémentaires. Les records des versions précédentes restent lisibles. Un classement commun aux deux barèmes serait trompeur.

| Séquence GEMDOS | VBL | Pages par seconde | Changements visibles par seconde |
| --- | ---: | ---: | ---: |
| Partie active | 42 296 | 46,18 | 40,71 |
| Passage | 18 294 | 48,14 | 47,82 |
| Combat | 13 281 | 42,56 | 39,39 |
| Bombe | 1 481 | 36,93 | 37,51 |
| Orage | 803 | 25,90 | 29,39 |

## RC24 — Le remontant et le duel du phare

Le [squelette du remontant](../animations/hybrid/uppercut.js) reprend la garde aux deux extrémités de ses 16 poses. Les deux chevilles gardent leurs appuis et la distance du poing au fer reste de 13 pixels. Le centre du fer arrive en (52, 16) puis (52, 12) aux phases 9 et 10. Après le contact, le coude passe sous le poing et le manche se redresse à la verticale. Le fer culmine en (42, 4) à la phase 12. Le [contrôle des banques](../animations/hybrid/check.rb) vérifie que les coordonnées utilisées par le 68000 correspondent aux poses de l’atlas. Le GIF du guide ralentit le geste pour faciliter sa lecture.

Avec ce mouvement, ramener la table de 1 400 à 1 360 miroirs libère 400 octets de BSS. La version disquette du premier épisode passe de 963 106 à 962 706 octets en RAM et conserve 2 328 octets sous le plafond de la machine de 1 Mio. Le programme comprimé passe de 395 744 à 395 714 octets. Pour le remontant vers la gauche, seuls les indices de pose 2 et 14 demandent chacun une inversion de bloc supplémentaire. Les deux contacts et le sommet gardent les mêmes accès.

Le [parcours GEMDOS](campagne_i.rb) termine les 55 vagues, les 54 départs à droite et les 148 objets avec les trois reprises et 94 650 points sur ST PAL 1 Mio. Il mesure 39,33 changements visibles par seconde en combat et 28,88 pendant les orages. Ces mesures précèdent la retouche du remontant. La version de développement conserve le bloc vide en miroir (dix octets) et retourne les autres à la demande.

### Trois réponses au signal

Tops relatifs à la fin de la marche du phare, en difficulté normale. Reprendre les [entrées de la dernière patrouille](route_i.rb). Les deux premiers estocs font lever la garde. Bram frappe à 60, tente de répéter le geste à 91 puis change de hauteur à 120. Le dernier coup de pied part à 154.

| Essai | Garde | Résultat |
| --- | --- | --- |
| GEMDOS, pied puis remontant | Basse au top 72 | Au top 134 le capitaine passe de quatre à deux gemmes. Son second disparaît de la file d’entrée. |
| Disquette, remontant puis pied | Haute au top 74 | Au top 132 le pied coupe le signal. Dans les deux essais le capitaine tombe au top 166. |
| GEMDOS, deux coups de pied puis attendre | Basse au top 72 | Le capitaine garde quatre gemmes, arme son lourd au top 157 et touche Bram au top 191. L’artificier entre par la gauche et lance une bombe. |

Le [parcours continu sur disquette](campagne_st.rb) revient au menu et sauvegarde 96 450 points au niveau 11, dont 31 050 à la mort du roi. Les six captures du navire correspondent aux tops 35, 85, 134, 185, 235 et 285. Le départ donne 35,25 changements visibles par seconde. Le contrôle FAT du premier disque se lance à la racine avec `VALBRUME_I=1 ruby tools/disks.rb check`.

## Le phare et le marteau

Depuis le dossier du jeu, lancer `ruby raid/phare.rb` après la construction du disque I. Le banc 19 charge les données du port puis du phare. Il vérifie la marche, les trois frappes espacées à 50 Hz ou rapprochées à 60 Hz, les douze sons de réponse et le retour au menu. Un appui au large ne doit pas écourter la scène.

Le bateau recule pendant 12 secondes. Les quatre séries commencent à 0,50 s, 3,60 s, 7,20 s et 10,40 s. Dans chaque série, les coups sont espacés de 0,64 s. Après le fondu, THE END reste seul pendant 1,80 s. Le carton du deuxième épisode apparaît à 15 s.

Le banc 20 mesure les dégâts contre une cible sans garde de huit points de vie. Il contrôle notamment le dernier top avant la pleine charge, le premier top à pleine puissance et une attente prolongée avant de relâcher Feu.

## RC25 — Valbrume

`ruby raid/raccord.rb` suit la sortie des champs, celle du marché et celle du val. La page suivante attend que Bram soit sorti du cadre à droite. Après le dialogue, son abscisse passe de −32 à 160 en 96 tops. Pendant cette marche, le jeu suspend les ennemis et le chronomètre des obstacles. Les groupes planaires situés hors écran sont ignorés par la routine de rognage de l’archer.

`ruby raid/rythme.rb` teste le titre et la démo, la collision entre deux adversaires après une charge et une patrouille par quartier. Le chantier, l’écluse et le phare ont une dernière rencontre sans obstacle. La fonderie et la grotte ont des traversées de sept et huit objets. Chaque nouveau combat attend toujours la droite.

La musique du phare, *Trois coups au large*, occupe les canaux A et B. Le canal C reste libre pour la cloche et les bracelets. Le chant cesse au départ du bateau, la basse disparaît avant la quatrième réponse. La mélodie revient sur l’illustration finale.
