# NeoST Megademo II — Inside the Atari

**Projet autonome.** Le premier disque reste dans [neostmegademo](../../neostmegademo/VERSION-10MIN.md). Le [plan de reprise](../../neostmegademo/PLAN.md) envisageait de l’allonger à quinze minutes. La suite associe ses idées restées à l’état de projet à sept tableaux inédits. On peut réutiliser les outils, le lecteur musical et les routines système. Décors, lettrages, partition et montage seront originaux.

## Le point qui voulait sortir

Dans une pièce sombre, un Atari attend devant une chaise vide. Un point blanc clignote dans la vitre du moniteur. Au troisième clignotement, il laisse une trace **sur le bureau**, hors de l’écran. Comment est-il passé de l’autre côté ?

La caméra traverse le verre et suit ce point sur la carte mère. Le processeur lui donne une trajectoire, le Shifter une couleur et le YM une voix. À la fin, on voit le point franchir les quatre bords de l’image, puis se poser sur le bureau. La boucle montre enfin d’où venait le premier éclair.

Un repère traverse tout le film, deux pistes de cuivre parallèles séparées par une interruption. Le point saute le vide à chaque reprise du thème. Les pistes deviennent les deux barres du **II**. Réserver le titre complet pour le moment où elles dépassent le cadre.

## Montage actuel

Le montage dure **8 min 04,8 s** à 50 Hz, hors démarrage. Floppy Drive, Quartz Lens, YM2149, Desoldering, The Great Wave et Outside ont été raccourcis de 60 mesures au total. La partition garde la levée avant Player Piano. Le menu, les interruptions et les générateurs utilisent les dates de [spectacle.h](../spectacle.h).

| Menu | Tableau | Début PAL | Durée en secondes |
|---:|---|---:|---:|
| 2 | The Glass | 0:00,00 | 30,72 |
| 3 | Motherboard | 0:30,72 | 61,44 |
| 4 | Memory City | 1:32,16 | 30,72 |
| 5 | 68000 | 2:02,88 | 30,72 |
| 6 | Floppy Drive | 2:33,60 | 15,36 |
| 7 | Four Planes | 2:48,96 | 30,72 |
| 8 | Shifter | 3:19,68 | 30,72 |
| 9 | Rotozoom | 3:50,40 | 30,72 |
| 10 | Unlimited Bobs | 4:21,12 | 30,72 |
| 11 | Quartz Lens | 4:51,84 | 11,52 |
| 12 | YM2149 | 5:03,36 | 16,32 |
| 13 | Player Piano | 5:19,68 | 30,72 |
| 14 | Shadow Theatre | 5:50,40 | 30,72 |
| 15 | Liquid Tin | 6:21,12 | 30,72 |
| 16 | Desoldering | 6:51,84 | 11,52 |
| 17 | Breaking Borders | 7:03,36 | 30,72 |
| 18 | The Great Wave | 7:34,08 | 15,36 |
| 19 | Outside | 7:49,44 | 15,36 |

## Partition de travail initiale (archives)

**10 minutes hors démarrage**, soit 30 000 trames PAL à 50 Hz. Les onze tableaux du premier montage gardent leurs durées. Sept nouveaux tableaux de seize mesures ajoutent 3 min 35,04 s. Une levée de deux temps ajoute les 0,96 s restantes avant le piano mécanique.

À 125 BPM, une noire dure 24 trames et une mesure à quatre temps en dure 96. Le compteur de mesures part de zéro. La levée occupe 48 trames hors des 312 mesures complètes. Les raccords sont inclus. Déclencher les accents sur l’horloge musicale, même quand le dessin prend plusieurs trames.

| Début | Trame | Mesures | Tableau | Action et raccord |
|---|---:|---:|---|---|
| 0:00,00 | 0 | 0–15 | La vitre | Nouvelle photographie de la pièce. Une onde déforme le reflet de la fenêtre. La caméra s’approche du point et les lignes du tube remplissent le champ. |
| 0:30,72 | 1536 | 16–47 | Inside the Atari | Les lignes se changent en pistes. Vue d’ensemble du STF, plongée au ras des soudures, passage sous le débord d’un boîtier, remontée au-dessus des rangées de RAM. |
| 1:32,16 | 4608 | 48–63 | RAM · La ville mémoire | Au ras des puces, chaque cellule devient une fenêtre. Trois plans de façades défilent à des vitesses différentes. Le point saute de toit en toit. Une panne de courant éteint les étages en cascade et laisse les broches en silhouette. |
| 2:02,88 | 6144 | 64–79 | 68000 | Longer les broches en perspective. Le boîtier se soulève, tourne et se sépare en couches opaques. La caméra passe entre deux couches. Les contacts s’allument par rangées. |
| 2:33,60 | 7680 | 80–95 | Disquette · La face cachée | Les contacts se courbent en pistes concentriques. Vue en coupe du lecteur, volet qui coulisse, plateau en rotation. La tête saute en rythme entre les anneaux. Sous sa pointe, un secteur se déroule en ruban de pixels. |
| 3:04,32 | 9216 | 96–111 | Les quatre calques | Le ruban dessine une gravure de la pièce initiale. Quatre plans binaires glissent séparément, révélant tour à tour la chaise, la fenêtre et le reflet. Leur alignement restitue les seize couleurs. La fenêtre se décompose en stores horizontaux. |
| 3:35,04 | 10752 | 112–127 | Shifter | Les stores deviennent des barres de couleur. Deux fronts de plasma se croisent, révélant en négatif le tracé du circuit. La dernière zone froide reste carrée. |
| 4:05,76 | 12288 | 128–143 | Rotozoom | Le carré devient une tuile de cuivre. Rotation, recul jusqu’à la mosaïque, inversion du mouvement. Bloquer un via au centre, puis faire tourner le monde autour de lui. |
| 4:36,48 | 13824 | 144–159 | Unlimited Bobs | Le via laisse des empreintes métalliques persistantes. Deux courbes en opposition tressent une nappe. L’effacement en ordre inverse laisse une rosace sous la loupe. |
| 5:07,20 | 15360 | 160–175 | Loupe de quartz | Une lentille traverse les empreintes des bobs, grossit leur grain et inverse le décor à son bord. Elle suit le point avec un léger retard. Le dernier grossissement révèle les lettres YM2149 gravées sur le boîtier. |
| 5:37,92 | 16896 | 176–191 | YM2149 | Retour en vue rapprochée sur la carte. Trois voix déforment séparément le haut, le centre et le pied d’un lettrage élastique NeoST. Une mesure de silence fige le caoutchouc tendu. |
| 6:08,64 | 18432 | 2 temps | Levée | Deux coups secs déverrouillent le logo figé. Les deux pistes de cuivre servent de rails au rouleau. |
| 6:09,60 | 18480 | 192–207 | MIDI · Le piano mécanique | Les trois bandes du logo deviennent les rouleaux d’un piano mécanique. Les perforations annoncent les notes avant qu’elles ne frappent la ligne de lecture. Les touches basculent, puis les touches noires grandissent en rideau de scène. |
| 6:40,32 | 20016 | 208–223 | Théâtre d’ombres | Un petit automate de cuivre sort des coulisses. Animation de profil par découpes articulées. Il essaie trois fois d’attraper le point, tandis que son ombre prend de l’avance. À la troisième tentative, seule l’ombre le saisit. |
| 7:11,04 | 21552 | 224–239 | Étain liquide | Le poing de l’ombre fond en gouttes chromées. Les surfaces se rejoignent puis se pincent au rythme de la basse. La fenêtre se reflète dans les bosses. Vue de dessus, les gouttes se rangent sur les pastilles de la carte. |
| 7:41,76 | 23088 | 240–255 | Dessoudage | Sur un coup de caisse claire, les soudures quittent la carte. Champ d’étoiles en profondeur, virage décentré, freinage brutal. Quatre étoiles restent coincées aux coins du cadre. |
| 8:12,48 | 24624 | 256–271 | Breaking the Borders | Les étoiles tirent chacune sur un coin. Une diagonale lumineuse parcourt les quatre marges. Les deux pistes se dressent et composent enfin NeoST Megademo II. |
| 8:43,20 | 26160 | 272–295 | La grande vague | Une seule ligne de lettres géantes, texturée de cuivre, ondule du haut en bas et déborde des deux côtés. Les crédits courts sont gravés dans le texte. Le dernier O redevient la vitre. |
| 9:29,28 | 28464 | 296–311 | Dehors | Recul sur la pièce du départ. Le point traverse le verre, éclaire le bois puis s’éteint. Rétablir exactement la lumière, le cadrage et la phase sonore du début. |
| 10:00,00 | 30000 | — | Boucle | Reprise à la mesure zéro. |

**Direction artistique.** Vert pétrole, cuivre et étain pour la carte. Garder le blanc pur pour le point et les reflets brefs. Réserver les couleurs saturées au Shifter et au franchissement des bords. La même fenêtre se reflète dans la vitre, les broches et les bobs. Aucun carton entre les effets.

**Musique.** Écrire un motif de trois notes, deux proches puis une longue après un vide. Au départ, seul le bruit du contact marque le rythme. Introduire successivement basse, arpège et réponse aiguë. Au YM, faire entendre chaque voix seule avant de les réunir. Laisser le dernier son se résoudre sur le premier contact. Piloter le logo avec les événements de la partition, sans analyse audio.

## Ce qui change par rapport au premier disque

- La distorsion photographique et le retour dans la pièce encadrent la traversée. La vitre remplace la visière de la pilote. Une seule source originale sert aux deux mouvements.
- La 3D sert à explorer un lieu. Aucun retour des animaux, du cube, des polyèdres de Solid Dreams, de la route ou du jeu de tir.
- Les bobs laissent une trace cumulative. Les étoiles ont une profondeur et une parallaxe propres. Les deux effets se distinguent du morphing ponctuel et du vortex déjà livrés.
- La première démo ouvre le bas pour les salutations. Le défi du second disque porte sur les quatre côtés et les coins, avec un texte qui les traverse effectivement. Les crédits tiennent dans cette séquence.

## Construction par essais indépendants

### 1. Le passage entre les broches — premier livrable

Produire une disquette AUTO autonome de **768 trames, soit 15,36 secondes** (huit mesures du travelling), en boucle avec sortie par Espace. La tester sur ST avant de détailler le reste de la carte.

1. Identifier la séquence de Simulcra retenue pour le mouvement, relever ses repères sur une copie locale et comparer à vitesse réelle. Ne reprendre aucun élément graphique. La séquence précise reste à identifier.
2. Choisir un 1040 STF dont on lit la référence et la révision. Réunir vue orthogonale, détails et schéma correspondant. Documenter provenance, droits et incertitudes. Caler les fixations et connecteurs puis contrôler la position du 68000, de la RAM, du Shifter et du YM par superposition. Les impulsions lumineuses relèvent de la mise en scène.
3. Mesures 1–2, plan large et point de départ identifiable. Mesures 3–4, descente le long de la double piste. Mesures 5–6, une broche masque le point puis le révèle sur son autre flanc. Mesures 7–8, remontée derrière le boîtier. Garder une vitesse continue aux raccords.
4. Essayer un sol en bandes projetées et des volumes opaques triés, avec projection sur le 68000. Réduire les détails lointains avant de diminuer la cadence. Viser au moins 12,5 images distinctes par seconde, mesurer aussi le pire intervalle entre deux pages. Refuser les pistes qui glissent, les flancs transparents et les changements de détail qui clignotent.

### 2. Les quatre coins — lever le risque avant le montage

Construire une mire indépendante avec quatre coins numérotés, un trait mobile continu et une grille traversant chaque bord. Vérifier séparément haut, bas, gauche, droite, puis leur combinaison avec musique. Tester ensuite une lettre géante en mouvement. Consigner pour ST et STE les lignes visibles, la stabilité et les éventuelles coupures sonores. Si un modèle échoue, garder une présentation encadrée pour les essais et laisser le plein écran ouvert dans le bilan.

### 3. Le raccord de cuivre — vérifier que les effets s’enchaînent

Monter seize mesures avec quatre mesures par effet, plasma, rotozoom, bobs, logo élastique. Le même via reste au même pixel lors du passage de la texture au premier bob. Vérifier l’effacement complet des traces sur chaque page et l’arrêt du logo pendant le silence. Ce montage court fixe la palette, le motif musical et la cadence des transitions.

### 4. Les sept nouveaux tableaux — essais ciblés

- **Ville mémoire et disquette.** Faire défiler les façades avec des bandes de tuiles réutilisables. Pour le lecteur, séparer la coupe fixe, les secteurs animés et le bras mobile. Les mouvements de tête suivent la musique indépendamment des lectures réelles du disque.
- **Calques et loupe.** Dessiner une gravure conçue pour rester lisible plan par plan. Vérifier la recomposition pixel par pixel. Pour la lentille, préparer une table de déplacements limitée à son disque et contrôler la restauration du fond au passage des bords.
- **Piano et ombres.** Lire en avance les événements de la partition pour dessiner les trous du rouleau. Le son reste sur le YM, sans clavier MIDI externe. Vérifier la coïncidence du marteau et de la note après la levée. Pour l’automate, stocker les poses clés et décaler celles de l’ombre d’une croche.
- **Étain liquide.** Essayer un champ de distances sur une grille réduite avec des reflets calculés à partir des pentes. Comparer deux résolutions sur la fusion de trois gouttes. Surveiller les sauts de contour et la cadence au point de contact.

### 5. Le disque complet

Cible commune ST et STE PAL, 8 MHz, 1 Mo, une disquette de 720 Kio. Prévoir un lecteur résident, deux écrans au départ et une zone réutilisable par tableau. Mesurer la mémoire simultanée de deux scènes pendant leur raccord, y compris les données compressées et les tampons de lecture. Charger pendant les passages légers. Préparer le plein écran en mémoire avant son premier balayage.

Pour chaque essai, relever taille disque, pic mémoire, cadence des pages visibles, durée des lectures et continuité de la musique. À la fin, contrôler deux boucles, les raccords image par image et le retour au bureau sur les deux modèles dans NeoST. Consigner séparément les résultats sur machines réelles. Toujours monter une copie. Aucun changement de l’émulateur ni du premier disque.

## État de réalisation

La [première version jouable du montage complet](../SPECTACLE.md) contient les dix-huit tableaux, y compris les 32 mesures autour du 1040 STF C103088. Le [premier travelling autonome](CARTE.md) reste disponible pour mesurer le moteur. Le découpage ci-dessus reste la cible artistique. Les côtés en plein écran, la validation de la géométrie sur photographies et plusieurs raccords restent ouverts.
