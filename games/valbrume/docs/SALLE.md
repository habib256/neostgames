# La porte du roi

La disquette autonome `out/Salle.st` démarre dans une salle fixe en
320 × 200 sur ST ou STE couleur de 1 Mo. Le nain se déplace entre deux
limites, son point d'appui restant entre les abscisses 35 et 284.
La porte est décorative. Brisecroc commence à droite du nain. Il
avance, marque une pause puis recule. Il porte un gantelet et une
rondache, sans sabre. Si le nain frappe dans sa direction à 46 pixels
ou moins, il lève le bouclier. Il ne frappe jamais. La salle reste
un exercice sans dégâts ni points de vie. Les outils et la caisse apparaissent pendant leur geste.

| Action | Joystick Atari, port 1 | Clavier |
| --- | --- | --- |
| Avancer ou reculer en garde | Gauche ou droite | Flèche gauche ou droite |
| Courir | Avant, neutre, avant maintenu | Deux appuis sur la flèche avant, maintenir le second |
| Sauter | Haut, éventuellement en diagonale | Flèche haut |
| S'accroupir | Bas | Flèche bas |
| Monter ou descendre | Haut ou bas devant l'échelle de gauche | Flèches haut et bas |
| Estoc au poignard | Feu bref au neutre | Ctrl bref |
| Coup de botte | Avant + Feu | Avant + Ctrl |
| Coup de bouclier | Arrière + Feu | Arrière + Ctrl |
| Charge d’épaule | Feu pendant la course | Ctrl en courant |
| Esquive basse ou retrait | Avant puis bas-avant, ou deux fois arrière | Même geste avec les flèches |
| Marteau plongeant | Feu en vol | Ctrl en vol |
| Rebond sur le casque | Saut diagonal vers Brisecroc | Haut et direction |
| Coup rasant | Bas + Feu bref | Bas + Ctrl bref |
| Remontant | Haut + Feu ensemble | Haut + Ctrl ensemble |
| Écrasement chargé | Maintenir Feu puis relâcher | Maintenir Ctrl puis relâcher |
| Boule de forge | Maintenir Feu au neutre puis pousser vers le garde | Espace |
| Enchaînement | Trois impulsions sur Feu | Trois pressions sur Ctrl |
| Choisir un geste | Bas + Feu maintenus | Maintenir Entrée |
| Masquer ou rappeler Brisecroc | | G |
| Quitter | | Échap |

## Saut

Donner une impulsion vers le haut pour un petit saut ou maintenir le
manche vers le haut pour prendre plus de hauteur. Le nain emporte
sa vitesse de course. Recentrer le manche pour freiner progressivement,
l’inverser pour faire demi-tour, ou pousser vers le bas pour retomber
plus vite. Une diagonale haute permet de sauter devant l’échelle ou
de la quitter. Haut seul permet de grimper.

Un nouvel appui dans les six trames précédant la réception prépare
le prochain saut. Il faut relâcher puis pousser de nouveau pour
enchaîner. Haut et Feu ensemble restent réservés au coup remontant.

Pour passer derrière Brisecroc, partir à environ 40 pixels de lui,
maintenir la diagonale haute vers lui puis recentrer le manche quand les
bottes arrivent sur le casque. Le rebond est automatique à la descente.
Le nain repart vers le côté opposé et se retourne en garde. On peut
corriger le vol avec le manche. Feu avant le contact choisit le marteau
plongeant et empêche le rebond. Le garde fléchit sous le poids du nain.

Le test `./salle/rebond.sh` vérifie le contact, le second sommet de la
trajectoire et les deux changements de côté sur ST et STE émulés.

Le test `./salle/saut.sh` utilise le lecteur GEMDOS temporaire sur ST
et STE. Il contrôle les hauteurs visibles sous les bottes, l’élan,
le demi-tour, la descente accélérée, la relance et le saut de l’échelle.

## Boule de forge

Sur une manette standard reconnue par NeoST, A et B envoient le même
Feu Atari. Maintenir au neutre pour armer le marteau. X envoie Espace
et rassemble la boule de forge entre les mains. Y envoie Entrée.
Sur joystick à un bouton, maintenir Feu au neutre puis pousser vers
Brisecroc. La jauge passe de POWER à ORB en conservant la charge.
Relâcher Feu pour tirer. Le quart de cercle du bas vers le partenaire
reste disponible, même sans diagonale. Avant et Feu pressés ensemble
au départ donnent toujours le coup de botte.
La vitesse varie de 3 à 6 pixels par trame. Brisecroc prend ses
distances et pare le projectile. Un seul projectile peut être actif.
Le test `./salle/orbe.sh` vérifie les deux commandes, les vitesses,
la restauration du décor et la pose du marteau.

## Combat

| Hauteur | Déplacement | Frappe au sol |
| --- | --- | --- |
| Haute | Haut ou diagonale haute pour sauter | Haut + Feu pour viser le visage |
| Moyenne | Marche en garde ou course | Feu bref au neutre pour viser le corps |
| Basse | Bas pour rester accroupi, diagonales basses pour avancer ou reculer | Bas + Feu bref pour les jambes, immédiat en diagonale basse |

Après le poignard ou le coup de manche, choisir Haut ou Bas en donnant
la prochaine impulsion sur Feu pour finir à cette hauteur. Le choix reste
mémorisé après recentrage du manche. Si Feu arrive en premier au neutre,
la direction verticale peut encore être précisée avant les dix trames de
charge. Bas + Feu maintenu sans direction horizontale ouvre le menu.
Le test `./salle/niveaux.sh` contrôle les deux sens du pas bas, le maintien
de la flexion, les variantes du combo et les pressions décalées.

Un appui inférieur à 0,2 seconde donne un coup rapide. Au-delà, le
marteau passe derrière la tête et la jauge se remplit jusqu'à MAX en
une seconde au total. La puissance règle la longueur de la fente,
l'arrêt au contact et le recul. Le fer doit atteindre la rondache
pour produire le choc. Une frappe dans le vide ne fige pas la salle.

Pour enchaîner poignard, manche et balayage, donner trois impulsions
sur Feu au neutre. Les deux suivantes peuvent être mémorisées dès le
premier coup. Les esquives demandent deux impulsions séparées par
un retour au neutre en 12 trames au plus. En duel, le regard reste
dirigé vers le partenaire pendant la retraite. G donne accès à la
marche libre en solo. Le test `./salle/combat.sh` retrouve les poses
du combo, des esquives, du plongeon, de la charge et du dernier
exercice dans les captures des deux modèles.

## Autres gestes

À l'arrêt, le nain revient en garde. Après 15 trames de Bas + Feu, le menu
apparaît au bas de l'écran. Garder le bouton ou Entrée enfoncé, donner
une impulsion à gauche ou à droite par choix, puis relâcher pour lancer
le geste. Le menu revient à SWING à chaque ouverture. Depuis SWING,
une impulsion à gauche sélectionne CANCEL.

| Choix | Geste |
| --- | --- |
| SWING | Balayer au marteau |
| BLOCK | Lever le bouclier |
| MINE | Piocher |
| LIFT | Soulever la caisse |
| DRINK | Boire |
| TORCH | Lever la torche |
| WIN | Célébrer la victoire |
| FORGE | Frapper sur l'enclume |
| HURT | Simuler un coup reçu |
| OVERHEAD | Abattre le marteau |
| BASH | Frapper du bouclier |
| SIDESTEP | Prendre le contre-pied |
| KICK | Donner un coup de botte |
| SALUTE, TAUNT | Saluer ou provoquer |
| LOWGUARD | Prendre la garde basse |
| DAZED, FALL, RISE | Vaciller, tomber ou se relever |
| WINDED, INSPECT | Reprendre son souffle ou examiner le marteau |
| WARCRY, QUAKE | Pousser un cri de guerre ou secouer le sol |
| CANCEL | Annuler |

## Développement rapide

Depuis la racine de NeoSTGames, lancer `./games/valbrume/salle/dev.sh`.
L’assembleur reconstruit le PRG et les banques graphiques sont réutilisées
tant que leurs sources restent inchangées. NeoST lance le programme par
GEMDOS sur le lecteur C temporaire avec TOS 1.04 et 1 Mo. Le lecteur A
contient une disquette vierge. La configuration personnelle reste intacte.

Pour contrôler le démarrage sans fenêtre, ajouter `--test`. Le test
compare le haut de la salle affichée à la trame 275 avec le décor
assemblé. Sur ST à 50 Hz, le premier affichage du décor a été observé
à la trame 177 avec ce montage. Le lancement rapide laisse `out/Salle.st`
inchangé. Reconstruire la disquette avant les tests du support final.

## Construction et vérification

Depuis `games/valbrume`, lancer `./salle/build.sh` avec Ruby, Node.js, vasm et
mtools. Le cache du SDK vérifie le contenu des sources et des banques,
ainsi que les options `ATLAS_ORIGINAL` et `VALBRUME_FORGE`. Utiliser
`FORCE=1 ./salle/build.sh` pour tout régénérer. Le catalogue `salle/poses.rb`
sert aussi à l'éditeur et au second épisode sans écrire les banques de la salle.
Le programme utilise un dictionnaire de lignes de 64 pixels
avec masque et quatre plans. Il décale les mots au dessin et restaure
uniquement la zone occupée sur chaque page et le bandeau des commandes.

Les scripts `./salle/manche.sh` et `./salle/verify.sh` activent le mode solo et utilisent les
TOS locaux et le binaire neost-headless. Ils montent des copies et
comparent les captures aux poses prévues sur les deux modèles.
Les tests injectent les états du port émulé et les touches du clavier.
Le script `./salle/pare.sh` vérifie les poses du gobelin à chaque trame,
le recul, la parade au marteau et le retour vers le joueur. Prévoir
environ 1,6 Go pour les captures temporaires des quatre scripts.
Le script `./salle/charge.sh` compare le remplissage de la jauge,
la durée du contact et les poses des coups simples et enchaînés.

## Animations permanentes et gestes d’occasion

La garde, la marche, la course, le saut avec réception, la frappe, la
flexion, la parade, le recul et l’escalade restent dans la banque active.
Les pas impairs de la marche et de la course sont dessinés avec leurs
propres positions de bottes, genoux, bras et marteau. Un cycle comprend
32 poses. L’arrêt de la course utilise huit poses de reprise.
Le saut a ses propres poses de réception. Toute nouvelle commande peut interrompre cette reprise.

Les 560 poses du nain se répartissent entre 384 poses actives et 176
poses d’occasion. Les deux orientations partagent leurs indices de lignes.
Chaque ligne référence quatre blocs de 16 pixels. Comme sur la route,
le lecteur garde les miroirs des premiers blocs de chaque banque et retourne
les autres au décodage. Dans la salle, les deux tables de miroirs ont la
même taille et précèdent les blocs correspondants. Avec 3 000 miroirs par
banque, les deux tables et les blocs occupent 248 210 octets au lieu de
376 420. Il faut ajouter 256 octets pour l’inversion des bits.

Avec l’uppercut à manche vertical, le programme utilise 8 664 octets de
code, 694 294 de données et 191 666 de BSS. Le PRG comprimé occupe
472 508 octets sur la disquette de 720 Kio.

Les dix exercices, la pioche, la caisse, la chope, la torche, la victoire et l’enclume
partagent deux emplacements de 46 080 octets chacun. Un emplacement
contient un geste dans un seul sens. À la première lecture, le programme
déplie chaque pose au moment de la montrer. Un masque de seize bits
indique les poses déjà disponibles. Si les deux emplacements sont pris,
le geste consulté le moins récemment est remplacé. Les originaux
compressés restent en mémoire, ce qui évite tout accès à la disquette
pendant le jeu. Les gestes ne contiennent aucun état modifiable à sauver.

Les poses du garde sont prédécalées par pas de deux pixels. Le dessin
ne parcourt que les groupes de seize pixels contenant de l’encre.
Chaque page conserve les deux empreintes et les efface avant le dessin.
Le test clavier compare les pixels de chaque nouvelle pose sur les deux
modèles émulés. Le test joystick redemande la pioche avant de choisir
la chope, puis rappelle la caisse qui vient de quitter le cache.
