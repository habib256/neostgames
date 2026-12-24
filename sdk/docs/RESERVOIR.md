# Pistes pour le SDK à partir de Reservoir Gods

Analyse des sources [GODLIB](https://github.com/ReservoirGods/GODLIB/tree/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9)
et [TOOLS.RG](https://github.com/ReservoirGods/TOOLS.RG/tree/6e1830ae927741043240bedd46f8034092d8f396).
Les propositions ci-dessous sont indépendantes de leur code.

## Transitions

Le module [WIPE de GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/WIPE/WIPE_S.S)
décrit 39 effets par masques. Le SDK propose 39 motifs originaux calculés
sur sa grille de 20 × 25 pavés. Il ne reprend ni les masques ni les routines
de GODLIB. Chaque jeu exporte sa sélection avec `NgUI.wipe_compact`.

## Quatrième lecture pour la version 1.0

J'ai relu les deux révisions indiquées en tête de ce document après les
bancs 0.9. Les dernières mesures recommandent de garder les bandes et
les sprites compilés dans les bancs. Les gains suivants concernent surtout
le temps perdu à diagnostiquer une version, une entrée ou une ressource.

### 1. Faire voyager les tests avec le convertisseur

[GOD_TEST](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/GOD_TEST/GOD_TEST.C#L15-L70)
utilise une liste commune pour déclarer, nommer et lancer ses tests.
[UT_BASE](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/BASE/TEST/UT_BASE.C#L49-L77)
vérifie les largeurs de types et [l'ordre des octets](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/BASE/TEST/UT_BASE.C#L225-L241).
[LinkFile_Relocate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/LINKFILE/LINKFILE.C#L663-L676)
convertit le champ de version avant d'examiner les dossiers.

**Application immédiate.** Le SDK vérifie désormais la largeur des arguments
du pont C dans [camera.c](../examples/scroll/camera.c). Un même
[test de compatibilité](../tests/compat.rb) peut prendre comme argument le
convertisseur décompressé de chaque archive. Il vérifie sept productions
octet par octet et le refus d'une signature NGA2 inconnue. La
[liste de distribution](../distribution/FILES) sert aussi à constituer la
copie isolée testée. Un fichier oublié devient donc détectable avant livraison.

Il faut aussi tester le support final. [UT_DISK](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/DRIVE/TEST/UT_DISK.C#L56-L103)
exerce la recherche d'une place libre et écrit un bloc de huit secteurs.
Le [test ST du SDK](../tests/disque.sh) relit 4097 octets pour couvrir
le début du secteur suivant et vérifie que la saturation du disque laisse
l'image précédente intacte.

### 2. Comparer les ressources de développement et la banque finale

[ASCOT](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/ASCOT/README.TXT#L78-L112)
travaille sur des fichiers individuels, puis les regroupe avant compression.
Pour Coastal Radio, la banque et la table de pointeurs viennent déjà du
[même générateur](../examples/ui/script.rb). Le test actuel compare le
rendu historique au rendu scripté. Une ressource rarement affichée peut
encore échapper aux captures.

**Premier essai recommandé.** Construire sur l'hôte un relevé de chaque
nom, type, longueur et contenu source, puis rouvrir NGB1 et comparer
chaque entrée avec le fichier d'origine. Signaler le premier nom divergent
et son décalage. Échanger deux textes de même taille et modifier un octet
de palette sans changer la longueur. La commande doit refuser les deux
cas. Garder la lecture par répertoire sur l'hôte pour éviter un second
chargeur et des accès GEMDOS supplémentaires en jeu.

### 3. Transformer une panne en point de rejeu

[Except_ShowRegisters](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/EXCEPT/EXCEPT.C#L279-L335)
affiche les registres, le PC, la base du texte, leur différence et une
partie de la pile. [Except_Main](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/EXCEPT/EXCEPT.C#L259-L272)
reste ensuite dans une boucle. La priorité du SDK est de préserver le
retour bureau et les vecteurs.

**Essai sur l'hôte.** Réutiliser la base VBL de [probe.rb](../tests/probe.rb)
et la pile d'appels de [NG_PROFILE](../tools/profile.rb). À l'échec,
conserver les huit derniers PC relatifs, la routine appelante, le dernier
pas complet, la graine et le CRC du PRG. Distinguer une étiquette Echec
d'un plantage avant le premier point de contrôle. Tester deux bases de
chargement, un symbole absent et une sortie normale. Le rapport doit
retrouver le même décalage aux deux bases et refuser un listing périmé.
Aucun nouveau gestionnaire d'exception sur le 68000 dans ce premier essai.

### 4. Tester les doubles commandes plutôt que multiplier les pilotes

[Input_CombinedUpdate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/INPUT/INPUT.C#L418-L455)
recopie successivement les états non nuls de chaque source. Si deux
sources ont des états différents pour la même action, l'ordre compte.
Le [menu du SDK](../examples/ui/menu.i) fusionne les maintiens puis remet
le front du feu à NgActions. Un appui sur le feu pendant qu'Entrée reste
maintenue peut valider une seconde page.

**Régression reproduite sur ST émulé.** Dans le
[test du sélecteur](../tests/menu_video.rb), le feu arrive deux trames
après Entrée, avant son relâchement. Le sélecteur se refermait sans
laisser choisir la scène. Coastal Radio ignore maintenant ce front
quand la validation était déjà maintenue. L'impulsion isolée de feu
d'une seule trame reste acceptée. NgActions et l'encodage NGR1 sont
inchangés. Pour une seconde production, essayer aussi le cas inverse
avec plusieurs boutons physiques et une action de tir répétable.

### 5. Conserver les préférences et scores sans figer la mémoire du jeu

[ACHIEVE](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ACHIEVE/ACH_MAIN.C#L145-L206)
distingue version, identifiant de jeu, construction et compteur de
sauvegarde. [Les tests REGISTRY](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/REGISTRY/TEST/UT_REGIS.C#L145-L165)
vérifient le nombre de notifications et la valeur reçue.

**Prototype local à Coastal Radio.** Sauver uniquement les réglages
validés et les trois couples valeur/scène de chaque classement. Stocker
des clés de scène stables, distinctes des indices du manifeste. Alterner
deux fichiers courts avec version, jeu, génération, longueur et CRC.
Au chargement, choisir la dernière génération complète. Simuler une
écriture interrompue, un autre jeu, un classement mal ordonné et un disque
protégé. Un réglage saturé ne déclenche aucune écriture. Attendre une
deuxième production avant de définir un format public.

### 6. Montrer les erreurs de transparence aux graphistes

[MASKMAKE](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/MASKMAKE/MAIN.C#L75-L95)
inverse le OU des quatre plans. Cette convention assimile le zéro à la
transparence. Dans NGTool, l'indice zéro peut représenter un noir opaque.
Le masque doit provenir de la transparence PNG explicite ou du masque
NGA1. Une vue de diagnostic dans l'atlas pourrait juxtaposer la pose
sur damier, son masque et les groupes opaques, mixtes ou vides par phase.
Vérifier sur une ligne contenant côte à côte noir opaque et transparence,
puis comparer les comptes au coût réel des trois chemins de dessin.

## Troisième lecture pendant NG_DMA

Révisions identiques à celles de la deuxième lecture. Les constats sur
Reservoir Gods viennent du code source. Les mesures ST et STE viennent du
SDK sous NeoST. Le modèle d'avance ci-dessous s'exécute sur l'hôte.

### 1. Séparer avance DMA et délai des impacts

Dans [AudioMixer_Enable](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L185-L214),
la fréquence, le nombre de canaux et une cadence de 50 Hz déterminent une
quantité de travail de deux trames. Le [chemin lent](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L445-L509)
remplace la distance calculée au curseur par une quantité fixe. Garder
l'idée d'un **plafond** par appel. Déterminer les octets nécessaires à
partir du curseur de lecture et de l'avance visée.

Le [modèle du SDK](../benchmarks/dma_margin.rb) compare une politique
simple qui écrit la partie entière de la fréquence divisée par 50 à une
politique qui rétablit trois blocs d'avance, avec deux blocs de travail
au maximum par appel. Un bloc vaut la fréquence divisée par 50, arrondie
au supérieur. Le tampon contient huit blocs. Le test simule 10 000 trames
PAL, dont une sans production à la trame 51. Il ne reproduit ni les
horloges physiques ni le code de GODLIB.

| Hz mono | Première rupture avec quota fixe | Avance minimale avec curseur | Plus gros rattrapage |
| ---: | ---: | ---: | ---: |
| 6 258 | trame 807 | 128 octets | 250 octets |
| 12 517 | trame 748 | 253 octets | 500 octets |
| 25 033 | trame 764 | 502 octets | 1 001 octets |
| 50 066 | trame 3 141 | 1 004 octets | 2 002 octets |

Avec le curseur, aucune rupture sur ces quatre essais. Trois appels
consécutifs manqués déclenchent bien l'alarme. À 6 258 Hz, écrire 125
octets à chaque trame perd huit octets par seconde même sans retard.
En revanche, remplir trois blocs en avance peut ajouter environ **60 ms**
à un événement inséré après les sons déjà préparés. Mesurer le délai
jusqu'au premier échantillon audible, en plus du délai de mise en file.

[HotPot](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/A_SPL.C#L262-L368)
décrémente la durée de validité des demandes et utilise une valeur initiale
de 30 mises à jour. [AudioMixer_PlaySampleDirect](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L321-L356)
préfère une voix libre puis celle qui a le moins d'octets restants.
Pour le SDK, départager les voix de même priorité par durée restante.
Réserver le délai aux ambiances. Pour les impacts, comparer une voix
YM immédiate au remplacement d'une voix DMA, toutes deux sous musique.

### 2. Contrôler le panoramique par la sortie audio

[MIXER](https://github.com/ReservoirGods/GODLIB.SPL/blob/80f62d45c12550936f6513d3e2178b4b49b278b1/MIXER/MIXER.C#L182-L232)
expose gauche, centre, droite et plusieurs lois. Dans
[AudioMixer_MixerSampleActivate](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L258-L285),
les lignes 282–283 réécrivent les gains choisis par le switch. La
sélection affichée ne suffit donc pas à établir les gains appliqués.
Dans le futur banc stéréo, capturer une même impulsion à cinq positions.
Contrôler la symétrie gauche/droite, l'énergie au centre et la saturation
de deux crêtes simultanées. Ajouter les curseurs de lecture et d'écriture
à la représentation du tampon pour relier chaque décrochage à sa trame.

### 3. Fermer les accès aux banques avant de les recycler

[GODLIB publie puis efface les pointeurs des clients](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ASSET/ASSET.C#L52-L106).
Le SDK a désormais deux consommateurs matériels qui peuvent survivre à
l'appelant. Produire dans NGTool une table fixe des références par scène.
À la sortie de A, refuser de nouveaux départs sur A, attendre NgBlitWait,
terminer ou arrêter le son, puis invalider les références propres à A.
Conserver celles de la banque commune. En diagnostic, ajouter un numéro
de génération et des [gardes de début et fin](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/MEMORY/MEMORY.C#L706-L744).
Tester une ancienne référence après A → B → A à la même adresse.

[PACKCHEK](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/PACKCHEK/MAIN.C#L66-L97)
consigne taille disque et taille décompressée. Étendre le budget de
transition avec une ligne par banque et une colonne de mémoire temporaire.
Contrôler la taille effectivement produite au décompactage avant publication.

### 4. Rendre un rejeu indépendant des effets visuels

[GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/RANDOM/RANDOM.C#L106-L141)
permet plusieurs états de tirage, mais leur initialisation dépend de
l'ordre de création. Dériver un état logique et un état visuel de la
graine NGR1 et de deux identifiants fixes. Rejouer avec puis sans
particules et comparer positions, collisions et score à chaque pas.
Conserver le format actuel de [NgReplayNote](../asm/common/replay.i),
qui compresse déjà les suites d'actions identiques. Le
[journal des octets modifiés du noyau](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/KERNEL/KERNEL.C#L753-L805)
devient intéressant si le SDK adopte des entrées analogiques ou plusieurs
joueurs. Mesurer alors les deux encodages sur le même parcours.

### 5. Deux idées de portée limitée

- [La liste bornée de rappels VBL](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/VBL/VBL.C#L83-L124)
  suggère de fixer à l'assemblage l'ordre vidéo, lecture du curseur et YM.
  Garder le mixage dans la boucle principale. Mesurer le pire retard du
  timer B avec défilement, musique et Blitter simultanés.
- [Les classements de GODLIB](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/ACHIEVE/ACH_MAIN.C#L531-L568)
  acceptent un tri croissant ou décroissant. Essayer une table fixe pour
  scores et chronos dans Coastal Radio, avec égalités stables et refus
  d'une entrée hors classement. Attendre un second usage avant extraction.

## Deuxième lecture après le jalon 0.6

Le SDK dispose maintenant des [séquences et du rejeu](../README.md#sequence-editor-and-collision-overlay),
de [mesures de restauration](TRACES.md), d'un [banc YM](YM.md) et de
[texte, fondus et transitions](CONTRATS.md#ng_font). Cette lecture ajoute
les [exemples GODLIB.SPL](https://github.com/ReservoirGods/GODLIB.SPL/tree/80f62d45c12550936f6513d3e2178b4b49b278b1) et le [jeu HotPot](https://github.com/ReservoirGods/GAMES.RG/tree/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE)
aux deux dépôts cités en tête. Les liens fixent les révisions examinées.
Il s'agit d'une lecture des sources, sans compilation des projets Reservoir
Gods. Les mesures citées viennent du SDK. Les noms de cibles proposés
ci-dessous restent des suggestions.

| Ordre | Proposition | Premier résultat vérifiable |
| --- | --- | --- |
| Avant 0.7 | Contrôler la restitution du matériel | Détecter un vecteur oublié malgré un bureau visuellement correct |
| 0.7 | Choisir le Blitter par opération | Même page de 32 000 octets, seuil mesuré par géométrie |
| 0.7 | Mesurer la marge du tampon DMA | Lecture continue lors du bouclage et de la fin de deux sons |
| 0.8 | Décrire les ressources par scène | Échec de chargement sans perte de la scène en cours |
| 0.8 | Compiler les attentes de scénario | Fin normale et interruption déterministes |
| 0.9 | Attribuer le temps aux symboles | Distinguer une routine fréquente d'un pic isolé |
| Expériences | Menus compilés et sprites spécialisés | Deux consommateurs puis décision sur le coût |

### 1. Contrôler le retour au bureau avant toute accélération

[COCOON](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/COCOON/MAIN.C#L416-L449) encadre le lancement d'un programme
par deux relevés, puis [journalise les différences](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/COCOON/MAIN.C#L650-L750).
Il distingue les familles de machines. C'est l'idée la plus utile à court
terme. [Le test de la démo](../tests/coast.rb) compare déjà des captures
après sortie normale et anticipée. Une capture ne révèle pas une interruption
qui pointe encore dans le programme terminé.

**Point précis dans le SDK.** La table de [SauveSysteme](../asm/common/systeme.i#L9-L35)
occupe 13 longs et 11 octets, soit **63 des 64 octets** réservés dans
[la visionneuse](../examples/preview/preview.s). Ajouter un mot dans la
sauvegarde sans changer les appelants dépasserait ce tampon. Le vecteur
IKBD et son masque sont [gérés séparément](../asm/common/ikbd.i#L4-L34),
comme les [registres de défilement STE](../examples/scroll/scroll.s#L30-L40).
Conserver un état distinct pour chaque extension et dériver la taille de
la sauvegarde commune des deux listes d'adresses à l'assemblage.

**Premier essai proposé, `test-restore`.** Un petit programme de test
relève les valeurs stables juste avant la prise de contrôle et juste après
la restitution, avant de rendre la main au bureau. Comparer les vecteurs
VBL, clavier et timers, les masques MFP, la palette et la configuration
vidéo avec des masques par machine. Contrôler l'arrêt du DMA si le test
l'a démarré. Exclure les compteurs libres et les lectures à effet de bord.
Garder un octet témoin après chaque tampon. Exercer fin normale, Échap
pendant un effet et échec d'initialisation. Vérifier le détecteur avec une
différence simulée dans la copie du relevé. Ne jamais laisser un vecteur
volontairement invalide dans TOS.

### 2. Blitter : séparer présence, activation et rentabilité

[GODLIB sélectionne des fonctions par opération](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/GRAPHIC/GRAPHIC.C#L170-L207).
Même en mode accéléré, certaines entrées conservent la même fonction.
[L'exemple BLITTER1](https://github.com/ReservoirGods/GODLIB.SPL/blob/80f62d45c12550936f6513d3e2178b4b49b278b1/BLITTER/BLITTER1.C#L143-L177) bascule à la volée
et mémorise la position précédente pour chaque page logique.
[System_CalcBLT](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SYSTEM/SYSTEM.C#L754-L767) teste le bit 0 de
`Blitmode(-1)`. Selon la [documentation XBIOS](https://freemint.github.io/tos.hyp/en/xbios_special.html),
ce bit indique l'activation et le bit 1 la présence. La fonction est
officiellement disponible à partir de TOS 1.02. Rapporter séparément
ces deux bits et le chemin réellement choisi. Garder la copie 68000 sur
réponse incertaine ou matériel désactivé.

[Blitter_CopyBox](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/BLITTER/BLITTER.C#L141-L229) gère les masques,
le décalage et quatre passages par plan. [NgRestaureTraces](../asm/common/traces.i#L104-L149)
copie des groupes entiers déjà alignés. Essayer d'abord une copie des
quatre plans contigus, sans décalage, puis traiter les sprites séparément.
Pour chaque cas, compter programmation, transfert et attente de fin.

| Cas de test à ajouter à bench-traces | Pourquoi |
| --- | --- |
| 1 × 32 et 16 × 2 groupes × lignes | Même volume de 256 octets, géométrie différente |
| Un rectangle puis huit bandes sur la diagonale existante | Comparer coût de lancement et octets évités |
| Liste saturée, copie de 32 000 octets | Garder la boucle MOVEM comme référence |
| Copie avec effet YM et entrée joystick | Relever aussi le retard maximal des interruptions |

Sur la [diagonale du banc](TRACES.md), le 68000 prend déjà 9 273 cycles
pour huit bandes contre 13 584 pour le rectangle. À géométrie inchangée,
les 4 848 cycles d'enregistrement des bandes restent dus. Les 4 425 cycles
de restauration laissent **environ 553 cycles par bande**, tous frais de
copie compris, pour égaler la référence en moyenne. C'est un seuil à
battre, sans présumer du résultat du Blitter. Comparer aussi les pires
trames et les octets de garde.

### 3. DMA : visualiser l'avance et tester les limites du tampon

[Le programme MIXER](https://github.com/ReservoirGods/GODLIB.SPL/blob/80f62d45c12550936f6513d3e2178b4b49b278b1/MIXER/MIXER.C#L168-L232) rend le tampon visible
et permet de changer le panoramique. [HotPot](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/A_SPL.C#L262-L315)
sépare demandes de sons et disponibilité du lecteur. Ses
[priorités et durées de validité](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/A_SPL.C#L325-L368)
donnent une piste pour les sons que l'on peut retarder. Pour les impacts,
garder la priorité immédiate étayée par [nos essais YM](YM.md).

**Détail important.** L'entrée [AudioMixer_Vbl](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER_S.S#L87-L105)
appelle AudioMixer_Slow. [Le chemin C](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/AUDIO/AMIXER.C#L445-L509)
calcule une distance au curseur DMA puis réaffecte une taille fixe à
`ringSize` ligne 467. La boucle découpe ensuite le travail aux limites
du tampon et des deux échantillons, en remplaçant une voix terminée par
du silence. Ce découpage est réutilisable comme principe. Il reste à
mesurer comment maintenir l'avance réelle en cas de retard.

**Essai proposé.** Commencer par une sortie mono et deux sources courtes
de longueurs différentes. Enregistrer position de lecture, position
d'écriture, avance minimale en octets, retards et cycles par bloc.
Distinguer plein et vide avec un compteur de production. Provoquer la fin
des deux sources avant, sur et après le retour au début du tampon. Retarder
un remplissage d'une trame. Comparer les octets mixés à une référence hôte
puis vérifier la sortie WAV et le silence final. Sur ST sans DMA, rejouer
les mêmes événements en YM. Le journal YM6 seul ne couvre pas le DMA.

### 4. Générer la liste des ressources réellement nécessaires

[HotPot active des sections par masque](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/RESOURCE.C#L135-L214).
Une ressource reste chargée tant qu'une section active l'utilise.
[Resource_LogGenerate](https://github.com/ReservoirGods/GAMES.RG/blob/4dcd5689f41208dfd621a30c39b0069f1c1a199d/HOTPOT/CODE/RESOURCE.C#L515-L544) parcourt
les sections et journalise les fichiers. [GODLIB suit le pic d'allocation](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/MEMORY/MEMORY.C#L240-L253).
Ce sont trois idées complémentaires pour NG_ASSET.

Proposer à NGTool un manifeste ordonné avec identifiant, type, banque,
taille et scènes utilisatrices. Générer les constantes VASM et C depuis
la même source. Croiser la liste déclarée et les accès relevés sur plusieurs
rejeux. Signaler les ressources jamais observées sans les supprimer
automatiquement. Un embranchement rare peut expliquer leur absence.

Pour une transition A vers B, calculer le maximum simultané des octets
communs, des ressources propres à A et B, des écrans, du son et de la
mémoire temporaire. Compter une banque commune une seule fois.
[NgChargeBanque](../asm/common/banque.i#L90-L147) attend déjà une zone
libre. Valider B dans cette zone, basculer seulement après succès et
attendre que les anciens pointeurs vidéo et audio soient libérés avant
de réutiliser A. Tester fichier tronqué, mauvais type, manque de place
et transition annulée pendant un son.

### 5. Des attentes explicites pour les scènes

[Le moteur de scènes](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/CUTSCENE/CUT_SYS.C#L143-L176) distingue animation,
déplacement, fondu et délai. [La boucle](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/CUTSCENE/CUT_SYS.C#L206-L245)
met à jour les objets puis avance le script jusqu'à une attente. Attention,
les commandes [d'attente du son et du texte](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/CUTSCENE/CUT_SYS.C#L306-L369)
ont des branches vides dans cette révision.

Pour une première version, compiler sur l'hôte des commandes linéaires.
Chaque départ d'effet renvoie un identifiant. Une attente désigne
l'opération précise et sa fin, y compris si elle est interrompue.
Borner les commandes immédiates par pas logique et refuser à la compilation
les attentes sans producteur. Éviter la récursion au premier essai.
Utiliser [Coastal Radio](../examples/ui/ui.s) comme référence, puis une
seconde scène avec dialogue et mouvement simultanés. Rejouer chaque sortie
anticipée et vérifier page, palette, silence et prochaine scène.

### 6. Deux outils de diagnostic complémentaires

[Profiler_HBL](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/PROFILER/PROFILES.S#L33-L47) échantillonne le compteur
ordinal dans un tampon circulaire de 32 Kio. [PROST](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/PROST/MAIN.C#L45-L93)
associe un exécutable et un profil pour produire un rapport.
Pour NG_PROFILE, commencer par exploiter [les traces et symboles VASM](../tests/probe.rb)
sur l'hôte. Produire par routine le nombre d'appels, la médiane, le maximum
et le numéro de la pire trame avec la graine du rejeu. Séparer temps propre,
sous-appels et interruptions. Un échantillonnage donne une distribution,
pas le nombre exact de cycles d'un appel. Réserver la sonde HBL à une
expérience sur machine réelle où son coût et les conflits raster sont mesurés.

### 7. Deux expériences à garder hors du chemin critique

- **Menus compilés.** [FEBUILD](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/FEBUILD/MAIN.C#L21-L43) transforme
  une description en données. [FED](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/FE/FED.H#L181-L230) sépare visibilité,
  verrouillage, listes et réglages. Essayer trois contrôles avec NG_FONT
  et NgActions. Un choix absent du matériel doit être distingué d'un choix
  visible mais verrouillé. Tester une page sans aucun choix actif, les
  touches maintenues et le retour à la sélection précédente.
- **Sprites compilés.** [AsmSprite](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/ASPRITE.C#L398-L490)
  produit des instructions selon les valeurs rencontrées. Le code observé
  manipule des pixels de 16 bits. Pour nos quatre plans, expérimenter
  une génération VASM sur l'hôte qui élimine les groupes vides et simplifie
  les groupes opaques. Limiter l'essai à deux poses fréquentes entièrement
  visibles, avec repli sur Silhouette aux bords. Mesurer code, banque,
  taille RaidPack et cycles sur les seize phases avant toute intégration.

## Première lecture et essais initiaux

[Les sprites RLE](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/SPRITE/RSPRITE.C)
alternent sauts et pixels. NgSparse conserve le groupe planaire de seize
pixels et remplace les groupes vides par des bits. Une pose de 32 × 13
à 16 décalages occupe 3 528 octets contre 6 240. Sous NeoST, ST et STE
1 Mio donnent environ 5 111 cycles contre 5 553 dans le cas entièrement
visible du banc. Le résultat dépend de la densité et du cadrage.
Garder le format masqué par défaut.

## État des pistes aux versions 0.2 et 0.3

NGTool 0.2 couvre les trois premières pistes avec `budget`, `bench-anim`,
`anim` et les routines NG_ANIM et NG_TRACES. La version 0.3 ajoute
la visionneuse interactive, NG_REPLAY et les banques NGB1. Les commandes
sont décrites dans le [README](../README.md) et les registres dans
[CONTRATS.md](CONTRATS.md).

1. **Comparer les coûts par pose.**
   [PACKCHEK](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/PACKCHEK/MAIN.C#L78-L94)
   relève les tailles sur disque et après décompression. Ajouter à la
   génération un rapport des octets résidents, des octets comprimés avec le
   même codec, du code et des cycles. Une économie de RAM ne prédit pas
   le gain sur disquette. Mesurer aussi des poses opaques et hors champ.
2. **Exporter plusieurs poses depuis une feuille.**
   [BSBMAKER](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/BSBMAKER/MAIN.C#L288-L306)
   décrit cadres, pas, masque et pivot. Commencer par une grille et produire
   les offsets longs des poses, leurs dimensions et le point d'ancrage.
   [BSBVIEW](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/BSBVIEW/BSBVIEW.C#L112-L158)
   inspire une boucle de prévisualisation sur la cible. Vérifier la stabilité
   du pied au changement de pose et les deux bords de l'écran.
3. **Restaurer le fond par page.**
   [Graphic_ChunkList](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/GRAPHIC/GRAPHIC.C#L529-L589)
   conserve offset et hauteur par colonne de seize pixels. Comparer à des
   rectangles de largeur variable. Borner la liste, restaurer la page entière
   en cas de saturation et tester deux objets qui se croisent puis disparaissent.
   L'offset zéro est valide. Garder un compteur explicite.
4. **Rejouer les actions logiques.**
   [Kernel_Main](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/KERNEL/KERNEL.C#L225-L330)
   sélectionne les entrées avant la mise à jour. Capturer après fusion clavier
   et joystick, conserver les impulsions courtes, la graine et le pas logique.
   Comparer des états de jeu à intervalles fixes sur ST et STE.
5. **Regrouper les ressources par scène.**
   [MAKELINK](https://github.com/ReservoirGods/TOOLS.RG/blob/6e1830ae927741043240bedd46f8034092d8f396/MAKELINK/MAIN.C)
   regroupe un dossier. [LinkFile_FileLoadAt](https://github.com/ReservoirGods/GODLIB/blob/ae600aae192f35c8fe8a7e8164ec0e4caaa7e6e9/LINKFILE/LINKFILE.C#L337-L377)
   permet au client de fournir le tampon. Préférer un manifeste ordonné,
   vérifier la capacité et les bornes avant lecture et mesurer le pic de RAM
   lors d'un changement de scène avec ressources communes.
