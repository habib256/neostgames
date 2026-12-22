# Valbrume · Critique de la version à neuf leçons

**Mon appréciation provisoire est de 8/10.** Le meilleur de Valbrume tient dans un geste qui change ce qui va arriver. Bram place un ennemi sur la trajectoire d’un autre, prive un capitaine de son renfort ou répond à Eira avec le bouton qui lui sert à frapper. Le plaisir faiblit quand on peut répéter une solution sans avoir à regarder ce qui se présente.

## Ce que je garderais

**La cloche du phare.** Trois coups appris au moulin deviennent une action du joueur au terme de la traversée. Cette scène mérite son silence entre les réponses et le temps laissé au joueur. Je garderais le score en dehors de ce dialogue.

**Le sabre du capitaine.** La hauteur du dernier coup influence sa garde. Le joueur peut lire la lame, viser l’ouverture et empêcher l’arrivée d’un artificier. Une bonne décision change le nombre d’adversaires à l’écran. C’est la meilleure idée de combat à réutiliser dans le reste du jeu.

**La quatrième traversée de la grotte.** Après huit objets, une saillie et un coffre suffisent à poser une question. Est-ce que je prends une reprise ou est-ce que je fragilise le groupe en plongeant sur la glace ? C’est un modèle de rythme pour les autres quartiers.

## 1. Le rang S arrive parfois avant le moment décisif

Dans les champs, j’ai rejoué la séquence de progression du test d’aventure. Le résultat donne **7 500 points, cinq vagues parfaites, trois primes techniques et S**. La charge atteint 5 tops sur les 48 requis. Aucune collision. Deux des trois primes arrivent dans la dernière vague à 39 tops d’intervalle. La performance est légitime. Elle montre aussi que le classement renseigne peu sur la diversité du jeu.

Au marché, le parcours réussi des trois interceptions atteint **CLEAN 4 et TECH 6** après la quatrième vague. Le rang S est déjà acquis par la formule 4 + min(6, 3) = 7. La cinquième vague peut coûter des cœurs et des reprises. Le rang ne peut plus monter ni redescendre.

**Essai prioritaire.** Conserver le rang comme mesure de régularité. À la sortie, accorder une distinction propre au lieu qui reste à conquérir même avec S. Dans les champs, une projection réussie à la troisième vague. Au marché, les trois alertes coupées. Au phare, le capitaine privé de son artificier. Remplacer un compteur sans usage local par le résultat de ce défi. Montrer l’objectif avant le geste et le rappeler dans la pause. Tester trois lieux avant de généraliser.

Le [guide](SERMENTS.md) annonce encore 200 points pour certaines actions techniques. Dans [maitrise.i](raid/asm/maitrise.i), la branche de paiement rejoint directement PrimeAdresse, qui donne 400 points et incrémente TECH. Le guide et les règles doivent donner le même barème.

## 2. Au marché, le joueur réussit parfois deux choses différentes

Un renvoi coupe l’alerte. Une explosion sur l’ennemi rapporte une prime supplémentaire. Cette nuance est excellente pour apprendre progressivement. Le message NO BACKUP confirme le premier résultat et le bilan BOMB compte le second. Entre les deux, le joueur doit déduire ce qui s’est produit.

| Décalage de Bas + Feu à 50 Hz | Renforts annulés | Bombe revenue sur une cible | Cœurs au relevé |
| --- | --- | --- | ---: |
| 120 ms plus tôt | Oui | Oui | 8 |
| Geste de référence | Oui | Oui | 8 |
| 120 ms plus tard | Oui | Oui | 8 |
| 240 ms plus tard | Oui | Non | 8 |
| 360 ms plus tard | Oui | Non | 7 |

Ces cinq essais ne donnent pas les limites exactes de la fenêtre. La dernière perte de cœur ne permet pas à elle seule d’identifier la source du dommage.

**Essai prioritaire.** Garder NO BACKUP dès le renvoi. Si l’explosion touche, réutiliser DIRECT HIT de l’école pendant l’impact, avec deux notes brèves. Pour le renvoi trop tardif, laisser voir la bombe s’éteindre avant sa cible. Vérifier si un joueur qui a coupé l’alerte sans toucher sait expliquer pourquoi BOMB reste à zéro.

## 3. La fin de partie gagnerait à varier la prise de décision

Sur le parcours à pied ST, les six quartiers occupent environ **9 min 38 s** sur **13 min 46 s** de la première vague au générique. Les objets y occupent 200 secondes et les ennemis vivants 225 secondes. Le temps avec un objet actif a déjà baissé d’environ 24 secondes depuis la première critique. Cette coupe a porté ses fruits.

La répétition qui reste vient du calendrier. Les six quartiers proposent tous le détour ou la course aux vagues 2, 3 et 4. Le duel, la bombe et l’arc changent d’ordre. Après plusieurs lieux, on connaît la nature du choix avant même d’avoir vu le quartier.

**Prototype au chantier.** Remplacer la traversée de trois crochets de la quatrième vague par une poursuite courte. Montrer le mousse qui va donner l’alerte, puis un crochet sous lequel il faut ramper pour le rejoindre. En cas d’échec, laisser entrer l’escorte normale. Le joueur garde ses ressources et le même nombre de combats. Ce prototype réutilise la course, le déplacement accroupi et les renforts. Comparer les deux versions sur la lisibilité du but et l’envie de rejouer.

Au marché, les vagues 3 et 5 ont provoqué un K.-O. sur les deux traversées automatisées. C’est le seul doublé commun aux deux machines. Avant de réduire les dégâts, observer si les joueurs repèrent le tireur et l’arrivée du second flanc.

## 4. À 320 × 200, le regard est une ressource rare

Le moulin installe le monde en un écran. Au marché, les lanternes restent au-dessus de la ligne des armes et les combattants ressortent sur l’eau. Les [captures de l’école](../../docs/valbrume-ecole.png) montrent aussi un problème de regard. Au moment où KICK NOW apparaît tout en haut, il faut surveiller les bottes de Bram tout en bas. Je testerais un petit éclat au premier contact de la bombe avec le sol, synchronisé avec un bruit sec. Le texte peut rester en haut pour expliquer le geste avant le lancer.

Le bandeau de sortie aligne CLEAN, TECH, SLAM, BOMB et RANK. Les intervalles échantillonnés où le jeu est en sortie vont d’environ 1,5 à 2,9 secondes selon le lieu et la position de Bram. La durée visible exacte peut différer. Donner la priorité au rang, à la distinction locale et au record battu. Laisser le détail consultable depuis Level pendant la session. Éviter une validation obligatoire après chaque lieu.

Dans le [court extrait sonore](../../docs/valbrume-rang-s.mp4), j’entends clairement le contour mélodique du moulin et la montée des notes de fin. Les impacts rapprochés prennent beaucoup de place au premier plan. Je vérifierais en priorité que l’armé d’une bombe et le signal de pleine charge restent identifiables pendant une série de coups au port. L’extrait du moulin ne suffit pas pour juger ce mixage.

## Décider si le jeu a franchi un cap

Faire jouer cinq personnes sans manuel, dont deux habituées au joystick à un bouton. Leur laisser choisir de passer par l’école. Après les champs, leur demander de décrire un geste qu’elles cherchent à reproduire. Puis proposer le marché, rejouer une interception et observer si la deuxième tentative change. Enfin, offrir une dernière partie au choix. Le lieu choisi spontanément et la raison du retour seront plus instructifs qu’une note demandée à chaud.

Je validerais d’abord trois points. Les joueurs savent provoquer une collision volontaire, expliquent la différence entre renvoyer et toucher, et ont envie de refaire un lieu déjà réussi. Ces observations orienteraient les retouches suivantes. Elles ne constituent pas une étude statistique.

## Périmètre et méthode

Version locale à neuf leçons, RAID.PRG compressé de 411 554 octets. Relecture des deux traces de campagne NeoST PAL, ST et STE 1 Mio, Normal, obtenues sur la disquette reconstruite lors de la passe précédente. Les deux parcours ont terminé les 55 rencontres avec six K.-O. chacun. Les temps ST sont estimés à 50 Hz à partir des états échantillonnés, reprises comprises. Le trajet à pied ne représente pas un joueur qui court dès que possible.

Nouveaux essais ciblés sous NeoST ST PAL 1 Mio en GEMDOS. Les champs reprennent les gestes de [progression](raid/aventure.rb) sans quitter après la sortie. Pour le marché, départ sur le profil temporaire du [test des choix](raid/choix.rb), même duel puis pression de six tops à la date 1 787 décalée de −6, 0, +6, +12 et +18 tops. Contrôle de l’alerte, des renvois et des impacts à la fin de la troisième vague ou au top 1 940 si elle continue. Lecture des variables sans écriture en mémoire. Consultation des captures, du montage du moulin et du code. Aucun test de découverte avec des joueurs ni essai sur Atari physique.
