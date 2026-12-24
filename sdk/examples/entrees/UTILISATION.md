# Port 1 et clavier

Depuis la racine de NeoSTGames, `make sdk` construit `sdk/examples/entrees/out/PAD.PRG`. Depuis une copie indépendante du SDK, lancer `make inputs` avec VASM dans le PATH ou fournir le chemin absolu dans la variable VASM.

Lancer le programme en couleur sur un ST ou STE PAL. Les quatre pavés de gauche représentent les directions. Ils passent au cyan lorsqu’on utilise le manche du port 1 ou les flèches. Le pavé de droite passe à l’orange avec le bouton de tir ou Espace. Échap quitte le diagnostic.

Le programme lit volontairement l’état toutes les huit trames. La réception série reste active entre ces lectures. Un front de tir fugitif doit allumer le témoin même si le relâchement est déjà arrivé. Le clavier représente seulement les touches maintenues.

Pour rejouer le test depuis le SDK, exporter NEOST_ROOT vers une installation de NeoST puis utiliser `make test-inputs`. Il faut mtools, Ruby et les ROM locales TOS 1.04 et 1.62. Le script contrôle les pixels affichés sur ST et STE 1 Mo pour une diagonale, le retour au neutre, une impulsion de tir d’une trame, Espace et Échap.

La même commande lance ensuite [le test de réception](../../tests/ikbd.rb). Il frappe une touche pendant une préparation longue et envoie du MIDI en continu, puis vérifie que la manette et Échap répondent encore.
