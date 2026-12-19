# Mesures reproductibles

Depuis la racine, lancer `make -C sdk bench` pour la compression ou `make bench` pour inclure un passage court dans Valbrume. Le [banc du jeu](../games/valbrume/raid/BANC.md) décrit les mesures détaillées.
Pour rejouer la campagne après `make valbrume`, utiliser `CAMPAGNE=1 ruby games/valbrume/raid/epreuve.rb` avec NEOST_ROOT et VASM exportés.

Lors de la migration, sur NeoST PAL 1 Mo, la première scène a donné 48,77 images/s sur ST et 48,92 sur STE. Les Mines ont donné 47,79 et 47,88 images/s. Le retard maximal observé était de 1 tick. Les trois scores du parcours ST étaient 9 450, 18 200 et 26 350.
Ces mesures portent sur les séquences rejouées en émulation. Il reste à les confirmer sur matériel réel.
