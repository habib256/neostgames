# Feuille de route du SDK

**Priorité — éprouver les idées du SDK dans les jeux.**
Après le premier profil privé pour la difficulté et le record,
[NG_SAVE](docs/CONTRATS.md#ng_save) permet d'essayer les copies alternées
dans Coastal Radio. Chaque jeu garde son propre format de données. Voir les
[pistes issues de la quatrième lecture de Reservoir Gods](docs/RESERVOIR.md#quatrième-lecture-pour-la-version-10)
et le [contrat de compatibilité 1.0](docs/VERSION.md). La validation
physique du profil, du son STE et la piste HBL restent ouvertes.
Les travaux jusqu'à 0.6 figurent dans les [jalons réalisés](#jalons-réalisés).

Le [dossier Reservoir Gods](docs/RESERVOIR.md) relie chaque piste aux sources
de GODLIB, GODLIB.SPL, TOOLS.RG et HotPot. Les noms de modules et de cibles
à créer sont provisoires. Les numéros indiquent l'ordre de travail.

| Jalon | Dépendances | Résultat attendu |
| --- | --- | --- |
| 0.7 | Sauvegarde système, NG_TRACES, bancs vidéo et YM | Sorties contrôlées, copie accélérée et audio DMA optionnels |
| 0.8 | Banques NGB1, NG_SEQUENCE, NG_FONT, NG_FADE, NG_WIPE | Scènes, menus et ressources pilotés par des données |
| 0.9 | Rejeux NGR1, mesures des deux jalons précédents | Profils reproductibles et choix des optimisations |
| 1.0 | Contrats éprouvés et essais sur matériel | SDK autonome et distribution des outils |

### Règles de validation

- Cibler le 68000 PAL couleur, 1 Mio. Garder un chemin ST et un SDK utilisable sans le dépôt parent. Réserver les allocations au chargement.
- Cocher après essais sur l'hôte et, pour le 68000, sur ST et STE émulés. Sur une machine sans l'extension, exercer le repli. Distinguer les résultats physiques.
- Documenter registres, alignement, pile et durée de vie des tampons dans [CONTRATS.md](docs/CONTRATS.md). Éprouver chaque interface sur deux productions avant stabilisation.
- Mesurer avant et après sur le même rejeu. Publier RAM maximale, octets bruts et RaidPack, cycles moyens et maximaux, débit et trames perdues. Conserver les résultats négatifs.

## 0.7 — Restitution et accélérations matérielles

### 0.7.1 — NG_RESTORE et mesures de référence

Première étape inspirée de COCOON. Voir [la table actuelle](asm/common/systeme.i)
et les [essais de restitution](tests/restore.rb).

- [x] Dériver la taille de l'état système des listes d'adresses VASM. Vérifier les appelants et poser des témoins après les tampons. La visionneuse réserve 64 octets dont 63 utilisés.
- [x] Séparer les états IKBD et défilement STE. Prévoir des rappels indépendants pour les pilotes Blitter et DMA, vérifiés avec des routines témoins. Restaurer uniquement les extensions prises en charge, y compris si l'initialisation s'arrête à mi-chemin.
- [x] Créer `test-restore` avec deux relevés avant prise de contrôle et après restitution. Comparer vecteurs VBL, clavier et timers, masques MFP, configuration vidéo, palette et directions YM. Définir les bits stables par machine et exclure les lectures à effet de bord.
- [x] Tester fin normale, Échap pendant un effet, erreur de chargement et refus monochrome. Injecter une différence dans la copie d'un relevé pour prouver que le test la signale. Conserver aussi les captures du bureau.
- [x] Étendre [la sonde](tests/probe.rb) pour conserver machine, graine, pas logique, trame, cycles et retard maximal des interruptions de timer. Comparer à pas fixes l'état d'un même rejeu sur ST et STE.

### 0.7.2 — NG_BLITTER

Le [pilote](docs/CONTRATS.md#ng_blitter) offre une copie bloquante et une
copie avec préparation simultanée de la pose. Voir les [mesures](docs/TRACES.md#copie-et-travail-en-parallèle).
Le seuil automatique reste provisoire en attendant les essais physiques.

- [x] Interroger `Blitmode(-1)` lorsque disponible. Distinguer présence, activation et choix effectif. Revenir au 68000 si le matériel est absent, désactivé ou incertain.
- [x] Reprendre la bascule interactive de BLITTER1 pour comparer les chemins sur la même scène. Conserver l'état des traces par page et contrôler les changements de page.
- [x] Raccorder le pilote réel à NgRestoreBlitter. Vérifier la fin de la copie et la restitution après abandon.
- [x] Commencer par les rectangles alignés de NgRestaureTraces, quatre plans contigus. Mesurer programmation, transfert et attente de fin. Comparer ensuite effacement, page entière et sprites masqués séparément.
- [x] Étendre `bench-traces` aux géométries 1 × 32 et 16 × 2 groupes × lignes, aux huit bandes, aux objets qui se croisent puis disparaissent et à la saturation de liste. Vérifier les 32 000 octets et les gardes.
- [x] Mesurer les seuils par opération et géométrie, avec YM et joystick actifs. Pour la diagonale actuelle, comparer la copie des huit bandes aux 4 425 cycles du 68000, puis le total aux 9 273 cycles. Conserver le chemin le plus fiable si le gain est incertain.

### 0.7.3 — NG_DMA

- [x] Ajouter à NGTool une conversion d'échantillons avec format, fréquence et longueur explicites. Vérifier silence, crêtes, signe et longueurs limites sur l'hôte.
- [x] Jouer un échantillon mono sur STE. Raccorder le pilote réel à NgRestoreDma. Tester arrêt, redémarrage, sortie anticipée, restitution et rejet d'un échantillon invalide. Sur ST, rejouer les mêmes événements avec [NG_YMFX](docs/YM.md).
- [x] Simuler sur l’hôte la dérive du quota fixe, le rattrapage sur curseur et une rupture volontaire aux quatre fréquences.
- [x] Construire un tampon circulaire avec compteurs de production et de lecture. Visualiser les curseurs comme dans MIXER. Relever avance minimale, retards, sous-alimentations et cycles par bloc.
- [x] Mixer deux sources de longueurs différentes. Découper aux limites du tampon et de chaque source, puis remplacer les voix terminées par du silence. Tester les trois positions autour du bouclage et un remplissage retardé d'une trame.
- [x] Comparer les octets à une référence hôte, puis vérifier la capture WAV et le silence final. Contrôler simultanément le journal YM6 pour la musique.
- [x] Comparer la file de HotPot aux impacts immédiats. Expirer les ambiances périmées, préférer une voix libre, puis à priorité égale la durée restante la plus courte. Rejouer une rafale à deux voix occupées.
- [x] Mesurer du déclenchement au premier échantillon audible, avance du tampon comprise. Comparer l'impact YM immédiat et le remplacement DMA sous musique.
- [x] Comparer coût mono et stéréo, mémoire et débit. Tester cinq panoramiques, la symétrie, l’énergie au centre et deux crêtes simultanées dans le WAV.
- [x] Mesurer l’amorçage, le coût courant et le rattrapage du mixeur mono aux quatre fréquences STE sous NeoST. Voir [le banc](benchmarks/mix_rates.rb).
- [ ] Mesurer sur STE physique la prélecture, le délai audible sous musique et la marge de rattrapage. Vérifier les quatre modes et le retour bureau après interruption.

## 0.8 — Ressources, scènes et menus

### 0.8.1 — NG_ASSET

Voir le [contrat des banques](docs/CONTRATS.md#ng_asset), les [essais hôte](tests/manifest.rb)
et la [transition sur ST et STE émulés](tests/assets_scene.rb). Le test
mesure 440 octets de banques simultanées pour les trois banques de sa
transition. Cette transition utilise des banques NGB1 sans compression.
Pour les flux compressés, le [sélecteur de banques](docs/PREDICTION.md#banque-résidente)
produit séparément des lecteurs bornés pour NG_BANK.

- [x] Étendre [les banques](asm/common/banque.i) avec un manifeste ordonné. Générer les mêmes identifiants en VASM et en C, préciser type, intégrité, taille, banque et scènes utilisatrices. Préserver la lecture NGB1.
- [x] Valider l'index une fois au chargement. Associer les ressources partagées à des masques de sections comme dans HotPot. Définir quand les pointeurs deviennent invalides.
- [x] Journaliser les accès sur plusieurs rejeux. Comparer ressources déclarées et observées. Signaler les données jamais vues et les dépendances manquantes sans supprimer les branches rares.
- [x] Étendre `ngtool budget` au pic de transition A vers B. Compter une fois les banques communes, puis A et B propres, écrans, audio, pile et espace de décompression. Comparer à un compteur de pic réel.
- [x] Produire un relevé par banque inspiré de PACKCHEK avec tailles disque, décompressée et temporaire. Refuser une taille réellement produite différente du manifeste.
- [x] Charger et valider B dans un tampon libre avant la bascule. Conserver A sur lecture courte, mauvais type, erreur d'intégrité ou manque de place. Attendre la fin des accès vidéo et audio avant réutilisation.
- [x] Invalider les références par génération après la dernière lecture DMA ou Blitter. Tester la réutilisation de la même adresse et les gardes autour des banques.
- [x] Tester A → B → A, annulation pendant un son et ressource commune à trois sections. Vérifier les transitions avec un budget de 1 Mio.

### 0.8.2 — NG_CUTSCENE

- [x] Compiler des scripts linéaires de décor, dialogue, animation, mouvement, son, fondu et transition. Résoudre les identifiants via NG_ASSET et refuser les commandes inconnues.
- [x] Associer un identifiant à chaque opération. Attendre un délai ou la fin précise d'un mouvement, d'une animation, d'un texte, d'un son ou d'un fondu. Définir le résultat d'une interruption.
- [x] Borner les commandes immédiates par pas logique. Refuser les attentes sans producteur et les appels récursifs. Tester la pause, la reprise et le saut de scène sans événement doublé.
- [x] Reproduire [Coastal Radio](examples/ui/ui.s) avec les mêmes six transitions. Ajouter une scène où dialogue et mouvement se chevauchent. Comparer les rejeux, la cadence et l'état final après interruption à chaque étape.

### 0.8.3 — NG_MENU

- [x] Compiler des pages inspirées de FEBUILD et FED. Commencer par une action, une liste de choix et un curseur borné avec titre, position et valeur initiale.
- [x] Distinguer visibilité et verrouillage. Utiliser NG_FONT et NgActions pour les entrées clavier et joystick. Préserver la sélection au retour d'une sous-page.
- [x] Tester page vide ou entièrement verrouillée, option indisponible sur ST, maintien des directions, impulsion brève, validation et retour. Vérifier le même parcours avec NG_REPLAY.
- [x] Partager la fusion clavier et joystick entre PAD, le menu et la visionneuse avec [NG_INPUT](docs/CONTRATS.md#ng_input). Tester les touches affectées à la même action, les appuis entre deux lectures et leur rejeu NGR1.
- [x] Éprouver le format sur un écran de réglages et un sélecteur de scènes avant de le figer.
- [x] Essayer un classement borné dans Coastal Radio, scores décroissants et chronos croissants, égalités stables et refus hors classement. Attendre un deuxième usage avant extraction.

## 0.9 — Diagnostic et optimisations à mesurer

### 0.9.1 — NG_PROFILE

- [x] Séparer les tirages logiques et visuels issus de la graine NGR1. Vérifier le même rejeu avec et sans particules.
- [x] Fixer à l’assemblage l’ordre vidéo, relevé DMA et YM en VBL. Mesurer le retard maximal du timer B avec défilement, Blitter et musique. Garder le mixage dans la boucle principale.
- [ ] Si des commandes analogiques ou multijoueurs arrivent, comparer NGR1 à un journal des octets modifiés sur les mêmes parcours, en taille et en cycles.
- [x] Associer les traces de la sonde 0.7 aux symboles VASM sur l'hôte, comme PROST associe profil et programme. Gérer la relocalisation et les appels imbriqués.
- [x] Rapporter par routine appels, temps propre, sous-appels, interruptions, médiane, maximum et dépassements de trame. Conserver le numéro et la graine permettant de rejouer le pire cas.
- [x] Réunir profil, pic mémoire et taille comprimée dans un rapport comparable entre deux versions. Tester un appel rare et long face à une routine courte et fréquente.
- [ ] Confronter les mesures NeoST au ST et au STE physiques. Étudier une sonde HBL séparée, mesurer son surcoût, les pertes du tampon et les conflits raster. Distinguer échantillonnage et cycles exacts.

### 0.9.2 — Sprites compilés et bandes de restauration

- [x] Choisir deux poses fréquentes à partir des profils. Générer du VASM sur l'hôte pour les quatre plans, en omettant les groupes vides et en simplifiant les groupes opaques. Garder Silhouette pour les bords.
- [x] Comparer le résultat à Silhouette et NgSparse sur les seize phases, au centre et hors champ. Vérifier masque, pivot, pages et octets de garde. Mesurer code et données ensemble, bruts et comprimés.
- [x] Tester les bandes précalculées de `bench-traces` sur des poses réelles denses et clairsemées. Comparer au rectangle visible et à la restauration par colonnes. Inclure l'enregistrement des zones dans les cycles.
- [x] Décider séparément de l'intégration de chaque optimisation sur deux productions. Documenter les compromis et conserver le rendu générique disponible.

## 1.0 — Stabilisation et distribution

- [x] Stabiliser les formats et les contrats de registres retenus. Documenter compatibilité, versions et migrations. Retirer les expériences non retenues des interfaces publiques.
- [x] Vérifier une copie isolée du SDK sans ROM pour les tests hôte, puis avec les tests ST et STE, le chemin C facultatif et les exemples. Vérifier qu'aucun exemple ne dépend d'une production.
- [x] Distribuer les outils macOS, Linux et Windows avec exemples, tests, crédits et licences. Exclure ROM, captures privées, configurations locales et sorties de travail.

Les ZIP 1.0 sont produits localement par `make package`. Le test
de compatibilité du binaire livré a été exécuté sur macOS arm64.
La validation native des autres architectures reste à faire.

## Suite proposée après 1.0

- [ ] Exécuter `tests/compat.rb` sur les convertisseurs extraits sous Linux x86_64, Windows x86_64 et macOS Intel. Comparer les sept sorties binaires de référence.
- [x] Comparer les fichiers sources et le contenu NGB1 de Coastal Radio. Détecter deux entrées permutées de même longueur et une modification de palette.
- [x] Ajouter au diagnostic de la sonde les derniers PC relatifs, la pile des appels, la graine, le pas et l'identité du PRG. Tester deux relogements et le refus d'un listing périmé.
- [x] Conserver la difficulté et le record dans un premier profil privé. Tester écriture interrompue, version incompatible et support protégé sur ST et STE émulés.
- [x] Partager la gestion de deux copies GEMDOS entre la sonde minimale et le [profil de Coastal Radio](examples/ui/profile.i). Contrôler les réglages, les deux classements et les clés de scène indépendantes de l'ordre des ressources.
- [x] Prévisualiser le masque dans l'atlas avec le noir opaque et les pixels transparents. [Comparer la densité par phase aux coûts de dessin](docs/RESERVOIR.md#masques-et-coût-des-décalages).
- [x] [Cadrer les sprites sur les quatre bords](docs/RESERVOIR.md#cadrage-des-sprites-sur-les-quatre-bords) avec NG_CLIP. Tester les deux formats, les gardes mémoire, le rejeu vertical et les contours dans la visionneuse.

## Jalons réalisés

### 0.2 et 0.3 — Premières pistes de Reservoir Gods

- [x] NGTool, export de poses et pivots, estimations RAM et RaidPack, `bench-anim` et comparaison du rendu masqué avec NgSparse.
- [x] NG_ANIM, NG_TRACES et restauration indépendante par page, avec repli sur la page entière en cas de saturation.
- [x] Visionneuse, rejeu des actions logiques NG_REPLAY et chargement de banques NGB1 dans un tampon fourni par l'appelant.

### 0.4 — Animation et chargement

- [x] NG_BOUNDS. Calculer le rectangle visible de chaque pose et le donner à NGTraces. Conserver le pivot et ignorer les poses vides.
- [x] NG_SEQUENCE. Séparer la chronologie des poses NGA1, avec durées, boucles, déplacements et événements à l'entrée de chaque pose.
- [x] Valider les offsets et les tailles des poses masquées et Sparse dans les banques avant rendu. Garder NGA1 et NGB1 compatibles.
- [x] [Mesurer les cycles de restauration](docs/TRACES.md) par rectangle et par ligne sur sprites denses et clairsemés. Les gains en octets ne suffisent pas.
- [x] Ajouter à la [visionneuse](README.md#sequence-editor-and-collision-overlay) l'édition des séquences et la visualisation des zones de collision. Ne pas déduire les collisions du rectangle visible.

### 0.5 — Audio YM2149

- [x] NG_YMFX. Compiler les effets, arbitrer les priorités sur le canal C, préserver le bruit partagé, les ports et la reprise de la musique.
- [x] [Comparer les journaux YM6](docs/YM.md) pour deux consommateurs. Mesurer le coût en VBL et la taille après compression.
- [x] [Étudier une file bornée](docs/YM.md) d'effets simultanés et les enveloppes matérielles.

### 0.6 — Interface et transitions

- [x] [NG_FONT](docs/CONTRATS.md#ng_font). Polices fixes et proportionnelles, métriques par glyphe, centrage, scores, dialogues progressifs et retour à la ligne.
- [x] [NG_FADE](docs/CONTRATS.md#ng_fade). Palettes ST et STE précalculées, noir, blanc et interpolation. Vérifier les extrémités et les bits de poids faible STE.
- [x] [NG_WIPE](docs/CONTRATS.md#ng_wipe). Rideaux, damier, dissolution, ouverture centrale, stores et diagonales avec une progression bornée par trame.
