# Valbrume I · Critique de la RC22

**Mon avis** — Une belle proposition d’arcade sur ST, avec un vrai sens du duel. Le premier tiers promet une aventure plus variée que ce que propose la longue traversée du port. Je réglerais d’abord une contradiction dans les points, puis je donnerais à chaque quartier une règle de jeu qui lui soit propre.

Cette lecture s’appuie sur les captures de NeoST, les tables de rencontres et des parcours au joystick programmés. Les durées concernent le parcours PAL décrit ici. Le plaisir de la prise en main, la fatigue et la compréhension sans guide restent à évaluer avec des joueurs.

## Le meilleur moment est un retournement de situation

Un archer se poste à distance. Bram bloque son trait au dernier instant. La flèche tombe et le joueur peut s’élancer pour porter le marteau en vol. L’ennemi qui tenait le joueur à distance vient de lui donner le moyen de traverser l’écran. C’est une excellente idée de jeu d’arcade. La bombe renvoyée du pied a la même qualité. La mèche qui continue de brûler rend le geste immédiatement compréhensible et risqué.

La clairière laisse enfin voir cette idée en isolant l’archer. Mais le trajet de test y fonce sur lui et l’abat sans apprendre la parade. C’est une bonne liberté. Son coût apparaît plus tard, lorsque le jeu demande de reconnaître une occasion de bond au milieu d’une mêlée. Je laisserais un court reflet sur le bouclier au moment de la première flèche, puis je mesurerais combien de joueurs découvrent la riposte avant le port.

Le garde de la porte me convainc davantage comme professeur. Deux estocs, une garde qui se ferme, un coup bas qui l’ouvre. L’adversaire explique lui-même pourquoi changer de geste. La même logique revient chez le capitaine. C’est une progression que je conserverais.

## Le score contredit la leçon

J’ai rejoué la porte depuis le même état, en Normal sur ST PAL. Les deux essais partent de 22 100 points. Ils se terminent avec six cœurs et la prime de vague sans blessure.

| Geste | Marche à droite de nouveau disponible | Points gagnés |
| --- | ---: | ---: |
| Feu répété toutes les 0,30 s | 9,26 s | 1 850 |
| Deux estocs puis coup bas | 7,46 s | 1 550 |

La rupture de garde fait gagner **1,80 seconde et perdre 300 points** par rapport aux frappes répétées. Dans les deux essais, le premier coup interrompt une attaque lourde et prend la seule prime technique disponible sur ce garde. Les touches supplémentaires restent rémunérées. Le joueur qui vise le record a donc une raison de laisser l’adversaire se remettre en garde. [Détail du test](raid/BANC.md#le-garde-de-la-herse)

Je testerais un barème où chaque point de vie réellement retiré rapporte autant, avec un bonus unique pour la première rupture de garde, indépendant de l’interruption. Limiter le calcul aux points de vie restants évite de payer les dégâts excédentaires. Critère de réussite sur ce duel, une victoire propre et rapide doit au minimum égaler le score du martelage. Je garderais intacte la possibilité de gagner avec un seul bouton.

## Le port occupe trop longtemps le même terrain

Sur 55 vagues, 35 se déroulent aux quais puis dans les six quartiers. Au marché, choisir entre la marche qui ravitaille et la course qui coupe les renforts est une vraie décision. À l’écluse, un habitué reconnaît les trois mêmes interceptions dans un ordre différent. Une fois la réponse apprise, il reste surtout à bien l’exécuter.

Du marché au phare, sur le [parcours PAL à pied](raid/BANC.md), le jeu passe **6 min 30 avec un objet de parcours actif** et **2 min 39 avec au moins un ennemi vivant**. Au marché, ce rapport approche même trois pour un. Les anneaux font partie des objets. Les dialogues sont comptés séparément. La course permet d’éviter 18 passages. Le problème est la répétition des réponses. Parmi les 148 objets, 39 tonneaux, flammes et récifs demandent le même saut vers la droite. Les 28 crochets et stalactites appellent la même posture accroupie.

Dans la tradition de *Kung-Fu Master*, la pression des deux côtés donne du sens au placement. Ici, les parcours d’obstacles et les affrontements sont volontairement séparés. Quand une vanne disparaît de l’écran, elle a généralement fini de compter. C’est là que je chercherais le prochain progrès.

### Trois changements à essayer, dans cet ordre

1. **Faire agir un obstacle sur la rencontre suivante.** À la fonderie, un coup de pied sur la vanne coupe le jet qui protège un artificier. Le joueur peut aussi sauter le jet, garder sa vitesse et tenter de le prendre de court. Un signal sur le tuyau et une réaction visible du tireur relient les deux moments. Tester cette seule salle avant d’étendre le principe.
2. **Rompre la cadence des cinq vagues.** Dans la grotte, remplacer une succession de deux parcours semblables par une traversée brève et une embuscade en deux temps. Garder la marche à droite comme seul déclencheur du groupe suivant. Conserver la liberté de s’arrêter pour prendre une fiole. Comparer les deux versions à durée de combat égale.
3. **Donner une silhouette propre au capitaine.** Le sabre vertical du marin en garde se lit bien. Le capitaine mérite un profil reconnaissable dès son premier pas. Je testerais un manteau asymétrique et une épaulette claire, visibles même en silhouette. Préserver la position du poignet qui annonce le coup bas.

## Les seize couleurs portent bien la distance

[Comparer les vagues 1, 3 et 5](../../docs/valbrume-palettes-rc22.png) · [Voir les combats](../../docs/valbrume-rc22.png)

La clairière est le décor le plus réussi. Les rayons convergent vers une ouverture qui donne envie d’avancer. La porte est plus lisible avec ses deux bannières et sa herse. Sur les ponts, les pierres, les reflets du métal et certains costumes partagent des valeurs proches. Dans une mêlée, l’œil peut revenir au soleil ou aux arches pendant le bref armé d’un ennemi.

Je commencerais par réduire les petites touches claires du parapet dans la bande où passent les armes. Changer une encre globale assombrirait aussi les personnages. Le bon test consiste à montrer deux secondes de combat sans texte, puis à demander de quel côté vient le coup et à quelle hauteur le bloquer. Mesurer les erreurs avant et après sur une sortie 320 × 200 et sur un écran avec filtrage CRT.

## Ce que je testerais avec cinq personnes

Faire jouer sans guide jusqu’à la porte, puis lancer le marché et l’écluse. Relever le premier bond volontaire, la première rupture de garde, la raison du choix marche ou course et les morts que le joueur ne sait pas expliquer. Demander ensuite de décrire un quartier sans citer son décor. Si personne ne distingue l’écluse du chantier par ses règles, la prochaine version doit travailler cette différence avant d’ajouter des adversaires.

Le signal d’Eira mérite de rester. Trois coups appris au moulin deviennent une commande à la fin du jeu. Ce petit souvenir donne au voyage une conclusion plus personnelle qu’un écran de score.
