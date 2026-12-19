# Les Forges des profondeurs

Tableau autonome de la Megademo II pour ST et STE 1 Mo, 320 × 200 en
16 couleurs. La disquette démarre par AUTO. Espace rend la main au système.

Lancer `./forges/build.sh` depuis neostmegademo2 avec Ruby, vasm et mtools.
Le résultat se trouve dans `out/Forges.st` et `out/FORGES.PRG`. Monter
une copie de la disquette. L’initialisation calcule seize décalages de
la cité souterraine avant la première image.

## Animation

La cité avance d’un pixel toutes les douze trames. Le pilier, le colosse,
la roue et le viaduc en prennent quatre, les ateliers deux et le parvis une.
Le wagon roule en sens inverse. La roue utilise seize poses sur un huitième
de tour. Les deux nains se font face. Les seize poses de chacun synchronisent
la flexion des jambes, la prise du marteau, le coup et les étincelles.

Le timer B lance le parvis à la ligne 178. Le fond est construit en trois
trames et publié à la quatrième. La musique YM et les deux marteaux partagent
un cycle de trente-deux trames.

## Taille du colosse

La version retenue remplace la deuxième roue par le colosse. Le panorama
lointain boucle sur 320 pixels pour libérer de la mémoire. Le colosse
de 192 × 100 utilise 13 groupes de 16 pixels par ligne avec le débordement,
10 octets par groupe et 16 décalages, soit 208 000 octets. On peut comparer
les variantes avec `COLOSSE=160 ./forges/build.sh` ou 176 ou 192.

Le tampon haut fait 100 lignes. Sur le circuit de 512 pixels, les 320 pixels
visibles laissent 192 pixels cachés. Au-delà il faudrait traiter deux fragments
du même objet aux deux bords. Cette limite décrit ce moteur et ce cadrage.

## Vérification

Après construction de la version 192, lancer `./forges/verify.sh` avec
neost-headless et les TOS UK 1.04 et 1.62 locaux. Prévoir 900 Mo temporaires.
Sur 1 240 intervalles sur chaque machine émulée, le parvis a avancé 1 240 fois,
le tablier 620 fois et le viaduc 310 fois. Les yeux du pilier et le bijou du
colosse ont avancé d’un pixel toutes les quatre trames pendant leur visibilité.
Essai sur machine physique à faire.
