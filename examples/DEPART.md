# Premiers essais

Pour isoler la vidéo, suivre [le défilement ST et STE](../sdk/examples/scroll/UTILISATION.md).
Lancer `make sdk` puis `make c` depuis la racine pour comparer les points d’entrée assembleur et C.

Pour étudier une boucle de jeu complète, partir du [jeu Étincelle](../games/etincelle/README.md).
Construire avec `make etincelle`, tester avec `make test-etincelle` et lancer avec `make run-etincelle`.
Les sources restent dans chaque projet pour éviter les copies divergentes.

Pour vérifier la manette et le clavier, construire le [diagnostic des entrées](../sdk/examples/entrees/UTILISATION.md) avec `make sdk`. La commande `make test-sdk` rejoue le diagnostic et les essais vidéo.
