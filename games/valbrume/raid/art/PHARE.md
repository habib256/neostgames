# Le phare de Valbrume

La planche originale `beffroi.png` a été créée avec ImageGen pour la fin de la campagne. En haut figurent la jetée et l’intérieur du phare. En bas se trouvent le large et la cloche isolée.

Le générateur [phare.rb](../generators/phare.rb) utilise ImageMagick pour cadrer les quatre motifs. Il réduit les couleurs aux seize encres de la scène, nettoie les points isolés et ajoute la suspension. Le jeu reconstitue la salle par symétrie. La cloche reste un objet masqué indépendant pour que le pivot reste fixe quand le bronze s’écarte du marteau.

Depuis la racine, lancer `make valbrume-i` pour reconstruire les plans et la disquette. Les [captures NeoST](../../../../docs/valbrume-phare.png) montrent la jetée et le premier impact.
