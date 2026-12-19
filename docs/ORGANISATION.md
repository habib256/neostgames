# Où ranger les fichiers

Les commandes `make` partent de la racine. `make help` affiche les cibles disponibles.

| Dossier | Contenu |
| --- | --- |
| [games](../games/) | Jeux et prototypes associés. Chaque jeu possède son guide et son dossier de compilation. |
| [demos](../demos/) | Productions de la scène Atari. La seconde mégadémo et Scrolling partagent un dossier. |
| [sdk](../sdk/) | Code 68000, interface C facultative, outils, exemples et tests autonomes. |
| [assets](../assets/) | Générateurs utilisés par plusieurs productions. |
| [tools](../tools/) | Conversion, lancement avec NeoST et contrôles des disquettes. |
| [examples](../examples/DEPART.md) et [benchmarks](../benchmarks/PROFILS.md) | Points de départ et protocoles de mesure. |
| [releases](../releases/) | Sept disquettes de diffusion. Toujours monter une copie. |

## Fichiers locaux exclus de Git

- Les dossiers `out/` et `export/` contiennent les résultats de compilation et les données intermédiaires. Le programme de développement de Valbrume et ses deux banques doivent rester ensemble dans `games/valbrume/out/`.
- La copie de compilation de la variante Iron Dawn se trouve dans `.build/iron-dawn/`. Modifier les illustrations et le correctif dans `demos/neostmegademo-belier/`.
- Le dossier `media/` accueille les captures et vidéos à conserver, classées par production. La documentation peut aussi citer des captures temporaires produites dans `out/`.
- Les sauvegardes privées de la migration sont dans `.local/archives/`. L’assembleur facultatif se trouve dans `tools/bin/`.

`make check` reconstruit les disquettes et vérifie leur contenu. `make release` actualise les exemplaires locaux de diffusion. Aucun envoi vers GitHub ne découle de ces commandes.
