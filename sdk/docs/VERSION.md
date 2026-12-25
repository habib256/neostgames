# Compatibilité 1.0

NGTool annonce sa version par `ngtool --version`. Le sélecteur assembleur
et l'en-tête C de défilement publient NG_SDK_VERSION (trois octets
majeur, mineur, correctif) et NG_SDK_ABI (1). Vérifier une version
minimale puis l'égalité de l'ABI. Ne pas sérialiser les contextes de
travail ni supposer leur taille constante. Recompiler tous les modules
avec les mêmes sélecteurs et réserver les tailles NG_*_BYTES courantes.

## Engagement de compatibilité

Pour la série 1.x, conserver les paramètres, résultats et registres
préservés des routines retenues selon les [contrats](CONTRATS.md).
Les registres déclarés temporaires restent libres. L'ordre des octets
et les signatures ci-dessous restent lisibles. Une rupture d'encodage
demande une nouvelle signature et une procédure de conversion.

| Groupe | Contrat retenu |
| --- | --- |
| Vidéo et système | Entrée et sortie PAL, IKBD, restauration, défilements ST et STE, appels C m68k-elf |
| Rendu | Silhouette masquée, NgPose, NgTrace et restauration CPU, police, fondus et transitions |
| Ressources | NGB1 et NGA1 masqué avec 8 ou 16 phases, NGD1, NGS1, NGF1 et NGP1 |
| Entrées | NgActions et rejeu binaire NGR1 à huit actions |

Les variantes en évaluation restent facultatives. Cela comprend NGA1
sparse, NG_CLIP, NG_COLUMNS, NG_STRIPS, NG_PAIRS, NG_RUNS, NG_INTERLEAVE,
NG_DENSE_SAFE, les lecteurs générés par select.rb,
NG_ASSET et son journal, NGC1, NGM1, NG_INPUT, NG_SAVE,
NG_RANDOM, les mesures JSON, le pilote Blitter et les réglages du mixeur
DMA. Conserver les sources de création et régénérer les données de ces
variantes avec la même version que le lecteur. Les bandes et colonnes de restauration,
le panoramique stéréo et les poses compilées restent des expériences de banc.

## Migration depuis 0.x

1. Recompiler les appels assembleur et C avec les en-têtes livrés.
   Les décalages de paramètres du pont C supposent des pointeurs et
   des arguments longs de quatre octets. Vérifier avec `make c`.
2. Garder les fichiers aux signatures retenues et les options de phase
   correspondantes. Une pose brute sans en-tête ne devient pas une banque
   NGA1 en changeant son extension. Régénérer la banque depuis la feuille.
3. En cas de changement du manifeste, régénérer ensemble les identifiants,
   les scripts NGC1 et les tables. Les fins de ligne participent au tag.
   Les identifiants numériques ne servent pas de clefs de sauvegarde.
4. Le prototype de compilation de poses passe de `tools/compiled.rb` à
   `benchmarks/pose_compiler.rb`. Pour le chemin courant, utiliser
   `ngtool anim --format masked` avec une entrée et une taille de pose,
   puis NgPose et Silhouette.
5. Contrôler les fichiers de référence avec `ruby tests/compat.rb bin/ngtool`
   ou `ruby tests/compat.rb bin/ngtool.exe` dans une archive binaire.
   Ces contrôles s'exécutent sans ROM. Le test du flux NGR1 et le rendu
   sur les deux cibles demandent NeoST et les ROM locales.

## Construire une distribution

Depuis le SDK sur macOS, prévoir Ruby, CMake, Xcode Command Line Tools,
MinGW-w64 x86_64, Zig 0.14.1, zip et unzip. `make package` construit
NGTool universel arm64 et x86_64, Linux x86_64 statique et Windows x86_64.
La variable ZIG accepte le chemin absolu du compilateur. Les archives ZIP
sont placées avec SHA256SUMS dans `out/distribution`. Le paquet source
omet les exécutables. Vérifier les sommes depuis ce dossier avec
`shasum -a 256 -c SHA256SUMS`.

La liste explicite [FILES](../distribution/FILES) sert aussi à
`make verify-host` et `make verify-sdk`. Ajouter les nouvelles sources
après revue, jamais les sorties ni les fichiers locaux. Le premier test
copie le SDK dans un dossier temporaire et retire NEOST_ROOT. Le second
ajoute les essais vidéo, les scènes, les exemples et le pont C.
