; Sélectionner les modules avec -DNG_SYSTEME=1, -DNG_SPRITE=1, etc.
; Inclure en section texte hors du chemin normal, sauf pour l'entrée système.
    ifd NG_SYSTEME
    include "asm/common/systeme.i"
    endc
    ifd NG_SPRITE
    include "asm/common/silhouette.i"
    endc
    ifd NG_COPIE
    include "asm/common/copie.i"
    endc
    ifd NG_PACK
    include "asm/common/pack.i"
    endc
