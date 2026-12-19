# Feuille de route du SDK

Pistes issues de [Reservoir Gods](docs/RESERVOIR.md). Les numéros ci-dessous
sont des jalons de travail. Cocher une brique après les essais sur l'hôte
et, pour les routines 68000, sur ST et STE émulés. Avant de stabiliser une
interface, la mesurer sur deux productions et documenter ses limites.

## 0.4 — Animation et chargement

- [x] NG_BOUNDS. Calculer le rectangle visible de chaque pose et le donner à NGTraces. Conserver le pivot et ignorer les poses vides.
- [x] NG_SEQUENCE. Séparer la chronologie des poses NGA1, avec durées, boucles, déplacements et événements à l'entrée de chaque pose.
- [x] Valider les offsets et les tailles des poses masquées et Sparse dans les banques avant rendu. Garder NGA1 et NGB1 compatibles.
- [x] [Mesurer les cycles de restauration](docs/TRACES.md) par rectangle et par ligne sur sprites denses et clairsemés. Les gains en octets ne suffisent pas.
- [x] Ajouter à la [visionneuse](README.md#sequence-editor-and-collision-overlay) l'édition des séquences et la visualisation des zones de collision. Ne pas déduire les collisions du rectangle visible.

## 0.5 — Audio YM2149

- [x] NG_YMFX. Compiler les effets, arbitrer les priorités sur le canal C, préserver le bruit partagé, les ports et la reprise de la musique.
- [x] [Comparer les journaux YM6](docs/YM.md) pour deux consommateurs. Mesurer le coût en VBL et la taille après compression.
- [x] [Étudier une file bornée](docs/YM.md) d'effets simultanés et les enveloppes matérielles.

## 0.6 — Interface et transitions

- [x] [NG_FONT](docs/CONTRATS.md#ng_font). Polices fixes et proportionnelles, métriques par glyphe, centrage, scores, dialogues progressifs et retour à la ligne.
- [x] [NG_FADE](docs/CONTRATS.md#ng_fade). Palettes ST et STE précalculées, noir, blanc et interpolation. Vérifier les extrémités et les bits de poids faible STE.
- [x] [NG_WIPE](docs/CONTRATS.md#ng_wipe). Rideaux, damier, dissolution, ouverture centrale, stores et diagonales avec une progression bornée par trame.

## 0.7 — Accélérations matérielles

- [ ] NG_BLITTER. Détecter le matériel et comparer les copies de NGTraces au 68000 pour déterminer le seuil de bascule. Conserver le chemin logiciel.
- [ ] NG_DMA. Convertir les échantillons, lire en DMA, puis mesurer un mixeur deux voies. Tester l'arrêt et le retour bureau.

## 0.8 — Scènes et ressources

- [ ] NG_CUTSCENE. Compiler les commandes de décor, dialogue, mouvement, son, attente et fondu. Prévoir l'interruption d'une scène.
- [ ] NG_ASSET. Identifiants C et assembleur, types, intégrité, index validé une fois, durée de vie des pointeurs et ressources communes.
- [ ] Mesurer le pic de RAM à la transition et préserver la scène active en cas de chargement incomplet.

## 0.9 — Diagnostic

- [ ] NG_PROFILE. Rapports par routine, mémoire, taille comprimée, cycles et dépassements de trame, avec rejeux reproductibles.
- [ ] Confronter les mesures NeoST au matériel physique et consigner les écarts.

## 1.0 — Distribution

- [ ] Stabiliser les formats et les contrats de registres. Documenter la compatibilité et les migrations.
- [ ] Vérifier une copie isolée du SDK et distribuer les outils macOS, Linux et Windows avec exemples, tests et licences.
