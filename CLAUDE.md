# Développer pour le ST et le STE

Le matériel réel prime. Cible initiale PAL couleur, 1 Mo, 68000 sans accélérateur.
Écrire les commentaires et les guides en français, les README, interfaces et journaux en anglais.
Ne publier aucune ROM, image commerciale, clé ou configuration locale. Monter des copies des disquettes.
Conserver les crédits et les licences des ressources. Ne pas modifier le cœur de NeoST pour faciliter une production.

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
| Compression et banques | sdk/tools/pack.rb, games/valbrume/raid/banques.rb | make check puis make test-long |
| Performances | games/valbrume/raid/banc.rb | make bench |

En cas de délégation, attribuer des chemins distincts et éviter deux générations dans le même out. Une seule personne réunit les résultats et vérifie les disquettes. Ne pas pousser sans demande.

## Contraintes de conception

- Le SDK se construit isolément. Aucune référence aux productions ou aux sources de NeoST. NEOST_ROOT ne sert qu'aux lancements et tests externes.
- Donner la priorité au 68000. Documenter les registres, alignements, mémoire temporaire et préconditions. Le C est facultatif. Garder un chemin ST pour les optimisations STE.
- Préparer les données sur l'hôte ou au chargement. Éviter les allocations dans la boucle de jeu. Consigner le coût mémoire, la taille comprimée, les cycles et le débit pertinent avant et après toute optimisation.
- Conserver une routine spécialisée dans le jeu tant qu'une extraction générique n'a pas été mesurée. Tester au moins deux consommateurs avant de figer une interface.
- Vérifier les retours bureau, les transitions, la cadence logique et le joystick. Distinguer une sonde dans l'émulateur d'un essai sur machine physique.
