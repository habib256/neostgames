# La traversée

## Repère et intégration

Le bateau avance de profil. Le milieu du segment poupe–proue est à l’abscisse 144 dans le repère du solveur. La caméra ajoute un décalage au dessin. L'ordonnée zéro correspond à la ligne 140 près des côtes et à la ligne 120 en haute mer. Les ordonnées et la demi-largeur horizontale sont des mots signés Q8.8. La distance parcourue est un long à huit bits de fraction.

Dans [flottaison.i](flottaison.i), chaque point conserve sa position et la précédente. Le pas de Verlet ajoute à la position courante leur différence et l'accélération. Les entrées modifient la vitesse de défilement et appliquent un couple progressif. Les deux extrémités reçoivent des corrections opposées pour préserver la hauteur du centre. Le rappel et le frein de rotation limitent le tangage.

Les sondes de poupe, de quille et de proue lisent la même somme de houles que le dessin. Au mouillage, les longueurs d'onde sont de 256 et 128 pixels, les amplitudes de 11 et 4 pixels. Près des côtes, les quatre crêtes d’appel montent à 25, 26, 23 et 26 pixels à pleine amplitude. Chacune a son propre arrondi à la montée et à la descente. La poupe a ainsi le temps de sortir avant que le bateau dépasse le sommet. Le clapot secondaire a deux pixels d'amplitude. Le [générateur](chenal.rb) borne la somme des deux pentes pour les dix-sept inclinaisons de la ligne d'eau. Chaque extrémité prend trois quarts de sa poussée locale et un quart de celle du milieu. À cinq pixels de tirant d'eau, la poussée compense la pesanteur de 40/256 pixel par pas au carré. Le freinage dépend du déplacement relatif à l'eau et croît sur les quatre premiers pixels d'immersion. Une sonde sèche ne fournit plus de poussée.

Comme dans DirtBike, la longueur est corrigée sans extraire de racine. Pour le demi-segment r et le rayon R de 22 ou 7 pixels, deux passes successives appliquent

    r ← r − r × (r·r − R²) / (2 R²)

Le mouvement horizontal du centre dépend de la direction choisie ou, sous voile, du vent et de la résistance de l'étrave. Le modèle est bidimensionnel. Il ne simule ni gouvernail ni propagation des vagues produites par la coque.

## Commandes au clavier et au joystick

Le [jeu](mer.s) affiche 25 images par seconde et intègre deux pas de 20 ms par image. Au premier retour vertical, `DemiManche` mémorise le port 1 et les touches de navigation. Son bit 6 distingue le neutre de l’absence de mesure. Le premier pas consomme cet échantillon, le second relit le clavier et le port. Le menu et la démonstration restent en lecture directe. Les changements de plan et les chargements à terre effacent l’échantillon en attente.

**Pilotage direct (Sail)** — Relâcher le bouton de départ pour armer le premier saut. Droite accélère jusqu’à 4 unités de route par pas. Gauche freine puis recule jusqu’à 3 unités par pas. Dans [large.i](large.i), `Manoeuvre` approche la consigne de 112/256 par pas, ou 224/256 en cas d’inversion. Au neutre, la vitesse revient à zéro de 112/256 sur l’eau et de 4/256 en vol. La jauge sous **L/R MOVE** indique la vitesse signée. Le recul s’arrête au début du tronçon actif, les données du précédent ayant déjà été remplacées.

**Cadrage** — [Le solveur](flottaison.i) accumule en Q8.8 la translation réelle dans `VueFine`, entre −32 et +16 pixels. Au large, la translation est divisée par trois. La caméra suit le bateau quand il atteint une butée et conserve son cadrage au neutre. À gauche, le recul de la caméra est limité à un pixel par pas. La houle continue ainsi de défiler. L’écume du premier plan reprend les 5/4 du déplacement de la houle, propagation comprise. [CadreNef](dessin.i) arrondit la projection au pixel pour les vagues et les objets, et au multiple de huit le plus proche pour la coque, y compris pendant une gerbe ou un éclair.

**Saut chargé** — Maintenir Feu au joystick, ou Espace, Ctrl, Entrée ou Haut au clavier. Une diagonale au joystick conserve la charge. La coque s’enfonce et le trait corail se remplit en 20 pas (400 ms). La charge reste pleine jusqu’au lâcher, même à l’arrêt ou en marche arrière. Bas permet de piquer en vol. On peut déjà préparer le prochain saut en l’air. Un lâcher juste avant la réception attend au plus huit pas supplémentaires (160 ms). Si la houle seule a soulevé la coque, le joueur garde huit pas pour décoller.

**Manœuvres dans NeoST** — Au phare, au large et devant l’île sur ST, une inversion à pleine vitesse donne une allure négative après 120 ms contre 240 ms auparavant. En revenant au neutre après le recul, l’arrêt prend 80 ms à la côte et 160 ms au large contre 600 ms auparavant. Sur ces trois séquences, la houle principale et l’écume défilaient en sens opposés pendant respectivement 7, 8 et 7 images. Le même essai donne désormais zéro image en sens opposé.

**Délai au lâcher** — Dans NeoST au phare, sur ST et STE, le joystick maintient Feu pendant 2, 10, 20, 34 ou 60 trames PAL. Chaque essai est rejoué une trame plus tard, en marche avant, en recul et à l’arrêt. Du relâchement simulé au premier relevé de `DetenteNef`, 30 essais prennent 40 ms et 30 prennent 60 ms. Les forces lues sont respectivement 2, 10, 20, 20 et 20. Cette mesure s’arrête à l’impulsion physique, avant l’affichage.

**Pièces et obstacles** — [MomentSaut](chenal.i) indique **HOLD FIRE** puis **RELEASE!**. Pendant les trois premières leçons, à partir de trois unités par pas, charger à la phase 452 sur 1 024 pour le prochain arc haut et lâcher entre 568 et 672. Devant un récif, une épave ou un requin, le calcul utilise l’écart signé entre la quille et le danger. Le requin parcourt lui-même un pixel par pas. Lorsque l’écart diminue d’au moins deux pixels par pas, charger 56 pas avant le croisement des centres et lâcher à partir de 36 pas avant ce croisement. Le signal cesse douze pas avant la zone de contact de 24 pixels. Le calcul est symétrique en marche arrière. Le conseil ne modifie ni les commandes ni les collisions.

**Sous voile (Surf)** — Au titre, pousser une fois à gauche depuis **Sail** et valider. Le choix reste fixe pour la traversée. Garder Feu enfoncé pour avancer. Une impulsion vers le haut borde la voile et appelle un saut. La première crête de tremplin atteinte dans les 45 pas consomme cet appel. Garder Haut enfoncé ne compte qu’une fois. Tant que le joueur garde le bouton enfoncé, il peut revenir au centre, corriger la proue et piquer sans perdre la pleine voile. Lâcher Feu annule ce réglage. Le clavier suit la même règle. Les traits turquoise du [bandeau](dessin.i) indiquent les commandes actives et le déplacement du poids de Bram.

Le levier manuel évolue entre −16 et +16 par pas de deux. Le retour au centre avance de quatre unités par pas avant tout changement de sens. Depuis le neutre, atteindre la butée prend 160 ms. Le retour au neutre demande au plus 80 ms et l’inversion complète 240 ms contre 640 ms auparavant. Ces durées concernent le déplacement du poids. Le tangage conserve l’inertie du solveur de Verlet.

Près des côtes, à pleine voile en vol, la droite oriente la proue vers le bas et la gauche la relève. Le [couple de tangage](flottaison.i) vise une dénivellation entre le milieu et l’extrémité de la coque de `(4 × Ampleur + 240) / 256` pixels, soit environ 6 à 13°. Le couple de rappel vaut un soixante-quatrième de l’écart en Q8.8, limité à ±8. Un seizième de la différence des vitesses verticales des flotteurs amortit la rotation en plus du frein habituel. On peut maintenir la direction jusqu’à la gerbe puis revenir au centre.

Au large, quand la demi-coque s'incline de moins de 160/256 pixel dans le sens demandé, le levier reçoit un huitième de l’assiette en renfort. À partir de 544/256 pixel, soit environ 18°, la différence des vitesses verticales de la proue et de la poupe renforce l’amortissement. Le seuil du rappel vaut `(2 × Ampleur + 160) / 256` pixels, soit environ 22° au plus fort de l’orage. Il diminue dans l’accalmie. Au neutre, dans les deux plans, la coque conserve sa rotation libre. Ce calcul ne lit ni la position de la prochaine vague ni la zone de bonus.

Les [chevrons dorés](chenal.i) indiquent la direction conseillée près du sommet d’un vol à pleine voile. Près des côtes, ils s’effacent après deux surfs de suite. Dans l’orage, la paire courte appelle un bref piqué avant d’incliner la proue. Les gestes déjà faits sont mémorisés pendant le vol pour éteindre chaque conseil. Les chevrons ne modifient aucune commande.

À terre, [le déplacement](plage.i) limite la variation de vitesse à 6/16 pixel par pas. Une inversion volontaire autorise 16/16 tant que l’élan est opposé au manche, hors garde et attaque. À vitesse de marche, la distance résiduelle avant le demi-tour descend de 2,25 à 0,5 pixel. Le délai de double appui continue de s’écouler pendant le saut et les gestes. Pendant les quatre premiers pas de charge, haut avec feu maintenu déclenche le remontant. Une demande de saut pendant la fin d’une frappe reste valable six pas et attend la libération de Bram.

## Du phare à la crique

[Le changement de plan](large.i) suit la distance, exprimée dans le repère du phare sur trois tronçons de 14 336 unités chacun. Deux traits blancs marquent les tiers sur la jauge de 256 pixels. Le dernier pas de chaque tronçon s’arrête à sa limite exacte, même pendant l’éclair ou si le retour au plan rapproché attend une réception. La durée dépend du pilotage et des contacts avec l’eau. L'allure, le butin et le chronomètre passent d'un plan à l'autre.

| Distance | Déroulement |
| --- | --- |
| 0 à 14 336 | La nef quitte le phare. Les vagues grandissent pendant que la pluie se renforce. |
| Premier éclair | Après deux images, [Bram vu du pont](art/furie.png) occupe tout l'écran. Le temps de jeu reste arrêté pendant l'illustration et les changements de banque. |
| 14 336 à 27 648 | La caméra recule. La vitesse de défilement due au bateau est divisée par trois. La distance entre les sondes passe de 44 à 14 pixels. |
| 27 648 à 28 672 | La tempête se dissipe. Le ciel s'éclaircit en deux paliers. La caméra attend un contact avec l'eau avant de se rapprocher. |
| 28 672 à 43 008 | La nef retrouve sa taille de départ et les obstacles du chenal devant les palmiers de la crique. Le ponton entre en scène à 42 688. |

Les [quatre paires de vagues](chenal.rb) forment un cycle de 2 048 pixels. Chaque paire commence par un creux. Une rampe plus haute se termine à l’abscisse 192, puis la crête suivante donne une pente de réception. La courbure déplace la partie raide de chaque face vers le sommet. Pour une progression normalisée `f`, le générateur utilise `f + c × f × (1 − f)`. Les hauteurs aux extrémités et les tangentes horizontales y restent inchangées. Le calcul se fait à la compilation. L’écume du tremplin se lève et s’enroule sur quatre images. Le [dessin](large.i) ombre les pixels abrités par le rang supérieur pour détacher les gouttes blanches du corps de la lèvre. Les reflets turquoise apparaissent sur la pente descendante, à partir de seize pixels après le second sommet. Les deux repères suivent la surface calculée.

| Paire | Distance entre les crêtes | Hauteurs sur la côte | Hauteurs [au large](tempete.rb) | Pilotage dans la tempête |
| --- | ---: | ---: | ---: | --- |
| 1 | 256 px | 25 puis 21 px | 45 puis 35 px | Prendre de l’élan et ajuster la proue à la descente. |
| 2 | 272 px | 26 puis 20 px | 54 puis 34 px | Garder la voile ouverte au-dessus du creux de 82 pixels. |
| 3 | 240 px | 23 puis 18 px | 50 puis 33 px | Piquer brièvement au sommet du vol pour raccourcir le saut. |
| 4 | 280 px | 26 puis 17 px | 52 puis 32 px | Porter le vol jusqu’à la pente la plus éloignée. |

Les hauteurs sont mesurées au-dessus de la ligne moyenne, à pleine amplitude et hors clapot. En entrant dans le plan large, le clapot se décale de 80 pixels pour renforcer le versant de la dernière vague pendant l’accalmie. Le défilement propre des vagues vaut 392/256 pixel par pas près des côtes et 427/256 au large. La pente reste dans les 33 inclinaisons des motifs. Au premier plan, une onde plus sombre défile un quart plus vite sous la crête blanche qui porte la nef.

Sous voile, à chaque pas, `Glisse` compare le dénivelé de la coque à celui des deux sondes d'eau. Le calcul se ramène à la même échelle en multipliant l'écart par trois au large. Jusqu'à quatre pixels d'écart sur un versant d'au moins trois pixels, la coque lancée gagne 9/256 pixel par pas en montée ou 15/256 en descente, en plus de l'effet du vent. La poussée de la vague cesse dès que les trois sondes sont sèches. Au-delà de la tolérance, chaque pixel entier d'erreur coûte 1/256 pour une proue haute, 2/256 pour une proue enfoncée, dans la limite de quatorze pixels d'erreur supplémentaire.

## Décollage et réception

Près des côtes, le dessin et l’écartement des flotteurs sont réduits à 22/32 de leur taille initiale. En pilotage direct, une charge de n pas abaisse le point d’équilibre des trois sondes de 128n/256 pixels à la côte et de 52n/256 au large. Au lâcher, [BondLibre](flottaison.i) donne aux deux flotteurs une vitesse ascendante de (580 + 23n)/256 pixels par pas à la côte et de (460 + 17n)/256 au large. Le solveur applique immédiatement ses forces. Pendant cinq pas, le frottement à la remontée dans l’eau est réduit au quart pour accompagner la détente. La manœuvre reste possible jusqu’aux 128 dernières unités avant le quai.

**Franchir la vague suivante dans Sail** — À partir de 2,5 unités de route par pas et de 12 pas de charge (240 ms), **LET GO!** annonce la crête d’appel entre les phases 88 et 188 d’une paire de 512 pixels. Si le départ a lieu entre 112 et 224, autour du sommet à 192, **GLIDE!** confirme le plané. L’impulsion se produit dès le lâcher. Près des côtes, l’accélération de chute passe de 30/256 à 22/256 à la montée et 16/256 à la descente. Au-dessus de 39 pixels, le vent freine la montée pour dégager le mât du bandeau. Au large, la pesanteur en plané vaut 8/256. La portance dure jusqu’au contact avec l’eau. Bas reste prioritaire.

Sous voile, pour décoller, la quille doit monter au contact de l’eau, sur une vague qui dépasse le niveau moyen d’au moins quatre pixels. Le passage de la surface sous le niveau moyen réarme le mécanisme. Aucune impulsion n’est possible en vol.

Avec le bouton de tir seul, la vitesse visée est de 3 pixels par pas. À partir de 2,5 pixels par pas, la poupe doit se trouver sur une pente où la surface est au moins quatre pixels plus bas qu’au milieu et la proue doit avoir presque fini sa montée. L’impulsion dépend de la vitesse et de la pente. Une coque alignée conserve sa vitesse. Sinon, le coût usuel est un quart de l’impulsion. Ces sauts courts restent possibles jusqu’à 128 pixels du ponton.

La pleine voile porte la vitesse visée à 4,5 pixels par pas. À partir de 3,25 pixels par pas, la nef peut planer jusqu’à la vague suivante. Sur les côtes, seules les grandes lames donnent l’impulsion de planage. La crête de réception, plus basse de quatre à neuf pixels à pleine amplitude, permet de reprendre de la vitesse. Les récifs et les épaves restent ancrés dans le monde pendant le saut. Le départ attend la phase 174 au moins, pour un sommet à 192, et une hauteur de neuf pixels sur la houle principale. La vitesse verticale visée vaut, dans l’ordre des quatre paires, 852, 876, 820 et 892 unités de 1/256 pixel par pas. Le troisième tremplin donne un vol rasant. Le quatrième porte plus haut. Au-delà de 58 pixels au-dessus de la ligne moyenne, un amortissement par pas d’un huitième de la vitesse ascendante limite la montée. Dans la forte houle, les durées des deux vols se rapprochent. On en retranche le quart de l’écart absolu entre l’allure et 4,5 pixels par pas pour éviter de sauter deux crêtes après une relance. On déduit la montée déjà acquise sur la vague avant de donner l’impulsion. Hors de l'axe, le coût en allure tombe à un huitième de l’impulsion. La voile se rabat à 320 pixels du ponton.

Au large, les sondes se dégagent à 2,5 pixels. La voile bordée agit entre les phases 171 et 201 de la lame. La montée visée combine 460/256 pixel par pas, un huitième de l’allure et un quart du coefficient d’amplitude. On déduit la montée déjà acquise. Après le décollage, l’accélération de chute en planage vaut 9/256 pixel par pas au carré. Elle tombe à 6/256 à plus de 54 pixels d’altitude au plus fort de l’orage. Le vent freine la montée au-dessus de 54 pixels, davantage au-delà de 78 pixels. Sur chaque lame, trois pièces sont placées à 16, 64 et 112 pixels après la crête. Le générateur extrait les huit sommets du profil de flottaison et s’en sert pour placer ces arcs en fonction de l’amplitude. À l'approche de l'île, la relance cesse à 5 664.

Dans les deux plans, l’impulsion modifie les positions précédentes des deux extrémités, avec une légère rotation vers le haut. Le solveur de Verlet poursuit l’intégration jusqu’au contact avec la surface mobile. En vue rapprochée, une fois les trois sondes hors de l’eau, le dernier remous s’éloigne et une ombre suit les quatre travées sous la quille. Elle se resserre au-delà de vingt pixels entre le milieu de la coque et la surface. Le couple de rappel diminue et Bram garde la moitié de son levier. Le rappel augmente progressivement au-delà de 27 degrés. Lors des sauts courts, la proue redescend après le sommet du saut. En planage, la voile maintient la proue et réduit l’accélération de chute de 40/256 à 30/256 pixel par pas au carré. La démo adopte la commande haut et tir après 2,8 secondes et laisse l’assiette au neutre en planage.

Après au moins huit pas de vol, la reprise de contact en descente déclenche une gerbe de vingt pas. L’intensité du choc vaut un quart de la vitesse de chute, augmenté d’un huitième de la différence absolue entre les immersions avant et arrière. Le total est plafonné à la moitié de la vitesse de chute. Deux tailles de gerbe et le volume du choc sur la voix B du YM traduisent cette intensité. Au-delà de quatre pixels d’écart, la perte d’allure vaut la totalité du choc en navigation normale et un quart en planage. Une réception parallèle au flanc descendant de la vague préserve davantage de vitesse pour le saut suivant.

À partir du quatrième pas de vol, **bas** permet de piquer vers l’eau. La pesanteur passe à 56/256 pixel par pas au carré sur la côte et à 18/256 au large. Le bouton de tir maintenu porte la cible à 5,5 pixels par pas pendant le piqué. La coque conserve sa vitesse verticale quand le joueur rend la main. Le test rejoue le premier bond avec dix pas de piqué au sommet. Le vol passe de 25 à 21 images à 25 images/s et la nef franchit le récif.

## Le chenal

[Les pièces du chenal](chenal.i) suivent la houle par groupes de cinq espacés de 256 pixels d’un début d’arc au suivant. Au large, chaque arc suit sa propre crête, décalage de réception compris. À chaque pas, `Onde` accumule le déplacement entier de la phase sous la quille, y compris au retour circulaire. Les pièces culminent à la ligne 80 sur une vague ordinaire et à la ligne 59 sur une grande lame. La dernière redescend vers le flanc suivant. Le chenal teste les collisions à 50 Hz avant les forces de flottaison. Au large, les prises sont testées au dessin à 25 Hz, avec une tolérance horizontale de quatorze pixels de chaque côté pour un déplacement maximal de sept pixels par image. Un bit par pièce évite les doubles prises. Les 64 cases des prises sont recyclées à 32 vagues du bateau. Pendant le recul, seule la course libre de 48 pixels dans le cadre permet de remonter la houle. Au-delà, la propagation de la houle dépasse la vitesse de recul. Les prises déjà comptées restent donc mémorisées.

Le passage d’une lame à la phase 50 annonce un obstacle à droite du champ. On mémorise une fois son abscisse dans le monde. À chaque pas, on en soustrait la partie entière de la distance parcourue. Les pièces utilisent seize décalages au pixel près. Les obstacles utilisent huit décalages espacés de deux pixels. La collision conserve la position exacte, le dessin peut s’en écarter d’un pixel. Les pièces peuvent quitter le champ sans déplacer le décor. Le sommet du récif reste à la ligne 124, celui de l’épave à la ligne 110. L’eau passe devant eux et une pointe submergée ne coûte aucune vitesse. Seul le tonneau suit le niveau local de la mer. Chaque obstacle possède son propre témoin de choc.

À la première immersion après un vol d'au moins huit pas, la différence de tirant d'eau doit tenir dans six pixels. Si la vitesse de descente atteint 1,25 pixel par pas près des côtes ou 0,75 au large et que le bateau plane encore, l'assiette décide de la relance. À −10 ou plus penché vers l'avant, le gain atteint 240/256 pixel par pas avant amortissement et dure 42 pas. Sinon il vaut 80/256 et dure huit pas. La cible de vitesse augmente de 160/256 quand la voile est bordée. Les filets d'or sous le vent indiquent la durée restante.

Une première réception précise donne **SURF +2**. Chaque tremplin suivant réussi augmente la prime d’une pièce et fait monter la note, jusqu’à **SURF +6**. Le changement de plan conserve la série si le joueur réussit la première paire. Un choc ou une paire manquée ramène la prochaine prime à deux pièces. Le premier pas entièrement sec doit tomber entre les phases 160 et 212. La table `Caps` donne le décalage du véritable sommet suivant par rapport à la grille de 256 pixels. Au premier contact, la quille doit avoir dépassé ce sommet de 16 à 96 pixels et l’eau sous la proue doit être au moins deux pixels plus basse que sous la poupe. La position déroulée du départ empêche de confondre un rebond sur place et un saut complet.

Un récif ou une épave divise l'allure par deux, annule la relance et applique un couple à piquer. Un tonneau brisé en planage vaut trois pièces et porte l’allure à 5,5 pixels par pas avec 52 pas de relance. À petite vitesse il coûte un quart de l'allure. Le compteur est propre à chaque départ, y compris après une reprise de la démo. L'ouverture de la plage reste indépendante de l'or.

## Pluie et vent

[grain.i](grain.i) dessine jusqu’à 30 filets derrière le bateau et 30 devant. Les gouttes parcourent respectivement cinq et neuf lignes par image. La dérive dépend de l’allure et des rafales. Au premier plan, chaque goutte qui atteint la cote de sa travée laisse une ride sur l’eau. Les positions occupent 360 octets modifiables dans la section de données. Le dessin par plans conserve A2 pour le calcul de la surface et A6 pour l’écran de travail.

L’intensité se rapproche de la consigne d’une unité par image. Le grain se renforce au large puis s’éteint à l’arrivée. La touche R bascule la consigne entre zéro et sa valeur locale sans modifier la flottaison. Huit palettes suivent l’intensité. La VBL charge la palette en même temps que le Shifter prend la nouvelle page. La voix C mélange le souffle du vent et le ressac. La voix A fait sonner les prises et les réceptions en mer puis ponctue les actions de Bram à terre.

À 14 336, le premier éclair attend que la coque touche l’eau. La simulation termine le saut en cours, sans autoriser de nouvelle impulsion sur cette limite. L’éclair déclenche ensuite l’illustration et un roulement grave décroissant. Les sept suivants surviennent 2 560, 5 248, 7 936, 14 080, 16 000, 17 792 et 19 456 unités plus loin, avec un long répit au milieu. La branche de foudre apparaît durant trois images. Deux palettes successives illuminent le ciel et l'eau durant neuf images. Le tonnerre rejoint le ressac sur la voix C sept images après l'éclair. R coupe les éclairs et le tonnerre et dissipe progressivement l'averse. Le délai avant l'illustration reste identique.

## Débarquement et montée

Soixante pas après l’accostage, [plage.i](plage.i) déplie le décor de la crique en mémoire pendant que la dernière image du ponton reste affichée. Bram quitte la nef suivant un arc balistique, puis le joueur reprend la main dès que ses pieds touchent le sable. Le décor et les limites physiques des passerelles, des échelles et des coquillages proviennent du même plan dans [plage.rb](plage.rb).

Le menu propose aussi un départ direct à Coral Cove. La touche 2 lance ce même débarquement depuis le titre, la démonstration ou le col. La sélection au joystick change une fois par impulsion. Les deux modes utilisent le même terrain et les mêmes commandes.

[Le générateur du décor](crique.rb) convertit les [trois illustrations](art/README.md) dans deux palettes de seize encres. La crique laisse les noirs à Bram, aux pontons et à la végétation proche. Les échelles, les bords de rondins et les corniches ont la même cote que les appuis du jeu. Le col remplace les verts du feuillage par des nuances de violet. Chaque changement de palette accompagne la présentation de l’écran correspondant.

La fenêtre de 173 lignes parcourt une image de 261 lignes utiles. Sur le sable, le ressac progresse suivant le tracé du rivage sur 128 × 14 pixels. Dans la falaise, une bande de 16 × 44 pixels anime le rideau d’eau. Les deux braseros occupent chacun 16 × 16 pixels et partagent une copie par ligne. Le 68000 coupe ces motifs au ras des bandeaux avant de dessiner les acteurs. La cascade avance à chaque image, le ressac et les flammes une image sur deux.

Les coordonnées terrestres sont en Q12.4. Un pas ajoute la pesanteur puis balaie la trajectoire des semelles. Les planches se traversent en montée. Le jeu mémorise une demande de saut pendant huit pas à l’approche du sol. Le compteur de grâce au bord d’une planche passe de quatre à six pas. L’écart entre les étages est de 52 pixels. Une caméra verticale parcourt 88 pixels pendant l’escalade pour conserver la même hauteur de saut sur chaque passerelle. Elle reste stable en vol tant que les pieds restent entre les lignes 72 et 178. Si Bram reprend un barreau près du sommet de son saut et repart aussitôt, la caméra remonte juste assez pour garder le casque sous le bandeau.

L’ascension complète d’une échelle fixe un point de reprise. Les crabes se retirent quatre secondes quand Bram leur tombe dessus ou les touche pendant la phase active d’une frappe. Le bouclier repousse un crabe venant de face. Un choc de côté ramène Bram au dernier point de reprise avec 1,4 seconde de protection et sans perte de coquillages. Le sommet donne sur le chemin des mines. Le retour au menu restaure les deux pages vidéo.

[Le crabe](crabes.rb) reprend les sept cadres de 64 × 48 du [port de Valbrume](../valbrume/raid/generators/marins.rb), dans les deux sens. La marche alterne les deux tripodes. La pince suit la séquence 2, 2, 3, 3, 4, 4, 5, 0 à portée de Bram. La dernière pose accompagne le demi-tour. Le dessin ne lit que les groupes opaques ou partiellement masqués des 26 dernières lignes. Les pages où il faut recopier le décor entier utilisent les quatre décalages de marche du premier jeu.

[Les archers](archers.i) occupent sept plateformes dans les [plans](etapes.rb). Le générateur vérifie les appuis et interdit une position à la hauteur du départ ou plus bas. Le tireur attend un appui sur son étage à au moins 48 pixels, verrouille son sens puis lâche la corde après 46 pas. Les dix poses originales de 64 × 48 gardent le pivot de Bram en (32,44). Le trait part 24 pixels au-dessus des planches, avance de 2,75 pixels par pas et décrit une parabole de huit pixels de flèche sur une portée de 256 pixels. La parade doit faire face au tir. Les attaques, la protection après un choc et le temps de retrait utilisent les règles des patrouilles.

**Parer une flèche** — Dès la levée de l’écu, Maj et la direction orientent Bram, même si les deux touches arrivent au même pas. Au joystick, pendant les 48 pas de l’alerte, Feu et la direction du tir lèvent l’écu dans les deux ordres. [ViseTrait](gestes.i) consulte le même délai que la frise. La priorité s’applique au sol, y compris au retour du marteau, et laisse les diagonales aux autres gestes. L’archer conserve le sens du tir pendant tout le vol.

La frise annonce le côté du tir, puis la commande entre 34 et 19 pas avant le contact. Un écu bien orienté remplace le conseil de se baisser par **HOLD SHIELD**. Une garde tenue arrête le trait avec un éclat et **BLOCKED** pendant 20 pas, sans gel. Pendant les douze premiers pas de la garde précise, le trait repart vers l’archer avec **REFLECTED**. Tourner un écu déjà levé conserve le délai initial. [Le test de parade](test_contre.rb) rejoue le même tir depuis les deux côtés avec Maj et au joystick. Il contrôle aussi le dos exposé et le blocage après un demi-tour en garde.

Trois coquillages commandent la herse. Le deuxième apparaît à l’ouverture du coffre près du palmier. Le verrou utilise la portée, le sens et la fenêtre de frappe du héros. La collecte est indépendante de l’ouverture. Le dernier coquillage déclenche la montée de la grille sur 32 pixels à raison d’un pixel par pas. Le joueur peut revenir en arrière tant qu’il n’a pas traversé le seuil. Au point de reprise, il conserve son butin et l’état du coffre.

Le coffre fermé et la grille baissée font partie du décor fixe. Une fois le coffre ouvert, le jeu copie son nouveau motif de 32 × 24 pixels avant les acteurs. Pour la grille, deux motifs de 32 × 32 pixels portent les barreaux et la voûte dégagée. Les 22 pixels de gauche défilent pendant la levée, les dix pixels de pierre restent fixes. La routine coupe les premières lignes hors champ selon la cote de la caméra.

## Bram sur le rivage

[bram.rb](bram.rb) importe la [banque de la salle](../valbrume/salle/banques.rb) dans un répertoire temporaire, indépendamment des disquettes du premier épisode. Les 560 poses de la salle gardent leurs numéros. Le saut libre de l’atlas ajoute seize poses. Les retouches locales passent par le même lecteur. Les pixels restent à leur taille d’origine dans des cadres de 64 × 48. Les encres du cuir et du métal sont adaptées à la palette de la crique.

Le générateur met en commun 13 297 lignes et 15 377 motifs de huit pixels. Chaque motif comporte quatre octets de couleur et un de transparence. Les trois premières références de chaque ligne codent aussi sa marge et sa longueur. Une relecture vérifie chaque pixel des 576 cadres, transparence comprise. [bram.i](bram.i) retourne les octets et lit les colonnes à rebours pour la gauche. Une rotation des quatre plans réunis et deux accès MOVEP répartissent les couleurs sur les groupes voisins du Shifter.

[gestes.i](gestes.i) choisit la pose d’après les appuis, la vitesse verticale, l’état de la garde et la progression des frappes. La marche et la course entrelacent chacune leurs deux demi-cycles de seize images. L’escalade dépend de la distance parcourue le long des barreaux. Le répertoire des gestes d’occasion reste accessible sur place avec Entrée. Les gestes de métier jouent leur animation sans créer d’objets dans la crique.

## Affichage PAL

Le 68000 exécute deux pas fixes de 20 ms par image de 40 ms. Le jeu utilise deux pages alignées sur 256 octets, soit 64 256 octets avec la marge. Une fois le dessin terminé et le premier retour vertical passé, `Presente` programme la base du Shifter pour le deuxième retour vertical. L’interruption applique la palette puis autorise la réutilisation de la page précédente. Le contrôle de cadence compare les empreintes des images et les changements de page. La nouvelle image arrive un balayage PAL plus tôt, soit 20 ms gagnées sur la présentation.

Le générateur prépare 17 orientations de −37 à +37 degrés en vue rapprochée et 15 de −42 à +42 degrés pour la petite nef. À chaque pas de 20 ms, `PenteVue` rattrape la moitié de l’écart à la pente réelle, avec une limite de 288/256 pixel près des côtes et de 92/256 au large. Seule l’orientation du dessin passe par ce filtre. Les contacts et les primes de réception utilisent les valeurs du solveur. Pour chaque pixel, seize échantillons du modèle servent à choisir une encre commune au soleil et à la pluie. Ce calcul se fait entièrement sur l’hôte. Une table d’arcsinus convertit la pente du demi-segment, échantillonnée au seizième de pixel, en l’orientation disponible la plus proche. La simulation conserve la pente complète. Les travées de 16 pixels interpolent la ligne d'eau entre les sondes du rendu. La pente maximale est de huit pixels par travée dans le chenal, seize en haute mer. La mer recouvre la partie immergée du bateau et du ponton.

À bord, [le dessin](dessin.i) renouvelle la bande du mât et les lignes situées sous la plus haute vague. Chaque page dispose de 512 octets pour repérer les gouttes, les colonnes d'objets et les branches d'éclair à restaurer ailleurs. Les voiles, la pluie et les objets gardent leur ordre de dessin. Les gerbes, les ombres et les pièces utilisent un répertoire commun de groupes masqués. Les tonneaux, les récifs et les épaves ont leur propre répertoire de colonnes. Au premier plan, le clapot de 128 pixels se répète en seize décalages d’un pixel. Chaque ligne contient huit références et trois copies permettant des lectures de quatre motifs consécutifs en bout de période. Les quatre phases de texture de la mer conservent une lecture séquentielle des plans. La lecture du compteur vidéo par MOVEP permet de limiter les dernières gouttes du premier plan sans changer la simulation.

### Coût du dessin en mer

Depuis ce dossier, lancer `ruby banc_mer.rb` après la construction. Le [banc](banc_mer.rb) compare les quatre plans à un écran de référence calculé en Ruby, y compris les marges. La mesure de Pack68 isole les routines sur 68000, sans interruption ni contention. Le coût de la boucle témoin est soustrait. Les moyennes portent sur les 17 orientations près des côtes, les 15 orientations au large, 36 profils de houle près des côtes, 17 au large, les 128 phases du clapot et deux pages alternées pour les compteurs.

| Dessin | Cycles avant | Cycles après |
| --- | ---: | ---: |
| Nef près des côtes, alignée | 51 132 | 48 108 |
| Nef près des côtes, décalée de 8 pixels | 98 791 | 88 585 |
| Nef au large, alignée | 10 033 | 9 350 |
| Nef au large, décalée de 8 pixels | 18 359 | 16 102 |
| Restauration près des côtes, mât bas | 72 580 | 61 706 |
| Même restauration, mât haut | 72 580 | 72 598 |
| Ligne d’eau près des côtes | 45 717 | 43 851 |
| Ligne d’eau au large | 67 485 | 66 379 |
| Clapot au premier plan | 18 930 | 15 874 |
| Bandeau, deux premières images | 9 524 | 9 893 |
| Bandeau, moyenne sur 1 024 images | 9 478 | 2 589 |

Sur les poses décalées, le dessin traite séparément les moitiés transparentes et opaques de chaque groupe de 16 pixels. Le tampon de la vallée reçoit une table de 256 masques de quatre octets à la suite des 2 368 hauteurs. [DeplieHoule](large.i) la refait au chargement du plan. Une fois à terre, les gardiens réutilisent cette place.

Sur chaque page vidéo, la dernière hauteur du mât détermine si la restauration reprend à la ligne 16 ou 46. Dans ce dernier cas, seul le conseil de sept lignes doit être recopié plus haut, en plus des traces de pluie et de foudre. Le bandeau conserve sept valeurs par page. [NouveauBord](dessin.i) invalide les deux séries au changement de décor. Les traits sous les commandes restent actualisés à chaque image.

## Mesures sur NeoST

Sur ST PAL émulé, une trame vaut 160 256 cycles, soit 320 512 cycles disponibles par image à 25 images/s. Le premier ponton masqué demandait 32 000 octets et certaines images d'approche prenaient trois trames, soit 480 768 cycles de présentation. Le premier ponton précomposé occupait 131 200 octets. La réduction des phases redondantes de la mer économise 62 288 octets. À ce stade, le programme comprimé est passé de 284 712 à 305 312 octets. Les copies de transition se limitent ensuite aux zones du texte.

Avec la nef réduite et les premiers bonds, le programme occupait 649 604 octets en mémoire et 210 812 octets comprimés. Lors de l’ajout de la pluie, le passage aux lignes opaques sous la crête a ramené les données de 549 244 à 543 532 octets et le programme comprimé de 211 602 à 210 908 octets. Les 1 231 images comparées en émulation avaient les mêmes empreintes.

Avant le débarquement, la version avec pluie, 81 orientations, ombres et gerbes occupait 819 340 octets en mémoire et 296 536 octets comprimés. Le lissage de la nef coûte 2 294 octets de données. Le premier débarquement utilisait un ponton précomposé de 67 200 octets et neuf poses de Bram sur seize pixels de large. Avec les sauts de vague en vague, le programme occupait alors 839 338 octets hors en-tête, page de base et pile du TOS, et 319 956 octets comprimés.

Une première réduction du ponton par réemploi des groupes opaques l’a ramené à 25 832 octets. Les calques de l’écume et des ombres omettent les blocs transparents. À cette étape, la nef avait encore 81 angles et ses contours noirs tenaient dans un masque. Le clapot réutilise sa période de 256 pixels. Les 1 571 trames comparées pendant cette optimisation de la traversée avaient les mêmes empreintes.

La première intégration des poses d’origine avec copie complète de l’écran prenait trois trames par image sur la plage. À caméra fixe, chaque page restaure maintenant l’ancienne position de Bram sur 80 × 48 pixels et les cinq petites silhouettes au maximum. Le décor entier est rétabli dès que la caméra change de cote. Le rendu utilise 320 512 cycles de présentation par image dans le parcours testé.

Avant la refonte de la crique, le programme occupait 944 572 octets et sa version comprimée 522 320 octets. Avec les pontons, la cascade, le ressac et les braseros, le programme occupait 956 492 octets et sa version comprimée 559 064 octets.

Le premier affichage des indices et des objets interactifs prenait trois trames au sommet de la deuxième échelle. Les conseils sont précalculés sur un seul plan. La copie du fond passe de cinq transferts de 32 octets à quatre de 40 par ligne et les objets fermés sont intégrés au fond. La version limitée à la crique occupait 960 056 octets hors en-tête, page de base et pile du TOS. Son programme AUTO comprimé occupait 561 376 octets.

## Les vingt tableaux

Dans la première version à vingt tableaux, les 25 poses de la nef occupaient 94 354 octets, contre 307 440 auparavant. Cet espace permet de conserver la campagne entière en mémoire. Les 19 nouveaux tableaux jouables, le col et les retrouvailles occupent ensemble 248 170 octets comprimés. Avant les ajouts en mer, le programme occupait 957 978 octets en mémoire et 642 520 octets comprimés. Avec le chenal seul, il occupait 948 874 octets hors en-tête, page de base et pile du TOS, dont 653 704 octets pour la version AUTO comprimée.

Avant les archers et les nouveaux crabes, le programme occupait 963 898 octets en mémoire et 677 942 octets comprimés. Le rangement des motifs du ressac ramène les seize phases de 14 336 à 9 936 octets. La crique passe de 44 000 à 29 392 octets sur la disquette avant compression du programme. Avec les deux adversaires et les nouvelles paires de vagues, le jeu occupait 969 820 octets en mémoire et le programme AUTO comprimé 696 446 octets. Les chiffres communs au temps et au butin passent de 5 552 à 140 octets. La table de 3 440 octets des archers pointe sur 657 motifs de seize pixels. Le chargement prépare une copie en miroir de chaque motif. À l’épave, le retournement en cours de jeu coûtait une troisième trame sur le profil droit. Les deux profils précalculés tiennent dans les deux trames du départ. Avec les quatre paires de vagues, le programme passe de 969 086 à 968 908 octets en mémoire et de 693 690 à 693 672 octets comprimés. La lecture intermédiaire du joystick, le réglage de la voile et les indicateurs portent ces chiffres à 969 254 et 693 936 octets. L’amortissement en vol, les inversions et les enchaînements à terre donnent 969 436 octets en mémoire et 694 066 octets comprimés. Le rappel adapté à la houle et les chevrons portent le total à 969 966 et 694 468 octets. Avec les nouveaux profils, les quatre impulsions, la lèvre bicolore et les reflets en profondeur, le programme atteint 970 416 octets en mémoire et 695 572 octets comprimés. Après chaque dépliage de la houle, un retour vertical sépare la fin du chargement des deux premières trames de jeu. La pause illustrée et le chargement des calques de l'île sont mesurés séparément des séquences jouables. Le dernier écran reste visible pendant chaque décompression.

À chaque passage, [le chargeur](campagne.i) garde la dernière image à l’écran et emprunte 5 408 octets de la page invisible pour les tables de décompression. Il déplie une seule vue dans 32 000 octets. Chaque groupe de huit octets décrit seize pixels, transformés sur place en quatre mots de plans. Pour les salles jouables, les 187 premières lignes sont suivies du coffre ouvert et de l’arche libre. La frise inférieure est commune à la crique. À l’entrée d’une salle fixe, `PrepareSalle` compose la première vue avant le début des déplacements, puis la copie avec les empreintes des acteurs sur la seconde page. Le premier pas de jeu peut ainsi utiliser les mêmes restaurations locales que les suivants. Le jeu ne lit plus la disquette après le démarrage.

La nouvelle vue du fjord est commune au menu et à la mer. Le ponton est gravé en quatre phases séparées de quatre pixels. Les colonnes transparentes disparaissent et les répétitions verticales se partagent le même masque. La banque tient dans 8 804 octets. La réserve de 48 100 octets contient tour à tour le chenal et la crique, l'illustration, le ciel et les motifs du large, puis les tableaux à terre. Le [chargeur de houle](large.i) interpole 297 points de 16 bits espacés de huit pixels au changement de plan. Les 4 736 derniers octets de la réserve contiennent le cycle des 2 048 hauteurs et une copie des 320 premières. Les sondes et le dessin lisent directement cette table sans interpolation pendant le jeu. La banque d’eau comprimée occupe 13 298 octets. Elle est restituée pour l'accalmie et pour tout retour au menu depuis la haute mer ou les tableaux à terre.

Les reflets sont ancrés à huit endroits par paysage. Le 68000 restitue sept lignes de seize pixels à chaque emplacement avant de placer les éclats de lumière. La jauge de charge du marteau prolonge temporairement l’empreinte de Bram de huit lignes vers le haut. Son effacement suit l’alternance des deux pages. Quand Bram saisit une échelle, sa position logique s’aligne immédiatement sur les barreaux. Le dessin et son rectangle d’effacement rattrapent ensemble un quart de l’écart restant à chaque pas.

Le test part du menu, traverse la mer, gravit les trois échelles et ouvre la première grille avec les trois coquillages. Il vérifie aussi la marche, la course, la garde, la flexion, le coup de pied, le remontant, la charge et le plongeon. Au départ suivant, il enchaîne les sauts de vague en vague avant de revenir à l’allure normale puis au menu et à la démonstration. Un second parcours rejoint la porte sans ouvrir le coffre et vérifie que la grille tient. Une dernière tentative démarre au joystick et vérifie le retour au point de reprise après contact avec un crabe.

Pour compter un saut, [test.rb](test.rb) vérifie que les trois sondes passent à plus de quinze pixels de l’eau au creux de la houle. Il contrôle la phase déroulée du départ et la distance au sommet suivant. Le premier contact doit produire une gerbe en descente, avec une allure d’au moins 3,25 pixels par pas et une pente descendante confirmée par les deux sondes d’eau. Le parcours à pleine voile demande dix réceptions consécutives de ce type dans chaque tronçon côtier et deux au large. Sur ce trajet, chaque réception doit aussi donner le bonus de précision et les deux pièces, sans heurter de récif ni d’épave. Deux appels successifs doivent être séparés de deux crêtes. Sauter une paire interrompt la série.

Le parcours à pleine voile mesure aussi le dégagement au-dessus des lames, le gain de vitesse à la réception, les huit éclairs, le changement de focale, la pause sur le pont, le bris d'un tonneau et la progression du compteur. Le trajet à allure normale vérifie les quatre types de collision et la reprise de vitesse.

Avant la séparation des modes Sail et Surf, dans NeoST, avec la disquette et 1 Mio, `PARTIES=mer` mesure 275,70 s de traversée sur ST et 275,14 s sur STE. Sur l'ensemble du parcours, menus et plage compris, les 10 532 images mesurées sur ST et 10 517 sur STE tiennent les 25 images/s hors chargements. À pleine voile, `PARTIES=pilote` réussit les 79 réceptions sur ST et les 80 sur STE, sans choc et avec sept requins évités sur chaque machine.

[Le barreur](barreur.rb) pilote directement la traversée. Il lit l’état du jeu toutes les deux trames, donne une impulsion vers le haut avant chaque crête d’appel, pousse la proue vers l’avant 14 pas après le décollage près des côtes et 34 au large, puis la maintient jusqu’après la gerbe. Toutes les sondes sont relevées pendant ce pilotage, sans rejeu. Au troisième tremplin de l’orage il pique. Un état sauvé à cet instant permet de rejouer le même saut sans piqué : celui-ci doit retomber plus loin.

Le test compare la hauteur des deux vols dans chaque paire de surfs rapides sur les troisième et quatrième tremplins. Pour les paires qui restent sous le seuil du freinage et sans gain de vitesse entre les deux réceptions, le quatrième vol doit durer en moyenne au moins 120 ms de plus.

Un second barreur corrige plus tard, 26 et 44 pas après le décollage. Les deux doivent finir la traversée sans choc, éviter au moins cinq requins, enchaîner dix réceptions au phare et devant l’île, deux dans l’orage, et garder une image toutes les deux trames.

Depuis le dossier du jeu, `PARTIES=commandes ruby test.rb` vérifie les commandes au phare, y compris un second saut préparé en vol et le retour au menu avec la direction maintenue. `PARTIES=libre ruby test.rb` poursuit sur les trois plans en pilotage direct. Le test compare deux charges se terminant à la même phase de la houle. Il mesure le dégagement au-dessus de la crête suivante après un départ sur l’écume. Il contrôle la protection du bouton de départ, la charge en diagonale, la profondeur de la coque, la hauteur du bond, la marche arrière, le freinage, les sauts à l’arrêt et les touches fléchées. Les déplacements de la houle principale, du courant et de l’écume sont vérifiés par rapport au chemin parcouru et au mouvement de la caméra. Le pilote réagit aux deux conseils avec dix trames PAL (200 ms) de retard et rejoue les mêmes passages sans charger pour un arc de pièces, un récif, une épave et un requin. Sur la disquette de 720 Kio dans NeoST avec 1 Mio, le passage mesuré rapporte cinq pièces avec le saut sur les deux machines. Sans sauter, le pilote en ramasse une sur STE et aucune sur ST. Les 5 375 images contrôlées sur chaque machine durent chacune deux trames PAL, soit 25 images par seconde.

Le test du joystick rejoue deux impulsions de deux trames PAL, décalées d’une demi-image l’une par rapport à l’autre. Il vérifie la pleine voile, le lâcher du bouton, l’inversion complète de l’assiette et le retour au neutre. À la crique, deux impulsions brèves déclenchent un premier saut en diagonale puis un second préparé avant la réception. Le parcours suivant vérifie les inversions en marche et au sprint, le remontant décalé, le saut en fin de geste et l’expiration du double appui en vol.

Un [second test](test_parcours.rb) reprend le menu, débarque avec la touche 2 et franchit les vingt portes au joystick. Il contrôle le butin à chaque entrée et sortie, le passage par le col, la pose de victoire, le retour au menu et l’accès direct aux mines par la touche 3. À l’épave, le test rejoue le même tir trois fois. Bram perd un cœur debout, le bouclier intercepte la flèche et le tir passe au-dessus du casque en position accroupie. Il rejoue ensuite le coup de pied bas et l’abattement chargé face au même scarabée du premier puits.

Pour la crique, le décodage ajoute 42 trames PAL à l’accostage. La première page prend trois trames à préparer. Le chronomètre est arrêté pendant ces deux opérations. Avec les crabes du port, le premier relevé montrait dix images de trois trames à la crique, hors changement de tableau. Les décalages de marche précalculés ramènent toutes les images jouables mesurées à deux trames dès la première présentation. Le contrôle de cadence couvre 3 264 images en mer, sur le rivage et dans les menus, hors chargements. Avant la réduction à huit phases pour les obstacles, la mesure donnait 970 660 octets en mémoire et 718 390 octets comprimés.

Lors de la première intégration des poses, le parcours de contrôle avec ouverture du coffre comportait 2 608 images complètes consécutives de deux trames. La comparaison de 418 images de la plage sur ST avec les cadres d’origine, après adaptation de la palette et retournement éventuel, trouve les 392 472 pixels opaques attendus aux positions prévues. Les mesures portent sur les durées de présentation dans NeoST, sur ST sous TOS 1.04 et STE sous TOS 1.62, avec 1 Mio. Essai sur matériel physique à faire.

## Coups, rangs, mécanismes et vagues

Les [contres](contre.i), les [impacts](impact.i), les [réactions](reaction.i), les [mécanismes](mecanismes.i), les [vagues](vagues.i), la [course vers la porte](retour.i) et les [rangs](rang.i) sont des fichiers séparés, appelés depuis [plage.i](plage.i) et [campagne.i](campagne.i).

L'écran réservé par le TOS sert de seconde page vidéo. La réserve du programme diminue de 32 000 octets, ce qui rend au jeu la mémoire prise par les nouvelles règles. Le programme passe de 970 704 à 946 328 octets en mémoire et de 718 422 à 725 312 octets comprimés. Il restait alors 3 072 octets libres sur la disquette. Le bureau revient à l'identique sur ST sous TOS 1.04 et STE sous TOS 1.62.

Un crabe arrêté hors d'un multiple de quatre pixels est décalé en cours de jeu. Pour un décalage de huit pixels au plus, la rotation à droite remplace la rotation à gauche. À Windmills, avec une rafale et un crabe en charge, 27 images sur 335 prenaient trois trames. Les 350 images du même relevé en prennent désormais deux.

Le contrôleur clavier livre un octet une trame après l'appui, parfois deux. L'écart dépend de la phase au démarrage, donc de la taille du programme. Les tests mesurent l'arrivée au rivage au lieu de la fixer. Un trajet piloté manqué est rejoué deux puis quatre trames plus tard, avec les mêmes exigences, et chaque reprise est affichée. Les appuis les plus brefs du test durent deux trames au lieu d'une.

Les temps de référence des rangs viennent du parcours automatique. Il attend une accalmie à Windmills et livre les trois vagues à Deep Throne. L'équilibrage n'a pas encore été jugé manette en main. Essai sur matériel physique à faire.

## Musique

[musique.rb](musique.rb) contient les partitions, lisibles note à note, et produit les suites jouées par [musique.i](musique.i). La mer tourne en 38,4 secondes, la côte en 61,4 et les mines en 71,7. La mélodie occupe la voix B, l'accompagnement la voix A. À terre, une frappe d'un top emprunte la voix C à l'ambiance. La partie B des mines cite « La porte d'ambre », la ballade du premier Valbrume, et ouvre la musique de fin.

Le jeu avance d'un top de 40 ms après chaque présentation, quand rien d'autre n'écrit dans le YM. Pendant un décodage, la VBL prend le relais une trame sur deux. Un bruitage lève `BruitA` ou `BruitB` et garde sa voix. La partition continue dessous.

Le programme passe de 946 328 à 948 656 octets en mémoire et de 725 312 à 726 612 octets comprimés. Il reste 2 048 octets libres sur la disquette. Un top a demandé au plus 119 instructions sur douze relevés au menu, sur ST. NeoST ne donne pas leur durée en cycles. Les contrôles de cadence en mer et dans les vingt salles restent à deux trames par image.

[test_musique.rb](test_musique.rb) lit les registres du YM à chaque trame et compare hauteurs et durées aux partitions, chargements compris. Il vérifie aussi la priorité des bruitages, le silence pendant l'illustration de la tempête et la reprise. Le timbre et l'équilibre avec les bruitages restent à juger à l'oreille.

## Carapace et signal d'Eira

Dans les mines, [scarabee.i](scarabee.i) décide si un coup porté de face est renvoyé. Le coup de pied bas, le plongeon, le rebond, la parade précise, la pleine charge et les coups dans le dos passent. Le scarabée est aussi vulnérable quand il se dresse et quand il souffle. Un coup renvoyé lui fait faire demi-tour, protège Bram pendant 24 pas et rompt une charge en cours.

[eira.i](eira.i) joue trois tintements à la levée de la herse de Kingsgate, Stone Kings et Dragon Vault, à 30 pas d'écart. L'étoile est celle des impacts. La sortie n'attend pas. Aux retrouvailles, les trois coups suivent la fanfare.

Le programme passe de 948 656 à 949 116 octets en mémoire et de 726 612 à 726 972 octets comprimés. Il reste 2 048 octets libres sur la disquette. [test_scarabee.rb](test_scarabee.rb) compare les mêmes coups sur un crabe et sur un scarabée, puis vérifie les tintements et la cadence de deux trames par image. Le parcours automatique utilise désormais la botte face aux scarabées.

## Énigmes à clé

Blue Quartz et Glowcaps reprennent le principe des premiers jeux de clé et de porte : porter la clé, la poser pour prendre une échelle, échanger deux couleurs de sol au levier. [etapes.rb](etapes.rb) décrit les salles, [enigmes.i](enigmes.i) contient les règles. Une fiche de 50 octets par salle donne la clé, le levier et trois sols de couleur, tous larges de 64 pixels et alignés sur 16.

[enigmes.rb](enigmes.rb) parcourt tous les états d'une salle à chaque construction : 448 pour Blue Quartz, 480 pour Glowcaps. Il refuse une salle sans solution, avec un cul-de-sac, ou dont le levier et la pose de la clé peuvent être évités. Le modèle suppose les sauts possibles entre paliers. [test_parcours.rb](test_parcours.rb) joue donc les deux solutions au joystick et [test_enigmes.rb](test_enigmes.rb) vérifie chaque règle, sur ST et STE émulés.

Le feu qui pose la clé n'arme aucun coup avant d'être relâché. Les temps de référence des rangs viennent là encore du parcours automatique, pas d'une partie manette en main.

## Fonds repeints

Les dix-neuf salles après Coral Cove venaient de petites vignettes réunies sur deux planches. Chacune a maintenant sa propre illustration dans art/salles, voir [les briefs](art/SALLES.md). [encres.rb](encres.rb) choisit ses encres : le noir, l'or, le cuir et le rouge restent communs, l'acier de Bram varie d'un niveau au plus par composante et quatre encres sont libres. La palette de Twin Falls est arrêtée à la main, le calcul y perdait les verts.

[paysage.rb](paysage.rb) fond deux encres voisines par un damier dans les dégradés doux et laisse les arêtes franches. Une trame plus contrastée partout ajoutait 23 Ko et dépassait la disquette. Seule l'aurore d'Ice Bridge l'utilise. L'accentuation des contours est réduite de moitié, les images étant plus nettes au départ.

Avec les énigmes, le programme passe de 949 116 à 950 792 octets en mémoire et de 726 972 à 726 538 octets comprimés. Il reste 2 048 octets libres sur la disquette. Aucun cycle n'est ajouté au jeu par les fonds : le format des vues et leur décodage sont inchangés.

## La mer en leçons

La traversée dure environ trois minutes en surf et un peu moins de cinq minutes au bouton seul. Chaque plan compte sept leçons de 2 048 unités. La table `Lecons` de [chenal.i](chenal.i) donne pour chacune un jeu d’obstacles et un conseil, la table `Houles` de [large.i](large.i) l’amplitude des vagues aux huit repères du plan, avec un raccord linéaire.

| Plan | Progression |
| --- | --- |
| Phare | Trois leçons sans danger sur petite houle, une de tonneaux, une de récifs, deux avec épaves. L’amplitude va de 100 à 256. |
| Large | Une première série monte à 256, un répit redescend à 120, une seconde série reste au plus haut. |
| Île | Une leçon calme, une avec des requins isolés, une de meutes, deux où tout se mêle, une de récifs et d’épaves, une dernière libre. |

Le requin occupe l’emplacement des récifs. Sa borne recule d’une unité par pas : il part 44 unités plus loin pour croiser la nef dans le creux, sous l’arc du saut. L’aileron se change en gueule ouverte à 236 pixels du bord gauche. Une morsure retire cinq pièces et la moitié de l’allure, un passage par-dessus en rapporte trois.

Sous voile, une impulsion vers le haut arme le prochain saut. Il faut relâcher la direction entre deux appels, même en gardant le feu enfoncé. L’équilibrage vient des barreurs automatiques et n’a pas encore été jugé manette en main.

La table des prises garde 64 octets. Elle tourne et efface les prises à 32 vagues de la nef. La pluie plafonne à 45 gouttes tant qu’un obstacle peut entrer dans le champ : à 59, une image prenait trois trames près de la dernière épave dans deux traversées sur sept. Aucune image en retard ensuite sur les huit traversées relevées.

Les fonds du titre, de la mer, de la crique et du col sont repeints, voir [les briefs](art/README.md). La banque des obstacles passe à 39 480 octets avec les deux poses du requin, adressée en déplacements signés depuis son milieu. Le programme passe de 950 792 à 968 244 octets en mémoire et de 726 538 à 726 648 octets comprimés. Il reste 2 048 octets libres sur la disquette.

## Trois parties sur une disquette

La mer et les salles forment un programme, [la montée](montee/MONTEE.md) un second. Ensemble ils ne tiendraient pas dans 1 Mo. [lanceur.s](lanceur.s) les enchaîne et garde les totaux. [colis.rb](colis.rb) range chaque octet de même poids côte à côte avant ZX0 et n'écrit qu'une fois les dessins de Bram.

| Fichier | Octets |
| --- | ---: |
| `SEA.PAK` | 474 676 |
| `BRAM.PAK` | 142 050 |
| `CLIMB.PAK` | 80 128 |

Le programme de la mer et des salles occupe désormais 957 180 octets en mémoire, hors page de base et pile du TOS. Les 10 117 premiers motifs de Bram sont opaques. Les deux moteurs reconnaissent ces motifs à leur indice et ne stockent que les masques de contour. Les quatre poses du gardien actif occupent 6 400 octets après les profils de l'archer dans le tampon de mer. En mer et dans la tour, la pause conserve sept lignes sous le texte dans 1 120 octets. À terre, elle réutilise les 6 560 octets de la fenêtre des défis pour afficher aussi le temps de la salle et le seuil de l’étoile. Le lanceur garde les six records, le dernier point de reprise, les étoiles et les records des défis jusqu’au retour au TOS. À la lecture des paquets, chaque marque de la jauge correspond à un bloc de 64 Kio au maximum. Le premier bloc inclut les 28 octets d’en-tête pour que les lectures suivantes commencent en début de secteur.

Il reste 26 624 octets sur la disquette de 720 Kio. Le lanceur sur disquette passe de 2 226 à 2 376 octets et conserve sa réserve de 1 334 octets. Le premier acte passe de 956 726 à 956 856 octets en RAM. Les 1 672 octets de code supplémentaires sont en grande partie compensés par 1 536 octets de données et six octets de variables en moins. À ce stade, seul `SEA.PAK` grossit, de 47 octets. Le pilotage direct ajoute ensuite 514 octets de code et deux octets de variables, avec 78 octets de données en moins. Le premier acte atteint alors 957 294 octets et le paquet gagne 220 octets. Le cadrage mobile et la commande de saut au bouton ajoutent 1 794 octets en RAM, dont 1 024 pour les masques de huit pixels, et 1 039 octets sur disque.

Le passage de 12 800 à 10 696 octets pour le clapot élimine le remplissage en fin de banque. Le tampon des embruns s'arrête au début des hauteurs. Avec la charge, le nouveau cadrage, les conseils, le cache du bandeau et les dessins de Bram régénérés, le premier acte passe de 959 088 à 956 152 octets. Le code diminue de 264 octets, les données augmentent de 444 et les réserves diminuent de 3 116. Le paquet de la mer passe de 474 473 à 474 676 octets. Les trois paquets tiennent toujours dans les mêmes blocs de la disquette au total. La séparation des commandes Sail et Surf, la caméra et le plané ajoutent ensuite 458 octets de code, 346 de données et 8 de variables. Le paquet atteint 475 157 octets (+481). La parade directionnelle des flèches et ses indications ajoutent 216 octets au texte et 132 octets au paquet, qui atteint 475 289 octets. La réserve sur disquette reste identique.

### Passage entre programmes

Le lanceur demande un bloc à GEMDOS avec `Pexec 5` et conserve sa page de base initiale de 256 octets. Le bloc appartient au lanceur entre les appels à `Pexec 4`. À chaque départ il restaure la page, renseigne les sections et remet la réserve de l’enfant à zéro, sans dépasser le dernier mot. Il libère le bloc et l’environnement au retour au bureau.

Les 226 552 octets de dessins restent en mémoire. Ils commencent à 630 840 octets de la base du texte dans la mer, à 230 036 dans la tour. À l’aller, le paquet de la tour se déplie sous les dessins avant leur déplacement. Au retour, le lanceur les range provisoirement en haut du bloc. La copie par groupes de huit longs avance vers les adresses croissantes, ce qui permet de redescendre les dessins même si les deux plages se chevauchent. Le générateur vérifie les tailles et les décalages. Les fiches de 28 octets font partie du lanceur pour détecter les versions incompatibles avant décompression.

Si le bloc offre au moins 1 826 248 octets après la page de base, le lanceur place deux copies des programmes relogés après les 957 180 octets de jeu. Ces copies occupent 860 876 octets au total et laissent au moins 8 Kio pour la pile. Les copies restent intactes pendant le jeu. Au retour dans un programme déjà lancé, aucune lecture ni décompression n'est nécessaire. La première jauge compte onze marques. Sans cache, les suivantes en comptent deux pour la tour et huit pour la mer. La jauge disparaît quand les données sont déjà en mémoire.

## Ressorts, tapis et écu

[rouages.i](rouages.i) gère les ressorts et les tapis. `RESSORTS` et `TAPIS` dans [etapes.rb](etapes.rb) donnent leur place, la hauteur du lancer et le sens. Un tapis ajoute 12/16 de pixel par pas à la vitesse de Bram. Celui de The Winch poussait d'abord vers le vide, là où patrouille un scarabée. Il porte maintenant vers l'échelle.

Feu tenu puis une direction lève l'écu de ce côté, comme dans le premier Valbrume. Le marteau part donc au relâchement du feu, ou au bout de la charge. Trois feux de suite enchaînent marteau, revers et abattement. Pendant la fenêtre de la parade précise, Bram tient sa place : reculer le mettait hors de portée du coup à renvoyer.

Haut et feu lancent la clé sur le sol du dessus. [enigmes.rb](enigmes.rb) compte ce geste dans sa preuve. Blue Quartz a dû changer de couleurs : l'ancien plan se terminait sans toucher au levier.

Dans [gestes.i](gestes.i), la commande retenue pendant les quatorze derniers pas d’une frappe conserve le bouton et les quatre directions. Un saut demandé en fin de geste ou une blessure annule le coup en attente. À partir du pas 25 du marteau, une garde peut interrompre le retour du bras. Les poses de contact restent entières.

Bas sur un écu déjà levé joue les huit images du retrait. Le déplacement reprend le contrôle des appuis de la fente. Bram recule de trois, deux puis un pixel par pas pendant quatre pas à chaque vitesse, puis se cale sur place. L’écu protège de face sans relancer la parade précise. Bas et feu ensemble gardent la botte. Si l’écu ou la carapace repousse un contact à moins de quinze pixels, [plage.i](plage.i) vérifie la protection obtenue avant de traiter la collision du corps. Le même contact ne peut donc plus blesser Bram après avoir été repoussé.

Un archer touché tombe de son palier et ne revient plus avant la prochaine entrée. Les crabes et les scarabées simplement étourdis clignotent pendant les 24 derniers pas de leurs quatre secondes de retrait. À la fin du délai, ils restent inoffensifs tant que Bram est à 24 pixels ou moins de leur axe et que ses pieds se trouvent entre 24 pixels au-dessus et 12 pixels au-dessous des leurs. Cela lui laisse finir une réception. Les vagues de Deep Throne gardent leur calendrier. Un coup chargé, un second coup sur une carapace retournée ou l’effondrement des rondins sous le crabe de Shipwreck les éliminent pour la salle.

## Bram à l'échelle

[plage.i](plage.i) accepte une prise à neuf pixels de l’axe, portée à quatorze au sol si l’élan rapproche Bram de l’échelle. Le raccord visuel résorbe l’écart sans décaler les contacts. En chute, il faut un nouvel appui droit vers le haut et les pieds à hauteur des barreaux. Le saut de bord reste prioritaire, tout comme le saut anticipé dans les huit derniers pixels avant le sol. Les diagonales et Espace permettent de sauter sans agripper l’échelle.

Sur un barreau, feu ou Espace emprunte le même départ de saut qu’au sol. Bas fait descendre d’un pixel par pas, bas avec feu de trois. Seule la sortie par le haut en grimpant fixe le point de reprise. La frise affiche **CHECKPOINT** pendant le répit au sommet. [test_salles.rb](test_salles.rb) vérifie aussi le freinage sur un barreau et la réception après un saut anticipé.

Pour ajuster un saut, [mecanismes.i](mecanismes.i) applique à la marche accroupie le contrôle des bords utilisé sur la glace. L’élan s’annule avant de sortir du tronçon. Les tapis et le courant gardent leur effet et une planche qui cède laisse toujours tomber Bram.

Sur la deuxième échelle de la crique, la première version avec consigne de saut demandait trois trames pour cinq images sur ST. [gestes.i](gestes.i) garde maintenant l’adresse du dernier texte fixe sur chaque page, soit huit octets de réserve. Le manche reste animé. Un changement de texte, une jauge ou une direction calculée impose de recomposer la bande. Pour les sept lignes de 40 longs, l’effacement seul passe de 8 534 à 3 512 cycles théoriques sur 68000, boucles comprises et hors interruptions.

Avec cette modification, le programme passe de 956 506 à 956 594 octets et `SEA.PAK` de 473 118 à 473 114 octets. En amorçant la montée aux pas 60 et 310, NeoST affiche les 40 images complètes de chaque mesure en deux trames chacune sur ST et STE, soit 25 images par seconde. Sur la troisième échelle, deux sauts rapprochés amenaient les pieds à la ligne 55 sur ST. La limite haute de la caméra les garde à la ligne 72 sur les deux machines.

Dans les salles fixes, [plage.i](plage.i) réserve aussi un mot par page pour les cœurs, le butin et la clé. Quand rien ne change, le jeu évite les deux boucles de copie, soit 2 816 cycles théoriques hors préparation. À Windmills, la mesure de 540 trames présentait une image de trois trames au pas 212 de la manche à air sur ST. La même séquence passe sans retard après ce changement. Après le réveil différé des patrouilles et avant la refonte du dessin de Bram, le programme occupait 956 726 octets et le paquet 473 167 octets.

[echelle.js](echelle.js) dessine Bram de dos sur le squelette des animations hybrides. Le bassin porte le torse, qui porte la tête, le marteau et les épaules. Les bras et les jambes rejoignent leurs prises par cinématique inverse : une main et la botte opposée tiennent leur barreau pendant que le corps monte de seize pixels, puis passent au suivant. [bram.rb](bram.rb) met ces poses à la place de celles du premier jeu, qui montrait un Bram de profil. Les poses du premier jeu ne changent pas.

Le cycle de 32 pixels compte huit dessins. Seize auraient ajouté environ 5 Ko et dépassé le budget mémoire de l’époque. Lors de leur introduction, les huit poses portaient le programme à 966 788 octets. Il restait alors 3 028 octets sur ST et 2 960 sur STE dans NeoST. Vu de dos, Bram n'est jamais retourné à l'échelle : le miroir coûtait environ 30 000 cycles de plus et donnait des images de trois trames dans la crique.

## Aides et défis

[pilotage.i](pilotage.i) compare le premier contact après le vol à la fenêtre de réception de la vague suivante. Les messages TOO EARLY et TOO LATE donnent le sens de la correction. L’appel est annoncé 45 pas à l’avance. La cinquième réussite consécutive dore le sillage. À la dixième, la vitesse cible augmente pendant 24 pas. Le bilan à quai reste 180 pas à l’écran, avec le pourcentage de surfs réussis, les chocs et la meilleure série de cette traversée.

À terre, [gestes.i](gestes.i) anime le manche et le bouton sur la frise. Les signaux de combat et d’Eira restent prioritaires. [salles.i](salles.i) gère les deux sols fragiles, la cascade, le barrage d’os, l’éclairage, la vanne, la statue, les pilons et les flammes. Le sol manquant est désigné par l’adresse du tronçon pour ne jamais effacer les autres appuis de même hauteur. Les pilons suivent les compteurs des plaques de la forge.

[cap.i](cap.i) indique la position d’un objectif sur la frise après 100 pas de repos au sol ou sur demande avec H. La distance verticale compte double dans le choix du trésor. Le calcul reprend les coordonnées courantes des trésors, y compris celle de la clé déplacée. Le coffre de Bone Reef attend le coquillage du haut. Dans les deux énigmes, les gemmes passent avant la clé. Les alertes et les vagues gardent la priorité. Au retour dans la crique, la même initialisation que dans les salles fixes retire toute clé, tout tapis et tout ressort de la salle précédente.

Après une chute ou la perte du dernier cœur, un nouvel appui à partir du huitième pas rend la main sans attendre la fin des 32 pas de récupération. Un appui maintenu pendant la chute ne raccourcit pas ce délai. Les 70 pas de protection et le coût du choc restent les mêmes. Après un choc ordinaire au sol, les six derniers pas acceptent un saut en avance.

[gardiens.i](gardiens.i) distingue l’annonce, la trajectoire, l’ouverture du cœur et le recul. La pince et le rocher demandent de revenir sur la plateforme précédente. Une parade précise renvoie le projectile vers le cœur. Le dernier assaut enchaîne deux vagues au port, un tir haut et une vague basse dans la mine.

La frise utilise les positions du jeu. Avant le tir d’un gardien, les pas de préparation restants comptent pour trois pixels chacun. La consigne de saut arrive à 68 pixels du centre de Bram. Le premier et le second tir ont chacun leur signal. Pour les archers, [archers.i](archers.i) calcule le délai jusqu’au bord de la zone de contact à partir de la vitesse de 44 seizièmes de pixel par pas, en ajoutant la fin de la visée si nécessaire. Sur la jauge de 48 pixels, un pixel doré représente un pas avant la réaction et un pixel ivoire deux pas pendant l’ouverture du cœur. Le dessin ne change ni les trajectoires ni les collisions.

[defis.i](defis.i) conserve les étoiles dans un octet par salle. Elles récompensent la sortie avec les trois trésors, le parcours sans choc et le temps de référence. La table `TempsEtoile` du menu et du bilan vise 10 % de marge sur les trajets de référence rejoués dans NeoST, avec arrondi à la demi-seconde supérieure. Les temps varient selon les combats. Lors du dernier contrôle, le pilote a franchi Kingsgate en 27,92 s sur ST et 28,42 s sur STE pour un objectif de 30 s. Les anciens objectifs plus généreux sont conservés. `RangReperes` reste réservé au calcul des points de l’aventure. Le mode chronométré conserve le meilleur temps de chaque salle. Les deux gardiens ont un chrono commun et le parcours expert a son propre score. Au bilan, Feu recommence le défi et Bas ramène à la sélection. Le score du voyage et sa reprise sont sauvegardés une seule fois à l’entrée du défi et restaurés à la sortie, y compris après plusieurs essais. [test_salles.rb](test_salles.rb) partage le démarrage du test du scarabée.

## Reconstruction des banques

Depuis la racine, `make valbrume-ii` réassemble les deux programmes, le lanceur et la disquette. [fabrique.rb](fabrique.rb) contrôle séparément les décors, les poses de Bram et la tour. Chaque lot dépend du contenu des sources et des images, des options et des versions des outils. Le cache vérifie aussi chaque fichier produit. Un lot manquant ou modifié est régénéré dans un dossier temporaire avant de remplacer les fichiers du lot précédent. `make FORCE=1 valbrume-ii` force les trois générations. Les flux déjà comprimés par [colis.rb](colis.rb) restent indexés par le contenu à comprimer.

Sur le Mac de développement, une reconstruction sans modification, avec les flux ZX0 déjà présents, prenait 71,85 s. Deux nouvelles mesures donnent 2,37 et 2,55 s. La première construction depuis un dossier vide a pris 237,67 s, compression comprise. Les deux programmes, les deux variantes du lanceur et les trois paquets sont identiques octet pour octet entre construction complète et incrémentale. Ces temps dépendent de la charge de la machine hôte.

## Dessin et reprise des salles

[bram.i](bram.i) avance toujours de gauche à droite sur la page, par pas alternés de un et sept octets. Quand Bram se retourne, les motifs de chaque rangée sont lus en sens inverse. La table de couverture étend le masque sur les quatre plans. Un bloc transparent est sauté. Un bloc opaque aligné ne demande aucune lecture du fond.

[banc_bram.rb](banc_bram.rb) compare les 576 poses dans les deux sens et aux seize décalages sur un fond à quatre plans. Depuis ce dossier, lancer `ruby banc_bram.rb` après la construction, avec le programme `probe` de Pack68 installé. Moyennes en cycles 68000, hors interruptions et arbitrage mémoire, après déduction de la boucle témoin.

| Dessin | Avant | Après |
| --- | ---: | ---: |
| Aligné à droite | 72 503 | 41 617 |
| Aligné à gauche | 97 262 | 65 785 |
| Décalé de sept pixels à droite | 90 867 | 72 704 |
| Décalé de sept pixels à gauche | 115 728 | 96 998 |
| Ensemble des 18 432 dessins | 98 180 | 77 798 |

Après la régénération des dessins de Bram avec 10 117 motifs opaques, le même banc contrôle les 18 432 dessins en 77 845 cycles par pose en moyenne.

Sur ST et STE dans NeoST, une séquence de 384 trames PAL par salle alterne course, sauts, attaques et garde. Le relevé par changement de page comptait six images de trois trames au lieu de deux par machine. Désormais les 3 820 images complètes de chaque relevé durent deux trames. Pour rejouer la séquence depuis la disquette, lancer `CADENCE=1 ruby test_rang.rb` dans le dossier du jeu.

À l’accostage, les deux pages portent déjà le ciel de l’île. [dessin.i](dessin.i) efface les traces des acteurs et renouvelle les compteurs et le bilan. Les deux premières images du bilan passent de trois à deux trames chacune sur ST dans NeoST.

[campagne.i](campagne.i) réutilise 4 Kio de la page invisible après le décodage pour préparer les quatre positions de chaque paire de couleurs. Sur le 68000 du banc Pack68, la première optimisation de la conversion de 30 816 octets avait ramené son coût de 1 949 144 à 1 563 128 cycles. [NgPairs](../../sdk/asm/common/pairs.i) en mode large le ramène à 1 527 994 cycles, préparation incluse, soit de 154 à 158 Kio/s à 8 MHz. Pour 32 000 octets, le coût passe de 1 622 032 à 1 584 530 cycles. Les vingt décors correspondent à la référence planaire.

Ces mesures isolent la conversion, sans interruptions ni contention. Le saut final vers NgPairs évite une adresse de retour supplémentaire. La pile augmente de 12 octets pour A3 à A5. Sur la version comparée, MER.PRG passe de 857 583 à 857 573 octets, BSS inchangée. SEA.PAK passe de 473 434 à 473 445 octets après ZX0, soit toujours 925 secteurs.

**P puis R** conserve le paysage et les dessins des ennemis tant que la salle reste active. Les acteurs, les objets et les deux pages sont reconstruits. Dans les énigmes, les sols repartent du fond nu conservé lors de la première visite. Revenir depuis la mer ou le menu impose de déplier le décor.

Sur les vingt tableaux, la durée moyenne entre la demande à la frontière d’un pas et le premier appel de `PasPlage` passe de 47,7 à 44,6 trames à la première entrée et à 5,05 trames lors d’une reprise (ST et STE, 50 Hz). [test_rang.rb](test_rang.rb) vérifie séparément le délai au clavier, du relâchement de R au premier pas, et compare le contenu de la réserve graphique. [test_enigmes.rb](test_enigmes.rb) demande aussi la reprise après inversion des sols.

## Durées de chargement

[test_passage.rb](test_passage.rb) mesure dans NeoST à 50 Hz le temps écoulé jusqu’à la prise du vecteur vertical par chaque programme. La sonde relève le vecteur toutes les 25 trames, soit une précision de 0,5 s. Le premier titre inclut le démarrage du TOS. L’entrée dans la tour compte aussi, pour les deux versions, les 60 trames précédant la capture du chargement. L’ancienne mesure les omettait.

La comparaison part de la version qui conserve déjà Bram entre les deux actes. Les chiffres ci-dessous viennent de NeoST. Il reste à les confirmer sur matériel réel.

| Configuration | Premier titre avant → après | Première montée avant → après | Retour au titre avant → après | Reprise au seuil après |
| --- | ---: | ---: | ---: | ---: |
| ST, TOS 1.04, disquette, 1 Mio | 71,5 → 70,5 s | 15,7 → 15,2 s | 51 → 50 s | 16,5 s |
| STE, TOS 1.62, disquette, 1 Mio | 81,5 → 80,5 s | 15,7 → 15,2 s | 51 → 50 s | 16,5 s |
| ST, TOS 1.04, disque dur GEMDOS, 2 Mio | 47,5 → 46 s | 6,7 → 6,2 s | 1,5 → 1,5 s | 5 s |
| STE, TOS 1.62, disque dur GEMDOS, 2 Mio | 38 → 36 s | 6,7 → 6,2 s | 1,5 → 1,5 s | 5 s |

Entre la version précédant la charge et la première version avec charge, les deux titres sur disquette passent de 70 et 80 secondes à 70,5 et 80,5. La montée passe de 15,7 à 15,2 secondes. L'écart de 0,5 seconde correspond à l'intervalle de sondage.

Le [lecteur ZX0](zx0.i) traite deux paires de bits par tour de boucle et copie les longues plages littérales par seize octets. Sur le 68000 du [banc de Pack68](../../tools/pack68/probe.cpp), la lecture des trois paquets passe de 65 358 014 à 50 698 286 cycles, soit de 130 à 168 Kio dépliés par seconde à 8 MHz. Le banc mesure le décodage seul. Au premier lancement, seuls les paquets de la mer et de Bram sont lus.

Sur disquette, l’entrée dans la tour lit 80 128 octets et le retour 475 289 octets. Sur disque dur avec les deux programmes en mémoire, le retour ne relit aucun paquet. Le [redémarrage local de la tour](montee/MONTEE.md#mesures) dure 0,16 s avant la première neige et 3,44 s après, sur les quatre configurations.

Le test compare les animations de Bram après chaque changement de programme, puis le décor et les motifs en miroir après une nouvelle ascension. Il vérifie aussi la reprise à la porte du neuvième étage, la pénalité de 75 points pour un rappel, le déverrouillage des défis et le retour au bureau.

Le test sur disque dur lance `VAL2.PRG`. Sous TOS 1.62 dans NeoST, l’option `--auto VALBRUM2.PRG` provoque un arrêt du processeur au retour au bureau, même si on quitte dès le titre. Avec le même exécutable sous le nom court, le bureau revient sur ST et STE. La construction fournit les deux noms et le test compare leurs octets.

Le menu local de la tour évite ces lectures pour un rappel ou une nouvelle tentative. Le lancement depuis le bureau GEM laisse moins de mémoire au jeu que le démarrage par AUTO. Le lanceur vérifie la place disponible avant de déplier les paquets.
