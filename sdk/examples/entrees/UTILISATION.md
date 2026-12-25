# Port 1 et clavier

Depuis la racine de NeoSTGames, `make sdk` construit `sdk/examples/entrees/out/PAD.PRG`. Depuis une copie indépendante du SDK, lancer `make inputs` avec VASM dans le PATH ou fournir le chemin absolu dans la variable VASM.

Lancer le programme en couleur sur un ST ou STE PAL. Les quatre pavés de gauche représentent les directions. Ils passent au cyan lorsqu’on utilise le manche du port 1 ou les flèches. Le pavé de droite passe à l’orange avec le bouton de tir, Espace ou Entrée. Échap quitte le diagnostic.

Le programme lit volontairement l’état toutes les huit trames. La réception série reste active entre ces lectures. Même un appui relâché avant la prochaine lecture doit allumer son témoin pendant un intervalle. PAD affiche le OU des maintiens et des appuis fournis par [NG_INPUT](../../docs/CONTRATS.md#ng_input). Pour déplacer un personnage en continu, utiliser seulement les maintiens.

Pour rejouer le test depuis le SDK, exporter NEOST_ROOT vers une installation de NeoST puis utiliser `make test-inputs`. Il faut mtools, Ruby et les ROM locales TOS 1.04 et 1.62. La [sonde](../../tests/input.s) compare les commandes directes et rejouées. Le [test vidéo](../../tests/entrees.rb) contrôle les pixels affichés sur ST et STE 1 Mo pour une diagonale, le retour au neutre et des appuis d’une trame sur Feu, Espace, Gauche, Entrée et Échap.

La même commande lance ensuite [le test de réception](../../tests/ikbd.rb). Il frappe une touche pendant une préparation longue et envoie du MIDI en continu, puis vérifie que la manette et Échap répondent encore.
