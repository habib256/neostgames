NG_SDK_VERSION equ $010000
NG_SDK_ABI equ 1
; Sélectionner les modules avec -DNG_SYSTEME=1, -DNG_SPRITE=1, etc.
; Inclure en section texte hors du chemin normal, sauf pour l'entrée système.
    ifd NG_SYSTEME
    include "asm/common/systeme.i"
    endc
    ifd NG_CLIP
    include "asm/common/clip.i"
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
    ifd NG_DENSE_SAFE
    include "asm/common/dense_safe.i"
    endc
    ifd NG_RUNS
    include "asm/common/runs.i"
    endc
    ifd NG_PAIRS
    include "asm/common/pairs.i"
    endc
    ifd NG_INTERLEAVE
    include "asm/common/interleave.i"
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
    ifd NG_INPUT
    include "asm/common/input.i"
    endc
    ifd NG_RESTORE
    include "asm/common/restore.i"
    endc
    ifd NG_SPARSE
    include "asm/common/sparse.i"
    endc
    ifd NG_COLUMNS
    include "asm/common/columns.i"
    endc
    ifd NG_STRIPS
    include "asm/common/strips.i"
    endc
    ifd NG_ANIM
    include "asm/common/anim.i"
    endc
    ifd NG_TRACES
    include "asm/common/traces.i"
    endc
    ifd NG_BANK
    include "asm/common/banque.i"
    endc
    ifd NG_CUTSCENE
    include "asm/common/cutscene.i"
    endc
    ifd NG_ASSET
    ifnd NG_BANK
    include "asm/common/banque.i"
    endc
    include "asm/common/asset.i"
    endc
    ifd NG_MENU
    include "asm/common/menu.i"
    endc
    ifd NG_RANDOM
    include "asm/common/random.i"
    endc
    ifd NG_REPLAY
    include "asm/common/replay.i"
    endc
    ifd NG_SAVE
    include "asm/common/save.i"
    endc
    ifd NG_BOUNDS
    ifnd NG_TRACES
    include "asm/common/traces.i"
    endc
    include "asm/common/bounds.i"
    endc
    ifd NG_SEQUENCE
    include "asm/common/sequence.i"
    endc
    ifd NG_YMFX
    include "asm/common/ymfx.i"
    endc
    ifd NG_FONT
    include "asm/common/font.i"
    endc
    ifd NG_FADE
    include "asm/common/fade.i"
    endc
    ifd NG_WIPE
    include "asm/common/wipe.i"
    endc
    ifd NG_BLITTER
    ifnd NG_TRACE_BYTES
    include "asm/common/traces.i"
    endc
    include "asm/common/blitter.i"
    endc
    ifd NG_DMA
    include "asm/ste/dma.i"
    endc
    ifd NG_DMA_MIX
    include "asm/ste/mix.i"
    endc
    ifd NG_MIX_QUEUE
    include "asm/ste/mix_queue.i"
    endc
