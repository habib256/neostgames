# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Développer pour le ST et le STE

Le matériel réel prime. Cible initiale PAL couleur, 1 Mo, 68000 sans accélérateur.
Écrire les commentaires et les guides en français, les README, interfaces et journaux en anglais.
Ne publier aucune ROM, image commerciale, clé ou configuration locale. Monter des copies des disquettes.
Conserver les crédits et les licences des ressources. Ne pas modifier le cœur de NeoST pour faciliter une production.

## Commandes

Partir de la racine. `make help` liste les cibles, `make` construit les sept disquettes et l'exemple du SDK.

| Besoin | Commande |
| --- | --- |
| Construire un jeu | `make valbrume` ou `make etincelle` |
| Jouer dans NeoST | `make run-valbrume`, `make run-etincelle`, `make run-vibe` |
| Jouer la disquette publiée de Valbrume I, sans construire | `make play-valbrume` |
| Tester selon les fichiers modifiés | `make test-changed`, avec `BASE=HEAD~1` ou `LONG=1` au besoin |
| Suite courte, puis longue | `make test`, `make test-long` |
| Tester le démarrage de Valbrume depuis une copie de la disquette sur ST et STE émulés | `make test-valbrume-disk` |
| Comparer les disquettes reconstruites à releases et aux références locales de out | `make check` |
| Retouches d'animation | `make test-animations`, `make test-forge`, `make migration` |

releases ne contient que la dernière version des productions terminées, aujourd'hui NeoST Megademo et Valbrume I. Les candidates numérotées vont dans out/rc et les disquettes de développement dans out/tests, hors de Git. Pour publier une autre production, l'ajouter à RELEASES dans tools/disks.rb et au tableau du README.

`make release` remplace l'image suivie dans releases. La réserver à une mise à jour voulue. `make snapshot` et `make update-valbrume` n'écrivent que dans out/tests.

Le Makefile racine trouve VASM dans tools/bin et NeoST dans ../neost. Les appels directs, `make -C sdk` compris, n'héritent pas de ces valeurs. Les exporter avant de lancer un seul test.

```sh
export VASM="$PWD/tools/bin/vasmm68k_mot" NEOST_ROOT="$(cd ../neost && pwd)"
make -C sdk test                                   # SDK sans émulateur ni ROM
ruby games/valbrume/raid/manette.rb                # joystick ST et STE, après make valbrume
ruby games/valbrume/raid/epreuve.rb                # roi et Mines, CAMPAGNE=1 ajoute les trois actes
SHORT=1 SCENES=1 EXTRA=0 FRAMES=20 MACHINES=st ruby games/valbrume/raid/banc.rb
sh demos/neostmegademo2/verify-menu.sh             # après make megademo2
```

Les essais en émulation demandent build/neost-headless et les ROM tos104uk.img (ST) et tos162uk.img (STE) dans NEOST_ROOT. `make megademo2` et `make valbrume-ii` demandent aussi Pack68, à installer une fois avec `PACK68_HOME="$HOME/.cache/pack68" sh sdk/tools/pack68/setup.sh`. Les autres outils figurent dans le [README](README.md).

## Vue d'ensemble

La chaîne est la même partout. Des générateurs Ruby, Node, Python ou C écrivent les données dans le dossier out du projet, VASM les intègre par `incbin`, sdk/tools/pack.rb comprime si besoin et sdk/tools/disque.sh produit l'image de 720 Kio. Ne rien modifier dans out ni dans .build, corriger le générateur.

- **Valbrume est un seul programme assemblé depuis games/valbrume/salle/salle.s.** Sans option, il donne l'étude de salle. ROUTE ajoute traversee, RAID ajoute raid/asm et la campagne, DISQUETTE ajoute le prologue et réduit les panoramas à leur phase zéro. Une modification dans mouvements, salle ou traversee touche donc la campagne.
- **Deux binaires du jeu.** out/RAID.PRG entre directement au titre et sert aux tests et au banc. out/AVENTURE.PRG est la version DISQUETTE, lancée par `make run-valbrume` et comprimée dans out/Raid.st. PORT.PAK et MINES.PAK doivent accompagner les deux.
- **Les sprites du nain passent par plusieurs couches.** Les poses viennent de mouvements et de la banque hybride Node (animations/hybrid, animations/forge, sdk/tools/rig). Si animations/edits.json existe, ses retouches priment. salle/genere.rb en tire les banques du jeu. `VALBRUME_FORGE=0` désactive la banque hybride.
- **assets/valbrume sert deux productions**, le jeu et le panorama de demos/neostmegademo2/valbrume. Retester les deux.
- **Megademo II embarque Vibe, Étincelle et les quatre scènes de Scrolling.** Une modification de ces productions change aussi sa disquette. Iron Dawn applique edition.patch à une copie de demos/neostmegademo. Modifier cette première démo peut casser le correctif.
- **Les tests rejouent des entrées à des trames fixes** et lisent la mémoire ou les captures de neost-headless. Ils retrouvent les variables par leurs labels VASM. Un label renommé, une cadence ou un équilibrage modifié peut demander de recaler les entrées ou les scores attendus.

Les registres et tampons de chaque routine du SDK sont dans [CONTRATS.md](sdk/docs/CONTRATS.md), les règles du combat dans [RAID.md](games/valbrume/RAID.md), les mesures dans [BANC.md](games/valbrume/raid/BANC.md).

## Répartition

| Domaine | Sources | Validation |
| --- | --- | --- |
| Architecture et 68000 | sdk/asm et sdk/include | make -C sdk test |
| Matériel vidéo, passerelle C | sdk/examples/scroll | AVEC_C=1 make test-sdk |
| Outils de conversion | sdk/tools, tools/spectrum512 | make check |
| Graphismes et animation | assets/valbrume, games/valbrume/mouvements | make prototypes |
| Son et démos | demos, assets/valbrume/ballade.rb | make test-demos |
| Combat, manette et IA | games/valbrume/raid, salle et traversee | make test-valbrume puis make test-long |
| Jeu minimal intégré | games/etincelle | make test-etincelle |
| Compression et banques | sdk/tools/pack.rb, games/valbrume/raid/generators/banques.rb | make check puis make test-long |
| Performances | games/valbrume/raid/banc.rb | make bench |

En cas de délégation, attribuer des chemins distincts et éviter deux générations dans le même out. Une seule personne réunit les résultats et vérifie les disquettes. Ne pas pousser sans demande.

## Contraintes de conception

- Le SDK se construit isolément. Aucune référence aux productions ou aux sources de NeoST. NEOST_ROOT ne sert qu'aux lancements et tests externes.
- Donner la priorité au 68000. Documenter les registres, alignements, mémoire temporaire et préconditions. Le C est facultatif. Garder un chemin ST pour les optimisations STE.
- Préparer les données sur l'hôte ou au chargement. Éviter les allocations dans la boucle de jeu. Consigner le coût mémoire, la taille comprimée, les cycles et le débit pertinent avant et après toute optimisation.
- Conserver une routine spécialisée dans le jeu tant qu'une extraction générique n'a pas été mesurée. Tester au moins deux consommateurs avant de figer une interface.
- Vérifier les retours bureau, les transitions, la cadence logique et le joystick. Distinguer une sonde dans l'émulateur d'un essai sur machine physique.
