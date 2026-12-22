# Mesures reproductibles

Depuis la racine, lancer `make -C sdk bench` pour la compression ou `make bench` pour inclure un passage court dans Valbrume. Le [banc du jeu](../games/valbrume/raid/BANC.md) décrit les mesures détaillées.
Pour rejouer la campagne après `make valbrume`, utiliser `CAMPAGNE=1 ruby games/valbrume/raid/epreuve.rb` avec NEOST_ROOT et VASM exportés.

Lors de la migration, sur NeoST PAL 1 Mo, la première scène a donné 48,77 images/s sur ST et 48,92 sur STE. Les Mines ont donné 47,79 et 47,88 images/s. Le retard maximal observé était de 1 tick. Les trois scores du parcours ST étaient 9 450, 18 200 et 26 350.
Ces mesures portent sur les séquences rejouées en émulation. Il reste à les confirmer sur matériel réel.

## Poses compilées sur 68000

`make bench-poses` prépare Étincelle et Givre depuis la racine. Le
[compteur de poses](../tools/pose_profiles.rb) assemble un PRG temporaire
avec listing VASM. Il retrouve la base du texte par la VBL puis associe
A1 à l'adresse de chaque pose à l'entrée de Silhouette. Sur ST TOS 1.04,
entre les trames 280 et 328, sans commande du joueur, il relève les appels
suivants, même si le dessin est ensuite coupé.

- Étincelle appelle le cristal 96 fois, la boule de feu 48 fois et chaque
  pose du dragon 12 fois. Le cristal occupe 77 des 256 pixels.
- Givre appelle la cabine et les sapins 24 fois chacun, le pylône 12 fois.
  À égalité, la première pose rencontrée gagne. La cabine couvre
  574 des 896 pixels.

Le banc place le pivot au centre de la dernière ligne pour l'essai.
Les productions utilisent normalement le coin supérieur gauche. Les
résultats suivants sont identiques sur ST et STE émulés en PAL avec
1 Mio. Moyenne en cycles sur les seize phases au centre, puis sur les
32 origines X de −16 à −1 et de 304 à 319. Les tailles en octets incluent
le moteur et les données de la pose isolée, sans en-tête PRG ni table
de relogement. La variante compilée conserve Silhouette et sa pose pour
le cadrage. La compression applique RaidPack au texte suivi des données.

| Pose | Rendu | Centre | Bords | Code | Données | Total | Comprimé |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Cristal | Silhouette | 5051 | 3077,5 | 152 | 5120 | 5272 | 2114 |
| Cristal | NgSparse | 4675,5 | 4184 | 222 | 3116 | 3338 | 2125 |
| Cristal | Compilé | 2552 | 3203,5 | 9264 | 5120 | 14384 | 8501 |
| Cabine | Silhouette | 11964,8 | 6754,4 | 152 | 13440 | 13592 | 3356 |
| Cabine | NgSparse | 11527,5 | 10494,1 | 222 | 10014 | 10236 | 3375 |
| Cabine | Compilé | 5319 | 7010,4 | 21288 | 13440 | 34728 | 16429 |

### Restauration des poses

Cycles moyens au centre, enregistrement NgTrace compris. La colonne
Blitter force le pilote sur STE, avec attente de fin incluse. Ce test
ne mesure pas le travail que le 68000 pourrait effectuer en parallèle.

| Pose | Rectangle | Bandes | Colonnes CPU | Colonnes Blitter |
| --- | ---: | ---: | ---: | ---: |
| Cristal | 2651,5 | 9773,5 | 3008 | 2849,2 |
| Cabine | 5589,2 | 10125,8 | 7161 | 6852,5 |

Les listes de bandes demandent 90 et 66 octets. Les tables de colonnes
par phase demandent 272 et 408 octets. Le rectangle tient sur 10 octets.
Pour le cristal, l'enregistrement seul prend 6968 cycles par bandes,
contre 640 pour le rectangle. Pour la cabine, il en prend 5012 contre 640.

### Choix pour les deux productions

- **Étincelle** conserve Silhouette. Deux cristaux au centre économiseraient
  4998 cycles par trame pour 9112 octets supplémentaires en mémoire.
  Le jeu présente déjà ses images en VBL. Un passage complet du jeu avec
  compilation serait nécessaire pour démontrer un gain de cadence.
  Conserver aussi la restauration spécialisée par blocs de 24 octets
  du jeu. Les bandes perdent déjà contre le rectangle générique du banc.
- **Givre** conserve Silhouette. La cabine demanderait 21136 octets
  supplémentaires et le gain central ne vaut que pour les appels visibles.
  Le paysage est recomposé par étapes, avec deux passages de la cabine
  sur quatre trames. Ajouter une liste de bandes à cette recomposition
  n'apporterait pas de gain démontré. Les colonnes restent une option pour
  les transferts plus longs mesurés dans le [banc du SDK](../sdk/docs/TRACES.md).

Ces choix portent sur les deux scènes mesurées. Le générateur reste
disponible pour les projets qui peuvent échanger de la mémoire contre
du temps de dessin. Les mesures physiques restent à faire.
