# Séparation de NeoST et NeoSTGames

Point de départ de NeoST au 19 décembre 2026, révision `83f542e06aaf37fe716110a9aba3ae0b9e4c6f27`.
La seconde mégadémo et Valbrume proviennent aussi du travail local hors historique Git.
Le dépôt commence par un instantané des productions. Les ROM, caches et outils binaires locaux sont exclus.

| Ancien emplacement dans NeoST | Emplacement dans NeoSTGames |
| --- | --- |
| neostmegademo | demos/neostmegademo |
| neostmegademo-belier | demos/neostmegademo-belier |
| neostmegademo2 | demos/neostmegademo2 |
| neostmegademo2/{raid,salle,traversee,mouvements} | games/valbrume |
| Ressources partagées entre le jeu et les panoramas | assets/valbrume |
| Conversion Spectrum 512 pour la première démo | tools/spectrum512 |
| Disquettes distribuables | releases pour les versions terminées, out/rc et out/tests en local pour les autres |

Le jeu principal produit Raid.st, publié sous le nom Valbrume.st. Les premières études de mouvements, de salle et de traversée se reconstruisent avec `make prototypes`.
Le correctif Iron Dawn conserve la version de Caldera de cette édition. La mégadémo principale garde la révision suivante du shoot.

## Vérification

Depuis une copie des sources versionnées, reconstruire avec `make check`. Le contrôle compare les noms et chaque octet des fichiers FAT des images de 737 280 octets. Les horodatages et identifiants de volume peuvent varier.
Les deux éditions de la première démo disposent aussi de sommes de contrôle internes.
Les [profils de test](../benchmarks/PROFILS.md) nécessitent une installation locale de NeoST pour les essais en émulation.

## Frontière du SDK

Le [SDK](../sdk/README.md) fournit le socle assembleur, les outils de préparation et un exemple de défilement ST et STE avec interface C facultative.
Les règles de combat, les banques de niveaux et le rendu spécialisé de Valbrume restent dans le jeu.
Avant de mutualiser une routine, conserver une mesure de référence, tester les deux machines et vérifier le coût en RAM et en taille compressée.
