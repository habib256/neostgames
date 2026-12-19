# Atlas des animations

Depuis la racine de NeoSTGames, lancer `make run-animations`. Pour générer uniquement le fichier autonome, utiliser `make animations`. Utiliser Ruby et Node.js 20. Le fichier `games/valbrume/out/Animations.html` s’ouvre hors ligne et peut être copié seul.

Choisir un personnage en haut puis filtrer ses gestes à gauche. Un clic sur une vignette arrête la lecture sur cette pose. Les flèches gauche et droite avancent ou reculent d’une image. Les flèches haut et bas parcourent les gestes filtrés. Les touches `[` et `]` changent de personnage. Espace suspend ou reprend la lecture. Sortir du champ de recherche pour utiliser les raccourcis.

- **Onion skin** superpose la pose précédente en transparence.
- **Mirror** inverse la vue et les rectangles ensemble.
- **Hitboxes** affiche les rectangles de l’atelier quand la séquence dispose de données. Le corps est vert, l’attaque rouge et la protection jaune.
- **Frame** et **Strip** exportent la pose ou la planche PNG transparente à la résolution d’origine, sans miroir ni annotations.

Le lecteur utilise des durées de présentation en multiples de 20 ms. Les poses proviennent des générateurs Ruby et du moteur hybride. La garde, la marche, la course, le saut de combat, la frappe chargée et la chute de face reprennent les pixels et les articulations de la banque hybride avant retouches. Le jeu 68000 décide des transitions, déplacements, collisions et changements de palette en temps réel. L’atlas montre les gestes sur place et recompose les phases des boss avec une palette fixe. Les images répétées comptent dans la durée des séquences.

Le code générique de lecture et d’encodage PNG est dans `sdk/tools/atlas.html` et `sdk/tools/atlas.rb`. Les adaptateurs propres à Valbrume sont dans `games/valbrume/animations/`. Les fichiers intermédiaires des banques sont produits dans un dossier temporaire privé. Une vérification signale toute pose de la banque du nain absente du catalogue. Régénérer après modification des sprites.

## Retoucher un geste

La lecture démarre à **½×**. La vitesse est commune à tous les personnages et mémorisée si le navigateur accepte le stockage local. Les durées de travail sont en tops PAL de 20 ms à 1×. Une pose de 5 tops dure 100 ms à 1×, 200 ms à ½×.

1. Sélectionner **Iron Dwarf**, puis **Charged smash** et **Edit motion**. Cliquer sur une vignette pour choisir la pose.
2. En mode **Pose rig**, déplacer une articulation. **Chain** entraîne les enfants. Le bassin entraîne tout le corps. Les membres déforment le dessin indexé par pondération locale. Préférer des corrections de quelques pixels et contrôler les contours et les bords du cadre.
3. **Set anchors** déplace les pivots de cette pose sans modifier le dessin d’origine. Vingt mouvements du nain utilisent des points tirés des générateurs. Les autres disposent d’un gabarit à caler manuellement, notamment pour les monstres et boss.
4. Le déplacement crée une clé. **Add key** fige le décalage courant sur une pose. Les vignettes soulignées en vert se déplacent par glisser-déposer. Deux clés échangent leur place. Les durées et les retouches au crayon restent attachées à leur image.
5. Le menu de courbe règle la sortie de clé. **Hold** conserve le décalage jusqu’à la prochaine clé. **Smooth** amortit le départ et l’arrivée. Les décalages se superposent aux poses d’origine et reviennent à zéro aux extrémités sans clé. **PAL ticks** règle le temps propre à la pose.
6. **Path** suit le point sélectionné. **Compare** montre l’original à gauche et le résultat à droite. Choisir une encre pour passer au crayon. Le bouton droit efface. Les pixels peints sont appliqués après la déformation. **Undo** et **Redo** agissent par mouvement durant la session.
7. **Save edits** enregistre un projet JSON regroupant tous les mouvements modifiés. **Open edits** le recharge. Conserver ce fichier pour reprendre une séance. Les PNG seuls ne contiennent ni clés ni durées.

## Intégration dans Valbrume

Enregistrer le projet dans un fichier de travail séparé. Depuis la racine, avec Node 20 et Ruby, valider le projet puis l’installer dans les sources et reconstruire.

```sh
make import-animations EDITS="$HOME/Downloads/edits.json"
make test-animations
make valbrume
```

L’import remplace le projet complet `games/valbrume/animations/edits.json`. Conserver une copie du précédent. Le prochain atlas reconstruit intègre les pistes du projet. Déplacer ce fichier hors des sources et recompiler pour revenir aux originaux.

**Game pixels** indique que les pixels sont injectés dans les banques du jeu avant compression. Cela couvre les gestes du nain sauf **Jump**, réservé à l’atelier historique. Utiliser **Battle jump** pour le jeu. **Retreat** relit **Guard step** à l’envers. Des modifications contradictoires sont rejetées. Les autres personnages restent éditables et exportables dans le studio. Les durées et les collisions du moteur 68000 restent inchangées. Vérifier les contacts dans le jeu après une retouche. Les budgets de blocs et de lignes sont contrôlés à la compilation et peuvent limiter les modifications.
