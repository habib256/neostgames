# Valbrume — Le raid des gobelins

**The Goblin Raid 1.1** tient sur une disquette de 720 Kio pour ST et STE couleur avec 1 Mio. Depuis la racine, `make valbrume-i` génère `out/Continent.st` et sa copie `out/Raid.st` dans le dossier du jeu. `make play-valbrume` démarre une copie de la version publiée. Le TOS détermine la fréquence vidéo. Les entrées et les actions suivent les tops à 50 ou 60 Hz.

Voir [le guide du jeu](SERMENTS.md) pour les commandes, les modes, les runes et la sauvegarde. Les sections historiques sur les autres actes et leurs mesures restent disponibles pour les anciennes versions.

## Version RC29

Le chantier, la fonderie, la grotte et le phare ont des trajets raccourcis. Le marché conserve ses trois tonneaux consécutifs. Le premier renvoi par vague vaut 400 points et retire un point de vie au premier combattant de mêlée qui en possède au moins deux. Le [rang de sortie](SERMENTS.md#décrocher-le-rang-s) récompense aussi les détours sans blessure. Les compteurs de technique sont restaurés à la reprise de la vague pour éviter de créditer deux fois le même exploit.

## Apprentissage et poursuites en développement

Le [banc de maîtrise](raid/maitrise.rb) rejoue le remontant pendant l’armé du premier sabreur de la troisième vague, la parade haute de la deuxième, la charge de la quatrième et la chute au bord du pont. La chute réutilise la fin de la cabriole. Le score de KO n’est versé qu’une fois, même si le coup initial a déjà vaincu l’adversaire.

Les tables gardent cinq entrées par lieu. Le jeu compte les vagues réellement jouées pour la progression et ramène les vagues parfaites sur cinq pour les rangs. Sur les parcours à plusieurs objets qui se terminent par une pièce au sol, la course au sol permet de passer sans combat. Le voleur du marché et les interceptions de sentinelle ont été retirés à la RC30 : la côte n’offre plus qu’un chemin, le parcours puis la patrouille. Le répit, le soin et le décompte des passages parfaits restent communs.

Le treuil du chantier lève le crochet de 21 pixels en 128 tops aller-retour. Le foyer de la fonderie est actif 80 tops et refroidit pendant 48 tops, dont huit avec des braises. Les pièges laissés derrière Bram utilisent la même horloge pour le dessin et les collisions. Le freinage sur glace passe par les limites de déplacement habituelles.

## Raccourcis et ruptures de garde

Les [six raccourcis](raid/asm/breche.i) s’ouvrent sur le chemin de 10 des 23 patrouilles. La marche à droite reste la seule façon de lancer la vague. Un ouvrage forcé termine le passage courant et appelle la même patrouille avec un avantage local. Le [guide](SERMENTS.md#forcer-le-passage) détaille les effets. Le numéro de quartier reste en mémoire pendant les reprises de ce combat. Le choix de la vague suivante le remet à zéro.

La troisième touche ordinaire conserve ses dégâts et son interruption. Seuls la rune Storm et un coup chargé de foudre dessinent un éclair de série. Hors roi, la valeur d’un impact dépend des dégâts après le bonus et avant la soustraction des points de vie. Le premier désarmement d’une rondache peut rapporter sa prime même après une interruption sur la même cible. Le sort de zone et la bombe renvoyée conservent leur barème.

## Les champs en mode récit

La première fiole porte un chevron vers le sol. La deuxième rencontre commence à gauche et laisse 122 tops avant le départ du second gobelin à droite. Les deux suivants arrivent par la droite à 24 tops d’intervalle, assez près pour se heurter sur un remontant. À la quatrième rencontre, la paire laisse le temps de charger un coup pour les projeter. Au dernier duel, le vétéran lève sa rondache après deux estocs rapprochés en Normal et Hard. Aucun de ces gestes n’est obligatoire. Le départ vers la droite reste à la main du joueur.

## Lumière et combats de la vallée

Les [quinze formations](raid/asm/vallee.i) du récit règlent chaque entrée par côté, délai, vie et premier geste. Le joueur appelle toujours la vague suivante en avançant à droite. Les deux assauts des ponts sont espacés de 132 tops. Le premier garde de la ville permet de tester une rupture de garde en duel.

La [planche des trois lointains](raid/art/clairiere.png) a été créée avec imagegen pour cet épisode. Le [convertisseur](raid/generators/panorama.rb) utilise la première lumière du lieu pour choisir les pixels. Les indices 3 à 5 changent aux vagues 3 et 5. Les quatre séries de trois lumières occupent 72 octets. L’encre 15 reste disponible pour les effets.

Le marin passe de huit à quatorze poses. Les quatre pas suivent la distance parcourue. Les appuis et les attaques utilisent respectivement quatre et deux décalages par sens. Les 108 entrées du port occupent 432 des 480 octets de l’index. Les masques prennent 36 700 octets et laissent sa place au navire de 14 960 octets.

## Le matin du raid

Bram et la princesse Eira doivent se marier au crépuscule. À la forge,
ils ont une façon bien à eux de se dire « je suis là ». Trois petits coups
de marteau suffisent, même quand le feu couvre leurs voix.

Le matin des noces, Bram ouvre la porte de son moulin et rejoint Eira.
Au-delà des blés et des sapins, le soleil éclaire les tours de Valbrume
dans la brume. La mer se devine derrière la ville. Eira lève le poignet
et frappe trois fois ses bracelets. Le gros plan reprend son visage
de l’écran de titre. Une étoile marque le contact à chaque tintement.
Trois cœurs se posent entre les amoureux avant l’arrivée de la patrouille.

Les [dessins d’Eira](animations/hybrid/eira-cels.js) donnent le visage, les
mains et les plis de la robe. Le [squelette](animations/hybrid/eira.js)
articule les bras et la tresse. Le générateur vérifie les longueurs des
membres, la position des pieds et le contact des bracelets à chaque cycle.
Une silhouette distincte répond au loin sur le bateau.

Deux gobelins renversent Bram. Ils passent la corde autour d’Eira,
serrent le nœud, lui attachent les chevilles et la soulèvent ensemble
pour l’emporter sur leurs épaules. Deux traînards s'arrêtent pour se
moquer du nain et vendent la mèche. Le roi a besoin du talent de
forgeronne d'Eira pour équiper son armée. Lorsque Bram se relève,
les deux bavards détalent à travers les champs en direction de Valbrume.

La disquette et le lancement rapide `raid/dev.sh` jouent le prologue
une seule fois. Feu ou Ctrl passe au titre. Relâcher puis appuyer de
nouveau pour ouvrir le menu. [Voir le signal d’Eira dans NeoST](../../docs/valbrume-rc16.png).

Les 424 poses défilent à quatre tops par pose, puis cinq pendant la
poursuite de Bram. Le prologue dure 35,20 secondes à 50 Hz ou 29,33
secondes à 60 Hz. Le décor, le médaillon et les listes de
dessin occupent provisoirement les décalages du village, des berges et
des arches. Pendant le film, les deux dernières pages vidéo accueillent
les listes. Le dictionnaire des masques est commun à toutes les poses.
À la fin du film ou en cas de passage anticipé, le 68000 charge VAL.PAK,
lit les quartiers à la fin de PORT.PAK et génère les décalages avant d’afficher le titre. Le binaire de
développement `out/AVENTURE.PRG` suit ce parcours, tandis que
`out/RAID.PRG` garde l’entrée directe au titre pour les bancs de mesure.

## Du menu au titre

Sur l’accueil du menu, **Quit** réglé sur **Title** ou **Échap** réaffiche le
titre sans rejouer le prologue. Dans **Options**, Échap referme seulement la page.
En arène, Échap revient sur la ligne **Arena** du menu. Depuis les quais, le jeu relit les décors de la vallée et
conserve le niveau choisi, les niveaux ouverts et les réglages. Après une
partie, le jeu peut relire les deux banques pour réinstaller les images de
la visite dans les pages vidéo libérées. Pendant la boucle, les onze plans
sont accessibles en mémoire.

## Choisir la difficulté

Au titre, **Feu**, **Ctrl** ou **Entrée** ouvre le menu. Haut et bas déplacent le curseur. Sur **Play**, gauche et droite sélectionnent un niveau débloqué et Feu lance la partie. La difficulté se règle dans **Options**. Pour un combat sans enjeu, choisir **Arena**.

| Mode | Soins entre les vagues | Parade précise (écu et contre) | Protection après blessure | Vie devant le roi et le capitaine |
| --- | --- | --- | --- | --- |
| EASY | 1 gemme | 6 tops | 0,84 s | 6 PV |
| NORMAL (par défaut) | Aucun | 4 tops | 0,60 s | 5 PV |
| HARD | Aucun | 3 tops | 0,48 s | 4 PV |

Un top PAL dure 20 ms. Les soins respectent le maximum de chaque difficulté. Un cœur du bandeau vaut toujours un point de vie.

Depuis la RC30 les trois niveaux sont décalés d’un cran, parce que le jeu était trop simple. L’ancien Normal est devenu **Easy**, l’ancien Hard est devenu **Normal**, et **Hard** est un niveau neuf. L’ancien Easy (huit points, deux gemmes de soin, reprise au boss) n’existe plus. Les codes du profil ne bougent pas (`Normal equ 0`, `Difficile equ 1`, `Facile equ 2` dans raid/asm/campagne.i) : seuls les libellés et les valeurs du troisième changent, et un profil enregistré en Normal avant la RC30 s’affiche Easy. Une partie neuve démarre au second code (`DifficulteDepart`). Les essais rejoués assemblent avec `-DDifficulteDepart=0` et restent calés sur le premier niveau.

| Réglage | Easy | Normal | Hard |
| --- | --- | --- | --- |
| Fiole rouge | 1 point | 2 points | 2 points |
| Mèche de la bombe | 80 tops | 64 tops | 56 tops |
| Recharge de l’archer | 108 tops | 88 tops | 76 tops |
| Recharge de l’artificier | 150 tops | 128 tops | 112 tops |
| Consignes de piste | Jusqu’à la première réussite | Aucune | Aucune |
| Réserve du duel du roi | Deux gemmes | Aucune | Aucune |
| Qui lève une garde | Le vétéran des ponts et de la ville, le capitaine | Le premier sabre de chaque rencontre, vallée et côte | Le même |
| Quand la garde monte | Au deuxième estoc rapproché | Au deuxième estoc rapproché | Dès le premier estoc |

**Les adversaires parent davantage.** En Easy, seuls le vétéran et le capitaine lèvent une garde. En Normal et en Hard, le premier sabre de chaque rencontre le fait aussi (`ObserveBram`, raid/asm/maitrise.i) : gobelin à rondache dans la vallée, marin lame en travers sur la côte. Le lancier n’a pas de rondache et le capitaine garde sa seconde garde. La garde arrête un estoc de face. Dans la vallée elle est suivie d’un coup lourd. Pour passer : coup de pied bas, remontant, charge, coup plongeant ou attaque de dos.
Une partie commence avec trois reprises en plus de la jauge courante. Une reprise restaure le score et les cristaux de l'entrée dans la vague ou dans le duel. L'épuisement des reprises suivi d'un nouveau KO déclenche le panneau **Game Over** puis le menu. Un bouton resté enfoncé ne valide pas le choix suivant.

## Menu

L’accueil et les options ont chacun quatre lignes. La barre ambre marque le choix actif et les flèches encadrent les valeurs réglables.

| Ligne | Gauche et droite | Feu |
| --- | --- | --- |
| Play | Niveau débloqué, retour au mode Story | Lance le niveau ou le défi sélectionné |
| Arena | L’un des onze lieux, indépendamment de Play | Tire les adversaires au sort et lance le match |
| Options | | Ouvre Mode, Difficulty, Rune et Back |
| Quit | Écran titre ou bureau | Sauvegarde le profil et quitte |

Dans **Options**, Feu avance d’un cran comme la droite. **Back** et Échap reviennent à l’accueil. L’aide sous **Play** en mode Story indique le meilleur rang du niveau. Le choix de **Quit** suit le relais du lanceur.

## Équilibrage de la RC30

Une revue adverse des règles a précédé la RC30. Le bouclier de face reste sans limite : c’est un choix de l’auteur. Les réglages ci-dessous ferment les stratégies qui rendaient un adversaire ou une mécanique sans objet.

| Règle | Avant | RC30 | Code |
| --- | --- | --- | --- |
| Coup plongeant | 4 points dès le troisième top en l’air, soit un coup toutes les 18 tops qui traverse toutes les gardes | 4 points à partir de 19 pixels de hauteur ou sur le bond d’une parade de flèche, 2 sinon | salle/marteau.i, `.elan` |
| Avant + Feu | Ne déclenchait jamais la garde du vétéran ni celle du capitaine | Compte comme un estoc pour `ObserveBram` | raid/asm/maitrise.i |
| Garde du roi | Une charge pleine ôtait les six segments | Quatre segments, pleine ou non | raid/asm/duel.i, `HeurteArmure` |
| Coup de grâce sur le roi | 12 points, le roi tombait en trois charges sans attaquer | 8 points au plus | raid/asm/duel.i |
| Seconde garde du capitaine | Un coup chargé la vidait avant l’entrée de l’artificier | Deux points par coup au plus | raid/asm/combat.i, `Degats` |
| Vie devant le capitaine | Aucune recharge après la vague la plus dure du jeu | Vie entière, comme devant le roi | raid/asm/piste.i, `OuvrePatrouille` |
| Fiole rouge sans soin entre les vagues | 3 points, soit autant de soins sur la campagne qu’avec la gemme entre les vagues | 2 points | raid/asm/potions.i |
| Rune Ember | Pleine charge en 29 tops, plus courte qu’un coup lourd | 37 tops | raid/asm/serments.i, `ForgeCharge` |
| Parade précise de l’écu | 6 tops dans les trois difficultés | 6, 4 et 3 tops comme le contre | raid/asm/nain.i, `ArmeEcu` |
| Hauteur de garde | Chaque changement de hauteur rouvrait la fenêtre de parade précise : tapoter Haut la gardait ouverte | Une réouverture tous les 18 tops au plus | raid/asm/nain.i, `LitEcu` |
| Contre au tap Bas | Déviait une lame venue de dos et payait 250 points sans limite | Face à la lame seulement, une prime par adversaire et par vague | raid/asm/escrime.i, raid/asm/legende.i |
| Adversaire acculé au bord | Reculait sur place sans jamais armer | Frappe | raid/asm/combat.i, `Rival` |
| Capitaine et marin en arène | Seulement l’estoc, l’arène restant à la vague 1 | Coup lourd comme en campagne | raid/asm/escrime.i |
| Magie en arène | Cristaux et foudre gardés d’une manche à l’autre | Remis à zéro à chaque manche | raid/asm/arene.i, `FinManche` |
| Meilleur temps en arène | Noté même avec la vie réduite à un point | Les temps obtenus avec ce réglage étaient exclus en RC30. Le réglage a depuis été retiré. | raid/asm/arene.i |
| Record et arène | Le duel du roi lancé depuis l’arène alimentait le record | Aucun point d’arène dans le record | raid/asm/legende.i, `Renom` |
| Survie | Les adversaires plafonnaient à 5 points dès le troisième tour | 7 points, la montée dure jusqu’au cinquième tour | raid/asm/serments.i |

Ce qui reste volontairement en l’état : les rangs n’arrondissent pas vers le haut, les équipes de la course (**Run**) ne suivent pas le quartier, sept des vingt-trois rencontres de la côte peuvent se clore par une pièce au sol, les charges partielles restent moins rentables que deux coups, et le record enregistré est commun aux épreuves et aux difficultés.

## Bandeau, fin et disquette de la RC30

Le bandeau tient en une barre et une ligne de texte sans cadre, fermée par un filet violet. Les mots BRAM, BEST, SCORE et MAG ont disparu. La vie de Bram est une barre de segments, comme celle des adversaires. Le score s’affiche nu, les reprises et les cristaux dans la barre.

La fin coupe l’éloignement du navire par six gros plans de trois secondes : Bram puis Eira, trois fois, de la peine à l’effondrement puis au sursaut. Le navire attend pendant chacun (`SursisPhare`, compté en tops, en PAL comme en NTSC). Les portraits vont par deux, Bram puis Eira, dans les silences entre les quatre réponses du bracelet (`SeuilsFin`) : les trois chocs de chaque réponse sonnent en entier sur la mer, jamais sous un portrait. Les six visages de 80 sur 70 ont chacun seize encres, l’encre 14 restant celle des lettres. Ils viennent des planches `raid/art/adieux-bram.png` et `raid/art/adieux-eira.png`, créées avec ImageGen, et sont affichés doublés. La version 1.1 range leurs 16 800 octets dans un lot comprimé de 15 360 octets dans PORT.PAK, après le lot du phare : quatre sont rangés après les cloches balancées, deux après le lot. Le navire des gobelins est un drakkar à clins dont la carène plonge sous une ligne d’écume. Sa flottaison s’arrête à la ligne 130, sous l’horizon.

La RC30 utilisait 82 pistes, soit 738 Kio, pour loger ces visages. La version 1.1 revient à 80 pistes et conserve les six gros plans. Les [mesures de mémoire et de cadence](raid/BANC.md) portent sur NeoST. La disquette reste à essayer sur une machine physique.

Les encres demandées par le jeu (`TeinteSort`) ne sont plus posées tout de suite : la boucle les attache à la page qu'elle vient de dessiner (`TeintePrete`) et la VBL les pose à la trame où cette page est balayée (`TeinteSuivante`). Une image n'apparaît donc jamais dans les couleurs de la précédente. Au lancement depuis la disquette, le jeu passe au noir tant que sa première page n'est pas présentée.

Les gros plans de la fin montent du noir et y retournent en huit niveaux, deux tops par niveau. Entre deux séquences de la démo, un rideau de pavés de 0,8 s mène au nouveau décor. Hors de la visite, ce rideau suit `OrdreJeu`, un ordre de 500 pavés développé au démarrage : les tables de la visite et la quatrième page sont alors occupées par les banques du combat. Le ciel garde ses encres jusqu'à la moitié du rideau (`EncresVal`). Le départ d'une partie garde une coupe franche : derrière un rideau, la scène avancerait sans être dessinée et le combat s'en trouverait changé.

Derrière un crochet, une pointe de glace ou une pièce haute, `RetireAttache` fait recomposer le plan lointain de la page quand le fond mémorisé n'est pas à son abscisse (`.toits`). Il remet aussi le noir et le filet du bandeau sur les lignes 28 à 31.

Le générique porte le copyright GPL-3, la mention de l’usage de l’IA et centre toutes ses lignes au pixel près : une ligne de longueur impaire est décalée de quatre pixels. QUIT enregistre le profil avant de rendre le titre comme avant de rendre le bureau.

## Règles des épreuves

`ReglesEpreuve` (raid/asm/serments.i) porte un octet de drapeaux par épreuve et `Regle` les interroge. Les règles propres au récit se lisent toujours par `Epreuve` nul.

| Épreuve | Tenaille | Sans fin | Rencontre unique | Duel du roi |
| --- | --- | --- | --- | --- |
| Récit (0) | | | | |
| Siège (1) | oui | | | |
| Duel des rois (2) | | | | oui |
| Survie (3) | oui | oui | | |
| Arène (5) | | | oui | |

Le chronomètre du siège, le ciel et la pluie comparent encore le numéro de l’épreuve : leurs registres libres n’ont pas été vérifiés.

## Arène

**Arena** se lance directement depuis l’accueil. Seul le lieu se règle. Les adversaires gardent les points de vie de leur fiche. La difficulté et la rune choisies dans **Options** restent actives.

| Côté | Adversaires |
| --- | --- |
| Vallée | sabreur, lancier, vétéran, archer, artificier, Roi gobelin |
| Côte | marin, crabe, mousse, archer, artificier, capitaine |

`OuvreMatch` tire le premier adversaire au sort. Le roi et le capitaine entrent seuls. Pour les autres, le jeu tire un second adversaire et recommence si la paire contient un chef ou réclame deux fois le même poste. Les masques de `ClesArene` empêchent notamment deux tireurs de partager le poste de tir. Le premier entre à droite, le second à gauche 44 tops plus tard. `TirageArene` conserve cette paire pendant tout le match.

Il faut gagner deux manches, sans reprise. Le bandeau affiche `ROUND 1` à `ROUND 3`. Bram retrouve toute sa vie à chaque manche. Le verdict donne **VICTORY** ou **DEFEAT**, les manches, la durée du match et le meilleur temps de la paire. Feu relance un tirage au même endroit. Échap revient sur **Arena**. Le roi de la vallée garde son duel unique et son propre écran de fin.

`PauseRaid` décale `DebutArene` d’un top par top suspendu, et `SecondesArene` divise par 50 ou par 60. `PlaceArene` efface `Capitaine` et `Salut` à chaque manche. La seconde garde du capitaine vaut quatre gemmes. La jauge adverse plafonne à cinq gemmes. Seule la démo peut doubler la vie des adversaires avec `VieDoubleDemo`. Elle utilise `LieuDemo` pour préserver le lieu choisi sur **Arena**.

Le relais du lanceur conserve `EnArene`, `LieuArene` et `SortieChoix`. Il ne transporte pas `MeilleursArene`. Sur disquette, quitter la côte pour la vallée efface les meilleurs temps. L’épreuve `Arene` vaut 5. `EnArene` empêche aussi le duel du roi de toucher au record. Le code est dans raid/asm/arene.i et l’essai dans raid/arene.rb.

Sur la côte, l’arène installe le quartier choisi par `InstalleQuartier`. Revenir aux quais depuis un quartier relit la banque. Dans la vallée, `DepartVague` donne le lieu à `Secteur` et `ChoisitEtape` montre son décor comme en récit. Si le tirage donne le roi, `EntreeRoi` conserve ce décor même si l’épreuve devient `DefiRois`.

### Duel local

Sur **Arena**, la touche **2** ou le bouton du port 0 lance le duel. `EnArene` vaut alors 2 et suit le lieu dans le relais du lanceur. `OuvreMatch` tire l’ordre des deux combattants de mêlée, sabreur et vétéran ou marin et mousse. Chaque camp rejoue la même paire. `PlaceArene` ne pose que le premier. À sa mort, `ReleveDuo` fait entrer le second depuis le bord le plus éloigné de Bram. Chaque fiche occupe un poste distinct, pour laisser finir les projections.

Dans raid/asm/deux.i, `ManettesDuo` lit les deux ports et les touches physiques avant leur fusion. À la manche paire, J2 reçoit Bram. `PiloteDuo` remplace la décision de l’adversaire au repos. Les temps d’armé, les impacts, les parades et les projections restent ceux du jeu. Avant + Feu allonge l’estoc de vingt pixels au plus, Arrière + Feu recule de vingt-huit pixels si le cadre le permet. Le bandeau et le verdict comptent les victoires de chaque joueur, sans alimenter les meilleurs temps du solo.

`ruby raid/deux.rb` pilote les deux ports de NeoST. Ajouter `out/Continent.st` pour démarrer sur une copie de la disquette en lecture seule.

Lancé depuis le bureau GEM avec 1 Mo, le programme de développement ne disposait plus que d’environ 400 octets à la RC29. Les trois raccords du second acte, jamais affichés sur ce disque, ne sont plus embarqués, et l’école est retirée. Le bourrage de la banque du roi n’est pas libre : la visite s’en sert, et y loger des tables a déréglé le ciel du phare pendant la démo. raid/memoire.rb mesure les marges à chaque construction et l’arrête si le programme d’essai dépasse son plafond ou si les quatre grappes libres de la disquette manquent. Le programme de la disquette, lancé depuis AUTO, a plus de place : à 957 526 octets il lui reste 11 604 octets de pile sur TOS 1.62, et son plafond garde 4 096 octets de pile. Après les corrections de la RC30, le programme d’essai n’a plus que quelques dizaines d’octets sous son propre plafond : tout ajout de code doit d’abord en libérer.

Dans la démo, les trois encres du ciel suivent maintenant le rideau (`PlanEncres`, copié de `PlanDemo` par `ArmeRideau`) : elles changeaient dès le compte du plan, une demi-seconde avant l’image.

Le générique attend la bascule de page avant de dessiner (`AttendPage` dans `PeintMerci`). Avec trois pages, il écrivait parfois sur celle que le Shifter balayait, et des lignes de crédits manquaient une image sur deux selon la durée du chargement.

L’orage vise les adversaires engagés. `ViseSort` relève leurs abscisses au lancement et le monde reste suspendu : `FrappeTempete` et le dessin (raid/asm/tempete.i) parlent donc des mêmes cibles. À un marteau, `TraitsFer` tire du fer un trait de foudre vers chacune. À deux, chaque marteau tombe sur l’adversaire de son côté, puis `OndeSol` court au ras du sol. Les dégâts ne changent pas. Le guetteur peint devant le coffre de la fonderie, que rien ne pouvait toucher, est supprimé (`GuetteurFour`).

L’eau des six quartiers (`eclats`, raid/generators/quartiers.rb) est une seule nappe en perspective : rides serrées au loin, houles longues et sombres près du quai, éclats de lumière semés sur toute la largeur (`scintille`). Les reflets formaient auparavant des colonnes, coupées à la jonction de la frise et de l’eau proche, qui défilent à des vitesses différentes. La rade et la visite des quais suivent la même règle. Le motif revient tous les 64 pixels pour tenir dans la banque, 75 264 octets.

Le bandeau nomme pendant 60 tops le coup qui vient de réussir (`NommeCoup`, raid/asm/arene.i). `CoupPorte` lit `Etat` au contact du marteau, les parades, le contre, le renvoi de bombe et l’orage appellent `NommeCoup` directement. `NomsCoups` sert aussi au cartel de la démo. La table est résidente, car les quais recouvrent la banque du bandeau. Palmares ajoute le nom à la clé du ruban de chaque page et ne réécrit le centre que s’il change. La consigne de la seconde garde du capitaine reste prioritaire. Le duel du roi garde son cimier et ne nomme pas les coups. Coût : environ 430 octets en mémoire et 300 sur la disquette.

## Pièces

Une pièce vaut 50 points et fait sauter le joueur : la pièce libre est toujours à hauteur de saut. Elle ne bouge jamais d’elle-même. Seule la marche de Bram, par le défilement, la déplace à l’écran.

| Pièce | Naissance | Hauteur | Prise |
| --- | --- | --- | --- |
| Libre, après un combat | `SemePiece`, à la victoire, puis deux autres à chaque prise | Saut, ligne 109 | En sautant, à 19 pixels au moins |
| De piste, sur la côte | `LitObstacle`, à la distance écrite dans raid/generators/pistes.rb | Saut (`l`) ou sol (`o`) | En sautant ou en marchant |
| Manquée | `GardeObjet` la verse dans `Pieges` | Celle de sa naissance | Idem, jusqu’à la sortie du quartier |

La pièce libre est posée à l’abscisse 336, juste hors de l’écran à droite, quand une rencontre est gagnée. Elle se trouve ainsi sur le chemin de la rencontre suivante : Bram avance, le décor défile et la pièce entre avec lui par le bord (`ObstacleX` suit la caméra). Elle ne naît jamais dans le champ, ne sort pas du sol, ne monte pas et ne glisse pas.

Elle ne disparaît pas quand le combat reprend. Elle reste à sa place tant que Bram ne s’en éloigne pas de plus d’un écran, sauf si un adversaire la prend pour lui : celui qui s’attarde 25 tops à moins de huit pixels d’elle la ramasse, avec un éclat et un son (`Convoitise`, raid/asm/piste.i). Un adversaire qui passe ou qui entre encore la laisse.

La pièce libre a sa propre empreinte par page, dans la liste `Attaches` des objets de piste. Elle partageait auparavant la zone d’un acteur ou d’un trait : prise pendant qu’une flèche volait, elle restait peinte à côté de la suivante. Le banc 42 et `raid/objets.rb` gardent ce cas. Sur la côte, quand une piste commence, `LitObstacle` la verse dans `Pieges` comme une pièce haute. `NouvellePartie` efface la pièce libre : rien ne passe d’une partie à la suivante ni d’une reprise à l’autre. Les pièces de piste gardent la distance de leur tracé.

La pièce libre est semée au début de chaque rencontre (`SemePiece`), hors champ à droite. Le voleur du marché n’existe plus. Un coffre ouvert joue une fanfare de quatre notes (son 37) et lance trois gerbes d’or, aux tops 5, 10 et 15. Le tonneau est une seule image fixe : un point jaune, la bonde, tourne sur seize positions pour montrer qu’il roule.

## Jouer

Au titre, **D** ou 30 secondes sans commande lancent la démo jouée. Elle dure environ sept minutes, reste dans la vallée et ne lit jamais la disquette. Le générique suit.

La démo enchaîne seize séquences dans les quatre décors de la vallée. Chacune commence par une course : Bram poursuit deux gobelins qui détalent devant lui pendant 500 tops, puis ils filent hors du champ. Viennent ensuite trois vagues du même couple d’adversaires, dans le même décor. Chaque séquence montre une technique, nommée dans le bandeau à la place de `ROUND n`.

| Séquence | Décor | Adversaires | Technique |
| --- | --- | --- | --- |
| 1 | Champs | un sabreur | **Thrust**, l’estoc |
| 2 | Champs | deux sabreurs | **Combo**, l’enchaînement au neutre |
| 3 | Forêt | archer et sabreur | **Jump Smash**, le saut puis le coup plongeant |
| 4 | Forêt | lancier et sabreur | **Uppercut**, le remontant |
| 5 | Ponts | deux sabreurs | **Low Kick**, le coup de pied bas |
| 6 | Ponts | lancier et archer | **Shield**, la parade haute, médiane ou basse |
| 7 | Ville | lancier et sabreur | **Charge**, la hache chargée |
| 8 | Ville | vétéran | **Kick Guard**, la rupture de garde |
| 9 | Champs | vétéran et sabreur | **Counter**, le contre au tap Bas |
| 10 | Forêt | artificier et sabreur | **Kick Bomb**, le renvoi de la bombe |
| 11 | Ponts | archer et sabreur | **Leap**, le bond après une flèche parée |
| 12 | Ville | deux sabreurs | **Backhand**, le revers rapide |
| 13 à 16 | Les quatre décors | vie doublée | **Combo**, **Kick Guard** puis **Storm**, l’orage |

Un pilote automatique conduit Bram (`PiloteDemo`, raid/asm/exhibition.i). À chaque top il regarde d’abord tout coup armé à portée : sept tops avant le contact, il lève l’écu du côté de la menace et à la hauteur du coup, haute pour le revers et le coup lourd, basse pour le balayage, médiane pour l’estoc. La parade est donc précise et l’adversaire déséquilibré, que Bram frappe aussitôt. Il renvoie une bombe posée à portée, brise une garde levée d’un coup de pied bas, pare la flèche quand elle arrive puis bondit vers le tireur. Sinon il porte le coup de la fiche à l’adversaire le plus proche. Bram peut être touché mais ne descend jamais sous trois points : il gagne toujours. Une vague qui dépasse 1 500 tops laisse la place à la séquence suivante.

La mise en place est celle de l’arène : `LanceSequence` pose le décor sans adversaire, `Renforts` fait entrer le couple après la course et `SuiteDemo` remplace les manches. Les fiches et les noms sont dans la banque du bandeau (raid/asm/donnees.i), à la place des cœurs doubles de l’ancien mode facile, avec la table `Escarmouches` du récit : les quais recouvrent ce bloc, où ces tables ne servent pas. L’essai est dans raid/rythme.rb, sur ST et STE, à 50 et 60 Hz.

**V** lance la visite sans combat. Elle montre les onze niveaux dans l’ordre du jeu. Les dix premiers durent chacun 545 tops en PAL et 654 en NTSC. Le phare ferme le tour en 550 ou 660 tops. Les transitions du SDK sont incluses dans les deux minutes. Pendant la course, une direction revient au titre et Feu ouvre le menu. Pendant les combats de démonstration, les deux ouvrent le menu. Pour affronter le roi en entraînement, choisir le mode **King Duel**. Les trois dialogues dans la vallée suspendent les combats pendant 200 tops chacun. Feu permet de les passer.

Hors de portée, le nain range son marteau. Après quatre secondes sans commande,
il se tourne vers le joueur et le salue. Toute commande interrompt le geste.
Maintenir Maj suffit pour lever le bouclier. Au manche, maintenir Feu au neutre puis pousser dans une direction horizontale, ou faire un quart de tour de Bas vers l’avant suivi de Feu. Avant et Feu simultanés donnent toujours un estoc. Arrière + Feu lève immédiatement le bouclier. Le geste peut être amorcé
pendant la fin d’une frappe. Bram finit son mouvement et se protège dès
le premier top libre. Relâcher les deux commandes avant le sixième top
sans avoir paré donne un revers. Un contact, un changement de hauteur
ou le retour au neutre en gardant Feu confirme la garde.
Une fois le bouclier sorti, relâcher la direction arrière et garder Feu.
Haut protège la tête, Bas les jambes et le neutre le torse. Gauche ou droite
retourne Bram sans ranger le bouclier. Les diagonales changent le côté et
la hauteur en même temps.
Relâcher Maj ou Feu le range sans frapper. Une attaque dans le dos reste dangereuse.
Face à l’attaquant, l’écu levé arrête une lame ou une flèche à toute hauteur. Seule la hauteur exacte conserve la fenêtre de précision, donc le contre, le bond et la foudre. Le souffle d’une bombe demande toujours la garde basse.

Après le dernier danger, le jeu laisse une seconde de répit puis attend
sans limite. Si la droite était déjà tenue, les chevrons sombres invitent à la
relâcher. Garder la droite tenue relance aussi la partie, après 96 pixels
de marche continue. À **GO RIGHT**, faire 32 pixels vers la droite à pied ou en
courant. Le trait doré se remplit de gauche à droite, même si la caméra
reste immobile. S’arrêter annule le geste. Il est donc possible de
reprendre une fiole, de préparer sa garde et de choisir quand repartir.
Ce geste vaut aussi pour changer de décor et pour affronter le roi.
Au phare, le capitaine affronte Bram seul avec cinq gemmes. Quand ses cinq gemmes sont épuisées, il récupère quatre gemmes et donne le signal à son artificier. Après un coup de pied il couvre ses jambes, sinon il protège son visage. Toucher la ligne ouverte avec un remontant ou un coup de pied pendant la garde annule le renfort. La série repart de zéro entre les deux phases. Au port, la garde avance pendant 96 tops au maximum. Le capitaine arme ensuite une attaque lourde. Les coups ordinaires de face rebondissent encore pendant sa préparation. Un coup bas peut l’interrompre. Dans le phare, trois appuis distincts sur Feu font sonner la cloche. Eira répond quatre fois par trois coups de plus en plus faibles à mesure que le bateau s’éloigne.

Chaque lieu comprend trois à cinq vagues. Dans les champs, la forêt, sur les ponts et en ville, jusqu’à quatre gobelins entrent progressivement par les bords. Deux attaques peuvent être armées en même temps. Le jeu espace les contacts d’au moins douze tops. Les archers portent uniquement un arc et cèdent au premier coup. À partir de 26 pixels de hauteur, Bram laisse passer la flèche sous ses bottes. Elle poursuit sa course sans déclencher de riposte. Au sol, une flèche se bloque à hauteur de poitrine, face au tireur. Elle tombe ensuite hors de l’écran. Sur une parade précise, **Leap** laisse 30 tops pour relâcher Feu en poussant vers l’archer. Appuyer à nouveau sur Feu pour frapper en vol. L’élan est conservé si la commande arrive dès le décollage.

L’artificier remplace l’archer dans la troisième vague du bois, les
deuxième et quatrième des ponts, puis les deuxième et troisième en ville.
Il vise la position de Bram au lâcher. Le bras passe au-dessus du crâne
pour un lancer en cloche ou descend près du sol pour un roulement. Il
alterne ensuite les deux gestes. Une frappe peut interrompre son armé.

La mèche dure 80 tops en Easy, 64 en Normal et 56 en Hard. Ses quatre
témoins lumineux s’éteignent progressivement. Le dernier clignote avec
la coque. Un coup de pied bas peut renvoyer une bombe au sol. Le renvoi
ne rallonge pas le délai et Bram reste vulnérable. Le souffle porte à
30 pixels. Une garde basse tournée vers le feu protège à partir de
12 pixels. Un saut haut permet aussi d’y échapper, à partir de 22 pixels. L’esquive ne protège du souffle qu’en sortant du rayon de 30 pixels.

Le dernier gobelin peut perdre courage après avoir vu mourir deux des
siens. À la troisième perte observée, il s’enfuit à coup sûr. Le vétéran
tient sa position. Le fuyard lève les mains puis court vers le bord opposé
à Bram. Sa fuite ne donne ni butin ni points de victoire individuelle.
La patrouille se termine une fois le fuyard sorti et les projectiles éteints.

Dans les trois difficultés, le vétéran de la cinquième vague des ponts et des vagues 1, 4 et 5 de la ville réagit à deux estocs rapprochés. En Normal et Hard, le premier sabre de toute rencontre fait de même. Sa rondache bloque une frappe frontale ordinaire. Pendant 42 tops, **Braced** invite à changer de hauteur, charger le marteau ou prendre le vétéran à revers. Avant + Feu compte comme un estoc, au même titre que les deux pointes au neutre. L’arène permet de s’y exercer contre le vétéran.

Le premier adversaire vaincu laisse une fiole bleue à l’étape 1 et une rouge aux étapes 2 et 4 de chaque lieu. Les étapes 3 et 5 ne remplacent pas une fiole restée au sol. À douze pixels ou moins, Bram doit rester accroupi dix tops consécutifs (Bas ou K seul). Tout déplacement ou coup interrompt le ramassage. Rouge, elle rend un point en Easy et deux en Normal et Hard, jusqu’au plafond du mode (six, cinq et quatre points). Bleue, elle ajoute un cristal sur les trois possibles. Espace, le clic gauche (Feu du port 0) ou la touche Orage lancent le marteau céleste, même sans cible. En combat, Bas seul suivi d’arrière + Feu conserve la même fonction. Avec un cristal, le marteau tourne puis rayonne au centre de l’écran. Avec deux, deux masses tombent de chaque côté de Bram. Avec trois, Odin abat trois marteaux. Les ennemis ayant achevé leur entrée perdent deux, quatre ou six points selon la réserve. Le roi en perd deux, trois ou quatre. À trois cristaux, **Thunder Ready** conserve la foudre pour le prochain coup au contact. Cette réserve passe à la vague suivante et fait partie du point de reprise. Les fioles sont relevées de sept pixels pour que leur base affleure le chemin.

| Geste du gobelin | Délai avant le choc à 50 Hz | Réponse possible |
| --- | --- | --- |
| Revers haut | 12 tops, 240 ms | Garde haute, ramper ou coup de pied bas |
| Estoc | 16 tops, 320 ms | Garde médiane ou saut |
| Balayage | 24 tops, 480 ms | Garde basse ou saut |
| Frappe lourde | 34 tops, 680 ms | Interrompre ou lever le bouclier, puis riposter |

Le gobelin fixe sa direction en armant. La frappe lourde coûte deux
cœurs et laisse 28 tops entre le contact et la fin de la récupération.
Une gerbe en trois phases marque le contact pendant neuf tops. Elle est
blanche sur le bouclier, rouge sur Bram et dorée sur l’adversaire.

Les cœurs représentent la santé de Bram. En mode récit, le compteur voisin indique l’étape dans le lieu, sur trois à cinq vagues. Les segments verts indiquent
celle de l'adversaire vivant le plus proche. La garde se tourne vers lui
à moins de 69 pixels. Le nain clignote pendant sa brève protection
après une blessure.

| Action | Joystick | Clavier |
| --- | --- | --- |
| Marcher | Maintenir une direction | Flèches |
| Courir | Avant, neutre, avant maintenu | Deux appuis sur la flèche avant, maintenir le second |
| Estoc au poignard | Feu bref au neutre | Ctrl bref |
| Estoc haut, estoc bas, balayage | Trois impulsions de Feu au neutre | Ctrl |
| Remontant | Haut + Feu | ↑ + Ctrl |
| Home Run à la descente du remontant | Feu bref au neutre ou vers la cible en vol | Ctrl bref, seul ou avec la flèche vers la cible |
| Coup de pied vers le bas | Bas + Feu | ↓ + Ctrl |
| Coup d'épaule | Feu pendant la course | Ctrl pendant la course |
| Frappe chargée | Maintenir Feu au neutre, relâcher | Maintenir puis relâcher Ctrl |
| Bouclier frontal | Arrière + Feu maintenu, ou tirer vers l’arrière pendant la charge | Flèche arrière + Ctrl maintenu |
| Revers | Arrière + Feu très bref | Flèche arrière + Ctrl très bref |
| Parade de dernière seconde | Bas juste avant la lame | Flèche bas |
| Esquive basse ou retrait | Avant puis bas-avant, ou deux fois arrière | Même geste avec les flèches |
| Saut, rebond | Haut, retomber sur le casque | Flèche haut |
| Frappe plongeante | Feu en vol | Ctrl en vol |
| Bouclier pendant la charge | Maintenir Feu puis pousser vers l’avant | Maj maintenu |
| Niveau suivant après victoire ou revanche après défaite | Relâcher puis presser Feu | Ctrl |
| Marteau céleste | Bas, puis arrière + Feu | M |
| Revenir au menu | | Échap |
| Sauver et quitter | Choisir Quit et valider | Choisir Quit et valider |

Pendant le saut, Feu engage le marteau dans le sens où regarde Bram.
La pose du sommet est commune aux deux animations. En descente, le jeu
rejoint la phase du geste la plus proche. La réception termine l’arc.
La tête du marteau détermine le contact aux poses 4 et 5 (indexées à
partir de zéro). Le coup inflige quatre points avant les modificateurs
et enlève quatre points de garde au roi. Un seul choc par saut.

Sur un appui bref, le nain ramène le poignard à la ceinture puis
fait une fente. La pointe parcourt 30 pixels. Le coup peut toucher
jusqu’à 64 pixels entre les deux personnages grâce aux 10 pixels de
projection du corps. Le nain reprend son appui après la frappe.

Au repos, Bram respire en huit poses de seize tops PAL (2,56 s par cycle).
Ses épaules montent avant le casque et la barbe, les bottes restent au sol.
Au bout de quatre secondes de repos, le nain se tourne vers le joueur
et le salue pendant 3,84 secondes. Toute commande interrompt le geste
immédiatement. Après le salut, il reprend son souffle et attend une nouvelle période de repos avant de saluer à nouveau.

## La Forteresse des Marées

Dans le I, Bram poursuit les gobelins dans les champs, la forêt, les ponts
et la ville. Après la défaite du roi, relâcher Feu et appuyer à nouveau
pour rejoindre les quais. Le port devient alors sélectionnable sur la ligne **Play**.

Bram reconnaît Eira sur le bateau gobelin. Trois coups lui parviennent
depuis le large. Il doit se frayer un chemin jusqu’à son propre bateau.
Les quatre vagues des quais font alterner les entrées des boucaniers et des crabes.
Un archer arrive par la gauche à la quatrième.
Surveiller la lame lourde en haut et la pince au sol. Bas + Feu
inflige quatre dégâts au crabe à portée de marteau. Le coup haut
passe au-dessus de sa carapace.

Après les quais viennent le marché nocturne, le chantier naval, la fonderie,
la grotte, l’écluse du roi et le phare. Chaque quartier s’ouvre sur un
dialogue de 200 tops que Feu permet de passer. Les six quartiers comptent respectivement 4, 4, 3, 3, 4 et 5 rencontres. Sur les 23 rencontres, 16 commencent par un parcours à pied. La dernière du phare lance directement le duel. Les détours sans blessure rapportent 400 points chacun. En Normal, les indications s’effacent après une réussite. En Easy, elles restent visibles. En Hard, aucune indication ne reste.

Chaque quartier présente une des six permutations de trois défis. Le marin avance en garde, l’artificier lance une bombe et l’archer vise le torse. Briser la garde, renvoyer la bombe ou parer la flèche au dernier instant annule les deux entrées en attente. L’adversaire en jeu et ses projectiles restent actifs. En cas d’échec, la mêlée continue avec le premier renfort puis le second. Une reprise rétablit la même formation. Le [guide](SERMENTS.md#du-port-au-phare) décrit les commandes.

La [liste des passages](raid/generators/pistes.rb) indique les distances,
les objets et les postes de combat. Les 76 obstacles et bonus se déplacent
avec le chemin. Chaque quartier contient un coffre de 32 × 32 pixels.
Le couvercle porte Bram à 32 pixels du sol. Le saut suivant culmine à
56 pixels. Une frappe ouvre le coffre et ajoute une reprise, une seule
fois par quartier. Le compteur passe de trois heaumes à un nombre au-delà
de trois reprises. Rampe sous les crochets. Dans la grotte, la stalactite de 26 pixels
vibre pendant 24 tops quand Bram approche à 56 pixels. Elle tombe ensuite
en 29 tops. Arrête-toi avant son aplomb ou brise-la au remontant.
Face au tonneau, Avant + Feu déclenche le coup de pied à courte distance.
Bas + Feu fonctionne aussi. Sauter évite les tonneaux de 32 pixels,
la glace de la grotte, les flammes de la fonderie, les pierres et les braseros du phare. Ces pièges fixes restent actifs après le saut. Un coup de pied bas les détruit. Les pièces au sol et en hauteur tournent sur quatre images et rapportent 50 points chacune. Seules les fioles rouges soignent Bram parmi les objets à ramasser. Une fois le passage franchi, le jeu mémorise le
butin et accorde 24 tops avant la première entrée. Une reprise pendant le
combat conserve ce butin. Après la cinquième victoire au phare, Bram
marche automatiquement jusqu’à la porte et attend devant la cloche.

## Archives des anciens parcours

Le II commence en pleine mer. Après 320 tops PAL de navigation tranquille,
le Kraken de Fer attaque. À mi-vie, sauter les ondes ou les traverser
avec une esquive.

## Les Mines de Cendre

Après la victoire sur le Kraken, relâcher Feu et appuyer à nouveau pour
débarquer dans la ville portuaire des îles. La prairie et la montagne
mènent aux anciennes mines naines envahies par les gobelins.

| Adversaire | Tactique |
| --- | --- |
| Kobold | Bas + Feu le touche même pendant son esquive. Sauter sa lame. |
| Chauve-souris | Haut + Feu quand elle descend à portée. Se baisser pendant le piqué. |
| Renégat | Charger Feu au neutre au moins dix pas, puis lâcher face au bouclier. Un saut dans son dos permet de frapper sans charger. |
| Salamandre | Sauter la boule de feu et avancer pendant son repli. Viser bas. |
| Golem | Profiter de son armé lent. Le choc coûte deux gemmes. Les fissures révèlent les dégâts. |
| Artificier | Se tourner vers la bombe et frapper au marteau avant le contact pour la renvoyer. |

Le Gardien du Creuset ouvre son foyer entre deux frappes. S'approcher
pendant le repos, enchaîner les coups puis esquiver ou sauter quand les
pistons se lèvent. À mi-vie, les poings déclenchent une onde au sol.
Ses 28 calques comprennent les sections de la cuirasse, les poings, le
foyer, les fractures, les débris et l'explosion.

<details>
<summary>Après le dernier combat</summary>

Quand le Gardien s'effondre, Eira rejoint Bram. Elle a fondu le fer
du roi pour couler une cloche. Au crépuscule, le jour de leurs noces,
ils la font sonner trois fois. Tout Valbrume entend leur secret.

</details>

## Chargement

Sur disquette, `AUTO/BRAM.PRG` affiche le blason, Bram et Eira devant le moulin, la disquette et le message d’attente pendant les lectures de `RAID.PRG`. Le numéro de [version](VERSION) apparaît dans le filet de droite du bandeau de chargement. L’exécutable de lancement occupe 23 112 octets en version 1.1. L’écran de 320 × 200 comprend un cartouche entre les colonnes 98 et 221. Le sous-titre avec son ombre occupe les colonnes 101 à 218. Le même blason figure au titre animé.

Le [sélecteur du SDK](../../sdk/tools/select.rb) compare six possibilités pour cette image. Les trois encodeurs RaidPack partagent le lecteur rapide. Chacun essaie les plans bruts puis les paires de pixels avec table large. La construction compare la taille cumulée du flux et du lecteur, sans imposer de ROM. La table de 4 Kio prend la place du flux déjà consommé. Le lanceur rend au TOS le lecteur et le reste de l'image après avoir réservé sa pile de 2 Kio.

Pour les lectures suivantes, l’écran TOS montre le prochain paysage. Le jeu conserve les trois ciels nécessaires au retour depuis les quais. Après ce retour, le lanceur réinstalle la banque du val, la progression et les réglages sans rejouer le prologue. Aucune lecture disquette n’interrompt les combats.

### Les quais

Dans la démo, les cordages défilent deux fois plus vite que le clapot.
Le masque de chaque frise découvre les reflets du plan précédent.
Pendant le combat et les deux départs, les mâts et les haubans laissent
voir les remparts. Au loin, [Eira répond par trois éclats de bracelet](../../docs/valbrume-port-rc16.png).
Bram passe sept décors avant d’appareiller au soleil couchant.

### Banques de la RC22

Les [deux planches du port](raid/art/MAREES.md) fournissent les lointains.
Chaque vue occupe 27 600 octets, dont 10 880 pour le ciel, 8 448 pour les
silhouettes et leur fond, 3 328 pour la rambarde, 3 312 pour l’eau et
1 632 pour le sol. Les couples de pixels se compriment ensemble avant
la conversion en quatre plans par le 68000. Les six vues tiennent dans
77 312 octets, alignement compris. La même archive sert au titre et au jeu.

Le [chargeur](raid/asm/marees.i) vérifie la somme du lot avant de répartir
les données. Pendant le titre, la quatrième page et les emplacements des
phases du pont hébergent les six vues comprimées. Pendant les combats,
les réserves du roi et du port les accueillent. Le passage au quartier
suivant reconstruit les décalages en mémoire, sans appel au lecteur A.

Pendant la décompression du programme, le chargeur anime la couleur de fond du Shifter à chaque copie, puis rétablit sa valeur initiale. Cette option `--rasters` est réservée au mode dense.

Le [mode dense](../../sdk/tools/dense.rb) ramène le programme autonome de
818 884 à 408 172 octets. Avec les mêmes données, le mode `--lazy` en
demandait 490 986. La disquette de 720 Kio garde 50 176 octets libres.

### Banques de la RC18

L’archer et l’artificier se partagent la quatrième place. Les 50 poses
de tir, de marche et de fuite occupent 20 510 octets de motifs et 12 244
octets d’index. Les blocs de 16 pixels et les lignes identiques sont
mutualisés. Les lignes vides en tête et en pied sont omises. Le décompte,
les braises et les sept étapes du souffle occupent 3 088 octets au total.
La vasque du pont assemble ses décalages au dessin à partir de 300 octets
au lieu de 9 600.

### Transport des images et des chutes après la RC30

Le programme du continent reçoit quatre images en paires de pixels. Le premier pixel occupe les quatre bits de poids fort. `NgPairs` lit un groupe entier avant de rétablir les quatre plans du Shifter au même emplacement. La table de conversion large emprunte les premiers 4 096 octets des pages vidéo avant leur utilisation. Dans le port, elle se place après la vue décomprimée pendant le jeu et dans la réserve des toits pendant la visite. La fin de `matin.dat` conserve son format. L'index des tireurs voyage en deux colonnes.

Le jeu charge les banques du val, du port, des quartiers et du phare avec `DecompacteSur`. Le SDK optimise le découpage des jetons sur l'hôte et accélère la copie sur le 68000 avec `NG_PACK_FAST`. Le programme principal inclut uniquement le lecteur borné (`NG_PACK_SAFE_ONLY`). La recherche Dense approfondie s'applique à `RAID.PRG` seul.

Chaque décor de 8 000 octets réserve les octets 7 820 et 7 821 aux lignes entièrement opaques des deux frises. Le bit de poids faible représente la dernière ligne. Ce classement reste valable après tout décalage circulaire. Le moteur copie directement les quatre plans de ces lignes. Il traite les raccords tous les seize groupes et inverse le décalage à partir de la phase 9. Le [test de rendu](raid/frises.rb) exerce le code 68000 avec les quatre décors.

En combat, la crête composée occupe 960 octets des arches, après les deux masques. La clé de deux octets compare la position du plan médian modulo 256. Changer de source invalide cette clé. Le plan médian se termine avant les lignes opaques du premier plan. Le test reconstruit ces superpositions à la main, y compris au retour en arrière et au changement de décor.

Le sentier des champs et de la forêt occupe les 8 192 derniers octets des arches du pont. `LignesArche` invalide `CheminPret` dès la première écriture, même pendant le calcul anticipé de deux lignes. Au retour en forêt, `CheminChamps` rétablit les seize décalages avant de dessiner le sol. Le test de rendu les compare au motif d’origine après une arche entière et après un calcul interrompu.

La banque `VBV2` code en paires les trois premiers paysages de la vallée. Dans `VBPC`, les listes des marins et les chutes du port sont rangées en quatre colonnes après soustraction du mot situé quatre octets plus tôt, modulo 65 536. Les deux premiers mots restent intacts. Le dictionnaire des marins sépare les masques des couleurs en paires. Le port réutilise 5 228 octets de poses de Bram et 6 500 octets de motifs déjà présents dans le val. Le premier mot de l'index indique si les poses doivent être déplacées au premier passage. Le [test de transport](raid/transport.rb) rejoue deux chargements successifs, les six quartiers et la fin sur le 68000.

La grotte voyage en plans directs et les cinq autres quartiers en paires. Les trois fragments du marché reprennent les espaces libres des réserves du marché, de la cale et du roi. Ils sont réunis après les 27 600 octets de la vue, avant de réutiliser cette place pour la table de couples. La visite du titre a son propre placement sans fragmentation. Les fichiers de sauvegarde sont inchangés.

### Banques de la RC17

Le port utilise la signature `VBPA`. Les listes et les motifs de la horde
sont classés par colonnes avant compression. Le 68000 rétablit les mots
dans une page vidéo disponible pendant la lecture. La banque des quais
passe de 132 608 à 108 032 octets. Les poses de Bram partagent leurs
séquences de lignes identiques. Les index et les poses occupent ensemble
24 456 octets, soit 13 944 octets de moins en mémoire.

### Historique de la compression

[GodPack](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/PACKER/GODPACKP.C)
de Reservoir Gods enchaîne RLE et LZ77b. Sur la banque de Bram de la RC3.1,
un essai RLE avant RaidPack ne gagnait que 16 octets sur les 103 550 octets
de motifs. La RC4 trie les motifs similaires séparément dans chaque groupe
de résidence, réindexe les lignes et range les octets par colonnes avant
RaidPack. Le 68000 rétablit les mots dans leur ordre de lecture en utilisant
les pages vidéo encore libres, puis reconstruit 36 000 octets de reflets
à partir des 3 600 premiers blocs. Aucun travail supplémentaire en combat.

À contenu identique, la réorganisation ramène le PRG comprimé de 468 796
à 440 462 octets et le démarrage de 2 769 à 2 659 VBL sur ST émulé.
Le test `ruby animations/hybrid/check.rb` compare chaque référence de
motif et la résidence des miroirs à la banque de développement.

Pour changer de niveau, le jeu rend le contrôle au TOS et réemploie les
pages vidéo comme tampon de 128 000 octets. Après le secteur d’index,
les blocs comprimés sont contigus dans chaque lot. Seule la fin du lot
est alignée sur 512 octets. Le port demande deux lectures de données,
la mer et les Mines une chacune. Chaque bloc conserve sa somme de contrôle et ses limites
de sortie. Utiliser les archives de la même version à côté du PRG, y
compris en lancement rapide. Les combats ne lisent pas la disquette.

Mesures NeoST ST 1 Mio, TOS 1.04, PAL 50 Hz, sans accélération du lecteur.
`ruby raid/chargements.rb [disquette.st]` mesure les changements de vecteur
VBL. Le démarrage inclut le TOS. Les transitions vont du retour au TOS
à la reprise du jeu depuis les raccourcis du titre.

| Étape | RC2 | RC4 | Gain |
| --- | ---: | ---: | ---: |
| Démarrage jusqu’au prologue | 54,80 s | 53,18 s | 81 VBL |
| Port | 20,98 s | 18,68 s | 115 VBL |
| Mines | 12,68 s | 10,38 s | 115 VBL |

Le PRG comprimé passe de 493 286 à 440 462 octets, le port de 140 800 à
137 216 et les Mines de 66 048 à 62 976. Le gain net sur la disquette,
lanceur et arrondis du système de fichiers compris, atteint 49 152 octets.

## Musique interactive

Le motif des trois coups ouvre le pont. Au port, la flûte répond aux
cordes pincées. Dans les Mines, une attaque à l’octave et une basse
syncopée évoquent les coups d’enclume.

À chaque temps, le jeu choisit un arrangement selon la situation.
Le délai maximal est de 24 trames PAL, soit 0,48 s à 125 noires par minute.
Les impacts et les trois coups d’Eira restent indépendants de ce tempo.

| Situation | Ce qu’on entend |
| --- | --- |
| Titre, prologue ou embuscade | Thème de l’acte sur 24 mesures |
| Vague terminée | Les percussions se taisent, le chant continue sur des cordes pincées |
| Deux gemmes ou moins en combat | La basse bat par paires |
| Entrée dans l’arène | Thème de huit mesures propre à chaque boss |
| Boss en furie ou Bram à deux gemmes ou moins dans l’arène | La basse double la cadence, les percussions se resserrent |
| Victoire | Les trois coups ouvrent une phrase ascendante de quatre mesures |
| Défaite | Une réponse descendante accompagne la chute et l’attente de la revanche |

Les gestes réussis ont leur propre rythme. Dès la double croche suivante
(120 ms au maximum), la voix B joue deux notes de cloche pour une parade,
quatre notes ascendantes pour le troisième coup d’une série ou quatre notes
descendantes pour une rupture de garde. Chaque note suit l’accord de sa
mesure. La rupture de garde est prioritaire, puis la série, puis la parade.
La basse continue et le bruitage de frappe reste immédiat sur la voix C.

Les trois variantes du thème d’acte partagent le même chant. Le duel
et la furie partagent aussi leur position dans la partition. Seul un
changement de forme relance la première mesure sur le prochain temps.

`raid/generators/partition.rb` regroupe les motifs identiques de six
trames. Les voix A (basse) et C (chant) partagent un dictionnaire.
La voix B porte les arpèges, les percussions et le mélangeur.
`raid/asm/partition.i` reconstitue les onze registres YM2149 à chaque VBL
avant les bruitages. La partition tient dans les 25 344 octets prévus par
acte. Sur le premier disque en version 1.1, PORT.PAK (format VBPC) la remplace au
chargement des quais.
Garder le PRG et les deux fichiers PAK de la même compilation.

Le test de campagne compare les registres capturés par NeoST à la
partition avant compression et contrôle les changements de temps.
Pendant un bruitage, il vérifie les voix A et B qui restent musicales.

## Jouer pour le record

Trois touches réussies avec moins d'une seconde entre deux impacts
rapportent 100, 200 puis 300 points contre le roi. Contre les autres adversaires, chaque point de vie retiré vaut 100 points. La troisième ajoute deux dégâts et interrompt l'autre gobelin à proximité.
Le bonus **Skill +400** récompense une rupture de garde, la riposte en vol contre un archer, l’interruption d’une lourde ou une frappe sur une cible déstabilisée. Ce bonus ne se cumule qu’une fois par adversaire dans la vague. **Perfect** ajoute 500 points pour une vague sans blessure, y compris juste avant le roi ou l’embarquement. Se soigner ne rétablit pas ce bonus.

Un coup reçu brise la série. Pendant la fenêtre de parade,
le nain au repos peut parer une lame. Garder Bas jusqu'au contact,
puis relâcher et riposter dans les 45 tops. La parade rapporte 250 points
et prépare directement la foudre. Contre le roi, la parade déclenche une riposte immédiate.

Un gobelin vaincu vaut 250 points, un passage sans blessure vers la vague
suivante 500 et le roi 2 000. La jauge du marteau se remplit en 48 tops de charge. Un son montant marque le seuil et la barre clignote tant que Feu reste enfoncé. Hors garde, une pointe au neutre retire 1 point et les autres coups au sol 2. La charge retire 2 points dès 10 tops, 3 à 16, 4 à 32 et 8 à 48. Le coup plongeant en retire 4 s’il part d’au moins 19 pixels de hauteur ou du bond qui suit une parade de flèche, 2 sinon. À partir de la troisième vague, certains gobelins se jettent sur le nain pour allonger
leur portée. Les deux dernières vagues ajoutent des feintes.

### Record et difficulté

**Échap** rend la main au menu. **Quit** écrit le meilleur score, la difficulté et le plus haut niveau de Story ouvert sur une copie inscriptible. En lancement rapide avec `make run-valbrume-i`, les sauvegardes restent dans `.local/raid/continent/`. Quitter directement NeoST risque de perdre la progression de la session.

[Le code 68000](raid/asm/record.i) lit VALBRM1.SAV et VALBRM2.SAV au lancement. Les écritures ont lieu en mode utilisateur hors du combat. La version 3 ajoute le niveau atteint sur un mot à l’octet 26, puis le CRC32 IEEE à l’octet 28. Les profils V1 de 20 octets, V2 de 30 octets et V3 de 32 octets sont lus en ordre Motorola. Sans rang enregistré, à partir du sixième niveau ou d’un record supérieur à 65 535, le jeu écrit une V4 de 34 octets. Le mot faible du record reste à l’octet 14, le mot fort occupe l’octet 28 et le CRC32 passe à l’octet 30. Une sauvegarde antérieure valide reste disponible pendant l’écriture suivante. Une signature inconnue bloque toute réécriture.

Avec un classement, la V5 conserve les 30 premiers octets de données de la V4 et mesure 74 octets. Les octets 30 à 62 contiennent onze rangs par difficulté dans l’ordre Normal, Hard, Easy (0 pour une case vide, 1 à 4 pour C à S). L’octet 63 reste nul. Les trois mots aux octets 64, 66 et 68 contiennent les exploits, du bit 0 pour les champs au bit 10 pour le phare. Le CRC32 couvre les 70 premiers octets. Le jeu écarte les rangs et les masques hors limites avant de comparer les générations des deux copies.

### Commandes

Le port joystick mémorise une pression brève entre deux lectures.
La fin des gestes accepte une frappe anticipée et le combo au neutre
peut conserver ses deux coups suivants. La touche de direction est prise
en compte dès la pression. Les bruitages YM2149 empruntent temporairement
la voix C de la musique.

## Vérifier

`raid/artificier.rb` contrôle les deux gestes, la visée pendant le
défilement, le renvoi, les dégâts et les deux directions de fuite.
`raid/aventure.rb` teste aussi le répit sur ST et STE, en PAL et en NTSC.
`ruby raid/campagne_st.rb` rejoue la partie au lecteur A et relit le profil
après avoir quitté le jeu.

Depuis la racine, `make test-valbrume-i` lance les contrôles du disque I. Les scripts `raid/manette.rb` et `raid/patrouilles.rb` vérifient les gestes et les rencontres. `raid/aventure.rb` couvre les reprises, les fioles, le retour au menu et les profils. `raid/campagne_i.rb` rejoue toute la campagne en Normal par la manette sur ST PAL. `raid/disquette.rb` démarre le disque sur ST et STE en PAL et en NTSC. `raid/voyage.rb` vérifie la démo, les changements de plan et le générique du port sur une copie du disque. Après compilation, `ruby raid/controle_moulin.rb` compare chacune des 424 images du prologue à une composition indépendante des masques du ST.

Les anciens scénarios de campagne complète reposent encore sur les horaires et les scores antérieurs à la RC25. Pour les nouveaux raccords, les combats et la fin, utiliser `raid/raccord.rb`, `raid/rythme.rb` et `raid/phare.rb`.

Les raccords des maisons et des berges sont lus circulairement. Le village
est conservé sur chaque page tant que la caméra reste fixe et que le héros
n'y a pas sauté. Le bandeau suit les changements de vie et de vague.
La marche des gobelins associe la pose au décalage sur deux pixels.
Les quatre attaques ont chacune quatre poses et deux décalages par sens.
Le jeu arrondit alors l'abscisse au multiple de huit le plus proche.
La teinte verte
de la peau utilise l'entrée de palette des reflets, variable pendant le combat du roi dans le
raid. Les flammes gardent leur cycle de couleurs.

## Le Roi Gobelin

Après la cinquième vague de la ville, la caméra se fixe et Bram commence le duel
avec quatre points de vie en Hard, cinq en Normal ou six en Easy. Le roi a vingt points de vie. Chaque gemme verte en représente
quatre. Approcher sous sa masse et frapper au poignard. Avant + Feu
permet ici de donner un coup d’épaule sans élan.

Les six petits segments sous THE KING représentent sa garde.
Une pointe en retire un, le coup d’épaule et le balayage deux,
une parade parfaite trois et le marteau chargé quatre, plein ou non. À pleine charge il inflige en plus quatre points à travers la garde. Sur le roi à genoux, le coup de grâce est plafonné à huit points : il faut au moins quatre charges pleines pour le vaincre, et ses trois séquences se jouent.
Appuyer sur Bas juste avant l’impact et le maintenir déclenche
une riposte automatique. À distance, elle peut manquer sa cible.

Quand la garde cède, le roi tombe à genoux pendant deux secondes
de jeu. Maintenir Feu, puis relâcher pour asséner un coup de marteau
avec quatre dégâts supplémentaires et un éclair. Sa garde se reforme
au lever. Le roi change de séquence à douze points de vie, puis entre
en furie à cinq. Les rafales sont alors suivies de 65 tops de répit.

| Indice | Menace | Réponse |
| --- | --- | --- |
| Masse levée | Écrasement, deux cœurs | Bouclier de face ou contre |
| Arme près du sol | Balayage | Bouclier de face ou saut |
| Torse en avant | Charge | Bouclier de face ou esquive |
| Masse qui remonte | Seconde frappe | Garder le bouclier levé |
| Genou levé | Coup de botte | Bouclier de face ou recul |
| Masse abattue devant lui | Onde au sol | Bouclier de face ou saut |
| Hache ramenée en arrière | Lancer | Lever le bouclier |
| Arme suspendue | Feinte | Bouclier de face ou contre à la descente |

Depuis la règle de l’écu de face, toute hauteur de garde arrête ces huit attaques. La hauteur juste ne sert plus qu’à la parade précise.

Le test `CAMPAGNE=1 ruby raid/epreuve.rb` joue la campagne réunie dans les trois difficultés sur ST.
Le duel direct vérifie aussi la victoire sans orbe, la rupture et le
blocage des huit attaques sur ST et STE.

## Moteur du raid

- La VBL incrémente un compteur indépendant de la musique. La boucle
  traite les pas en attente avant de produire une nouvelle image.
- Une page stable restaure les empreintes des acteurs, de l'orbe
  et de l'onde. Le défilement renouvelle les bandes du décor.
- Les gobelins ont deux flux de blocs, opaques et masqués. Le nain
  garde en mémoire sa dernière pose décalée. Les pièces du roi sont
  compilées en instructions de dessin directes par `raid/generators/roi.rb`.
- Les deux banques sont embarquées dans le PRG. Les index et motifs de
  la horde sont permutés sur place avec les articulations et intervalles
  du roi. La permutation inverse prépare la revanche sans relecture de
  disquette et libère les 15 360 octets de l'ancienne zone de travail.
- La palette anime les flammes, la furie et les impacts. L'eau et
  les gemmes partagent le vert de la peau, y compris ses variations.
- `raid/BANC.md` détaille les mesures et la commande du banc.
  Le moteur est commun au ST et au STE. Les extensions matérielles
  particulières au STE ne sont pas utilisées.

## Dernier coup

Le nain et les gobelins partagent une trajectoire de 44 pas, avec dix
poses chacun. Le recul suit la direction du coup. Les corps passent
devant le parapet et le rendu borne le dessin et la restauration au bas
de la page. Le dernier gobelin finit sa chute avant l'entrée du roi.
Quand le roi tombe, la couronne rebondit. Le roi reste à terre,
derrière Bram, jusqu’à la fin de la scène. Les messages de fin attendent la sortie des personnages.

Le générateur `raid/generators/chute.rb` produit le dictionnaire des poses et
la trajectoire. `out/Cabrioles.gif` montre les trois séquences capturées
dans NeoST.

## Partie de référence des versions précédentes

La vidéo locale `../../media/valbrume/Valbrume.mp4` montre les cinq vagues et la victoire sur le roi avant cet ajustement
avec la musique et les bruitages du ST dans NeoST. Le score à battre
est de 9 750 points. Le parcours de test vérifie aussi la parade et
la riposte foudroyante dans un essai séparé.

Pour mesurer les vingt vagues du continent et le duel sur la version
actuelle, lancer `MESURE=1 ./raid/verify.sh`. Le détail est dans
[le banc](raid/BANC.md#vérification-du-continent-sur-st-et-ste).
Pour reproduire le parcours des Mines au joystick 1 émulé, lancer
`ruby raid/epreuve.rb`. La capture existante est dans `../../media/valbrume/Mines.mp4`. Ajouter `FILM=out/Mines.mp4` devant la commande
pour enregistrer le parcours ST avec le son du jeu (FFmpeg requis).

La RC4 laisse 76 800 octets libres avant les sauvegardes. Dans
`salle/banques.rb`, `pose_raid?` écarte 74 poses de la banque de campagne.
Leurs indices restent valides et renvoient à la garde. La salle conserve
les 560 poses originales. Les banques du
port et des Mines utilisent la compression différée de RaidPack. Une fois
le titre quitté, le pont réutilise les 10 240 octets du logo en fin de DATA
puis la zone contiguë en BSS. Les tirs des Mines suivent leurs deux caches
de silhouettes dans la banque de la horde. Sur 1 Mo, préférer
un démarrage sans accessoires résidents pour conserver assez de RAM.

### Cadence visuelle PAL

La capture locale `../../media/valbrume/Valbrume-RC14.mp4` montre les
combats dans les champs, les ponts puis leur passage en démo. Le sol
avance d’un pixel par trame dans cette démo, les arches d’un pixel toutes
les deux trames. Le ciel et les plans les plus lointains restent fixes.

Pour mesurer les combats, lancer `ruby raid/course.rb` pour le continent
et `ruby raid/epreuve.rb` pour les îles. Le [banc](raid/BANC.md) distingue
les changements de page vidéo et les changements visibles, car Bram peut
tenir une pose pendant plusieurs trames ou marquer une pause à l’impact.

Sur le titre, le sol progresse d’un pixel par VBL. La course change de pose tous les deux pixels. Le nain est aligné sur un groupe de 16 pixels pour utiliser le dessin direct. En jeu, la garde respire sur 128 tops et la pleine extension arrive au 17e top de charge. Le seuil du coup lourd reste à 10. Les quatre poses de réception durent deux tops chacune et une nouvelle commande peut les interrompre.
