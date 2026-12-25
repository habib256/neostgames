# La montée

Troisième et dernière partie de Valbrume II, à la façon de Nebulus. Bram reste au centre de l'écran, le pilier tourne. Trente étages mènent de la forge au sommet, où Eira l'attend dans la neige.

[`../build.sh`](../build.sh) assemble la montée en `CLIMB.PRG` et la range sur la disquette du jeu. Le menu du jeu l'ouvre aussi directement avec **Climb**. Seule, elle se construit avec `make montee`, se lance avec `make run-montee` et se vérifie avec `make test-montee`.

La disquette autonome utilise le [compacteur du SDK](../../../sdk/docs/PREDICTION.md) avec `--optimal --fast-raid --auto-filters`. Prévoir un compilateur C99 sur l’hôte (`HOSTCC=cc` par défaut) et du temps pour comparer les filtres. Les [mesures de démarrage](../../../tools/BANQUES.md#démarrage-des-jeux) incluent la lecture sur disquette. La campagne utilise `JEU=1` et récupère le programme brut avant cette étape.

## Passage de la mer à la montée

[`../lanceur.s`](../lanceur.s) reste en mémoire et enchaîne les deux programmes. Il garde la demande suivante, le total, le meilleur total et la reprise. [`../colis.rb`](../colis.rb) retire les dessins de Bram des deux programmes. Le lanceur déplie `BRAM.PAK` au premier départ et déplace ensuite les dessins d’un programme à l’autre. Il contrôle l’en-tête de chaque paquet avant le dépliage et la somme des longs après. Les [mesures de chargement](../FLOTTAISON.md#durées-de-chargement) distinguent la machine à 1 Mio sur disquette de celle à 2 Mio sur disque dur. Pendant la montée, Échap ouvre un menu local. Un second appui ramène au port ou au bureau si la montée est lancée seule. Feu ou Espace reprend le jeu, R ramène au dernier point de reprise et N reconstruit la tour depuis la base en mémoire.

## Règles

- Mêmes vitesses, même saut et mêmes tolérances que Bram à terre. Haut saute, deux appuis courts font courir.
- Bas avec gauche ou droite avance à petits pas et arrête Bram au bord, même avec une clé ou sur un monte-charge. La dalle peut toujours céder sous ses pieds. Relâcher Bas permet de se laisser tomber.
- Le marteau, la charge, les trois coups enchaînés, la botte et le remontant fonctionnent comme dans les salles. La direction du prochain coup reste celle donnée au moment de l’appui. Feu tenu puis une direction lève l'écu, qui arrête tout de face.
- Haut seul devant une porte traverse le pilier. Une diagonale haute ou Espace fait sauter Bram sur place ou en mouvement. Une porte franchie devient le point de reprise. Le lanceur conserve les objets, les serrures, le niveau de neige et le total à ce seuil. **Continue** les rétablit après le retour au port. Les clés inutilisées reviennent à leur emplacement initial. Le temps et les chutes restent comptés jusqu’au retour au menu.
- **P** suspend la partie. **R** pendant la pause rappelle Bram à la porte au prix d’une chute. Le code **5963** lance une montée neuve depuis le menu.
- Pour rebondir sur un scarabée, tenir haut pendant la descente.
- Trois clés ouvrent les trois portes fermées. Feu pose la clé, haut et feu la lancent un étage plus haut, jusqu'à 48 pixels devant Bram. Un levier échange les dalles de braise et de quartz.
- Une dalle fissurée tremble 40 pas de 20 ms, tombe, puis revient 150 pas plus tard.
- Au 21ᵉ, le détour par la gauche permet de rejoindre la gemme sur la corniche du 23ᵉ puis de retomber sur le balcon de départ. Le premier appui au 25ᵉ donne un point de reprise supplémentaire près du levier. Une chute de plus de trois étages ramène au dernier point de reprise. En dessous, Bram se rattrape où il tombe. Après quatre images du rappel, un nouvel appui sur gauche, droite, saut ou feu recadre le seuil et rend la main. Le manche maintenu pendant la chute conserve la seconde de répit.
- Entre les étages 21 et 27, la rafale pousse Bram en l’air. Le bandeau donne le sens du vent. La jauge dorée décompte la seconde de préavis et la jauge rouge les 1,8 seconde de rafale. Sur une dalle fissurée, la jauge rouge indique le délai avant la chute et la consigne indique de quel côté sauter. Ailleurs, la charge du marteau apparaît après dix pas et blanchit à pleine puissance.
- Tenir **H** ou rester immobile deux secondes pour obtenir un conseil sur la suite du parcours. Les alertes passent en premier. Les conseils distinguent les deux faces du pilier, le trajet aller et le retour avec la clé, les leviers et les monte-charges. Si Bram dépasse la porte, le sens indiqué s’inverse.
- Les fissures s’allongent avant la chute de la dalle. Le vent se calme dès le 28ᵉ et la dernière dalle fragile est au 29ᵉ. Au sommet, le score de la tour compte 1 200 points, 150 par gemme et une prime de 450 réduite de 75 par chute, sans descendre sous zéro. Le rang et le record dépendent du chapitre de départ.

## Plan

[tour.rb](tour.rb) décrit la tour, 32 dalles par étage. Une porte débouche toujours 16 dalles plus loin. Un étage a quatre tronçons au plus, chacun de neuf dalles au plus, sauf l'anneau du départ.

La construction parcourt les 23 041 états possibles de la tour : place de Bram, clés, couleur des dalles, serrures et reprise. Elle refuse une tour sans issue, un cul-de-sac, une clé, un levier ou une pose que l'on peut éviter. Les sauts exigés laissent au moins 0,6 dalle de marge et ne demandent jamais de courir. Le pilote de `test.rb` joue ensuite toute la tour au manche.

[genere.rb](genere.rb) associe à chaque tronçon du plan un conseil selon l’état de sa clé. Les balcons des étages 12 et 25 tiennent aussi compte de la couleur active. La position des clés posées vient de leur fiche en jeu. La marche prudente vérifie les deux pieds dans les mêmes coordonnées circulaires que les collisions. Le fichier [test.rb](test.rb) accepte `ESSAIS_TOUR=aides` pour rejouer uniquement les contrôles de ces commandes et du bandeau.

## Neige

[neige.rb](neige.rb) couvre le pilier en cinq niveaux. Les dalles changent pendant le demi-tour. Le givre du pilier peut continuer à se déposer une fois Bram sorti. Les quatre passes occupent 1 076 octets au lieu de 1 292. Le joueur retrouve les commandes après les 88 pas de la traversée. Une reprise à la porte reconstruit tout le niveau de neige avant la première image.

[givre.i](givre.i) prépare les 64 fenêtres circulaires de seize bits d’une ligne dans `Etalon`. [genere.rb](genere.rb) regroupe les colonnes d’un même mot vidéo qui lisent la même fenêtre. Au centre, un mot donne directement le masque des seize pixels. Aux bords, plusieurs morceaux forment le masque selon la courbure du fût.

Après chaque série de quatre vues, `TempsNeige` vérifie le temps restant avant la présentation. En deuxième trame, il compare l’octet médian du compteur vidéo à celui de la page affichée, alignée sur 256 octets. À partir de 120 blocs de 256 octets, soit 192 lignes PAL de 160 octets, il reporte la suite à l’image suivante. La fin de l’écran et la bordure basse laissent le temps d’achever la série en cours. Les 64 vues sont mises à jour en place. `VueNeige` conserve le prochain cran et `PasseSuite` la ligne à traiter.

## Rendu

Le fût, les portes, les dalles, les objets et Bram occupent les 224 pixels du milieu du champ de 320 × 170. La paroi défile plus lentement que le fût. Tant que la même ligne de paroi reste en haut d’une page, `Decor` reprend ses marges de 48 pixels et recopie seulement 19 040 octets au lieu de 27 200. Pour chaque page, `Flocons` sauvegarde au plus 24 groupes de quatre plans. La restauration en ordre inverse efface aussi les flocons superposés. Une fissure dans la marge impose une copie intégrale au passage suivant sur cette page. Au cours de la montée, [le test des parois](test.rb) compare les 48 pixels de droite à leur fond d'origine et n'accepte que le blanc des flocons sur les pixels qui diffèrent. Eira apparaît sur la corniche des retrouvailles. La neige forme des bandes continues au bord des assises, en laissant les joints et les entrelacs visibles pendant la rotation.

### Préparation du décor

Au chargement, [pilier.i](pilier.i) construit les 64 vues du fût puis les 16 vues de chaque famille de dalles. [genere.rb](genere.rb) regroupe les colonnes voisines par paires. Pour le fût, une paire avance d’une colonne par cran dans la texture de 64 × 48. Deux mots par paire suffisent pour ranger le départ et la limite du tour. Les 320 octets ainsi produits donnent 10 240 octets de positions en mémoire de travail.

Le 68000 associe deux tons de quatre bits et la phase de la trame à un déplacement dans une table d’éclairage. Pour chaque ligne, quatre lectures et trois `OR.L` donnent les huit pixels, que `MOVEP.L` répartit sur les quatre plans. Chaque octet est écrit en entier. La touche N peut donc refaire la pierre, même sous la neige, sans commencer par effacer 353 280 octets.

Les tables de paires, d’éclairage et d’angles occupent au plus 57 408 octets dans les 62 596 octets de `MotifsG`. L’assembleur vérifie cette limite. `PrepareEnvers` rétablit ensuite les dessins de Bram tourné vers la gauche. [Le test de passage](../test_passage.rb) contrôle les trois banques après un nouveau départ.

## Dalles

[dalles.rb](dalles.rb) dessine les six genres de dalles : deux lignes de dessus, le nez éclairé, la face gravée, puis des corbeaux qui sortent de l'ombre. La dalle fragile n'a pas de corbeau. Bram et les objets posent deux lignes sous l'arête, donc sur le dessus. [couronne.i](couronne.i) calcule la banque au chargement, sous seize angles et avec la lumière de chaque colonne. Toute faite, cette banque tramée ajoutait 51 Ko à la disquette. Les bouts et le dos des dalles sont des aplats à deux lignes éclairées, deux fois moins chers qu'une face.

## Mesures

NeoST, `BANC=1 sh build.sh` puis `ruby banc.rb`. Budget de 320 512 cycles pour 25 images par seconde. Deux cents appels par routine, à 800 cycles près. Les mesures historiques ci-dessous précèdent le réemploi des marges. L’endroit le plus chargé est l’étage 5, juste avant la porte de la forge.

| Endroit | Décor | Dalles | Portes | Objets | Bram | Total |
| --- | --- | --- | --- | --- | --- | --- |
| Départ, étage 0 | 127 403 | 56 089 | 4 807 | 12 820 | 42 467 | 264 420 |
| Clé de la forge, étage 7 | 127 403 | 83 333 | 15 224 | 16 025 | 41 666 | 306 087 |
| Levier, étage 12 | 128 204 | 48 878 | 17 628 | 16 025 | 42 467 | 274 036 |
| Monte-charge, étage 17 | 127 403 | 58 493 | 16 826 | 12 820 | 41 666 | 281 247 |
| Rafales, étage 21 | 127 403 | 36 858 | 14 423 | 9 615 | 42 467 | 252 401 |
| Hall des trois clés, étage 25 | 127 403 | 60 897 | 5 608 | 13 621 | 42 467 | 270 831 |
| Sommet, étage 30 | 128 204 | 34 455 | 13 621 | 12 820 | 42 467 | 252 401 |
| Porte de la forge, étage 5 | 127 403 | 85 736 | 12 820 | 17 628 | 42 467 | 307 689 |

Le total compte aussi les flocons, deux pas de jeu et la musique. Le STE donne les mêmes chiffres : la tour ne se sert ni du Blitter ni du défilement matériel.

Le titre variable s’écrit par quarts de ligne de 4 500 cycles environ, sur les deux pages en alternance. Les consignes fixes ont priorité. [genere.rb](genere.rb) prépare leurs sept lignes de 36 octets. Le 68000 copie deux lettres à la fois sur les deux plans de l’encre ivoire, en une image par page. La jauge de 64 pixels lit directement les compteurs du vent, de la dalle et de la charge. Le test complet vérifie la cadence de l’ascension.

### Coût du défilement et des portes

Sur ST et STE avec 1 Mio dans NeoST, au cran de la forge choisi par le banc, le décor à hauteur constante passe de 127 403 à 96 954 cycles. Le total de l’image passe de 307 689 à 277 241 cycles. La marge sur les 320 512 cycles disponibles passe ainsi de 12 823 à 43 271 cycles.

Mesures sur ST à chaque porte, du lancement du demi-tour avec `Porte` à 1 à la sortie, avec la caméra à 44 pixels sous les pieds. Les temps comprennent l’entrée et la sortie de Bram. Le test relève la durée de chaque image présentée à 50 Hz.

| Étage | Trames avant → après | Durée avant → après |
| --- | ---: | ---: |
| 5 | 104 → 88 | 2,08 → 1,76 s |
| 9 | 147 → 88 | 2,94 → 1,76 s |
| 15 | 187 → 88 | 3,74 → 1,76 s |
| 21 | 202 → 88 | 4,04 → 1,76 s |

Les quatre passages passent de 640 à 352 trames, soit de 102,6 à 56,4 millions de cycles écoulés. Le pilote de [test.rb](test.rb) inclut désormais les portes dans le contrôle des 25 images/s. Le parcours des trente étages avec trois gemmes passe de 97 à 91 s sur les deux machines.

Avec la neige révisée et sans la silhouette intermédiaire, le programme passe de 946 828 à 946 488 octets, écrans compris, sous les 956 152 octets de la mer. Les deux piles et le pointeur de paroi prennent 596 octets. Le traitement de la neige ajoute 130 octets de réserve. Sans les dessins de Bram, `CLIMB.PAK` passe de 80 477 à 80 128 octets. Le pilier et les dalles sont calculés au chargement et occupent 245 760 et 107 520 octets.

### Redémarrage local

Avant la première neige, les dalles fragiles et les leviers modifient le plan de jeu sans changer les dessins. Tant que `Niveau` vaut 1, [reprise.i](reprise.i) réinitialise donc les objets, Bram et la sauvegarde en gardant les 353 280 octets de décor et les motifs en miroir. La touche N passe de 172 à 8 trames PAL, soit de 3,44 à 0,16 s dans NeoST sur ST et STE. Cela représente environ 1,28 million de cycles écoulés, appui du test de six trames compris. Le branchement ajoute dix octets de code et ne demande aucune réserve supplémentaire.

Après la première neige, le redémarrage local avec N passe de 480 à 172 trames PAL sur ST dans NeoST, soit de 9,60 à 3,44 s. À 160 256 cycles par trame, cela représente environ 76,9 puis 27,6 millions de cycles écoulés. Le débit de reconstruction des 353 280 octets de décor passe de 36 800 à environ 102 700 octets/s. Cette mesure inclut la reprise du jeu et les dessins en miroir. Le pilote conserve 25 images/s sur les trente étages.

Rien n'a encore été essayé sur machine réelle.
