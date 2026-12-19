# Le nain des Forges et Brisecroc

La disquette autonome et silencieuse `out/Nain.st` démarre sur le duel
en boucle en 320 × 200 sur ST et STE couleur 1 Mo. H rejoint le duel
et bascule les rectangles de collision. Le corps est bleu clair,
l’arme active rouge et le bouclier vert. Espace fige ou relance
l’animation, les flèches gauche et droite permettent de reculer ou
d’avancer d’une pose. Échap quitte la démonstration.

| Touche | Personnage | Gestes |
| --- | --- | --- |
| 1 | Nain | Enclume, marche, course |
| 2 | Nain | Saut, accroupissement, escalade |
| 3 | Nain | Balayage, parade, recul |
| 4 | Nain | Pioche, caisse, chope |
| 5 | Nain | Garde, torche, victoire |
| 6 | Gobelin | Attente, marche, sabre |
| 7 | Gobelin | Parade, recul, chute |
| 8 | Les deux | Deux parades, riposte, chute et relevé |

## Jouer dans le navigateur

Ouvrir `out/Duel.html` hors ligne. Les flèches gauche et droite déplacent
le nain, Espace lance le marteau et la flèche bas maintient le bouclier.
H affiche les zones, P met en pause, le point avance d’une pose et R
redémarre. Les boutons à l’écran reprennent ces commandes.

Le navigateur calcule les contacts pendant le combat. Sur Atari, le
générateur les calcule à la construction du disque. Les deux utilisent
les rectangles de `mouvements/catalogue.rb`, exportés dans `out/zones.json`
par rangée puis par pose, nain avant gobelin. Chaque rectangle contient
x, y, largeur et hauteur en pixels natifs à partir du coin supérieur
gauche du sprite. Le marteau est actif aux poses 8 à 11 et le sabre
aux poses 7 à 10, en comptant depuis zéro. Il faut au moins un pixel
commun. Le bouclier a priorité et chaque frappe produit au plus un impact.

## Construire et vérifier

Lancer `./mouvements/build.sh` depuis games/valbrume avec Ruby, vasm et mtools.
ImageMagick produit aussi les planches transparentes et le duel HTML. Pour contrôler le rythme
et le clavier sur les deux modèles, lancer `./mouvements/verify.sh` avec
neost-headless et les TOS UK locaux. Le script monte des copies et écrit
environ 285 Mo de captures dans un répertoire temporaire.

## Réemployer le personnage

Dans `out/Nain.png` et `out/Gobelin.png`, les 16 colonnes de 64 × 48 pixels se lisent de gauche
à droite. Les rangées suivent le tableau des gestes, une par animation. La ligne des semelles est à y = 43, origine en haut à gauche.
Les fichiers `out/nain.msk` et `out/gobelin.msk` contiennent ces mêmes poses en ordre de lecture,
sans en-tête. Chaque groupe de 16 pixels occupe dix octets en ordre 68000,
un mot de masque (1 pour conserver le fond) puis quatre mots de plans
du poids faible au poids fort. Une pose occupe 1 920 octets.

| Cycle | Trames PAL par pose | Déplacement horizontal par pose |
| --- | ---: | ---: |
| Frappe | 2 | 0 pixel |
| Marche | 3 | 2 pixels |
| Course | 2 | 4 pixels |

La feuille contient les poses à taille native. La disquette les présente
au double, avec une caméra qui suit le nain. Les distances du tableau
sont données à taille native. Un cycle de marche couvre 32 pixels, un
cycle de course 64 pixels. Le personnage en course est en suspension
aux poses 6, 7, 14 et 15 en comptant depuis zéro.

Les méthodes de `forges/nain.rb` dessinent le visage, les membres et le
marteau. Dans `mouvements/poses.rb`, chaque clé de trajectoire décrit la
position horizontale de la botte par rapport au bassin et sa hauteur
au-dessus du sol. L’autre jambe suit la même trajectoire huit poses plus
tard. Pour ajouter un geste, poser d’abord les contacts et les changements
de poids, puis dessiner la trajectoire du bassin, des mains et de l’outil.
Le contrôle vérifie que chaque pied posé garde sa position dans le décor.

## Rythme du duel

La boucle de 112 poses dure 270 trames PAL, soit 5,4 secondes.
Le générateur écrit dans `out/rythme.dat` la durée de chaque pose
en trames. La préparation du coup ralentit, puis l’arme accélère.
Au contact, la pose reste visible trois trames pour une parade et
quatre pour un coup reçu. Le pas à pas ignore ces durées.
Le nain reprend sa garde avant de riposter. Le gobelin se relève
en rejouant en sens inverse les premières poses de la chute.
