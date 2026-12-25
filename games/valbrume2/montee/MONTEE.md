# La montée

Troisième et dernière partie de Valbrume II, à la façon de Nebulus. Bram reste au centre de l'écran, le pilier tourne. Trente étages mènent de la forge au sommet, où Eira l'attend dans la neige.

[`../build.sh`](../build.sh) assemble la montée en `CLIMB.PRG` et la range sur la disquette du jeu. Le menu du jeu l'ouvre aussi directement avec **Climb**. Seule, elle se construit avec `make montee`, se lance avec `make run-montee` et se vérifie avec `make test-montee`.

La disquette autonome utilise le [compacteur du SDK](../../../sdk/docs/PREDICTION.md) avec `--optimal --fast-raid --auto-filters`. Prévoir un compilateur C99 sur l’hôte (`HOSTCC=cc` par défaut) et du temps pour comparer les filtres. Les [mesures de démarrage](../../../tools/BANQUES.md#démarrage-des-jeux) incluent la lecture sur disquette. La campagne utilise `JEU=1` et récupère le programme brut avant cette étape.

## Passage de la mer à la montée

[`../lanceur.s`](../lanceur.s) reste en mémoire et enchaîne les deux programmes. Il garde la demande suivante, le total, le meilleur total et la reprise. Les dessins de Bram ne sont qu'une fois sur la disquette, dans `BRAM.PAK` : [`../colis.rb`](../colis.rb) les retire des deux programmes et le lanceur les remet à leur place avant le départ. Une somme de contrôle suit chaque dépliage. Échap ramène au menu du jeu, ou au bureau si la montée est lancée seule.

## Règles

- Mêmes vitesses, même saut et mêmes tolérances que Bram à terre. Haut saute, deux appuis courts font courir.
- Les coups sont ceux des salles : marteau, charge, enchaînement de trois feux, botte, remontant. Feu tenu puis une direction lève l'écu, qui arrête tout de face.
- Haut devant une porte traverse le pilier. Une porte franchie devient le point de reprise.
- Trois clés ouvrent les trois portes fermées. Feu pose la clé, haut et feu la lancent un étage plus haut, jusqu'à 48 pixels devant Bram. Un levier échange les dalles de braise et de quartz.
- Une dalle fissurée tremble 40 pas de 20 ms, tombe, puis revient 150 pas plus tard.
- Une chute de plus de trois étages ramène à la dernière porte. En dessous, Bram se rattrape où il tombe.
- Près du sommet, la rafale pousse Bram. Le vent se voit avant de souffler.
- La porte du dernier étage mène aux retrouvailles, puis au menu du jeu.

## Plan

[tour.rb](tour.rb) décrit la tour, 32 dalles par étage. Une porte débouche toujours 16 dalles plus loin. Un étage a quatre tronçons au plus, chacun de neuf dalles au plus, sauf l'anneau du départ.

La construction parcourt les 19 344 états possibles de la tour : place de Bram, clés, couleur des dalles, serrures et reprise. Elle refuse une tour sans issue, un cul-de-sac, une clé, un levier ou une pose que l'on peut éviter. Les sauts exigés laissent au moins 0,6 dalle de marge et ne demandent jamais de courir. Le pilote de `test.rb` joue ensuite toute la tour au manche.

## Neige

[neige.rb](neige.rb) couvre le pilier en cinq niveaux, un par porte franchie. Les congères s'épaississent, les glaçons descendent et la paroi blanchit. [givre.i](givre.i) applique ces passes sur place pendant la traversée d'une porte : les images du fût ne sont pas gardées en cinq exemplaires.

## Rendu

Le champ de 320 × 170 est recomposé à chaque image : paroi, fût, portes, dalles, flocons, Bram. La paroi défile moins vite que le pilier. Les 64 images du fût sont calculées sur l'hôte. `BramFixe` ne traite que le centre de l'écran et ne découpe pas : la caméra doit garder Bram dans le champ.

## Dalles

[dalles.rb](dalles.rb) dessine les six genres de dalles : deux lignes de dessus, le nez éclairé, la face gravée, puis des corbeaux qui sortent de l'ombre. La dalle fragile n'a pas de corbeau. Bram et les objets posent deux lignes sous l'arête, donc sur le dessus. [couronne.i](couronne.i) calcule la banque au chargement, sous seize angles et avec la lumière de chaque colonne. Toute faite, cette banque tramée ajoutait 51 Ko à la disquette. Les bouts et le dos des dalles sont des aplats à deux lignes éclairées, deux fois moins chers qu'une face.

## Mesures

NeoST, `BANC=1 sh build.sh` puis `ruby banc.rb`. Budget de 320 512 cycles pour 25 images par seconde. Deux cents appels par routine, à 800 cycles près. L'endroit le plus chargé est l'étage 5, juste avant la porte de la forge.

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

L'écriture d'un quart de ligne de texte y ajoute 4 500 cycles. Un titre qui change se compose sur une image et s'écrit sur les huit suivantes : tout faire à l'atterrissage coûtait une troisième trame. Le test complet vérifie la cadence de toute l'ascension.

Mémoire du programme : 937 472 octets, écrans compris. `CLIMB.PAK` occupe 73 728 octets, sans les dessins de Bram. Le pilier et les dalles sont calculés au chargement et occupent 245 760 et 107 520 octets.

Rien n'a encore été essayé sur machine réelle.
