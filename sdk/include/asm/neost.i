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
    ifd NG_LIGNE
    include "asm/common/ligne.i"
    endc
    ifd NG_NUAGE
    include "asm/common/nuage.i"
    endc
    ifd NG_VAGUE
    include "asm/common/vague.i"
    endc
    ifd NG_RUBAN
    include "asm/common/ruban.i"
    endc
    ifd NG_PANORAMA
    include "asm/common/bande.i"
    include "asm/common/cylindre.i"
    endc
    ifd NG_YM
    include "asm/common/ym.i"
    endc
    ifd NG_PAL
    include "asm/common/pal.i"
    endc
    ifd NG_IKBD
    include "asm/common/ikbd.i"
    endc
