# Scrolling — Megademo II

Dans Megademo II, les quatre scènes sont accessibles directement aux pages 5 et 6 de la disquette principale. La version autonome Scrolling.st conserve son menu à vignettes sur ST et STE couleur 1 Mio. Le titre reste en
place. Les quatre vignettes défilent verticalement tandis que le texte
du bas défile à l’horizontale. Les flèches désignent la scène centrale.

| Touche | Fonction |
| --- | --- |
| Haut, bas | Faire défiler les scènes dans les deux sens |
| Entrée ou Espace | Lancer la scène centrale |
| 1 | Néon |
| 2 | Valbrume |
| 3 | Les Forges des profondeurs |
| 4 | Givre |
| A | Enchaîner les quatre scènes à raison de 1 536 trames par scène |
| Espace dans une scène | Revenir au menu ou avancer pendant la visite automatique |
| Échap pendant la visite | Interrompre la visite |
| Échap dans le menu | Quitter |

Depuis le menu initial, Haut puis Entrée ouvre directement Givre. Attendre la
fin du défilement avant de valider. Le chargement depuis la disquette prend
plusieurs secondes.

## Construction

Depuis `neostmegademo2`, lancer `./scrolling/build.sh` avec Ruby, un compilateur C,
vasm 68000, mtools et lz4. Le résultat est `out/Scrolling.st`. L’option
`--menu` réemploie les quatre PRG déjà construits. Monter une copie du disque.
Les vignettes sont des extraits RVB 160 × 34 de nos propres captures.

Le programme AUTO lit un seul bloc LZ4 à la fois, le décompresse dans une
zone partagée de 916 000 octets, reloge les adresses du PRG et efface sa BSS.
L’entrée Supexec commune permet de reprendre la main après chaque scène.
Ce chargeur est spécifique aux fichiers produits par ce constructeur.

## Vérification dans NeoST

Lancer `./scrolling/verify.sh` avec `../build/neost-headless` et les TOS UK
1.04 et 1.62 locaux. Le script utilise une copie en lecture seule et affiche
le répertoire temporaire des journaux et captures (environ 18 Mo).
Sur chaque modèle, il vérifie le menu initial, lance Givre par Haut puis Entrée,
puis Néon, Valbrume et les Forges par leurs raccourcis. Il envoie Espace
après chaque scène et vérifie que le menu revient.

Le contrôle compare trois couleurs caractéristiques par écran sur des
captures espacées de 500 trames. Il valide les transitions en émulation.
La cadence et les animations relèvent des contrôles propres à chaque scène.
