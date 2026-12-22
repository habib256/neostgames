# Valbrume · The Goblin Raid — critique de la version de développement après RC25

## Ce que je retiens

Le plus beau moment de Valbrume tient en trois pressions sur Feu. Au moulin, Eira donne un sens à trois coups de bracelet. Au phare, le joueur prend la place de Bram pour lui répondre. Bien des jeux d’action auraient confié ce geste à une cinématique. Ici, le bouton qui a servi pendant toute la partie à cogner sert enfin à parler. Je garderais cette scène intacte, y compris le temps laissé à la réponse.

Mon autre souvenir fort, c’est un gobelin qui en percute un deuxième. Le marteau donne soudain une valeur à l’espace vide entre deux adversaires. On a intérêt à retarder sa frappe, à laisser entrer le suivant, à risquer de prendre un coup pour obtenir un meilleur alignement. La projection en chaîne et le rebond en bord d’écran sont les ajouts que je mettrais en avant dans une démo de trente secondes.

Le jeu a maintenant beaucoup plus de personnalité que ne le suggère son scénario d’enlèvement. Sa faiblesse tient à la fréquence à laquelle le joueur a de bonnes raisons de se servir de ses inventions.

## Le combat que la campagne enseigne vraiment

Le garde de la ville est un excellent professeur. Deux estocs, il se couvre, puis le pied passe sous sa garde. Le capitaine pousse l’idée plus loin en protégeant la hauteur qui vient de lui coûter un point. J’aime que ce soit l’adversaire qui se souvienne de moi. C’est plus intéressant qu’un ennemi qui encaisse simplement deux coups de plus.

Pourtant, sur les deux parcours décrits plus bas, les groupes ordinaires tombent avec une stratégie très étroite. Le pilote rejoint la cible la plus proche, répète Feu à courte portée et donne quelques coups bas selon l’état adverse. Il possède un enchaînement spécifique contre le roi. Il ne cherche ni la parade suivie du bond contre l’archer, ni la plongée, ni les interceptions à la course. Le second parcours conserve même ses trois marteaux allumés jusque devant le capitaine.

La tolérance de la campagne me paraît saine. En revanche, la première victoire risque de laisser le joueur ignorer ce que le jeu fait de mieux. Je garderais la solution simple et rendrais la solution brillante plus tentante.

**Premier essai dans les champs, vague 3.** Les deux ennemis arrivent déjà du même côté. Faire hésiter le premier juste à portée, le temps que le deuxième se place dans son dos. À la collision, prolonger brièvement la pose du deuxième qui décolle et faire apparaître la foudre sur le fer de Bram. La récompense existe déjà. Le point à vérifier est que le joueur attribue la foudre à son placement et tente de reproduire le geste sur les ponts. Éviter une nouvelle consigne en haut de l’écran.

## Le port a besoin de contrastes

La première partie passe d’un archer isolé à des charges croisées puis au duel royal. Le port introduit un excellent choix entre marcher pour se refaire et courir pour empêcher l’arrivée des renforts. Mais les six derniers quartiers partagent le même calendrier de cinq rencontres, avec les mêmes trois occasions de courir aux vagues 2, 3 et 4. Le joueur peut finir par anticiper la structure du niveau avant d’avoir regardé le décor.

Sur la disquette locale en Normal, voici le temps approximatif passé dans deux états distincts du trajet à pied. La première colonne inclut les objets bénéfiques. La seconde inclut les entrées des adversaires. Les dialogues, marches libres, attentes et bilans ne figurent dans aucune des deux colonnes.

| Quartier | Objet actif | Ennemi vivant | K.-O. |
| --- | ---: | ---: | ---: |
| Marché | 32 s | 47 s | 2 |
| Chantier | 36 s | 33 s | 0 |
| Fonderie | 37 s | 44 s | 2 |
| Grotte | 52 s | 32 s | 0 |
| Écluse | 23 s | 34 s | 1 |
| Phare | 43 s | 43 s | 1 |

**Je commencerais le remontage par la grotte.** Les vagues 3 et 4 enchaînent huit puis six objets si l’on marche jusqu’au bout. Garder la longue troisième traversée. À la quatrième, placer d’entrée une seule saillie de glace devant le coffre, puis lancer la patrouille. La plongée sur la glace affaiblit déjà les ennemis et fait sacrifier le coffre. Montrer les éclats de glace frapper les arrivants rendrait ce marché visible. Le joueur qui veut la reprise doit encore franchir l’obstacle normalement. Cette version donne une décision courte après une longue séquence d’adresse.

**Deuxième essai à la fonderie.** Le coffre chargé peut déjà priver l’artificier de son entrée. Faire dépasser son bras et sa bombe derrière la conduite avant la frappe, puis les faire disparaître dans la vapeur. Un ennemi absent est une récompense difficile à apprécier quand on ignore qu’il devait arriver. Cette petite mise en scène vendrait mieux la mécanique que le seul message NO BOMBS.

## Ce que voit le joueur

Les blés, les racines qui encadrent la clairière et les lanternes du marché donnent envie de découvrir l’écran suivant. Le marché fonctionne particulièrement bien. Toute sa richesse est en hauteur et le bleu sombre de l’eau détache les combattants. Dans la forêt, la barbe, les bottes et les armes croisent les petites touches lumineuses des racines. J’essaierais d’y réduire le contraste derrière le torse et les mains, en gardant la lumière de la canopée.

Le capitaine a le problème inverse. Il ressort sur l’eau, mais au premier regard il ressemble encore beaucoup au marin des quais. Le ciel du couchant et le phare ont plus de présence que lui. Lui donner une entrée propre, par exemple un salut du sabre devant lequel les autres marins reculent, puis une grande écharpe claire qui se soulève au moment de l’appel. Garder la lame totalement dégagée. À 320 × 200, c’est elle qui doit indiquer où frapper. Vérifier la reconnaissance sur une capture sans le mot CAPTAIN.

## Deux écarts qui brouillent l’évaluation

- [RAID.md](RAID.md) annonce 26 patrouilles avec une brèche sur 30. Le croisement des [trajets](raid/generators/pistes.rb) et des [cibles locales](raid/asm/breche.i) donne **11 trajets avec au moins une cible compatible**. Il y en a un au marché, au chantier, à la fonderie et à l’écluse, quatre à la grotte et trois au phare. Dans les quatre quartiers à coffre, c’est toujours la première vague. Déplacer un de ces coffres en vague 3 ou 4 permettrait de faire varier le choix sans ajouter d’objet. Vérifier alors que la marche reste attirante face à la course.
- [Le guide](SERMENTS.md) promet 200 points pour le détour intact. [La piste](raid/asm/piste.i) appelle [PrimeAdresse](raid/asm/maitrise.i), qui verse **400 points**. Je garderais 400 et alignerais le guide. À prime égale, une pièce solitaire et un passage de huit objets ne demandent toutefois pas la même prise de risque. Pour le jeu au score, tester un supplément plafonné sur les deux plus longues traversées.

## Comment valider les changements

Faire jouer cinq personnes sans manuel, dont deux habituées au joystick à un bouton. Observer le premier passage, puis demander une seconde tentative sur un niveau de leur choix. Relever qui provoque volontairement une deuxième collision, qui sait expliquer ce que le coffre a changé, qui choisit la course spontanément et qui reconnaît le capitaine avant de lire son nom. Si personne ne rejoue la grotte malgré une traversée plus courte, examiner le choix proposé avant de couper encore. Ces observations seraient exploratoires.

## Périmètre et méthode

Deux traversées automatisées dans NeoST, ST PAL 1 Mio, Normal, avec lecture de l’état du jeu et entrées programmées. Le [pilote du dépôt](raid/traversee_test.rb) a parcouru la disquette locale out/Continent.st en lecture seule avec TRACE=1. Les temps sont estimés en attribuant l’intervalle entre deux relevés à l’état initial, à 50 Hz. Les reprises sont incluses. De la première vague au générique, il s’est écoulé environ 14 min 15 s. Le second essai utilise le lancement GEMDOS de développement et une copie temporaire du pilote avec la branche de lancement de l’orage désactivée. Les captures de cet essai complètent les planches du dépôt.

Les deux parcours atteignent les 55 rencontres, le roi, le capitaine et les douze réponses d’Eira, avec sept K.-O. chacun et aucune fin de partie prématurée. Six K.-O. sur sept se produisent aux mêmes rencontres. Les modes de lancement et les timings diffèrent. On peut conclure que la campagne est franchissable sans lancer l’orage avec ce pilote. L’effet de la magie sur la difficulté humaine reste à mesurer. Le pilote connaît les positions exactes et le minutage royal. Aucune évaluation tactile sur joystick physique, aucune écoute critique du mixage et aucun test de découverte avec des joueurs dans cette analyse.
