# Valbrume I · Regard critique sur la RC19

**Le meilleur moment du jeu tient dans une bombe qui roule encore après la fuite du gobelin.** On peut la renvoyer du pied, sauter ou s’écarter. Le lâche a pris la fuite, la mèche continue à brûler, et le joueur a une petite histoire à raconter. J’aimerais que la traversée du port produise davantage de situations de cette qualité.

Mon verdict est celui d’un très beau jeu de combat sur un seul plan, dont la seconde moitié demande trop souvent d’exécuter une consigne. Pour une prochaine version, je garderais les onze paysages et je raccourcirais la traversée.

## Ce que je garderais

Le contre de l’archer transforme une bonne défense en déplacement offensif. Bram traverse l’espace qui le rendait vulnérable. C’est une récompense autrement plus parlante que les 200 points de maîtrise. Le vétéran qui ferme sa garde après deux estocs donne lui aussi une raison de changer de geste. Ces deux adversaires méritent une présentation soignée dès leur première apparition.

Le port a une vraie progression visuelle. Les fours orange, la grotte turquoise et le soleil au ras de la mer donnent l’impression d’avoir voyagé. Sur les quais, l’eau sombre derrière les combattants détache mieux les silhouettes que les façades très détaillées de la ville. Je préserverais cette bande de calme à hauteur des armes dans les prochaines retouches.

## Trois essais à faire dans cet ordre

### 1. Rendre du temps au combat

Le [banc RC19](../raid/BANC.md#rc19--du-moulin-au-phare) compte 40 399 trames actives sur le parcours GEMDOS. Les passages du port en occupent 45 %, le combat 33 %, le répit et le départ 20 %, l’orage 2 %. Les 2 min 43 s de répit comprennent la collecte et les déplacements volontaires. On ne peut donc pas les compter intégralement comme du temps perdu.

Le problème vient de la répétition de la même ponctuation. On termine une vague, on repart à gauche, on passe une série d’objets, puis la patrouille arrive. Cette structure revient trente fois après les quais. Même un très beau décor finit par annoncer une liste de tâches.

**Prototype.** Dans chacun des six quartiers, faire démarrer la deuxième et la quatrième patrouille directement après le départ à gauche. Garder les cinq combats, redistribuer les anneaux utiles et conserver la possibilité de souffler. Comparer les deux versions en Normal à vie et mana équivalents. Mesurer les reprises et demander à quel endroit le joueur a eu envie d’arrêter. Si la version courte fatigue autant, retravailler les rencontres avant de couper davantage.

### 2. Faire regarder l’adversaire

Dans la forêt, la flèche, l’écu et le texte LEAP occupent trois endroits différents. Le joueur qui surveille l’archer risque de manquer l’invitation à bondir. Au port, lire JUMP LEFT dans le bandeau suffit souvent à décider quoi faire avant même d’identifier l’obstacle.

**Prototype.** Au premier tir, isoler brièvement l’archer. Après une parade précise, faire jaillir de l’écu un éclat orienté vers lui. Garder le texte pour l’apprentissage. Au port, essayer de ne rappeler la commande qu’après une hésitation ou un échec, avec aide permanente en Easy. Tester à taille réelle sur un écran de jeu ST. Compter les joueurs qui réussissent un deuxième contre sans explication et vérifier que les dégâts dus aux obstacles ne grimpent pas.

### 3. Donner au phare une conclusion jouable

Sur le parcours disquette, il reste plus de onze minutes de jeu lorsque le navire d’Eira apparaît. Le roi a déjà livré son duel. Le phare est superbe, mais sa dernière patrouille reprend les quatre rôles déjà rencontrés. Le bateau part ensuite et le générique promet la poursuite. Le risque est de laisser au joueur le souvenir d’un boss placé au premier quart de l’aventure.

**Prototype.** Déplacer la dernière cloche après la patrouille. Trois coups de marteau du joueur feraient répondre les trois éclats d’Eira au large, puis la voile de Bram se déploierait. Aucun chronomètre ni échec possible. Le joueur aurait accompli quelque chose de précis au terme du premier épisode, même si les retrouvailles attendent le deuxième.

## Limites de cette lecture

Analyse des règles, des [patrouilles](../raid/generators/pistes.rb), des mesures et de captures d’un [parcours scripté](../raid/route_i.rb) en Normal sous NeoST, ST PAL de 1 Mio. Ce parcours connaît les gestes et les placements. Il renseigne sur la répartition du temps, beaucoup moins sur la difficulté d’une première partie. Le confort au joystick, le son et la lisibilité sur tube restent à évaluer en jeu sur matériel réel.
