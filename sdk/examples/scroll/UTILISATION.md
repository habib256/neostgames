# Défilement horizontal en basse résolution

Depuis le SDK, `make` produit `examples/scroll/out/SCROLL.PRG` avec Ruby et
VASM. `make c` assemble aussi `SCROLLC.PRG` avec GCC et Binutils m68k-elf.
L'exemple déplace une fenêtre de 320 × 200 sur un paysage de 384 × 200.
Le mouvement couvre 64 pixels dans les deux sens et se termine au bureau.

## Contrat des routines

- Appeler `NgEstSTE` une fois en superviseur. D0.L vaut 1 pour un cookie
  vidéo STE. En l'absence de cookie, employer le chemin logiciel.
- Placer en A0 la base paire du panorama au format écran entrelacé quatre
  plans. D0.W contient le décalage horizontal en pixels, D1.W le pas en
  octets, multiple de huit de 160 à 664. Le décalage doit rester entre 0
  et deux fois le pas moins 320. Les bornes sont à la charge de l'appelant.
- ST, `NgScrollST` écrit 160 octets par ligne dans une page distincte
  indiquée par A1, sur D2.W lignes de 1 à 200. Aligner la page sur 256
  octets pour la présenter telle quelle. Prévoir une page supplémentaire
  pour éviter de redessiner celle dont le balayage se termine. La copie
  générique de 200 lignes prend plusieurs trames. Pour un jeu, préférer
  les bandes courtes ou la préparation de phases décalées.
- STE, `NgScrollSTE` affiche directement les 200 lignes de la source
  en RAM vidéo. L'appeler en superviseur au début de la VBL. La routine
  programme la base, le compteur courant, la largeur supplémentaire et le
  décalage avec préchargement. A1 et D2 sont inutilisés en entrée. Restaurer
  les registres au retour au bureau comme dans l'exemple. Le programme
  suppose un bureau standard en basse résolution sans effets vidéo actifs.

Les en-têtes assembleur documentent les registres de travail. Les routines
de défilement n'utilisent ni BSS ni pile supplémentaire. Le PRG commun
réserve les trois pages du ST même si le chemin STE est retenu.

## Appel depuis le C

`include/c/ng_scroll.h` expose les adaptateurs de `c/scroll.i` avec l'ABI
GCC m68k-elf et des arguments de 32 bits. Le programme assembleur passe
le bon point d'entrée à `camera.c`, dont le code autonome est incorporé au
PRG. Le script refuse les références à reloger dans cette fonction. Une
production entièrement en assembleur peut inclure les deux modules vidéo
sans l'adaptateur ni le compilateur C.

## Vérification

`NEOST_ROOT=/chemin/vers/neost AVEC_C=1 make test-video` exerce quatre
combinaisons dans NeoST, avec les TOS UK 1.04 et 1.62 locaux et 1 Mo.
Sans AVEC_C, seul le chemin assembleur est testé. Chacune des 106 images
PAL consécutives doit correspondre à un recadrage exact des 64 000 pixels.
Sur STE, le banc exige un pixel de déplacement à chaque trame et un
demi-tour au pixel 64. Ces essais sous émulation ne certifient pas le
comportement sur machine physique.
